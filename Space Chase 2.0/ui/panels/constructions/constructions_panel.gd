extends Control

@export_category("Quantity Labels")
@onready var repair_robot_quantity_label: Label = $RepairRobotContainer/RepairRobotDesc/RepairRobotQuantityLabel
@onready var miner_quantity_label: Label = $MinerRobotContainer/MinerRobotContainer/MinerQuantityLabel
@onready var water_quantity_label: Label = $WaterCondenserContainer/WaterCondenser/Condenser/WaterQuantityLabel
@onready var hydroponics_quantity_label: Label = $HydroponicsContainer/Hydroponics/HydroponicsQuantityLabel
@onready var synthesizer_quantity_label: Label = $SynthesizerContainer/Synthesizer/SynthesizerQuantityLabel
@onready var solar_quantity_label: Label = $SolarPanelContainer/SolarPanel/SolarQuantityLabel

func _ready() -> void:
	UIStack.register(self)
	ConstructionSystem.registry_changed.connect(refresh)
	visibility_changed.connect(refresh)
	refresh()


func refresh() -> void:
	repair_robot_quantity_label.text = _quantity(&"repair_robot")
	miner_quantity_label.text = _quantity(&"miner_robot")
	water_quantity_label.text = ""
	hydroponics_quantity_label.text = _quantity(&"hydroponics")
	synthesizer_quantity_label.text = ""
	solar_quantity_label.text = _quantity(&"solar_panel")

func _quantity(id : StringName) -> String:
	return "%d / %d" % [ConstructionSystem.count(id), ConstructionSystem.data(id).max_count]
	
