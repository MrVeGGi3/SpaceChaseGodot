extends Node2D

@onready var slot_view_1: SaveSlotView = $SlotView1
@onready var slot_view_2: SaveSlotView = $SlotView2
@onready var slot_view_3: SaveSlotView = $SlotView3

@onready var new_game_window: Window = $NewGameWindow
@onready var continue_game_window: Window = $ContinueGameWindow
@onready var button_sound: AudioStreamPlayer = $ButtonSound
@export var buttons : MenuButtons

@onready var saves_buttons = [$Save1, $Save2, $Save3]
@onready var difficulty_option: OptionButton = $NewGameWindow/DifficultyOption
@onready var difficulty_description: Label = $NewGameWindow/DifficultyDescription

var LoadingScreen = "res://ui/menus/loading/loading_screen.tscn"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	new_game_window.hide()
	continue_game_window.hide()
	UIStack.register(self, _close)
	UIStack.watch_window(new_game_window)
	UIStack.watch_window(continue_game_window)
	_fill_difficulties()
	visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		_show_data()
		activate_save_button()

## ESC: fecha a confirmação aberta; senão volta aos botões do menu.
func _close() -> void:
	if new_game_window.visible or continue_game_window.visible:
		new_game_window.hide()
		continue_game_window.hide()
		activate_save_button()
		return
	buttons.show()
	buttons.activate_options_buttons()
	hide()
func _show_data():
	slot_view_1.show_slot(0)
	slot_view_2.show_slot(1)
	slot_view_3.show_slot(2)

func _on_continue_game_close_requested() -> void:
	continue_game_window.hide()
func _on_new_game_close_requested() -> void:
	new_game_window.hide()

func _on_save_1_pressed() -> void:
	disable_save_button()
	_play_button_sound()
	GameManager.slot_index = 0
	_window_management()
func _on_save_2_pressed() -> void:
	disable_save_button()
	_play_button_sound()
	GameManager.slot_index = 1
	_window_management()
func _on_save_3_pressed() -> void:
	disable_save_button()
	_play_button_sound()
	GameManager.slot_index = 2
	_window_management()

## Uma opção por perfil (texto = chave de tradução; o OptionButton traduz sozinho).
func _fill_difficulties() -> void:
	difficulty_option.clear()
	for id in GameManager.DIFFICULTIES:
		difficulty_option.add_item(GameManager.load_difficulty(id).name_key)
		difficulty_option.set_item_metadata(difficulty_option.item_count - 1, id)

func _select_difficulty(index : int) -> void:
	difficulty_option.select(index)
	var id : StringName = difficulty_option.get_item_metadata(index)
	GameManager.difficulty = String(id)
	difficulty_description.text = GameManager.load_difficulty(id).description_key

func _on_difficulty_selected(index : int) -> void:
	_play_button_sound()
	_select_difficulty(index)

func _window_management():
	if GameManager.is_new_game:
		_select_difficulty(GameManager.DIFFICULTIES.find(GameManager.DEFAULT_DIFFICULTY))
		new_game_window.show()
	else:
		continue_game_window.show()

func _on_new_game_window_confirm_pressed() -> void:
	button_sound.play()
	get_tree().change_scene_to_file(LoadingScreen)
	
func _on_new_game_window_cancel_pressed() -> void:
	activate_save_button()
	_play_button_sound()
	new_game_window.hide()

func _on_continue_window_confirm_pressed() -> void:
	_play_button_sound()
	get_tree().change_scene_to_file(LoadingScreen)

func _on_continue_window_cancel_pressed() -> void:
	_play_button_sound()
	activate_save_button()
	continue_game_window.hide()

func _play_button_sound() -> void:
	button_sound.play()

func disable_save_button():
	for button in saves_buttons:
		button.disabled = true

## Continuar só vale para slots com save; novo jogo usa qualquer um.
func activate_save_button():
	for i in saves_buttons.size():
		saves_buttons[i].disabled = not GameManager.is_new_game and not SaveSystem.has_save(i)
