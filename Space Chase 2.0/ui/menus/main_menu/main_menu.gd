class_name MainMenu
extends Control

@onready var exit_window: Window = $ExitWindow
@onready var slot_select_screen: Node2D = $SlotSelectScreen
@onready var menu_buttons: Control = $Buttons
@onready var options_menu: Control = $OptionsMenu
@onready var button_sound: AudioStreamPlayer = $AudioManager/ButtonSound

@export var buttons : MenuButtons

## "Finais: n/3" com os nomes dos já vistos; escondido se nenhum.
var endings_label : Label

func _ready() -> void:
	hide_ui()
	# No navegador quit() só congela a página (B39): quem fecha é a aba.
	buttons.exit_game.visible = not OS.has_feature("web")
	_build_endings_label()
	refresh_endings()

func _build_endings_label() -> void:
	endings_label = Label.new()
	endings_label.name = "EndingsLabel"
	endings_label.position = Vector2(34, 560)
	endings_label.size = Vector2(1091, 40)
	endings_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	endings_label.add_theme_font_size_override("font_size", 20)
	endings_label.add_theme_color_override("font_outline_color", Color.BLACK)
	endings_label.add_theme_constant_override("outline_size", 6)
	menu_buttons.add_child(endings_label)

func refresh_endings() -> void:
	var unlocked := SaveSystem.unlocked_endings()
	var names : PackedStringArray = []
	for id in EndScreen.ENDING_KEYS:
		if id in unlocked:
			names.append(tr(EndScreen.key(id, "NAME")))
	endings_label.visible = not names.is_empty()
	endings_label.text = "%s — %s" % [
		tr("ENDINGS_UNLOCKED").format({"count": names.size(), "total": EndScreen.ENDING_KEYS.size()}),
		", ".join(names)]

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
