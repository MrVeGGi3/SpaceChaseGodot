class_name StudiesUI
extends Control

const MAX_LEVEL := 5
## XP necessário para sair de cada nível (GDD fig. 2.9): índice = nível atual.
const XP_PER_LEVEL := [1440.0, 2000.0, 2100.0, 2300.0, 2500.0]

var actual_level : int = 0
var actual_experience : float
var level_experience_upgrade : float = XP_PER_LEVEL[0]
## Bônus sorteado ao subir de nível (salvo no save).
var current_bonus : float = 0.0

var progress_focus_bar : ProgressBar
var progress_exp_bar : ProgressBar
var level_label : Label
var actual_level_effects_text : RichTextLabel
var next_level_effects_text : RichTextLabel

var next_level_effects : Control
var actual_level_effects : Control

var studies_boost : int = 2
var time_to_focus_boost : float = 50.0
var current_time_focus : float = 0.0

var exp_multiplier : float = 1.0
var interface_type : String 

var study_button 
var level_button

@export var studies_ui : Control

# Faixas [mín, máx] por nível (0 a 5), conforme o GDD.
const METAL_BONUS_RANGES := [[0, 0], [2, 4], [5, 7], [8, 10], [11, 13], [14, 18]]
const ORGANIC_BONUS_RANGES := [[0, 0], [1, 2], [3, 5], [7, 9], [11, 13], [15, 15]]
const ELECTRONIC_BONUS_RANGES := [[0, 0], [400, 400], [800, 800], [1000, 1000], [1200, 1200], [1440, 1440]]

func is_max_level() -> bool:
	return actual_level >= MAX_LEVEL

func _upgrade_level():
	if is_max_level():
		return
	actual_level += 1
	actual_experience = 0.0
	level_experience_upgrade = XP_PER_LEVEL[mini(actual_level, XP_PER_LEVEL.size() - 1)]
	var bonus_range : Array = _get_ranges()[actual_level]
	current_bonus = randi_range(bonus_range[0], bonus_range[1])

func _get_ranges() -> Array:
	match interface_type:
		"Mechnics":
			return METAL_BONUS_RANGES
		"Botanics":
			return ORGANIC_BONUS_RANGES
		_:
			return ELECTRONIC_BONUS_RANGES

func _get_range_text(level : int) -> String:
	var bonus_range : Array = _get_ranges()[level]
	if bonus_range[0] == bonus_range[1]:
		return str(bonus_range[0])
	return "%d–%d" % [bonus_range[0], bonus_range[1]]

func _set_bonus_metal_gain_per_level():
	GameManager.bonus_metal_increase = current_bonus

func _set_bonus_organic_gain_per_level():
	GameManager.bonus_organic_increase = current_bonus

func _set_bonus_electronic_gain_per_level():
	GameManager.bonus_electronic_increase = current_bonus

func adjust_exp_bar(delta : float):
	level_label.text = str(actual_level)
	
	progress_exp_bar.max_value = level_experience_upgrade
	progress_exp_bar.value = actual_experience

func set_progress_nodes(p_bar : ProgressBar, e_bar : ProgressBar):
	progress_focus_bar = p_bar 
	progress_exp_bar = e_bar
	
func set_text_nodes(al_effects : RichTextLabel, nl_effects : RichTextLabel, label_l : Label):
	actual_level_effects_text = al_effects
	next_level_effects_text = nl_effects
	level_label = label_l

func set_effects_nodes(nl_effects : Control, al_effects : Control):
	next_level_effects = nl_effects
	actual_level_effects = al_effects
	
func persist_key() -> String:
	match interface_type:
		"Mechnics":
			return "studies.mechanics"
		"Botanics":
			return "studies.botany"
		_:
			return "studies.electronics"

func to_dict() -> Dictionary:
	return {
		"level": actual_level,
		"xp": actual_experience,
		"focus_minutes": current_time_focus,
		"bonus": current_bonus,
	}

