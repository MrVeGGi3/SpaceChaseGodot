class_name EndScreen
extends CanvasLayer
## Tela de fim de partida: Game Over (com a causa da morte) ou Vitória.

const MENU = "res://ui/menus/main_menu/main_menu.tscn"

const DEATH_KEYS := {
	&"hunger": "DEATH_HUNGER",
	&"thirst": "DEATH_THIRST",
	&"sleep": "DEATH_SLEEP",
	&"oxygen": "DEATH_OXYGEN",
	&"sanity": "DEATH_SANITY",
}

@onready var title_label: Label = $Background/Content/Title
@onready var reason_label: Label = $Background/Content/Reason
@onready var days_label: Label = $Background/Content/Days
@onready var main_menu_button: Button = $Background/Content/MainMenuButton

func _ready() -> void:
	hide()

func show_game_over(reason : StringName, days : int) -> void:
	title_label.text = tr("GAME_OVER_TITLE")
	reason_label.text = tr(DEATH_KEYS.get(reason, "GAME_OVER_TITLE"))
	_show_end(days)

func show_victory(days : int) -> void:
	title_label.text = tr("VICTORY_TITLE")
	reason_label.text = ""
	_show_end(days)

func _show_end(days : int) -> void:
	days_label.text = tr("DAYS_SURVIVED").format({"days": days})
	main_menu_button.text = tr("MAIN_MENU")
	show()
	get_tree().paused = true

func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	TimeManager.reset_flow()
	GameManager.is_game_over = false
	GameManager.is_paused = false
	get_tree().change_scene_to_file(MENU)
