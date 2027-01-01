class_name ConstructionCard
extends PanelContainer
## Um tipo de construção no painel de Obras: para que serve, custo, tempo de obra,
## produção por dia, estado das que já existem e o botão Construir.

signal build_pressed(id : StringName)

const HUD := preload("res://ui/hud/status_hud.gd")
const MISSING_COLOR := Color(0.95, 0.6, 0.45)
const RESOURCE_ICONS : Dictionary[StringName, Texture2D] = {
	&"metal": preload("res://assets/icons/resources/metal.png"),
	&"water": preload("res://assets/icons/resources/water.png"),
	&"energy": preload("res://assets/icons/resources/energy.png"),
	&"organics": preload("res://assets/icons/resources/organics.png"),
}
const UNITS : Dictionary[StringName, String] = {
	&"metal": "kg", &"water": "L", &"energy": "A/h", &"organics": "kg",
}

@export var id : StringName

@onready var build_button : Button = %BuildButton
@onready var status_label : RichTextLabel = %Status
@onready var data : ConstructionData = ConstructionSystem.data(id)

func _ready() -> void:
	%Icon.texture = data.icon
	%Title.text = data.name_key
	%Description.text = data.description_key
	%CostIcon.texture = RESOURCE_ICONS[&"metal"]
	%Cost.tooltip_text = "CONS_COST"
	%Time.tooltip_text = "CONS_TIME"
	%Output.tooltip_text = "CONS_OUTPUT"
	%Output.visible = data.production != null
	if data.production:
		%OutputIcon.texture = RESOURCE_ICONS[data.production.resource_id]
	build_button.pressed.connect(func(): build_pressed.emit(id))

func refresh(status : String) -> void:
	var affordable := ResourceStore.can_afford(data.cost)
	%Count.text = "%d/%d" % [ConstructionSystem.count(id), data.max_count]
	%CostText.text = "%d kg" % data.cost[&"metal"]
	%CostText.add_theme_color_override("font_color", Color.WHITE if affordable else MISSING_COLOR)
	%TimeText.text = HUD.format_remaining(Construction.build_time_of(data)).trim_suffix(" 0h").trim_suffix(" 0min")
	if data.production:
		%OutputText.text = tr("PER_DAY") % "%s %s" % [_daily_output(), UNITS[data.production.resource_id]]
	status_label.text = status
	build_button.disabled = not ConstructionSystem.can_build(id)
	if ConstructionSystem.is_at_limit(id):
		build_button.remove_theme_color_override("font_disabled_color")
		build_button.text = "CONS_BUILT" if data.max_count == 1 else "CONS_LIMIT"
	else:
		build_button.add_theme_color_override("font_disabled_color", MISSING_COLOR)
		build_button.text = "BUILD_BUTTON" if affordable else "CONS_NO_METAL"

## Produção em um dia, sem bônus de estudo ("72–216" quando a taxa é sorteada).
func _daily_output() -> String:
	var p := data.production
	var minutes := (p.active_hours.y - p.active_hours.x) * 60.0
	var low := String.num(p.rate_min * minutes, 0 if p.rate_min * minutes >= 10.0 else 1)
	if p.rate_max <= p.rate_min:
		return low
	return "%s–%s" % [low, String.num(p.rate_max * minutes, 0)]
