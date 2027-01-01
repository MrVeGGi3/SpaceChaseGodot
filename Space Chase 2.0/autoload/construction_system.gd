extends Node
## Catálogo dos tipos de construção e registro das que estão colocadas no mapa.
## As construções se registram ao serem colocadas (Construction.place / load_array)
## e saem ao deixar a árvore: ninguém varre grupos por frame.

signal registry_changed

const CATALOG : Array[ConstructionData] = [
	preload("res://data/constructions/repair_robot.tres"),
	preload("res://data/constructions/miner_robot.tres"),
	preload("res://data/constructions/water_condenser.tres"),
	preload("res://data/constructions/hydroponics.tres"),
	preload("res://data/constructions/synthesizer.tres"),
	preload("res://data/constructions/solar_panel.tres"),
]
## Robôs de conserto (GDD): o jogador designa robôs prontos para obras e consertos.
## Cada robô designado trabalha na velocidade do jogador, mesmo sem ele por perto;
## robôs livres não ajudam. Ao terminar a obra, os robôs voltam a ficar livres.
const REPAIR_ROBOT := &"repair_robot"

var _placed : Array[Construction] = []
## Durante load_array as construções chegam uma a uma: não redistribuir robôs no meio.
var _loading := false

func data(id : StringName) -> ConstructionData:
	for d in CATALOG:
		if d.id == id:
			return d
	push_error("Construção desconhecida: %s" % id)
	return null

## Instancia (sem adicionar à árvore) uma construção do tipo `id`, em modo PLACING.
func create(id : StringName) -> Construction:
	var d := data(id)
	var c : Construction = d.scene.instantiate()
	c.data = d
	return c

func register(c : Construction) -> void:
	if c in _placed:
		return
	_placed.append(c)
	c.state_changed.connect(_on_state_changed)
	c.tree_exiting.connect(unregister.bind(c))
	registry_changed.emit()

func unregister(c : Construction) -> void:
	if c not in _placed:
		return
	_placed.erase(c)
	c.state_changed.disconnect(_on_state_changed)
	c.tree_exiting.disconnect(unregister)
	_fit_assignments()
	registry_changed.emit()

func _on_state_changed(_state) -> void:
	_fit_assignments()
	registry_changed.emit()

func placed(id : StringName = &"") -> Array[Construction]:
	if id == &"":
		return _placed.duplicate()
	return _placed.filter(func(c): return c.data.id == id)

## A obra ou o conserto em que o jogador está trabalhando (null se nenhum).
func player_work() -> Construction:
	for c in _placed:
		if is_instance_valid(c) and c.is_working():
			return c
	return null

func count(id : StringName) -> int:
	return placed(id).size()

## Quantas estão prontas e funcionando (não quebradas).
func ready_count(id : StringName) -> int:
	return placed(id).filter(func(c): return c.is_ready()).size()

func has(id : StringName) -> bool:
	return count(id) > 0

func is_at_limit(id : StringName) -> bool:
	return count(id) >= data(id).max_count

func can_build(id : StringName) -> bool:
	return not is_at_limit(id) and ResourceStore.can_afford(data(id).cost)

# --- robôs de conserto --------------------------------------------------------

func assigned_robots() -> int:
	var total := 0
	for c in _placed:
		total += c.assigned_robots
	return total

## Robôs de conserto prontos que não estão em nenhuma obra.
func free_robots() -> int:
	return ready_count(REPAIR_ROBOT) - assigned_robots()

## Põe um robô livre na obra/conserto de `c`. Falso se não há robô livre ou nada a fazer.
func assign_robot(c : Construction) -> bool:
	if free_robots() <= 0 or not c.needs_work():
		return false
	c.assigned_robots += 1
	registry_changed.emit()
	return true

func unassign_robot(c : Construction) -> bool:
	if c.assigned_robots <= 0:
		return false
	c.assigned_robots -= 1
	registry_changed.emit()
	return true

## Libera os robôs de uma obra terminada.
func release_robots(c : Construction) -> void:
	if c.assigned_robots > 0:
		c.assigned_robots = 0
		registry_changed.emit()

## Se robôs quebraram ou sumiram, tira designações até caber nos prontos
## (das obras com mais robôs primeiro).
func _fit_assignments() -> void:
	if _loading:
		return
	var excess := assigned_robots() - ready_count(REPAIR_ROBOT)
	while excess > 0:
		var busiest : Construction = null
		for c in _placed:
			if busiest == null or c.assigned_robots > busiest.assigned_robots:
				busiest = c
		busiest.assigned_robots -= 1
		excess -= 1

func to_array() -> Array:
	return _placed.map(func(c): return c.to_dict())

## Apaga as construções atuais e recria as do save dentro de `parent`.
func load_array(entries : Array, parent : Node) -> void:
	clear()
	_loading = true
	for entry in entries:
		var c := create(StringName(entry.get("id", "")))
		if c == null:
			continue
		c.from_dict(entry)
		parent.add_child(c)
		register(c)
	_loading = false
	_fit_assignments()
	registry_changed.emit()

func clear() -> void:
	for c in _placed.duplicate():
		unregister(c)
		c.queue_free()
