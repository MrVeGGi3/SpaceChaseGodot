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
## Bônus de velocidade de obra/conserto por robô de conserto pronto (GDD; ver balanceamento).
const BOOST_PER_REPAIR_ROBOT := 5.0

var _placed : Array[Construction] = []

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
	registry_changed.emit()

func _on_state_changed(_state) -> void:
	registry_changed.emit()

func placed(id : StringName = &"") -> Array[Construction]:
	if id == &"":
		return _placed.duplicate()
	return _placed.filter(func(c): return c.data.id == id)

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

## Multiplicador da velocidade de obra e conserto.
func boost() -> float:
	return 1.0 + ready_count(&"repair_robot") * BOOST_PER_REPAIR_ROBOT

func to_array() -> Array:
	return _placed.map(func(c): return c.to_dict())

## Apaga as construções atuais e recria as do save dentro de `parent`.
func load_array(entries : Array, parent : Node) -> void:
	clear()
	for entry in entries:
		var c := create(StringName(entry.get("id", "")))
		if c == null:
			continue
		c.from_dict(entry)
		parent.add_child(c)
		register(c)

func clear() -> void:
	for c in _placed.duplicate():
		unregister(c)
		c.queue_free()
