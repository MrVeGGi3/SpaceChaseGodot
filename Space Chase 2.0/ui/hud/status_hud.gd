extends Control
## HUD: status com cores por faixa (GDD: verde/amarelo/vermelho/preto), contagem até a
## morte na barra preta, recursos, relógio e avisos (imprevistos, nave sem energia).

## Obras ou Estudos vai abrir: os outros painéis fecham.
signal panel_opening

## Faixas das barras de status (decididas em 2026-12-03).
const WARNING_BELOW := 50.0
const DANGER_BELOW := 25.0
const BAND_COLORS : Dictionary[StringName, Color] = {
	&"ok": Color(0.30, 0.78, 0.35),
	&"warning": Color(0.95, 0.80, 0.20),
	&"danger": Color(0.90, 0.25, 0.20),
	&"critical": Color(0.05, 0.05, 0.05),
}
const NO_POWER_COLOR := Color(0.90, 0.25, 0.20)
const WARNING_ICON_SIZE := 26
const NO_POWER_ICON : Texture2D = preload("res://assets/icons/events/power_outage.png")

@onready var player : Player = get_tree().get_first_node_in_group("player")
@onready var hour_label = $TopBarArea/TopBar/Row/HourLabel
@onready var date_label = $TopBarArea/TopBar/Row/DateLabel

#labels
@onready var water_label = $ResourcesBackground/WaterVBoxContainer/Water
@onready var o2_label = $ResourcesBackground/O2VBoxContainer/O2
@onready var h2_label = $ResourcesBackground/H2VBoxContainer/H2
@onready var energy_label = $ResourcesBackground/EnergyVBoxContainer/Energy
@onready var metal_label = $ResourcesBackground/MetalVBoxContainer/Metal
@onready var organics_label = $ResourcesBackground/FoodVBoxContainer/Food

@onready var hydration_bar: ProgressBar = $HydrationVBoxContainer/HydrationProgressBar
@onready var satiety_bar: ProgressBar = $SatietyVBoxContainer/SatietyProgressBar
@onready var oxygen_bar: ProgressBar = $OxygenVBoxContainer/OxygenProgressBar
@onready var rest_bar: ProgressBar = $RestVBoxContainer/RestProgressBar
@onready var sanity_bar: ProgressBar = $SanityVBoxContainer/SanityProgressBar
@onready var time_scale_label: Label = $TopBarArea/TopBar/Row/TimeScaleLabel
## Imprevistos em andamento (EventDirector).
@onready var event_label: RichTextLabel = $EventLabel
@onready var survival : SurvivalSystem = $"../SurvivalSystem"
## Barras por id de status (Vitals.IDS) e o rótulo de tempo restante de cada uma.
@onready var bars : Dictionary[StringName, ProgressBar] = {
	&"hydration": hydration_bar, &"satiety": satiety_bar, &"oxygen_tank": oxygen_bar,
	&"rest": rest_bar, &"sanity": sanity_bar,
}
var _countdown_labels : Dictionary[StringName, Label] = {}
var _bands : Dictionary[StringName, StringName] = {}
var _events : Array[GameEventData] = []
var _without_power := false

@onready var play_time_button: Button = $TopBarArea/TopBar/Row/TimeButtons/PlayTime
@onready var pause_time_button: Button = $TopBarArea/TopBar/Row/TimeButtons/PauseTime
@onready var accelerate_time_button: Button = $TopBarArea/TopBar/Row/TimeButtons/AccelerateTime

@export var constructions_panel : Control
@export var studies_panel : Control
@onready var status_animation: AnimationPlayer = $StatusAnimation

@export var studies_sound : AudioStreamPlayer
@export var constructions_sound : AudioStreamPlayer
@export var time_sound : AudioStreamPlayer
# Called when the node enters the scene tree for the first time.
func _ready():
	for id in bars:
		_setup_bar(id)
	survival.power_changed.connect(show_no_power)
	ResourceStore.changed.connect(_on_resource_changed)
	player.vitals.changed.connect(_on_vital_changed)
	for id in Vitals.IDS:
		_on_vital_changed(id, player.vitals.value(id))
	for id in ResourceStore.IDS:
		_on_resource_changed(id, ResourceStore.amount(id))

func _on_vital_changed(id : StringName, value : float) -> void:
	if not bars.has(id):
		return
	bars[id].value = floori(value)
	_set_band(id, band(value))

## Faixa de cor de um status: ok > 50, warning 25–50, danger abaixo de 25, critical em 0
## (a contagem até a morte está correndo).
static func band(value : float) -> StringName:
	if value <= 0.0:
		return &"critical"
	if value < DANGER_BELOW:
		return &"danger"
	if value <= WARNING_BELOW:
		return &"warning"
	return &"ok"

## Tempo restante legível: "2d 14h", "5h 20min", "7 min".
static func format_remaining(minutes : float) -> String:
	var total := maxi(ceili(minutes), 0)
	var days := total / 1440
	var hours := (total % 1440) / 60
	var mins := total % 60
	if days > 0:
		return "%dd %dh" % [days, hours]
	if hours > 0:
		return "%dh %dmin" % [hours, mins]
	return "%d min" % mins

