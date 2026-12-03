class_name EventDirector
extends Node
## Imprevistos (GDD: Dificuldade). Depois da carência (GRACE_MINUTES de partida),
## a cada tick sorteia um evento com chance `events_per_day * minutos / 1440` do perfil;
## só entram eventos com gravidade até `max_event_severity` e que não estejam acontecendo.
## Eventos `until_repaired` só acabam com repair(). Aplica os efeitos
## (quebrar, parar construções, drenar recursos) e avisa o HUD por sinais.

signal event_started(event : GameEventData)
signal event_ended(event : GameEventData)
## A lista de eventos ativos mudou (começo, fim ou carregamento).
signal changed

const MINUTES_PER_DAY := 1440.0
## Sem imprevistos nos 2 primeiros dias de partida.
const GRACE_MINUTES := 2.0 * MINUTES_PER_DAY
const CATALOG : Array[GameEventData] = [
	preload("res://data/events/wind_gust.tres"),
	preload("res://data/events/power_outage.tres"),
	preload("res://data/events/sandstorm.tres"),
	preload("res://data/events/oxygen_leak.tres"),
	preload("res://data/events/recycler_failure.tres"),
]

var rng := RandomNumberGenerator.new()
## Eventos em andamento: id -> minutos restantes.
var _active : Dictionary[StringName, float] = {}
## Minutos de jogo desde o começo da partida (para a carência).
var elapsed_minutes := 0.0

func _ready() -> void:
	add_to_group(SaveSystem.PERSIST_GROUP)
	TimeManager.tick.connect(simulate)

func data(id : StringName) -> GameEventData:
	for e in CATALOG:
		if e.id == id:
			return e
	push_error("Imprevisto desconhecido: %s" % id)
	return null

func is_active(id : StringName) -> bool:
	return _active.has(id)

func active_events() -> Array[GameEventData]:
	var events : Array[GameEventData] = []
	for id in _active:
		events.append(data(id))
	return events

func remaining_minutes(id : StringName) -> float:
	return _active.get(id, 0.0)

## Eventos que a dificuldade atual permite e que não estão acontecendo.
func eligible() -> Array[GameEventData]:
	var profile := GameManager.difficulty_profile()
	return CATALOG.filter(func(e): return e.severity <= profile.max_event_severity \
			and e.allowed_in(profile.id) and not _active.has(e.id))

func simulate(minutes : float) -> void:
	if GameManager.is_game_over:
		return
	elapsed_minutes += minutes
	for id in _active.keys():
		var event := data(id)
		for resource_id in event.resource_drain:
			ResourceStore.add(resource_id, -event.resource_drain[resource_id] \
					* GameManager.difficulty_profile().resource_use * minutes)
		if event.until_repaired:
			continue
		_active[id] -= minutes
		if _active[id] <= 0.0:
			_end(id)
	if not is_inside_grace():
		_roll(minutes)
	_apply_halts()

func _roll(minutes : float) -> void:
	var chance := GameManager.difficulty_profile().events_per_day * minutes / MINUTES_PER_DAY
	if chance <= 0.0 or rng.randf() >= chance:
		return
	var options := eligible()
	if not options.is_empty():
		start(options[rng.randi_range(0, options.size() - 1)].id)

func is_inside_grace() -> bool:
	return elapsed_minutes < GRACE_MINUTES

func _end(id : StringName) -> void:
	var event := data(id)
	_active.erase(id)
	_apply_halts()
	event_ended.emit(event)
	changed.emit()

## Eventos ativos que só acabam com conserto, na ordem em que começaram.
func repairable_active() -> Array[GameEventData]:
	return active_events().filter(func(e): return e.until_repaired)

## Dá para consertar agora: evento ativo com conserto e recursos no estoque.
func can_repair(id : StringName) -> bool:
	var event := data(id)
	return _active.has(id) and event.until_repaired and ResourceStore.can_afford(event.repair_cost)

## Conserta um evento `until_repaired`: gasta o custo, o tempo do conserto passa
## (o efeito continua durante ele) e o evento acaba.
func repair(id : StringName) -> bool:
	if not can_repair(id):
		return false
	var event := data(id)
	ResourceStore.try_spend(event.repair_cost)
	TimeManager.advance(event.repair_minutes)
	if _active.has(id):
		_end(id)
	return true

## Começa um evento agora (também usado pelos testes). Falso se já está acontecendo.
func start(id : StringName) -> bool:
	var event := data(id)
	if event == null or _active.has(id):
		return false
	_active[id] = event.duration_minutes
	GameManager.add_stat("events_faced")
	_break_targets(event)
	_apply_halts()
	event_started.emit(event)
	changed.emit()
	return true

func _break_targets(event : GameEventData) -> void:
	if event.break_chance <= 0.0:
		return
	var candidates := ConstructionSystem.placed().filter(
			func(c): return c.is_ready() and event.affects(c.data.id))
	_shuffle(candidates)
	var broken := 0
	for c in candidates:
		if event.max_breaks > 0 and broken >= event.max_breaks:
			return
		if rng.randf() < event.break_chance:
			c.break_down()
			broken += 1

func _shuffle(list : Array) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = list[i]
		list[i] = list[j]
		list[j] = tmp

## Liga/desliga a parada das construções conforme os eventos ativos
## (inclui as colocadas durante o evento e as recriadas ao carregar).
func _apply_halts() -> void:
	for c in ConstructionSystem.placed():
		var halted := false
		for id in _active:
			var event := data(id)
			if event.halts_targets and event.affects(c.data.id):
				halted = true
				break
		c.set_halted(halted)

# --- save -------------------------------------------------------------------

func persist_key() -> String:
	return "events"

func to_dict() -> Dictionary:
	var active := {}
	for id in _active:
		active[String(id)] = _active[id]
	return {"active": active, "elapsed_minutes": elapsed_minutes}

func from_dict(d : Dictionary) -> void:
	_active.clear()
	# Saves de antes da carência já passaram dela.
	elapsed_minutes = float(d.get("elapsed_minutes", GRACE_MINUTES))
	var active = d.get("active", {})
	if active is Dictionary:
		for id in active:
			if CATALOG.any(func(e): return e.id == StringName(id)):
				_active[StringName(id)] = float(active[id])
	changed.emit()
