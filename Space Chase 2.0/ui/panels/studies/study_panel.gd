class_name StudyPanel
extends Control
## Base dos painéis de estudo (botânica, metalurgia, eletrônica). A subclasse só
## define `study`; XP e foco avançam com o TimeManager enquanto o painel está aberto.

const ICONS : Dictionary[StringName, Texture2D] = {
	&"metallurgy": preload("res://assets/icons/studies/metallurgy.png"),
	&"botany": preload("res://assets/icons/studies/botany.png"),
	&"electronics": preload("res://assets/icons/studies/electronics.png"),
}
const HUD := preload("res://ui/hud/status_hud.gd")
const FOCUS_COLOR := Color(0.95, 0.8, 0.2)
const FOCUS_ON_COLOR := Color(0.35, 0.95, 1.0)
const PIP_OFF_COLOR := Color(1, 1, 1, 0.18)
const PIP_ON_COLOR := Color(0.3, 0.78, 0.35)

const DATA : Dictionary[StringName, StudyData] = {
	&"metallurgy": preload("res://data/studies/metallurgy.tres"),
	&"botany": preload("res://data/studies/botany.tres"),
	&"electronics": preload("res://data/studies/electronics.tres"),
}

@export var studies_panel : Control

## &"botany", &"metallurgy" ou &"electronics" (definido pela subclasse).
var study : StringName
var level : int = 0
var xp : float
## Bônus sorteado ao subir de nível (salvo no save).
var bonus : float = 0.0
var focus_minutes : float = 0.0

## XP, faixas de bônus e foco vêm de data/studies/*.tres.
var data : StudyData:
	get:
		return DATA[study]
var xp_to_next_level : float:
	get:
		return data.xp_for_level(level)

@onready var focus_bar : ProgressBar = %FocusBoostBar
@onready var focus_text : Label = %FocusText
@onready var xp_bar : ProgressBar = %ExperienceBar
@onready var xp_text : Label = %ExperienceText
@onready var level_label : Label = %LevelNumber
@onready var pips : HBoxContainer = %Pips
@onready var current_effects_text : Label = %ActualUpgrade
@onready var next_level_effects_text : Label = %NextUpgrade

func is_max_level() -> bool:
	return level >= data.max_level()

func level_up() -> void:
	if is_max_level():
		return
	level += 1
	xp = 0.0
	bonus = data.roll_bonus(level)

func _get_range_text(for_level : int) -> String:
	var r : Vector2i = data.bonus_ranges[for_level]
	return str(r.x) if r.x == r.y else "%d–%d" % [r.x, r.y]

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
	%Icon.texture = icon()
	%Title.text = title_key()
	%Description.text = description_key()
	for i in data.max_level():
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(18, 8)
		pips.add_child(pip)
	# Barra própria: a cor muda quando o foco liga.
	focus_bar.add_theme_stylebox_override("fill", focus_bar.get_theme_stylebox("fill").duplicate())

func _process(_delta : float) -> void:
	_apply_bonus()
	if xp >= xp_to_next_level:
		level_up()
	if is_visible_in_tree():
		refresh()

func _on_back_button_pressed() -> void:
	hide()
	studies_panel.show()

# --- textos (também usados pelos cards da lista) --------------------------------

func icon() -> Texture2D:
	return ICONS[study]

func title_key() -> String:
	return "STUDY_" + String(study).to_upper()

func description_key() -> String:
	return title_key() + "_DESC"

func level_text() -> String:
	return tr("STUDY_LEVEL") % [level, data.max_level()]

func effect_text(amount : String) -> String:
	return tr(title_key() + "_EFFECT") % amount

func has_focus_boost() -> bool:
	return focus_minutes >= data.focus_minutes

## Minutos de jogo até o próximo nível, contando o XP em dobro depois do foco.
func minutes_to_next_level() -> float:
	var missing := maxf(xp_to_next_level - xp, 0.0)
	var before_focus := maxf(data.focus_minutes - focus_minutes, 0.0)
	if missing <= before_focus:
		return missing
	return before_focus + (missing - before_focus) / data.focus_multiplier

func refresh() -> void:
	level_label.text = level_text()
	for i in pips.get_child_count():
		pips.get_child(i).color = PIP_ON_COLOR if i < level else PIP_OFF_COLOR
	xp_bar.max_value = xp_to_next_level
	focus_bar.max_value = data.focus_minutes
	focus_bar.value = focus_minutes
	if is_max_level():
		xp_bar.value = xp_to_next_level
		xp_text.text = tr("MAX_LEVEL")
	else:
		xp_bar.value = xp
		xp_text.text = tr("STUDY_XP_LEFT") % [int(xp), int(xp_to_next_level), HUD.format_remaining(minutes_to_next_level())]
	# No nível máximo o foco não rende nada.
	focus_bar.visible = not is_max_level()
	focus_text.get_parent().visible = focus_bar.visible
	var focused := has_focus_boost()
	focus_text.text = tr("STUDY_FOCUS_ON") if focused else tr("STUDY_FOCUS_HINT") % int(ceilf(data.focus_minutes - focus_minutes))
	(focus_bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = FOCUS_ON_COLOR if focused else FOCUS_COLOR
	refresh_effects()

func refresh_effects() -> void:
	current_effects_text.text = effect_text(str(int(bonus))) if level > 0 else tr("STUDY_NO_BONUS")
	next_level_effects_text.text = tr("MAX_LEVEL") if is_max_level() else effect_text(_get_range_text(level + 1))

# --- save -----------------------------------------------------------------------

func persist_key() -> String:
	return "studies." + String(study)

func to_dict() -> Dictionary:
	return {
		"level": level,
		"xp": xp,
		"focus_minutes": focus_minutes,
		"bonus": bonus,
	}

## O bônus vai para o GameManager no _process. Saves antigos têm Eletrônica fora da
## tabela (B45): o valor volta para a faixa do nível.
func from_dict(saved : Dictionary) -> void:
	level = clampi(int(saved.get("level", 0)), 0, data.max_level())
	xp = float(saved.get("xp", 0.0))
	focus_minutes = float(saved.get("focus_minutes", 0.0))
	var r : Vector2i = data.bonus_ranges[level]
	bonus = clampf(float(saved.get("bonus", 0.0)), r.x, r.y)

func reset_progress():
	level = 0
	xp = 0.0
	bonus = 0.0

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
		return
	focus_minutes = minf(focus_minutes + minutes, data.focus_minutes)
	if not is_max_level():
		xp += minutes * (data.focus_multiplier if has_focus_boost() else 1.0)
