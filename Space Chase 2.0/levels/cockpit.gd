extends Node2D
## Cabine: radar das condições de vitória e botão Decolar.
## Sem as metas, Decolar abre a janela do que falta (fig. 2.12 do GDD);
## com as metas, toca a sequência de decolagem (3-2-1, tremor, fade) e abre o final.

signal launch_finished

## Duração da contagem 3-2-1 e do fade (segundos reais).
const COUNTDOWN_SECONDS := 3
const FADE_SECONDS := 1.5
const SHAKE_PIXELS := 6.0

@onready var radar_conditions_list: Node2D = $"../RadarConditionsList"
@onready var cockpit_animation_player: AnimationPlayer = $CockpitAnimationPlayer
@onready var inside_space_shuttle: Node2D = $"../InsideSpaceShuttle"

@onready var radar_opened: AudioStreamPlayer = $AudioManager/RadarOpened
@export var end_screen : EndScreen

## Janela "o que falta para decolar" e camada da decolagem, criadas em código.
var missing_panel : PanelContainer
var _missing_list : VBoxContainer
var _launch_layer : CanvasLayer
var _countdown_label : Label
var _fade : ColorRect
var is_launching := false
var _shake_origin := Vector2.ZERO

const INTERIOR := preload("res://levels/inside_space_shuttle.gd")
const PANEL_COLOR := Color(0.09, 0.12, 0.19, 0.97)

func _ready() -> void:
	_style_hotspots()
	_build_missing_panel()
	_build_launch_layer()

## Radar (tela da esquerda) e Decolar (console do meio): transparentes, com o mesmo
## brilho ciano dos objetos do interior da nave.
func _style_hotspots() -> void:
	var styles := INTERIOR.hotspot_styles()
	for button : Button in [$Cockpit, $TakeOffButton]:
		for state in styles:
			button.add_theme_stylebox_override(state, styles[state])

func _process(_delta : float) -> void:
	if is_launching:
		position = _shake_origin + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * SHAKE_PIXELS

func _on_cockpit_pressed() -> void:
	radar_opened.play()
	radar_conditions_list.open()

func _on_take_off_button_pressed() -> void:
	if is_launching:
		return
	if GameManager.get_win_game_status():
		launch()
	else:
		show_missing()

func _on_go_to_shuttle_pressed() -> void:
	visible = false
	inside_space_shuttle.show()

# --- o que falta ---------------------------------------------------------------

func show_missing() -> void:
	for child in _missing_list.get_children():
		_missing_list.remove_child(child)
		child.queue_free()
	for c in GameManager.conditions():
		_missing_list.add_child(RequirementRow.new(c))
	missing_panel.show()

func _build_missing_panel() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MissingLayer"
	layer.layer = 5
	add_child(layer)
	missing_panel = PanelContainer.new()
	missing_panel.name = "MissingPanel"
	missing_panel.custom_minimum_size = Vector2(780, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.border_color = INTERIOR.HOTSPOT_COLOR
	style.set_border_width_all(3)
	style.set_corner_radius_all(14)
	style.shadow_color = Color(0, 0, 0, 0.5)
	style.shadow_size = 24
	missing_panel.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	var title := Label.new()
	title.text = "TAKEOFF_MISSING_TITLE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	_missing_list = VBoxContainer.new()
	_missing_list.add_theme_constant_override("separation", 12)
	var close := Button.new()
	close.text = "TAKEOFF_MISSING_CLOSE"
	close.custom_minimum_size = Vector2(120, 42)
	close.add_theme_font_size_override("font_size", 20)
	close.pressed.connect(missing_panel.hide)
	# Os depósitos ficam no radar: atalho, para não ter de procurar a tela dele.
	var radar := Button.new()
	radar.name = "OpenRadar"
	radar.text = "OPEN_RADAR"
	radar.custom_minimum_size = Vector2(120, 42)
	radar.add_theme_font_size_override("font_size", 20)
	radar.pressed.connect(func():
		missing_panel.hide()
		_on_cockpit_pressed())
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 16)
	for button : Button in [radar, close]:
		for state in [&"normal", &"hover", &"pressed"]:
			var look := StyleBoxFlat.new()
			look.bg_color = Color(0.2, 0.28, 0.38)
			look.border_color = Color(0.45, 0.55, 0.65) if state == &"normal" else INTERIOR.HOTSPOT_COLOR
			look.set_border_width_all(2)
			look.set_corner_radius_all(8)
			look.set_content_margin_all(8)
			button.add_theme_stylebox_override(state, look)
		actions.add_child(button)
	for node in [title, _missing_list, actions]:
		box.add_child(node)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	margin.add_child(box)
	missing_panel.add_child(margin)
	missing_panel.hide()
	# O centro é do contêiner: o painel cresce com o texto e continua no meio da tela.
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(missing_panel)
	layer.add_child(center)
	UIStack.register(missing_panel)

# --- decolagem -----------------------------------------------------------------

## Sequência de decolagem: o jogo para, contagem 3-2-1 com a cabine tremendo,
## "Decolagem!", fade para preto e a tela de final.
func launch() -> void:
	is_launching = true
	GameManager.is_game_over = true
	TimeManager.paused = true
	_shake_origin = position
	_launch_layer.show()
	var tween := create_tween()
	for n in range(COUNTDOWN_SECONDS, 0, -1):
		tween.tween_callback(_set_countdown.bind(str(n)))
		tween.tween_interval(1.0)
	tween.tween_callback(_set_countdown.bind(tr("TAKEOFF_LIFTOFF")))
	tween.tween_property(_fade, "color:a", 1.0, FADE_SECONDS)
	tween.tween_callback(finish_launch)

func _set_countdown(text : String) -> void:
	_countdown_label.text = text

## Fim da sequência (também usado pelos testes para não esperar o tween).
func finish_launch() -> void:
	if not is_launching:
		return
	is_launching = false
	position = _shake_origin
	end_screen.show_victory(TimeManager.days_survived())
	_launch_layer.hide()
	launch_finished.emit()

func _build_launch_layer() -> void:
	_launch_layer = CanvasLayer.new()
	_launch_layer.name = "LaunchLayer"
	_launch_layer.layer = 9
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_countdown_label = Label.new()
	_countdown_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_countdown_label.add_theme_font_size_override("font_size", 120)
	_countdown_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_countdown_label.add_theme_constant_override("outline_size", 12)
	_countdown_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_launch_layer.add_child(_fade)
	_launch_layer.add_child(_countdown_label)
	_launch_layer.hide()
	add_child(_launch_layer)
