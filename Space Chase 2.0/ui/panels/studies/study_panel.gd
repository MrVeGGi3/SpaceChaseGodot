class_name StudyPanel
extends Control
## Base dos painéis de estudo (botânica, metalurgia, eletrônica). A subclasse só
## define `study`; XP e foco avançam com o TimeManager enquanto o painel está aberto.

const MAX_LEVEL := 5
## XP necessário para sair de cada nível (GDD fig. 2.9): índice = nível atual.
const XP_PER_LEVEL := [1440.0, 2000.0, 2100.0, 2300.0, 2500.0]

var level : int = 0
var xp : float
var xp_to_next_level : float = XP_PER_LEVEL[0]
## Bônus sorteado ao subir de nível (salvo no save).
var bonus : float = 0.0

var focus_bar : ProgressBar
var xp_bar : ProgressBar
var level_label : Label
var current_effects_text : RichTextLabel
var next_level_effects_text : RichTextLabel

var next_level_effects : Control
var current_effects : Control

var focus_minutes_for_boost : float = 50.0
var focus_minutes : float = 0.0

var xp_multiplier : float = 1.0
## &"botany", &"metallurgy" ou &"electronics" (definido pela subclasse).
var study : StringName

var study_button 
var level_button

@export var studies_panel : Control

# Faixas [mín, máx] por nível (0 a 5), conforme o GDD.
const METAL_BONUS_RANGES := [[0, 0], [2, 4], [5, 7], [8, 10], [11, 13], [14, 18]]
const ORGANIC_BONUS_RANGES := [[0, 0], [1, 2], [3, 5], [7, 9], [11, 13], [15, 15]]
const ELECTRONIC_BONUS_RANGES := [[0, 0], [400, 400], [800, 800], [1000, 1000], [1200, 1200], [1440, 1440]]

func is_max_level() -> bool:
	return level >= MAX_LEVEL

func level_up():
	if is_max_level():
		return
	level += 1
	xp = 0.0
	xp_to_next_level = XP_PER_LEVEL[mini(level, XP_PER_LEVEL.size() - 1)]
	var bonus_range : Array = _get_ranges()[level]
	bonus = randi_range(bonus_range[0], bonus_range[1])

func _get_ranges() -> Array:
	match study:
		&"metallurgy":
			return METAL_BONUS_RANGES
		&"botany":
			return ORGANIC_BONUS_RANGES
		_:
			return ELECTRONIC_BONUS_RANGES

func _get_range_text(for_level : int) -> String:
	var bonus_range : Array = _get_ranges()[for_level]
	if bonus_range[0] == bonus_range[1]:
		return str(bonus_range[0])
	return "%d–%d" % [bonus_range[0], bonus_range[1]]

## O bônus do nível atual vale para o jogo inteiro (produção e tempo de obra).
func _apply_bonus() -> void:
	match study:
		&"metallurgy":
			GameManager.metallurgy_bonus = bonus
		&"botany":
			GameManager.botany_bonus = bonus
		&"electronics":
			GameManager.electronics_bonus = bonus

func _ready() -> void:
	reset_progress()
	set_text_nodes($ActualLevelEffects/ActualUpgrade, $LevelEffects/NextUpgrade, $LevelNumber)
	set_progress_nodes($FocusBoostBar, $ExperienceBar)
	set_buttons($StudyButton, $LevelButton)
	set_effects_nodes($LevelEffects, $ActualLevelEffects)
	hide_effects()

func _process(delta : float) -> void:
	_apply_bonus()
	adjust_bars(delta)
	update_hover_effects()
	refresh_effects()
	if xp >= xp_to_next_level:
		level_up()

func _on_back_button_pressed() -> void:
	hide()
	studies_panel.show()

func adjust_xp_bar(delta : float):
	level_label.text = str(level)
	
	xp_bar.max_value = xp_to_next_level
	xp_bar.value = xp

func set_progress_nodes(p_bar : ProgressBar, e_bar : ProgressBar):
	focus_bar = p_bar 
	xp_bar = e_bar
	
func set_text_nodes(al_effects : RichTextLabel, nl_effects : RichTextLabel, label_l : Label):
	current_effects_text = al_effects
	next_level_effects_text = nl_effects
	level_label = label_l

