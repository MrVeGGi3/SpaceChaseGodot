class_name SaveLoadPanel
extends Node2D

@onready var slot_view_1: SaveSlotView = $SlotView1
@onready var slot_view_2: SaveSlotView = $SlotView2
@onready var slot_view_3: SaveSlotView = $SlotView3

@onready var window_text: Label = $SaveLoadWindow/Text
@onready var ok_button: Button = $SaveLoadWindow/OK
@onready var confirm: Button = $SaveLoadWindow/Confirm
@onready var cancel: Button = $SaveLoadWindow/Cancel

@onready var slot_views = [slot_view_1, slot_view_2, slot_view_3]
@onready var save_load_window: Window = $SaveLoadWindow
@onready var button_sound: AudioStreamPlayer = $ButtonSound

@onready var save_or_load : String
@export var pause_menu : Control

@onready var saves_buttons = [$Save1, $Save2, $Save3]
var selected_slot : int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	save_load_window.hide()
	UIStack.register(self, _back_to_pause)
	UIStack.watch_window(save_load_window)
	visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		_show_data()
		activate_save_button()

## ESC: fecha a confirmação; com ela fechada, volta para a pausa.
## Durante o salvar/carregar (sem botões na janela) o ESC é ignorado.
func _back_to_pause() -> void:
	if save_load_window.visible:
		if confirm.visible:
			_on_cancel_pressed()
		elif ok_button.visible:
			_on_ok_pressed()
		return
	activate_save_button()
	pause_menu.show()
	hide()

func _show_data():
	for i in slot_views.size():
		slot_views[i].show_slot(i)

func _on_save_1_pressed() -> void:
	_play_button_sound()
	window_text_before()
	selected_slot = 0
func _on_save_2_pressed() -> void:
	_play_button_sound()
	window_text_before()
	selected_slot = 1
func _on_save_3_pressed() -> void:
	_play_button_sound()
	window_text_before()
	selected_slot = 2

func _play_button_sound() -> void:
	button_sound.play()

func _on_confirm_pressed() -> void:
	window_text.text = tr("WAIT_A_MOMENT")
	
	if save_or_load == "Save":
		hide_buttons_and_status()
		SaveSystem.save(selected_slot)
		save_load_window.title = tr("SAVING_THE_GAME")
		await get_tree().create_timer(5.0).timeout
		window_text.text = tr("SAVED_SUCCESS")
		save_load_window.title = tr("SUCCESS")
		slot_views[selected_slot].show_slot(selected_slot)
		ok_button.show()
		
	elif save_or_load == "Load":
		hide_buttons_and_status()
		save_load_window.title = tr("LOADING_THE_GAME")
		await get_tree().create_timer(5.0).timeout
		SaveSystem.load_slot(selected_slot)
		window_text.text = tr("LOAD_SUCCESS")
		save_load_window.title = tr("SUCCESS")
		slot_views[selected_slot].show_slot(selected_slot)
		ok_button.show()
	
	activate_save_button()
		

func window_text_before():
	show_buttons()
	disable_save_button()
	save_load_window.show()
	save_load_window.title = tr("CONFIRM_THE_ACTION")
	window_text.text = tr("WRITE_FILE")
	ok_button.hide()
	
		

func _on_cancel_pressed() -> void:
	activate_save_button()
	save_load_window.hide()

func hide_buttons_and_status():
	confirm.hide()
	cancel.hide()

func show_buttons():
	confirm.show()
	cancel.show()

func _on_ok_pressed() -> void:
	pause_menu.show()
	save_load_window.hide()
	hide()

func disable_save_button():
	for button in saves_buttons:
		button.disabled = true

## Carregar só vale para slots com save; salvar usa qualquer um.
func activate_save_button():
	for i in saves_buttons.size():
		saves_buttons[i].disabled = save_or_load == "Load" and not SaveSystem.has_save(i)
		
func hide_pause_menu():
	pause_menu.hide()

func _on_save_load_window_close_requested() -> void:
	save_load_window.hide()