func _setup_bar(id : StringName) -> void:
	var bar := bars[id]
	for style_name in ["fill", "background"]:
		var style := bar.get_theme_stylebox(style_name)
		var flat := style.duplicate() if style is StyleBoxFlat else StyleBoxFlat.new()
		bar.add_theme_stylebox_override(style_name, flat)
	var label := Label.new()
	label.name = "Countdown"
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	label.position = Vector2(bar.size.x + 6, -2)
	label.hide()
	bar.add_child(label)
	_countdown_labels[id] = label

func _set_band(id : StringName, new_band : StringName) -> void:
	if _bands.get(id) == new_band:
		return
	_bands[id] = new_band
	var bar := bars[id]
	(bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = BAND_COLORS[new_band]
	var background := bar.get_theme_stylebox("background") as StyleBoxFlat
	background.bg_color = BAND_COLORS[&"critical"] if new_band == &"critical" else Color(0.6, 0.6, 0.6, 0.35)
	bar.add_theme_color_override("font_color", Color.WHITE if new_band == &"critical" else Color.BLACK)
	_countdown_labels[id].visible = new_band == &"critical"
	if new_band != &"critical":
		bar.modulate.a = 1.0

func bar_band(id : StringName) -> StringName:
	return _bands.get(id, &"ok")

## Barra preta: tempo até a morte e piscar.
func _update_countdowns() -> void:
	if survival.vitals == null:
		return
	var blink := 0.55 + 0.45 * absf(sin(Time.get_ticks_msec() / 300.0))
	for id in _countdown_labels:
		var label := _countdown_labels[id]
		if not label.visible:
			continue
		var left : float = survival.death_minutes(id) - survival.vitals.depleted_minutes.get(id, 0.0)
		label.text = format_remaining(left)
		bars[id].modulate.a = blink

## Mostra os imprevistos em andamento; some quando não há nenhum aviso.
func show_events(events : Array[GameEventData]) -> void:
	_events = events
	_update_warnings()

## Nave sem energia à noite: aviso e energia em vermelho.
func show_no_power(without_power : bool) -> void:
	_without_power = without_power
	if without_power:
		energy_label.add_theme_color_override("font_color", NO_POWER_COLOR)
	else:
		energy_label.remove_theme_color_override("font_color")
	_update_warnings()

## Um aviso por linha, alinhado à esquerda sobre fundo escuro (QA #2), com o ícone do
## imprevisto (ou "!") na frente.
func _update_warnings() -> void:
	var warnings : Array = []
	if _without_power:
		warnings.append([NO_POWER_ICON, tr("WARNING_NO_POWER")])
	for event in _events:
		warnings.append([event.icon, "%s: %s" % [tr(event.name_key), tr(event.description_key)]])
	event_label.clear()
	event_label.push_paragraph(HORIZONTAL_ALIGNMENT_LEFT)
	for i in warnings.size():
		if i > 0:
			event_label.newline()
		var icon : Texture2D = warnings[i][0]
		if icon:
			event_label.add_image(icon, WARNING_ICON_SIZE, WARNING_ICON_SIZE, Color.WHITE, INLINE_ALIGNMENT_CENTER)
			event_label.add_text(" ")
		else:
			event_label.add_text("! ")
		event_label.add_text(warnings[i][1])
	event_label.pop()
	event_label.visible = not warnings.is_empty()

func _on_resource_changed(id : StringName, value : float) -> void:
	match id:
		&"water": water_label.text = "%d L" % value
		&"oxygen": o2_label.text = "%d L" % value
		&"hydrogen": h2_label.text = "%d L" % value
		&"energy": energy_label.text = "%d A/h" % value
		&"metal": metal_label.text = "%d Kg" % value
		&"organics": organics_label.text = "%d Kg" % value

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):

	hour_label.text = "%02d:%02d" % [TimeManager.hour, TimeManager.minute]
	date_label.text = "%02d/%02d" % [TimeManager.day, TimeManager.month]
	
	
	time_scale_label.text = "0x" if TimeManager.paused else "%dx" % TimeManager.speed
	_update_countdowns()

	

func _on_play_time_pressed() -> void:
	_play_time_sound()
	TimeManager.paused = false
	TimeManager.speed_index = 0

func _on_pause_time_pressed() -> void:
	_play_time_sound()
	TimeManager.paused = true
	
func _on_accelerate_time_pressed() -> void:
	_play_time_sound()
	TimeManager.paused = false
	TimeManager.cycle_speed()
		
func _on_construction_button_pressed() -> void:
	panel_opening.emit()
	constructions_sound.play()
	studies_panel.close_all()
	GameManager.synthesizer_requested = false
	constructions_panel.show()

func _on_studies_button_pressed() -> void:
	if GameManager.studying:
		return
	panel_opening.emit()
	studies_sound.play()
	constructions_panel.hide()
	GameManager.synthesizer_requested = false
	studies_panel.show()

func _play_time_sound():
	time_sound.play()
	
func play_status_animation(animation : String):
	status_animation.play(animation)
