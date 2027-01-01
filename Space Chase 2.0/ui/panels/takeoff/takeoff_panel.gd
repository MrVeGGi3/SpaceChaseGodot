class_name TakeoffPanel
extends Control
## Preparação para a decolagem: os requisitos, os depósitos e o botão Decolar, num
## painel só. Abre pelo console da cabine ou pelo radar (que fica ao fundo).

signal launch_requested
signal constructions_requested

var rows : Dictionary[StringName, RequirementRow] = {}

@onready var summary : Label = %Summary
@onready var launch_button : Button = %LaunchButton

func _ready() -> void:
	UIStack.register(self)
	for c in GameManager.conditions():
		var row := RequirementRow.new(c)
		row.constructions_requested.connect(constructions_requested.emit)
		rows[c.kind] = row
		%Rows.add_child(row)
	visibility_changed.connect(refresh)

func _process(_delta : float) -> void:
	refresh() # o estoque e os robôs mudam com o tempo correndo

func refresh() -> void:
	if not is_visible_in_tree():
		return
	var missing : PackedStringArray = []
	for c in GameManager.conditions():
		rows[c.kind].update(c)
		if not c.done:
			missing.append(tr(c.name_key))
	launch_button.disabled = not missing.is_empty()
	if missing.is_empty():
		summary.text = tr("TAKEOFF_READY")
	else:
		summary.text = tr("TAKEOFF_MISSING") % [rows.size() - missing.size(), rows.size(), ", ".join(missing)]
	summary.add_theme_color_override("font_color", CheckMark.DONE_COLOR if missing.is_empty() else RequirementRow.PROGRESS_COLOR)

func _on_launch_button_pressed() -> void:
	hide()
	launch_requested.emit()
