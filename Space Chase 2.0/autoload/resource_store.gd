extends Node
## Estoque de recursos da base. Valores nunca ficam negativos.
## Ids: oxygen (L), hydrogen (L), energy (A/h), metal (kg), water (L), organics (kg).

signal changed(id : StringName, value : float)

const IDS : Array[StringName] = [&"oxygen", &"hydrogen", &"energy", &"metal", &"water", &"organics"]

var _amounts : Dictionary[StringName, float] = {}

func _init() -> void:
	for id in IDS:
		_amounts[id] = 0.0

func amount(id : StringName) -> float:
	assert(_amounts.has(id), "recurso desconhecido: %s" % id)
	return _amounts[id]

func set_amount(id : StringName, value : float) -> void:
	assert(_amounts.has(id), "recurso desconhecido: %s" % id)
	value = maxf(value, 0.0)
	if _amounts[id] == value:
		return
	_amounts[id] = value
	changed.emit(id, value)

func add(id : StringName, value : float) -> void:
	set_amount(id, amount(id) + value)

func can_afford(cost : Dictionary) -> bool:
	for id in cost:
		if amount(id) < cost[id]:
			return false
	return true

## Gasta tudo ou nada.
func try_spend(cost : Dictionary) -> bool:
	if not can_afford(cost):
		return false
	for id in cost:
		add(id, -cost[id])
	return true

## Aplica entradas (gasto) e saídas (ganho) de uma vez, se houver estoque.
func try_exchange(spend : Dictionary, gain : Dictionary) -> bool:
	if not try_spend(spend):
		return false
	for id in gain:
		add(id, gain[id])
	return true

func set_all(values : Dictionary) -> void:
	for id in values:
		set_amount(StringName(id), float(values[id]))

func to_dict() -> Dictionary:
	var result := {}
	for id in IDS:
		result[String(id)] = _amounts[id]
	return result

func from_dict(data : Dictionary) -> void:
	for id in IDS:
		set_amount(id, float(data.get(String(id), 0.0)))
