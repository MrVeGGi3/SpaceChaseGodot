extends Node2D
## Cabine: radar e console abrem a preparação para a decolagem (TakeoffPanel).
## Sem as metas, Decolar mostra nele o que falta (fig. 2.12 do GDD);
## com as metas, toca a sequência de decolagem (3-2-1, tremor, fade) e abre o final.

signal launch_finished

## Duração da contagem 3-2-1 e do fade (segundos reais).
const COUNTDOWN_SECONDS := 3
const FADE_SECONDS := 1.5
const SHAKE_PIXELS := 6.0

@onready var radar_conditions_list: Node2D = $"../RadarConditionsList"
@onready var cockpit_animation_player: AnimationPlayer = $CockpitAnimationPlayer
@onready var takeoff_panel: TakeoffPanel = $"../TakeoffPanel"
@onready var inside_space_shuttle: Node2D = $"../InsideSpaceShuttle"

@onready var radar_opened: AudioStreamPlayer = $AudioManager/RadarOpened
@export var end_screen : EndScreen

## Camada da decolagem, criada em código.
var _launch_layer : CanvasLayer
var _countdown_label : Label
var _fade : ColorRect
var is_launching := false
var _shake_origin := Vector2.ZERO

const INTERIOR := preload("res://levels/inside_space_shuttle.gd")

func _ready() -> void:
	_style_hotspots()
	radar_conditions_list.opened.connect(takeoff_panel.show)
	takeoff_panel.launch_requested.connect(_on_take_off_button_pressed)
	takeoff_panel.visibility_changed.connect(func():
		if not takeoff_panel.visible:
			radar_conditions_list.close())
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
		takeoff_panel.show()

func _on_go_to_shuttle_pressed() -> void:
	visible = false
	inside_space_shuttle.show()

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