## O XP para o próximo nível vem do nível; o bônus vai para o GameManager no _process.
func from_dict(data : Dictionary) -> void:
	actual_level = clampi(int(data.get("level", 0)), 0, MAX_LEVEL)
	actual_experience = float(data.get("xp", 0.0))
	level_experience_upgrade = XP_PER_LEVEL[mini(actual_level, XP_PER_LEVEL.size() - 1)]
	current_time_focus = float(data.get("focus_minutes", 0.0))
	current_bonus = float(data.get("bonus", 0.0))

func set_initial_status():
	actual_level = 0
	actual_experience = 0.0
	level_experience_upgrade = XP_PER_LEVEL[0]
	current_bonus = 0.0

func adjust_focus_bar(_delta : float):
	progress_focus_bar.value = current_time_focus
	progress_focus_bar.max_value = time_to_focus_boost

func _enter_tree() -> void:
	add_to_group(SaveSystem.PERSIST_GROUP)
	UIStack.register(self, Callable(self, &"_on_voltar_pressed"))
	if not TimeManager.tick.is_connected(_on_time_tick):
		TimeManager.tick.connect(_on_time_tick)

## XP e foco avançam em minutos de jogo, só com o painel aberto.
func _on_time_tick(minutes : float) -> void:
	if not visible:
		current_time_focus = 0.0
		exp_multiplier = 1.0
		return
	current_time_focus = minf(current_time_focus + minutes, time_to_focus_boost)
	if current_time_focus >= time_to_focus_boost:
		exp_multiplier = 2.0
	if not is_max_level():
		actual_experience += minutes * exp_multiplier
		
func set_buttons(s_button, l_button):
	study_button = s_button
	level_button = l_button
		
func adjust_bars(delta : float):
	adjust_focus_bar(delta)
	adjust_exp_bar(delta)

func see_buttons_hovered():
	if visible and next_level_effects and actual_level_effects:
		if study_button.is_hovered():
			actual_level_effects.show()
		elif level_button.is_hovered():
			next_level_effects.show()
		else:
			hide_effects()
	else:
		return

func hide_effects():
	next_level_effects.hide()
	actual_level_effects.hide()



func show_upgrades_level():
	if is_max_level():
		next_level_effects_text.text = tr("MAX_LEVEL")
		return
	var amount := _get_range_text(actual_level + 1)
	var message : String
	match interface_type:
		"Mechnics":
			message = "+ {0} kg de {1}".format([amount, tr("METAL")])
		"Electronics":
			message = str("-{0}" + tr("MIN_OF") + "{1}").format([amount, tr("CONS_TITLE")])
		"Botanics":
			message = " + {0} kg de {1}".format([amount, tr("ORGANICS")])
	next_level_effects_text.text = message

func show_actual_stats():
	var amount := str(int(current_bonus))
	var actual_translation = TranslationServer.get_locale()
	var message
	match interface_type:
		"Mechnics":
			if actual_translation == "cmn":
				message = str("+ {0}个" + "{1}" + tr("KG_OF")).format([amount, tr("METAL")])
			else:
				message = str("+{0}" + tr("KG_OF") + "{1}").format([amount, tr("METAL")])
		"Electronics":
			if actual_translation == "cmn":
				message = str("-{0}个" + "{1}" + tr("MIN_OF")).format([amount, tr("CONS_TITLE")])
			else:
				message = str("-{0}" + tr("MIN_OF") + "{1}").format([amount, tr("CONS_TITLE")])
		"Botanics":
			if actual_translation == "cmn":
				message = str("+{0}个" + "{1}" + tr("KG_OF")).format([amount, tr("ORGANICS")])
			else:
				message = str("+{0}" + tr("KG_OF") + "{1}").format([amount, tr("ORGANICS")])
	actual_level_effects_text.text = message

func show_upgrades_bars():
	show_actual_stats()
	show_upgrades_level()
