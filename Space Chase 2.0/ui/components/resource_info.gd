class_name ResourceInfo
## Ícone, unidade e chave do nome de cada recurso do ResourceStore, para as telas.

const ICONS : Dictionary[StringName, Texture2D] = {
	&"oxygen": preload("res://assets/icons/resources/oxygen_tank.png"),
	&"hydrogen": preload("res://assets/icons/resources/hydrogen.png"),
	&"energy": preload("res://assets/icons/resources/energy.png"),
	&"metal": preload("res://assets/icons/resources/metal.png"),
	&"water": preload("res://assets/icons/resources/water.png"),
	&"organics": preload("res://assets/icons/resources/organics.png"),
}
const UNITS : Dictionary[StringName, String] = {
	&"oxygen": "L", &"hydrogen": "L", &"energy": "A/h", &"metal": "kg", &"water": "L", &"organics": "kg",
}

static func name_key(id : StringName) -> String:
	return String(id).to_upper()

## "6.66", "4"
static func number(value : float) -> String:
	return String.num(value, 2).trim_suffix(".0")

## "6.66 L"
static func amount_text(id : StringName, value : float) -> String:
	return "%s %s" % [number(value), UNITS[id]]
