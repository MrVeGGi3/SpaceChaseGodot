extends Control

@export var botany_panel : Control
@export var metallurgy_panel : Control
@export var electronics_panel : Control

func _ready() -> void:
	UIStack.register(self)

func _on_metallurgy_button_pressed() -> void:
	metallurgy_panel.show()
	hide()

func _on_botany_button_pressed() -> void:
	botany_panel.show()
	hide()

func _on_electronics_button_pressed() -> void:
	electronics_panel.show()
	hide()

func _on_back_button_pressed() -> void:
	hide()
