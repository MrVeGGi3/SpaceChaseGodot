class_name Player
extends CharacterBody2D

const STATUS_MIN := 0.0
const STATUS_MAX := 100.0

@export_category("Propriedades")
@export var speed : float = 100.00
@onready var is_moving : bool = false
@onready var target_position : Vector2

# Os status ficam sempre entre 0 e 100 (setters com clamp).
@export_category("Status do Player")
@export var oxigen_tank : float = 100.00:
	set(value):
		oxigen_tank = clampf(value, STATUS_MIN, STATUS_MAX)
@export var thirsty : float = 100.00:
	set(value):
		thirsty = clampf(value, STATUS_MIN, STATUS_MAX)
@export var hungry : float = 100.00:
	set(value):
		hungry = clampf(value, STATUS_MIN, STATUS_MAX)
@export var sleepy : float = 100.00:
	set(value):
		sleepy = clampf(value, STATUS_MIN, STATUS_MAX)
@export var crazyness : float = 100.00:
	set(value):
		crazyness = clampf(value, STATUS_MIN, STATUS_MAX)

@onready var working_sound: AudioStreamPlayer = $WorkingSound

@export_category("Nós de Conexão")
@export var status_ui: Control

func _ready():
	target_position = position

func _input(event):
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			target_position = event.position
			is_moving = true

func _process(delta):
	if is_moving and not TimeManager.paused:
		var direction = (target_position - position).normalized()
		var movement = direction * speed * delta
		if position.distance_to(target_position) <= movement.length():
			position = target_position
			is_moving = false
		else:
			position += movement

# Um status está "no limite" quando chega a zero; o MainLevel conta o tempo
# nesse estado para decidir o Game Over.
func _get_hungry_limit() -> bool:
	return hungry <= STATUS_MIN
func _get_thirsty_limit() -> bool:
	return thirsty <= STATUS_MIN
func _get_crazyness_limit() -> bool:
	return crazyness <= STATUS_MIN
func _get_sleepy_limit() -> bool:
	return sleepy <= STATUS_MIN
func _get_oxigen_limit() -> bool:
	return oxigen_tank <= STATUS_MIN

func play_working_sound():
	working_sound.play()

func stop_working_sound():
	working_sound.stop()

func _on_working_sound_finished() -> void:
	working_sound.play()