func set_effects_nodes(nl_effects : Control, al_effects : Control):
	next_level_effects = nl_effects
	current_effects = al_effects
	
func persist_key() -> String:
	return "studies." + String(study)

func to_dict() -> Dictionary:
	return {
		"level": level,
		"xp": xp,
		"focus_minutes": focus_minutes,
		"bonus": bonus,
	}

## O XP para o próximo nível vem do nível; o bônus vai para o GameManager no _process.
func from_dict(data : Dictionary) -> void:
	level = clampi(int(data.get("level", 0)), 0, MAX_LEVEL)
	xp = float(data.get("xp", 0.0))
	xp_to_next_level = XP_PER_LEVEL[mini(level, XP_PER_LEVEL.size() - 1)]
	focus_minutes = float(data.get("focus_minutes", 0.0))
	bonus = float(data.get("bonus", 0.0))

func reset_progress():
	level = 0
	xp = 0.0
	xp_to_next_level = XP_PER_LEVEL[0]
	bonus = 0.0

func adjust_focus_bar(_delta : float):
	focus_bar.value = focus_minutes
	focus_bar.max_value = focus_minutes_for_boost

func _enter_tree() -> void:
	add_to_group(SaveSystem.PERSIST_GROUP)
	UIStack.register(self, _on_back_button_pressed)
	if not visibility_changed.is_connected(_on_study_visibility_changed):
		visibility_changed.connect(_on_study_visibility_changed)
		tree_exiting.connect(func(): GameManager.studying = false)
	if not TimeManager.tick.is_connected(_on_time_tick):
		TimeManager.tick.connect(_on_time_tick)

func _on_study_visibility_changed() -> void:
	GameManager.studying = is_visible_in_tree()

## XP e foco avançam em minutos de jogo, só com o painel aberto.
func _on_time_tick(minutes : float) -> void:
	if not visible:
		focus_minutes = 0.0
		xp_multiplier = 1.0
		return
	focus_minutes = minf(focus_minutes + minutes, focus_minutes_for_boost)
	if focus_minutes >= focus_minutes_for_boost:
		xp_multiplier = 2.0
	if not is_max_level():
		xp += minutes * xp_multiplier
		
func set_buttons(s_button, l_button):
	study_button = s_button
	level_button = l_button
		
func adjust_bars(delta : float):
	adjust_focus_bar(delta)
	adjust_xp_bar(delta)

func update_hover_effects():
	if visible and next_level_effects and current_effects:
		if study_button.is_hovered():
			current_effects.show()
		elif level_button.is_hovered():
			next_level_effects.show()
		else:
			hide_effects()
	else:
		return

func hide_effects():
	next_level_effects.hide()
	current_effects.hide()



func show_next_level_effects():
	if is_max_level():
		next_level_effects_text.text = tr("MAX_LEVEL")
		return
	var amount := _get_range_text(level + 1)
	var message : String
	match study:
		&"metallurgy":
			message = "+ {0} kg de {1}".format([amount, tr("METAL")])
		&"electronics":
			message = str("-{0}" + tr("MIN_OF") + "{1}").format([amount, tr("CONS_TITLE")])
		&"botany":
			message = " + {0} kg de {1}".format([amount, tr("ORGANICS")])
	next_level_effects_text.text = message

func show_current_effects():
	var amount := str(int(bonus))
	var actual_translation = TranslationServer.get_locale()
	var message
	match study:
		&"metallurgy":
			if actual_translation == "cmn":
				message = str("+ {0}个" + "{1}" + tr("KG_OF")).format([amount, tr("METAL")])
			else:
				message = str("+{0}" + tr("KG_OF") + "{1}").format([amount, tr("METAL")])
		&"electronics":
			if actual_translation == "cmn":
				message = str("-{0}个" + "{1}" + tr("MIN_OF")).format([amount, tr("CONS_TITLE")])
			else:
				message = str("-{0}" + tr("MIN_OF") + "{1}").format([amount, tr("CONS_TITLE")])
		&"botany":
			if actual_translation == "cmn":
				message = str("+{0}个" + "{1}" + tr("KG_OF")).format([amount, tr("ORGANICS")])
			else:
				message = str("+{0}" + tr("KG_OF") + "{1}").format([amount, tr("ORGANICS")])
	current_effects_text.text = message

func refresh_effects():
	show_current_effects()
	show_next_level_effects()
