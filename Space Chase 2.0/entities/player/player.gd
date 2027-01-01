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
@export var status_hud: Control

func _ready():
	target_position = position
	add_to_group(SaveSystem.PERSIST_GROUP)

func persist_key() -> String:
	return "player"

func to_dict() -> Dictionary:
	return {
		"x": position.x,
		"y": position.y,
		"outside": GameManager.is_player_outside,
		"vitals": vitals.to_dict(),
	}

func from_dict(data : Dictionary) -> void:
	position = Vector2(float(data.get("x", position.x)), float(data.get("y", position.y)))
	target_position = position
	is_moving = false
	GameManager.is_player_outside = bool(data.get("outside", true))
	vitals.from_dict(data.get("vitals", {}))

func _input(event):
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and can_walk():
			# Da tela para o espaço do mapa (o mesmo de `position`): vale com câmera e zoom.
			target_position = get_parent().make_input_local(event).position
			is_moving = true

## Uma coisa por vez: estudando, no sintetizador, trabalhando numa obra ou dentro da nave, não anda.
func can_walk() -> bool:
	return GameManager.is_player_outside and not GameManager.studying \
		and not GameManager.synthesizer_requested and ConstructionSystem.player_work() == null

func _process(delta):
	if is_moving and not can_walk():
		is_moving = false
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
