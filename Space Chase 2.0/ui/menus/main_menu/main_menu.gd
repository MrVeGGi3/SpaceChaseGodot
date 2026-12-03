class_name MainMenu
extends Control

@onready var exit_window: Window = $ExitWindow
@onready var slot_select_screen: Node2D = $SlotSelectScreen
@onready var menu_buttons: Control = $Buttons
@onready var options_menu: Control = $OptionsMenu
@onready var button_sound: AudioStreamPlayer = $AudioManager/ButtonSound

@export var buttons : MenuButtons

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide_ui()

func _exit_game():
	_play_button_sound()
	get_tree().quit()

func _on_exit_game_pressed() -> void:
	buttons.disable_options_buttons()
	_play_button_sound()
	exit_window.show()
	
func _on_confirm_pressed() -> void:
	_play_button_sound()
	_exit_game()
	
func _on_cancel_pressed() -> void:
	_play_button_sound()
	exit_window.hide()
	buttons.activate_options_buttons()
	
func _on_exit_window_close_requested() -> void:
	_play_button_sound()
	exit_window.hide()
	buttons.activate_options_buttons()
	
func _on_start_new_game_pressed() -> void:
	_play_button_sound()
	buttons.disable_options_buttons()
	GameManager.is_new_game = true
	slot_select_screen.show()
	menu_buttons.hide()
		
func _on_continue_game_pressed() -> void:
	_play_button_sound()
	buttons.disable_options_buttons()
	GameManager.is_new_game = false
	slot_select_screen.show()
	menu_buttons.hide()

func _play_button_sound():
	button_sound.play()

func _on_options_pressed() -> void:
	buttons.disable_options_buttons()
	options_menu.show()
	
func hide_ui():
	exit_window.hide()
	slot_select_screen.hide()
	options_menu.hide()
