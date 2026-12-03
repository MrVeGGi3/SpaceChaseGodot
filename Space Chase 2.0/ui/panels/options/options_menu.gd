extends Control

@export var buttons : MenuButtons

func _ready() -> void:
	UIStack.register(self, _on_back_game_pressed)

func _on_back_game_pressed() -> void:
	buttons.activate_options_buttons()
	hide()
	