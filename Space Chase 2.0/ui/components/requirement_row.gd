class_name RequirementRow
extends PanelContainer
## Um requisito da decolagem: ícone, nome, como conseguir, progresso, ✔/✘ e a ação
## que o cumpre (depositar ou abrir Obras).

signal constructions_requested

## Ícone do que é pedido, por condição de GameManager.conditions().
const ICONS : Dictionary[StringName, Texture2D] = {
	&"nozzle": preload("res://assets/icons/resources/metal.png"),
	&"reactor": preload("res://assets/icons/resources/metal.png"),
	&"fuel": preload("res://assets/icons/resources/hydrogen.png"),
	&"robots": preload("res://assets/icons/tools/repair_robot.png"),
}
## Chave do texto que explica como cumprir.
const HINTS : Dictionary[StringName, String] = {
	&"nozzle": "NOZZLE_HINT", &"reactor": "REACTOR_HINT",
	&"fuel": "FUEL_HINT", &"robots": "ROBOTS_HINT",
}
## Depósito parcial, para não esvaziar o estoque de uma vez.
const STEP := 100.0
const PROGRESS_COLOR := Color(0.95, 0.8, 0.2)
const ACTIONS_WIDTH := 262.0

var kind : StringName
var mark := CheckMark.new()
var icon := TextureRect.new()
var progress_label : Label
var bar := ProgressBar.new()
var step_button : Button
var all_button : Button

var _fill := StyleBoxFlat.new()
var _actions := HBoxContainer.new()

func _init(c : Dictionary) -> void:
	kind = c.kind
	theme_type_variation = &"Card"
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	icon.texture = ICONS[kind]
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(44, 44)

	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	texts.add_theme_constant_override("separation", 1)
	var hint := _label(HINTS[kind], 13)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_color_override("font_color", Color(0.75, 0.8, 0.88))
	bar.max_value = c.goal
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 8)
	_fill.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("fill", _fill)
	for node in [_label(c.name_key, 17), hint, bar]:
		texts.add_child(node)

	progress_label = _label("", 17)
	progress_label.custom_minimum_size = Vector2(122, 0)
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	progress_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED

	_actions.custom_minimum_size = Vector2(ACTIONS_WIDTH, 0)
	_actions.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if GameManager.DEPOSIT_RESOURCE.has(kind):
		step_button = _button("+%d" % STEP)
		step_button.custom_minimum_size.x = 64
		step_button.tooltip_text = "DEPOSIT"
		step_button.pressed.connect(func(): GameManager.deposit(kind, STEP))
		all_button = _button("")
		all_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		all_button.pressed.connect(func(): GameManager.deposit(kind))
	else:
		all_button = _button("OPEN_CONSTRUCTIONS")
		all_button.pressed.connect(constructions_requested.emit)
	all_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for node in [icon, texts, progress_label, mark, _actions]:
		line.add_child(node)
	add_child(line)

func _label(text : String, font_size : int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label

func _button(text : String) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 14)
	_actions.add_child(button)
	return button

func update(c : Dictionary) -> void:
	bar.value = c.current
	_fill.bg_color = CheckMark.DONE_COLOR if c.done else PROGRESS_COLOR
	progress_label.text = GameManager.condition_progress(c)
	progress_label.add_theme_color_override("font_color", CheckMark.DONE_COLOR if c.done else Color.WHITE)
	mark.done = c.done
	# Transparente em vez de escondido: as colunas não mudam de lugar.
	_actions.modulate.a = 0.0 if c.done else 1.0
	if step_button == null:
		all_button.disabled = c.done
		return
	var resource := GameManager.DEPOSIT_RESOURCE[kind]
	var amount := GameManager.depositable(kind)
	step_button.disabled = amount <= STEP
	all_button.disabled = amount <= 0.0
	if amount > 0.0:
		all_button.text = tr("DEPOSIT_AMOUNT") % ("%d %s" % [maxi(int(amount), 1), ResourceInfo.UNITS[resource]])
	else:
		all_button.text = tr("SYNTH_MISSING") % tr(ResourceInfo.name_key(resource))
