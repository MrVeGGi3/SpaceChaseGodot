class_name EndScreen
extends CanvasLayer
## Tela de fim de partida.
## Game Over: causa da morte e dias. Vitória: epílogo do final da partida (Normal,
## Verdadeiro no Realístico, Bônus no Interestelar), uma tela de texto por vez com
## Continuar, e depois o resumo com as estatísticas.

const MENU = "res://ui/menus/main_menu/main_menu.tscn"

const DEATH_KEYS := {
	&"hunger": "DEATH_HUNGER",
	&"thirst": "DEATH_THIRST",
	&"sleep": "DEATH_SLEEP",
	&"oxygen": "DEATH_OXYGEN",
	&"sanity": "DEATH_SANITY",
}
## Prefixo das chaves de cada final: <PREFIXO>_NAME, _TITLE e _1.._PAGES.
const ENDING_KEYS := {
	&"normal": "ENDING_NORMAL",
	&"true_ending": "ENDING_TRUE",
	&"bonus_ending": "ENDING_BONUS",
}
const ENDING_PAGES := 3

@onready var title_label: Label = $Background/Content/Title
@onready var reason_label: Label = $Background/Content/Reason
@onready var days_label: Label = $Background/Content/Days
@onready var stats_label: Label = $Background/Content/Stats
@onready var continue_button: Button = $Background/Content/ContinueButton
@onready var main_menu_button: Button = $Background/Content/MainMenuButton

var ending : StringName
var page := 0
var _days := 0

func _ready() -> void:
	hide()

func show_game_over(reason : StringName, days : int) -> void:
	title_label.text = tr("GAME_OVER_TITLE")
	reason_label.text = tr(DEATH_KEYS.get(reason, "GAME_OVER_TITLE"))
	_show_summary(days, false)

## Vitória: começa o epílogo do final da partida.
func show_victory(days : int) -> void:
	ending = GameManager.ending_id()
	SaveSystem.unlock_ending(ending)
	_days = days
	page = 1
	_show_page()
	show()
	get_tree().paused = true

static func key(ending_id : StringName, suffix : String) -> String:
	return "%s_%s" % [ENDING_KEYS.get(ending_id, "ENDING_NORMAL"), suffix]

func _show_page() -> void:
	title_label.text = tr(key(ending, "TITLE"))
	reason_label.text = tr(key(ending, str(page)))
	days_label.hide()
	stats_label.hide()
	main_menu_button.hide()
	continue_button.show()

func _on_continue_button_pressed() -> void:
	page += 1
	if page <= ENDING_PAGES:
		_show_page()
		return
	title_label.text = tr("VICTORY_TITLE")
	reason_label.text = tr(key(ending, "NAME"))
	_show_summary(_days, true)

func _show_summary(days : int, with_stats : bool) -> void:
	continue_button.hide()
	days_label.text = tr("DAYS_SURVIVED").format({"days": days})
	days_label.show()
	stats_label.visible = with_stats
	if with_stats:
		var profile := GameManager.difficulty_profile()
		stats_label.text = "\n".join([
			tr("ENDING_STATS_DIFFICULTY").format({"difficulty": tr(profile.name_key)}),
			tr("ENDING_STATS_EVENTS").format({"count": GameManager.stats.events_faced}),
			tr("ENDING_STATS_BUILT").format({"count": GameManager.stats.constructions_built}),
		])
	main_menu_button.text = tr("MAIN_MENU")
	main_menu_button.show()
	show()
	get_tree().paused = true

func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	TimeManager.reset_flow()
	GameManager.is_game_over = false
	GameManager.is_paused = false
	get_tree().change_scene_to_file(MENU)
