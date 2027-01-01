extends Node2D

@onready var can_interact_ui: Control = $CanInteractUI
@onready var inside_space_shuttle: Node2D = $"../InsideSpaceShuttle"
@onready var player = get_tree().get_first_node_in_group("player")

var can_action = false
# Called when the node enters the scene tree for the first time.
func _ready():
	can_interact_ui.hide()
	
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		can_interact_ui.show()
		can_action = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		can_interact_ui.hide()
		can_action = false

func _hide_player_and_shuttle():
	hide()
	player.hide()

## Barry entra na nave (também usado ao carregar um save feito lá dentro).
func enter() -> void:
	inside_space_shuttle.show()
	_hide_player_and_shuttle()
	GameManager.is_player_outside = false

func _on_enter_ship_button_pressed() -> void:
	if can_action:
		var work := ConstructionSystem.player_work()
		if work:
			work.stop_work()
		enter()
