extends Control
class_name PauseMenu

@onready var go_main_menu_window: Window = $GoMainMenuWindow

@export var save_manager : SaveLoadMainGame
@export var constructions_build : Control
@export var status_ui : Control

@onready var save_game: Button = $SaveGame
@onready var load_game: Button = $LoadGame
@onready var main_menu: Button = $MainMenu
@onready var back_game: Button = $BackGame
@onready var pause_title_label: Label = $PauseTitleLabel


@export var button_effect : AudioStreamPlayer
const MENU = "res://scenes/menu/menu.tscn"
	

func _ready() -> void:
	go_main_menu_window.hide()
	hide()
	UIStack.register(self, _close)
	UIStack.watch_window(go_main_menu_window)
	UIStack.cancel_on_empty.connect(_on_cancel_on_empty)

## ESC com a pausa aberta: fecha a confirmação de sair; senão volta ao jogo.
func _close() -> void:
	if go_main_menu_window.visible:
		go_main_menu_window.hide()
	else:
		set_paused(false)

## ESC sem nenhum painel aberto abre a pausa (com ela aberta, o ESC a fecha via UIStack).
func _on_cancel_on_empty() -> void:
	if not GameManager.is_game_over:
		set_paused(true)

## Único lugar que abre/fecha a pausa do menu (não mexe no Pause do HUD).
func set_paused(value : bool) -> void:
	GameManager.is_paused = value
	visible = value
	status_ui.visible = not value
	get_tree().paused = value
	if not value:
		go_main_menu_window.hide()

func _process(_delta: float) -> void:
	save_game.text = tr("SAVE_GAME")
	load_game.text = tr("LOAD_GAME")
	main_menu.text = tr("MAIN_MENU")
	back_game.text = tr("BACK_GAME")
	pause_title_label.text = tr("PAUSE")

func _on_back_game_pressed() -> void:
	set_paused(false)

func _on_main_menu_pressed() -> void:
	_play_button_sound()
	go_main_menu_window.show()

func _on_no_pressed() -> void:
	_play_button_sound()
	go_main_menu_window.hide()


func _on_save_game_pressed() -> void:
	_play_button_sound()
	save_manager.hide_pause_menu()
	save_manager.show()
	save_manager.save_or_load = "Save"

func _on_load_game_pressed() -> void:
	_play_button_sound()
	save_manager.hide_pause_menu()
	save_manager.show()
	save_manager.save_or_load = "Load"

func _on_yes_pressed() -> void:
	_play_button_sound()
	get_tree().paused = false
	TimeManager.reset_flow()
	GameManager.is_paused = false
	get_tree().change_scene_to_file(MENU)


func _play_button_sound():
	button_effect.play()
