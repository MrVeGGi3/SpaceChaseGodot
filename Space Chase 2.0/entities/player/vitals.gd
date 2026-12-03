class_name Vitals
extends RefCounted
## Status de sobrevivência do jogador, sempre entre 0 e 100.
## Quem simula a perda ao longo do tempo é o SurvivalSystem.

signal changed(id : StringName, value : float)

const MIN := 0.0
const MAX := 100.0
const IDS : Array[StringName] = [&"satiety", &"hydration", &"rest", &"sanity", &"oxygen_tank"]

var _values : Dictionary[StringName, float] = {}
## Minutos seguidos com o status em zero (o SurvivalSystem decide o Game Over).
var depleted_minutes : Dictionary[StringName, float] = {}

func _init() -> void:
	for id in IDS:
		_values[id] = MAX
		depleted_minutes[id] = 0.0

func value(id : StringName) -> float:
	assert(_values.has(id), "status desconhecido: %s" % id)
	return _values[id]

func set_value(id : StringName, new_value : float) -> void:
	assert(_values.has(id), "status desconhecido: %s" % id)
	new_value = clampf(new_value, MIN, MAX)
	if _values[id] == new_value:
		return
	_values[id] = new_value
	changed.emit(id, new_value)

func add(id : StringName, amount : float) -> void:
	set_value(id, value(id) + amount)

func is_full(id : StringName) -> bool:
	return value(id) >= MAX

func is_depleted(id : StringName) -> bool:
	return value(id) <= MIN

func to_dict() -> Dictionary:
	var values := {}
	var depleted := {}
	for id in IDS:
		values[String(id)] = _values[id]
		depleted[String(id)] = depleted_minutes[id]
	return {"values": values, "depleted_minutes": depleted}

func from_dict(data : Dictionary) -> void:
	var values : Dictionary = data.get("values", {})
	var depleted : Dictionary = data.get("depleted_minutes", {})
	for id in IDS:
		set_value(id, float(values.get(String(id), MAX)))
		depleted_minutes[id] = float(depleted.get(String(id), 0.0))
