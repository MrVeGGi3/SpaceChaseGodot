class_name Player
extends CharacterBody2D

@export_category("Propriedades")
@export var speed : float = 100.00
@onready var is_moving : bool = false
@onready var target_position : Vector2

## Status de sobrevivência (simulados pelo SurvivalSystem).
var vitals := Vitals.new()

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

func play_working_sound():
	working_sound.play()

func stop_working_sound():
	working_sound.stop()

func _on_working_sound_finished() -> void:
	working_sound.play()
