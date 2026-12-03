extends Control

@export_category("Quantity Labels")
@onready var construct_quantity_label: Label = $ConsertRobotContainer/ConsertRobotDesc/ConstructQuantityLabel
@onready var miner_quantity_label: Label = $MinerRobotContainer/MinerRobotContainer/MinerQuantityLabel
@onready var water_quantity_label: Label = $WaterCondenserContainer/WaterCondenser/Condenser/WaterQuantityLabel
@onready var hidro_quantity_label: Label = $HidroponicContainer/Hidroponic/HidroQuantityLabel
@onready var sint_quantity_label: Label = $Sintetizator/Sintetizator/SintQuantityLabel
@onready var solar_quantity_label: Label = $SolarPanelContainer/SolarPanel/SolarQuantityLabel

func _ready() -> void:
	ConstructionSystem.registry_changed.connect(refresh)
	visibility_changed.connect(refresh)
	refresh()

func _unhandled_input(event: InputEvent) -> void:
	if visible:
		if event is InputEventKey:
			if event.keycode == KEY_ESCAPE and event.pressed:
				get_viewport().set_input_as_handled()
				hide()

func refresh() -> void:
	construct_quantity_label.text = _quantity(&"repair_robot")
	miner_quantity_label.text = _quantity(&"miner_robot")
	water_quantity_label.text = ""
	hidro_quantity_label.text = _quantity(&"hydroponics")
	sint_quantity_label.text = ""
	solar_quantity_label.text = _quantity(&"solar_panel")

func _quantity(id : StringName) -> String:
	return "%d / %d" % [ConstructionSystem.count(id), ConstructionSystem.data(id).max_count]
	
