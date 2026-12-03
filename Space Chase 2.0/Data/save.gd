class_name DataManipulator
extends Node

@onready var player : Player = get_tree().get_first_node_in_group("player")

@export var DateLabel : Label
@export var HourLabel : Label
@export var GameDateTimeLabel: Label 
@export var GameHourTimeLabel : Label 


@export var o2Label: Label 
@export var H2Label : Label
@export var EnergyLabel : Label
@export var MetalLabel : Label
@export var OrganicsLabel : Label
@export var GameTypeLabel: Label 
@export var WaterLabel: Label 


var labels = [DateLabel, HourLabel, o2Label, H2Label, EnergyLabel, MetalLabel, OrganicsLabel, WaterLabel, GameDateTimeLabel, GameHourTimeLabel]
 

# Saves ficam em user:// (res:// é somente leitura em builds exportados).
const SAVE_DIR = "user://saves"
var slots = [SAVE_DIR + "/slot_1.json", SAVE_DIR + "/slot_2.json", SAVE_DIR + "/slot_3.json"]

@export_category("Studies Nodes")
@export var botanics_studies : BotanicsStudiesUI
@export var electronics_studies : ElectronicStudiesUI
@export var mechanics_studies : MechanicsStudiesUI

@export var main_level : Node2D

func _save(index):
	var current_time = Time.get_datetime_dict_from_system()
	var data = {
		"player": {
			"position": {"x": player.position.x, "y": player.position.y},
			"thirsty": player.vitals.value(&"hydration"),
			"hungry": player.vitals.value(&"satiety"),
			"sleepy": player.vitals.value(&"rest"),
			"crazyness": player.vitals.value(&"sanity"),
			"oxygen_tank": player.vitals.value(&"oxygen_tank"),
			"outside": GameManager.is_player_outside,
			"speed": player.speed		
		},
	 	"resources":{
			"oxygen": ResourceStore.amount(&"oxygen"),
			"hidrogen": ResourceStore.amount(&"hydrogen"),
			"energy": ResourceStore.amount(&"energy"),
			"metal": ResourceStore.amount(&"metal"),
			"water": ResourceStore.amount(&"water"),
			"organics": ResourceStore.amount(&"organics")
		},
	 	"gametype":{
			"type": GameManager.game_type
		},
		"gametime": TimeManager.to_dict(),
		"time_var":{
			"t_day": current_time.day,
			"t_month": current_time.month,
			"t_year": current_time.year,
			"t_hour": current_time.hour,
			"t_minutes": current_time.minute
		},
		"constructions": ConstructionSystem.to_array(),
		"ship":{
			"nozzle_metal" : GameManager.nozzle_metal,
			"reactor_metal" : GameManager.reactor_metal,
			"fuel_h2" : GameManager.fuel_h2
		},
		"studies_misc":{
			"metal_bonus" : GameManager.bonus_metal_increase,
			"electronic_bonus" : GameManager.bonus_electronic_increase,
			"organics_bonus" : GameManager.bonus_organic_increase
		},
		"botanics_studies" :{
			"actual_level" : botanics_studies.actual_level,
			"actual_experience" : botanics_studies.actual_experience,
			"level_experience_to_upgrade" : botanics_studies.level_experience_upgrade,
			"current_time_focus" : botanics_studies.current_time_focus,
			"current_bonus" : botanics_studies.current_bonus
		},
		"electronics_studies" :{
			"actual_level" : electronics_studies.actual_level,
			"actual_experience" : electronics_studies.actual_experience,
			"level_experience_to_upgrade" : electronics_studies.level_experience_upgrade,
			"current_time_focus" : electronics_studies.current_time_focus,
			"current_bonus" : electronics_studies.current_bonus
		},
		"mechanics_studies" : {
			"actual_level" : mechanics_studies.actual_level,
			"actual_experience" : mechanics_studies.actual_experience,
			"level_experience_to_upgrade" : mechanics_studies.level_experience_upgrade,
			"current_time_focus" : mechanics_studies.current_time_focus,
			"current_bonus" : mechanics_studies.current_bonus
		} 
		}
		
		

	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var jsonFile = FileAccess.open(slots[index], FileAccess.WRITE)
	if jsonFile == null:
		push_error("Não foi possível salvar em %s: %s" % [slots[index], error_string(FileAccess.get_open_error())])
		return
	jsonFile.store_line(JSON.stringify(data))
	jsonFile.close()

