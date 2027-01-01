class_name SynthesisRow
extends PanelContainer
## Uma conversão do Sintetizador: entradas → saídas, com a quantidade escolhida no
## controle deslizante, no campo ou em Máx. Tudo vem da receita (data/synthesis/*.tres).

const OK_COLOR := Color(0.45, 0.9, 0.5)
const MISSING_COLOR := Color(0.95, 0.6, 0.45)
const MUTED_COLOR := Color(0.75, 0.8, 0.88)
## Segundos reais com o resultado da última conversão na tela.
const RESULT_SECONDS := 4.0

@export var recipe : SynthesisRecipe

## Quantidade do recurso principal (o resto escala pela receita).
var amount := 0.0
var _result_left := 0.0
var _amount_labels : Dictionary[StringName, Label] = {}
var _stock_labels : Dictionary[StringName, Label] = {}
var _output_labels : Dictionary[StringName, Label] = {}

@onready var slider : HSlider = %Slider
@onready var convert_button : Button = %ConvertButton
@onready var message : Label = %Message
var field : LineEdit
var max_button : Button

func _ready() -> void:
	%Title.text = recipe.name_key
	%Description.text = recipe.description_key
	_add_input(recipe.primary_input)
	for id in recipe.inputs:
		if id != recipe.primary_input:
			%Inputs.add_child(_text("+", 20))
			_add_input(id)
	for id in recipe.outputs:
		if not _output_labels.is_empty():
			%Outputs.add_child(_text("+", 20))
		_output_labels[id] = _text("", 20)
		var cell := HBoxContainer.new()
		cell.add_child(_icon(id))
		cell.add_child(_output_labels[id])
		%Outputs.add_child(cell)
	slider.value_changed.connect(_on_slider_changed)
	convert_button.pressed.connect(convert_materials)
	refresh()

func _process(delta : float) -> void:
	if is_visible_in_tree():
		_result_left = maxf(_result_left - delta, 0.0)
		refresh() # o estoque muda com o tempo correndo

func _add_input(id : StringName) -> void:
	var cell := HBoxContainer.new()
	cell.add_child(_icon(id))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	var line := HBoxContainer.new()
	if id == recipe.primary_input:
		field = LineEdit.new()
		field.custom_minimum_size = Vector2(92, 0)
		field.max_length = 8
		field.placeholder_text = "0"
		field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL
		field.text_changed.connect(_on_field_changed)
		max_button = Button.new()
		max_button.text = "SYNTH_MAX"
		max_button.add_theme_font_size_override("font_size", 14)
		max_button.pressed.connect(func(): set_amount(max_amount()))
		line.add_child(field)
		line.add_child(_text(ResourceInfo.UNITS[id], 16))
		line.add_child(max_button)
	else:
		_amount_labels[id] = _text("", 20)
		line.add_child(_amount_labels[id])
	_stock_labels[id] = _text("", 12)
	column.add_child(line)
	column.add_child(_stock_labels[id])
	cell.add_child(column)
	%Inputs.add_child(cell)

func _icon(id : StringName) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = ResourceInfo.ICONS[id]
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(38, 38)
	icon.tooltip_text = ResourceInfo.name_key(id)
	return icon

func _text(value : String, font_size : int) -> Label:
	var label := Label.new()
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	return label

# --- quantidade ----------------------------------------------------------------

## O que o estoque permite agora. Arredonda para baixo: nunca passa do que há.
func max_amount() -> float:
	var id := limiting_input()
	return floorf(ResourceStore.amount(id) / recipe.inputs[id] * 100.0) / 100.0

## A entrada que acaba primeiro.
func limiting_input() -> StringName:
	var limiting := recipe.primary_input
	for id in recipe.inputs:
		if ResourceStore.amount(id) / recipe.inputs[id] < ResourceStore.amount(limiting) / recipe.inputs[limiting]:
			limiting = id
	return limiting

func set_amount(value : float) -> void:
	amount = maxf(value, 0.0) if is_finite(value) else 0.0
	field.text = ResourceInfo.number(amount) if amount > 0.0 else ""
	refresh()

## Texto inválido ou negativo vale 0: um gasto negativo devolveria recurso.
## O campo não é reescrito, para não mexer no cursor de quem digita.
func _on_field_changed(text : String) -> void:
	var value := text.replace(",", ".").to_float()
	amount = maxf(value, 0.0) if is_finite(value) else 0.0
	_result_left = 0.0
	refresh()

func _on_slider_changed(value : float) -> void:
	_result_left = 0.0
	# Inteiros no meio do caminho; no fim, o máximo exato.
	set_amount(max_amount() if value >= slider.max_value - 0.01 else minf(roundf(value), max_amount()))

func can_convert() -> bool:
	return amount > 0.0 and ResourceStore.can_afford(recipe.scaled_inputs(amount))

func convert_materials() -> void:
	if amount <= 0.0:
		return
	var gain := recipe.scaled_outputs(amount)
	if not ResourceStore.try_exchange(recipe.scaled_inputs(amount), gain):
		return
	var parts : PackedStringArray = []
	for id in gain:
		parts.append("+%s %s" % [ResourceInfo.amount_text(id, gain[id]), tr(ResourceInfo.name_key(id))])
	set_amount(0.0)
	message.text = "   ".join(parts)
	message.add_theme_color_override("font_color", OK_COLOR)
	_result_left = RESULT_SECONDS

# --- tela ----------------------------------------------------------------------

func refresh() -> void:
	var needed := recipe.scaled_inputs(amount)
	for id in _stock_labels:
		var enough := ResourceStore.amount(id) >= needed[id]
		_stock_labels[id].text = tr("SYNTH_STOCK") % ResourceInfo.amount_text(id, floorf(ResourceStore.amount(id)))
		_stock_labels[id].add_theme_color_override("font_color", MUTED_COLOR if enough else MISSING_COLOR)
		if _amount_labels.has(id):
			_amount_labels[id].text = ResourceInfo.amount_text(id, needed[id])
			_amount_labels[id].add_theme_color_override("font_color", Color.WHITE if enough else MISSING_COLOR)
	var made := recipe.scaled_outputs(amount)
	for id in _output_labels:
		_output_labels[id].text = ResourceInfo.amount_text(id, made[id])
		_output_labels[id].add_theme_color_override("font_color", OK_COLOR if amount > 0.0 else MUTED_COLOR)
	var limit := max_amount()
	slider.set_block_signals(true)
	slider.max_value = maxf(limit, 0.01)
	slider.value = minf(amount, slider.max_value)
	slider.set_block_signals(false)
	slider.editable = limit > 0.0
	max_button.disabled = limit <= 0.0
	convert_button.disabled = not can_convert()
	if _result_left <= 0.0:
		_show_limit(limit)

func _show_limit(limit : float) -> void:
	var limiting := tr(ResourceInfo.name_key(limiting_input()))
	var missing := limit <= 0.0 or (amount > 0.0 and not can_convert())
	if missing:
		message.text = tr("SYNTH_MISSING") % limiting
	else:
		message.text = tr("SYNTH_LIMIT") % [ResourceInfo.amount_text(recipe.primary_input, limit), limiting]
	message.add_theme_color_override("font_color", MISSING_COLOR if missing else MUTED_COLOR)
