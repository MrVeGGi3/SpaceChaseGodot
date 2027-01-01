extends Node

## Fora da nave o O₂ vem do tanque do traje (SurvivalSystem).
var is_player_outside : bool = false
## Ids dos perfis em data/difficulty/, do mais fácil ao mais difícil.
const DIFFICULTIES : Array[StringName] = [&"relax", &"moderate", &"realistic", &"interstellar"]
const DEFAULT_DIFFICULTY := &"moderate"
## Dificuldade da partida (id de DIFFICULTIES). Saves antigos sem dificuldade contam como Moderado.
var difficulty : String = "moderate":
	set(value):
		difficulty = value if StringName(value) in DIFFICULTIES else String(DEFAULT_DIFFICULTY)
		_profile = null
var _profile : DifficultyProfile
## A construção do sintetizador pede para o painel abrir.
var synthesizer_requested : bool = false

@export_category("Studies Variables")
var metallurgy_bonus : float
var botany_bonus : float
var electronics_bonus : float

## Painel de estudo aberto: ocupa o Barry, que não anda nem trabalha (robôs seguem).
signal studying_changed
var studying := false:
	set(value):
		if studying == value:
			return
		studying = value
		studying_changed.emit()

@export_category("Control")
var slot_index : int
var is_new_game : bool
var is_paused : bool = false
var is_game_over : bool = false

# Condições de vitória (GDD): consertar bico e reator, abastecer com H2
# e ter 10 robôs de conserto prontos. Metal e H2 são depositados na cabine.
@export_category("Win Game Conditions")
const NOZZLE_METAL_GOAL := 100.0
const REACTOR_METAL_GOAL := 3500.0
const FUEL_H2_GOAL := 5000.0
const REPAIR_ROBOTS_GOAL := 10
var nozzle_metal : float = 0.0
var reactor_metal : float = 0.0
var fuel_h2 : float = 0.0

## Deposita metal ou H2 nos consertos da nave. Retorna quanto foi depositado.
## Bônus atual de um estudo (&"metallurgy", &"botany", &"electronics"); 0 para outros ids.
func study_bonus(study : StringName) -> float:
	match study:
		&"metallurgy":
			return metallurgy_bonus
		&"botany":
			return botany_bonus
		&"electronics":
			return electronics_bonus
	return 0.0

## `limit` = quanto depositar no máximo (o padrão é tudo o que couber).
func deposit(kind : StringName, limit := INF) -> float:
	var amount := minf(depositable(kind), limit)
	match kind:
		&"nozzle":
			nozzle_metal += amount
		&"reactor":
			reactor_metal += amount
		&"fuel":
			fuel_h2 += amount
		_:
			return 0.0
	ResourceStore.add(DEPOSIT_RESOURCE[kind], -amount)
	return amount

## O que cada depósito gasta do estoque.
const DEPOSIT_RESOURCE : Dictionary[StringName, StringName] = {
	&"nozzle": &"metal", &"reactor": &"metal", &"fuel": &"hydrogen",
}

## Quanto dá para depositar agora: o menor entre o estoque e o que falta.
func depositable(kind : StringName) -> float:
	var missing := 0.0
	match kind:
		&"nozzle":
			missing = NOZZLE_METAL_GOAL - nozzle_metal
		&"reactor":
			missing = REACTOR_METAL_GOAL - reactor_metal
		&"fuel":
			missing = FUEL_H2_GOAL - fuel_h2
		_:
			return 0.0
	return minf(ResourceStore.amount(DEPOSIT_RESOURCE[kind]), missing)

func get_win_game_status() -> bool:
	return missing_conditions().is_empty()

## As 4 condições de vitória, na ordem do radar: kind, name_key, current, goal, unit, done.
func conditions() -> Array[Dictionary]:
	var list : Array[Dictionary] = [
		_condition(&"nozzle", "NOZZLE", nozzle_metal, NOZZLE_METAL_GOAL, "kg"),
		_condition(&"reactor", "REACTOR", reactor_metal, REACTOR_METAL_GOAL, "kg"),
		_condition(&"fuel", "FUEL", fuel_h2, FUEL_H2_GOAL, "L"),
		_condition(&"robots", "FIX_ROBOTS_NECESSARY",
				ConstructionSystem.ready_count(&"repair_robot"), REPAIR_ROBOTS_GOAL, ""),
	]
	return list

func _condition(kind : StringName, name_key : String, current : float, goal : float, unit : String) -> Dictionary:
	return {"kind": kind, "name_key": name_key, "current": current, "goal": goal,
			"unit": unit, "done": current >= goal}

## Condições de vitória que ainda faltam (vazio = pode decolar).
func missing_conditions() -> Array[StringName]:
	var missing : Array[StringName] = []
	for c in conditions():
		if not c.done:
			missing.append(c.kind)
	return missing

## Texto de progresso de uma condição: "40/100 kg".
static func condition_progress(c : Dictionary) -> String:
	return ("%d/%d %s" % [mini(int(c.current), int(c.goal)), int(c.goal), c.unit]).strip_edges()

func victory_to_dict() -> Dictionary:
	return {"nozzle_metal": nozzle_metal, "reactor_metal": reactor_metal, "fuel_h2": fuel_h2}

func victory_from_dict(data : Dictionary) -> void:
	nozzle_metal = float(data.get("nozzle_metal", 0.0))
	reactor_metal = float(data.get("reactor_metal", 0.0))
	fuel_h2 = float(data.get("fuel_h2", 0.0))

## Estatísticas da partida mostradas no final (salvas em "stats").
var stats := {"events_faced": 0, "constructions_built": 0}

func reset_stats() -> void:
	stats = {"events_faced": 0, "constructions_built": 0}

func add_stat(key : String, amount := 1) -> void:
	stats[key] = int(stats.get(key, 0)) + amount

func stats_to_dict() -> Dictionary:
	return stats.duplicate()

func stats_from_dict(data : Dictionary) -> void:
	reset_stats()
	for key in stats:
		stats[key] = int(data.get(key, 0))

## Final da partida: o extra da dificuldade (Realístico, Interestelar) ou o normal.
func ending_id() -> StringName:
	var extra := difficulty_profile().extra_ending
	return extra if extra != &"" else &"normal"

func reset_ship_repairs() -> void:
	nozzle_metal = 0.0
	reactor_metal = 0.0
	fuel_h2 = 0.0

## Perfil da dificuldade atual (multiplicadores de balanceamento).
func difficulty_profile() -> DifficultyProfile:
	if _profile == null:
		_profile = load_difficulty(StringName(difficulty))
	return _profile

static func load_difficulty(id : StringName) -> DifficultyProfile:
	return load("res://data/difficulty/%s.tres" % id)
