class_name SaveSlotView
extends Node
## Mostra o resumo de um slot na tela de save/load. Quem salva e carrega é o SaveSystem.

@export var DateLabel : Label
@export var HourLabel : Label
@export var GameDateTimeLabel : Label
@export var GameHourTimeLabel : Label

@export var o2Label : Label
@export var H2Label : Label
@export var EnergyLabel : Label
@export var MetalLabel : Label
@export var OrganicsLabel : Label
@export var GameTypeLabel : Label
@export var WaterLabel : Label

func show_slot(index : int) -> void:
	var data := SaveSystem.read(index)
	if data.is_empty():
		_clear_labels()
		return

	var meta : Dictionary = data.get("meta", {})
	# saved_at = "AAAA-MM-DDTHH:MM:SS"
	var saved_at := str(meta.get("saved_at", "")).split("T")
	DateLabel.text = saved_at[0]
	HourLabel.text = saved_at[1].left(5) if saved_at.size() > 1 else ""
	var difficulty := StringName(str(meta.get("difficulty", "")))
	if difficulty not in GameManager.DIFFICULTIES:
		difficulty = GameManager.DEFAULT_DIFFICULTY
	GameTypeLabel.text = tr(GameManager.load_difficulty(difficulty).name_key)

	var time : Dictionary = data.get("time", {})
	GameDateTimeLabel.text = "%02d-%02d" % [int(time.get("month", 1)), int(time.get("day", 1))]
	GameHourTimeLabel.text = "%02d:%02d" % [int(time.get("hour", 0)), int(time.get("minute", 0))]

	var res : Dictionary = data.get("resources", {})
	var pairs := [[o2Label, "oxygen"], [H2Label, "hydrogen"], [EnergyLabel, "energy"],
		[MetalLabel, "metal"], [OrganicsLabel, "organics"], [WaterLabel, "water"]]
	for pair in pairs:
		pair[0].text = str(int(res.get(pair[1], 0)))

func _clear_labels() -> void:
	for label in [o2Label, H2Label, EnergyLabel, MetalLabel, OrganicsLabel, WaterLabel]:
		label.text = "0"
	for label in [DateLabel, HourLabel, GameDateTimeLabel, GameHourTimeLabel]:
		label.text = ""
	GameTypeLabel.text = "SLOT_EMPTY"
