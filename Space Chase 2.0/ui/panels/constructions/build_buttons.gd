extends Control
## Botões "Construir" do painel de construções. Os limites vêm de ConstructionData.

@onready var repair_robot_build: Button = $RepairRobotBuild
@onready var miner_robot_build: Button = $MinerRobotBuild
@onready var water_condenser_build: Button = $WaterCondenserBuild
@onready var hydroponics_build: Button = $HydroponicsBuild
@onready var synthesizer_build: Button = $SynthesizerBuild
@onready var solar_panel_build: Button = $SolarPanelBuild

@onready var buttons : Dictionary[StringName, Button] = {
	&"repair_robot": repair_robot_build,
	&"miner_robot": miner_robot_build,
	&"water_condenser": water_condenser_build,
	&"hydroponics": hydroponics_build,
	&"synthesizer": synthesizer_build,
	&"solar_panel": solar_panel_build,
}

func _ready() -> void:
	ConstructionSystem.registry_changed.connect(refresh)
	visibility_changed.connect(refresh)
	refresh()

func refresh() -> void:
	for id in buttons:
		var at_limit := ConstructionSystem.is_at_limit(id)
		buttons[id].disabled = at_limit
		buttons[id].text = "Construído" if at_limit else tr("BUILD_BUTTON")

func _build(id : StringName) -> void:
	var placer : BuildPlacer = get_tree().get_first_node_in_group(&"build_placer")
	placer.start(id)

func _on_repair_robot_build_pressed() -> void:
	_build(&"repair_robot")

func _on_miner_robot_build_pressed() -> void:
	_build(&"miner_robot")

func _on_water_condenser_build_pressed() -> void:
	_build(&"water_condenser")

func _on_hydroponics_build_pressed() -> void:
	_build(&"hydroponics")

func _on_synthesizer_build_pressed() -> void:
	_build(&"synthesizer")

func _on_solar_panel_build_pressed() -> void:
	_build(&"solar_panel")