## Lê o slot; retorna null se o arquivo não existir ou estiver corrompido.
func read_slot(index) -> Variant:
	if not FileAccess.file_exists(slots[index]):
		return null
	var jsonFile = FileAccess.open(slots[index], FileAccess.READ)
	if jsonFile == null:
		push_warning("Não foi possível abrir %s" % slots[index])
		return null
	var data = JSON.parse_string(jsonFile.get_as_text())
	jsonFile.close()
	if not data is Dictionary:
		push_warning("Save inválido em %s" % slots[index])
		return null
	return data

func _load(index):
	var data = read_slot(index)
	if data == null:
		push_warning("Slot %d vazio ou inválido; nada carregado." % (index + 1))
		return
	decrypt_data(data)
	ConstructionSystem.load_array(data.get("constructions", []), main_level)
	

func decrypt_data(data):
	load_player_stats(data)
	load_level_resources(data)
	load_level_misc(data)
	load_level_time(data)
	load_ship_repairs(data)
	load_studies_stats(data)

func load_player_stats(data):
	player.position = Vector2(data.player.position.x, data.player.position.y)
	player.vitals.set_value(&"hydration", float(data.player.thirsty))
	player.vitals.set_value(&"satiety", float(data.player.hungry))
	player.vitals.set_value(&"rest", float(data.player.sleepy))
	player.vitals.set_value(&"sanity", float(data.player.crazyness))
	player.vitals.set_value(&"oxygen_tank", float(data.player.oxygen_tank))
	GameManager.is_player_outside = bool(data.player.outside)
	player.speed = float(data.player.speed)
	
func load_ship_repairs(data):
	var ship : Dictionary = data.get("ship", {})
	GameManager.nozzle_metal = float(ship.get("nozzle_metal", 0.0))
	GameManager.reactor_metal = float(ship.get("reactor_metal", 0.0))
	GameManager.fuel_h2 = float(ship.get("fuel_h2", 0.0))

func load_level_resources(data):
	ResourceStore.set_amount(&"oxygen", float(data.resources.oxygen))
	ResourceStore.set_amount(&"hydrogen", float(data.resources.hidrogen))
	ResourceStore.set_amount(&"energy", float(data.resources.energy))
	ResourceStore.set_amount(&"metal", float(data.resources.metal))
	ResourceStore.set_amount(&"water", float(data.resources.water))
	ResourceStore.set_amount(&"organics", float(data.resources.organics))

func load_level_misc(data):
	GameManager.game_type = str(data.gametype.type)
	GameManager.bonus_metal_increase = float(data.studies_misc.metal_bonus)
	GameManager.bonus_electronic_increase = float(data.studies_misc.electronic_bonus)
	GameManager.bonus_organic_increase = float(data.studies_misc.organics_bonus)

func load_level_time(data):
	TimeManager.from_dict(data.gametime)

func load_studies_stats(data):
	_load_study(botanics_studies, data.get("botanics_studies", {}))
	_load_study(electronics_studies, data.get("electronics_studies", {}))
	_load_study(mechanics_studies, data.get("mechanics_studies", {}))

func _load_study(study : StudiesUI, study_data : Dictionary):
	study.actual_level = int(study_data.get("actual_level", 0))
	study.actual_experience = float(study_data.get("actual_experience", 0.0))
	study.level_experience_upgrade = float(study_data.get("level_experience_to_upgrade", StudiesUI.XP_PER_LEVEL[0]))
	study.current_time_focus = float(study_data.get("current_time_focus", 0.0))
	study.current_bonus = float(study_data.get("current_bonus", 0.0))

func _showSlot(index):
	var data = read_slot(index)
	if data == null:
		_clear_labels()
		return
	
	DateLabel.text = str("%d-%02d-%02d" % [data.time_var.t_year, data.time_var.t_month, data.time_var.t_day])
	HourLabel.text = str("%02d:%02d" % [data.time_var.t_hour, data.time_var.t_minutes])
	o2Label.text = str(data.resources.oxygen)
	H2Label.text = str(data.resources.hidrogen)
	EnergyLabel.text = str(data.resources.energy)
	MetalLabel.text = str(data.resources.metal)
	OrganicsLabel.text = str(data.resources.organics)
	GameTypeLabel.text = str(data.gametype.type)
	WaterLabel.text = str(data.resources.water)
	GameDateTimeLabel.text = str("%02d-%02d" % [data.time_var.t_month, data.time_var.t_day])
	GameHourTimeLabel.text = str("%02d:%02d" % [data.time_var.t_hour, data.time_var.t_minutes])
	
func _clear_labels():
	for label in [DateLabel,HourLabel, o2Label, H2Label, EnergyLabel, MetalLabel, OrganicsLabel, WaterLabel, GameDateTimeLabel, GameHourTimeLabel]:
		label.text = "0"
	GameTypeLabel.text = "Não Criado"	
	
