class_name RequirementRow
extends HBoxContainer
## Um requisito da decolagem: ícone, nome, como conseguir, progresso e ✔/✘.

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

var condition : Dictionary

static func make_icon(kind : StringName, side : float) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = ICONS[kind]
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(side, side)
	return icon

func _init(c : Dictionary) -> void:
	condition = c
	add_theme_constant_override("separation", 14)
	add_child(make_icon(c.kind, 48))

	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 2)
	var title := Label.new()
	title.text = c.name_key
	title.add_theme_font_size_override("font_size", 20)
	var hint := Label.new()
	hint.text = HINTS[c.kind]
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", Color(0.75, 0.8, 0.88))
	var bar := ProgressBar.new()
	bar.max_value = c.goal
	bar.value = c.current
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 8)
	for pair in [["background", Color(1, 1, 1, 0.15)], ["fill", CheckMark.DONE_COLOR if c.done else Color(0.95, 0.8, 0.2)]]:
		var style := StyleBoxFlat.new()
		style.bg_color = pair[1]
		style.set_corner_radius_all(4)
		bar.add_theme_stylebox_override(pair[0], style)
	for node in [title, hint, bar]:
		texts.add_child(node)
	add_child(texts)

	var progress := Label.new()
	progress.text = GameManager.condition_progress(c)
	progress.custom_minimum_size = Vector2(130, 0)
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	progress.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	progress.add_theme_font_size_override("font_size", 20)
	progress.add_theme_color_override("font_color", CheckMark.DONE_COLOR if c.done else Color.WHITE)
	add_child(progress)
	var mark := CheckMark.new()
	mark.done = c.done
	add_child(mark)
