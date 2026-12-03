extends Control
## Painel de construções: um card por tipo com quantidade e resumo dos estados
## (GDD fig. 2.7): prontas (verde), em obra com % (amarelo), quebradas com % (vermelho).

const READY_COLOR := Color(0.30, 0.78, 0.35)
const BUILDING_COLOR := Color(0.95, 0.80, 0.20)
const BROKEN_COLOR := Color(0.90, 0.25, 0.20)
## Atualiza a % das obras enquanto o painel está aberto (segundos reais).
const REFRESH_SECONDS := 0.5

@export_category("Quantity Labels")
@onready var repair_robot_quantity_label: Label = $RepairRobotContainer/RepairRobotDesc/RepairRobotQuantityLabel
@onready var miner_quantity_label: Label = $MinerRobotContainer/MinerRobotContainer/MinerQuantityLabel
@onready var water_quantity_label: Label = $WaterCondenserContainer/WaterCondenser/Condenser/WaterQuantityLabel
@onready var hydroponics_quantity_label: Label = $HydroponicsContainer/Hydroponics/HydroponicsQuantityLabel
@onready var synthesizer_quantity_label: Label = $SynthesizerContainer/Synthesizer/SynthesizerQuantityLabel
@onready var solar_quantity_label: Label = $SolarPanelContainer/SolarPanel/SolarQuantityLabel

## Onde fica o resumo de estados de cada card (a caixa de descrição).
@onready var _status_parents : Dictionary[StringName, Control] = {
	&"repair_robot": $RepairRobotContainer/RepairRobotDesc,
	&"miner_robot": $MinerRobotContainer/MinerRobotDesc,
	&"water_condenser": $WaterCondenserContainer/WaterCondenserDesc,
	&"hydroponics": $HydroponicsContainer/HydroponicsDesc,
	&"synthesizer": $SynthesizerContainer/SynthesizerDesc,
	&"solar_panel": $SolarPanelContainer/SolarPanelDesc,
}
var status_labels : Dictionary[StringName, RichTextLabel] = {}
var _since_refresh := 0.0

func _ready() -> void:
	UIStack.register(self)
	for id in _status_parents:
		status_labels[id] = _make_status_label(_status_parents[id])
	ConstructionSystem.registry_changed.connect(refresh)
	visibility_changed.connect(refresh)
	refresh()

func _process(delta : float) -> void:
	if not visible:
		return
	_since_refresh += delta
	if _since_refresh >= REFRESH_SECONDS:
		refresh()

func refresh() -> void:
	_since_refresh = 0.0
	repair_robot_quantity_label.text = _quantity(&"repair_robot")
	miner_quantity_label.text = _quantity(&"miner_robot")
	water_quantity_label.text = ""
	hydroponics_quantity_label.text = _quantity(&"hydroponics")
	synthesizer_quantity_label.text = ""
	solar_quantity_label.text = _quantity(&"solar_panel")
	for id in status_labels:
		status_labels[id].text = summary_bbcode(id)

func _quantity(id : StringName) -> String:
	return "%d / %d" % [ConstructionSystem.count(id), ConstructionSystem.data(id).max_count]

## Contagem por estado de um tipo: prontas, em obra (com a maior %) e quebradas
## (com a maior % de conserto). Só entram estados presentes.
static func summary(id : StringName) -> Dictionary:
	var result := {}
	for c in ConstructionSystem.placed(id):
		var key : StringName
		var ratio := 0.0
		match c.state:
			Construction.State.ACTIVE:
				key = &"ready"
			Construction.State.PENDING, Construction.State.BUILDING:
				key = &"building"
				ratio = c.build_ratio()
			Construction.State.BROKEN, Construction.State.REPAIRING:
				key = &"broken"
				ratio = c.repair_progress / c.repair_minutes()
			_:
				continue
		var entry : Dictionary = result.get(key, {"count": 0, "percent": 0})
		entry.count += 1
		entry.percent = maxi(entry.percent, floori(ratio * 100.0))
		result[key] = entry
	return result

func summary_bbcode(id : StringName) -> String:
	var s := summary(id)
	var lines : PackedStringArray = []
	if s.has(&"ready"):
		lines.append(_line(READY_COLOR, tr("CONS_STATUS_READY") % s.ready.count))
	if s.has(&"building"):
		lines.append(_line(BUILDING_COLOR, tr("CONS_STATUS_BUILDING") % [s.building.count, s.building.percent]))
	if s.has(&"broken"):
		lines.append(_line(BROKEN_COLOR, tr("CONS_STATUS_BROKEN") % [s.broken.count, s.broken.percent]))
	return "\n".join(lines)

func _line(color : Color, text : String) -> String:
	return "[color=#%s]● %s[/color]" % [color.to_html(false), text]

func _make_status_label(parent : Control) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.name = "StatusSummary"
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.position = Vector2(60, 262)
	label.size = Vector2(540, 110)
	label.add_theme_font_size_override("normal_font_size", 30)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	parent.add_child(label)
	return label
