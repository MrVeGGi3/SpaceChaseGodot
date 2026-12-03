extends Control

@onready var close_radar: Button = $"../CloseRadar"
@onready var title_label: Label = $"../ItensToBuild/Label"


func _process(_delta: float) -> void:
	close_radar.text = tr("BACK_HIDE")
	title_label.text = tr("TO_TAKE_OFF")
