extends Node2D

@onready var player = get_tree().get_first_node_in_group("player")

@export_category("Level Scenes")
@onready var save_load_screen: Node2D = $SaveLoadScreen
@onready var inside_space_shuttle: Node2D = $InsideSpaceShuttle
@onready var cockpit: Node2D = $Cockpit
@onready var radar_conditions_list: Node2D = $RadarConditionsList
@onready var constructions: Control = $Constructions
@onready var sintetyzer_interface: Sintetizor = $SintetyzerInterface
@onready var studies_ui: Control = $Studies
@onready var botanics_interface: BotanicsStudiesUI = $BotanicsInterface
@onready var mechanics_interface: MechanicsStudiesUI = $MechanicsInterface
@onready var electronic_interface: ElectronicStudiesUI = $ElectronicInterface
@onready var status_control: Control = $StatusControl
@onready var end_screen: EndScreen = $EndScreen
@onready var survival_system: SurvivalSystem = $SurvivalSystem


@export_category("Manutence Ratio Adjustment")
@export var manutence_ratio_chance : float
@export var storm_destruction_ratio : float
@export var wind_destruction_ratio : float
@export var ratio : float

@onready var slot_index = GameManager.slot_index

# Called when the node enters the scene tree for the first time.
const GAME_START : GameStartConfig = preload("res://data/balance/game_start.tres")

func _ready() -> void:
	TimeManager.reset_flow()
	survival_system.vitals = player.vitals
	survival_system.game_over.connect(GameOver)
	GameManager.is_game_over = false
	GameManager.is_paused = false
	GameManager.is_player_outside = true
	if save_load_screen.get_acess_type():
		TimeManager.set_time(GAME_START.month, GAME_START.day, GAME_START.hour, GAME_START.minute)
		ResourceStore.set_all(GAME_START.resources)
		GameManager.reset_ship_repairs()
		GameManager.bonus_metal_increase = 0.0
		GameManager.bonus_organic_increase = 0.0
		GameManager.bonus_electronic_increase = 0.0
	else:
		_get_save_manager_index()._load(slot_index)
	_hide_UI_and_levels()
	
func _get_save_manager_index():
	if slot_index == 0:
		return save_load_screen.save_manager_1
	elif slot_index == 1:
		return save_load_screen.save_manager_2
	elif slot_index == 2:
		return save_load_screen.save_manager_3
	else:
		print("Ocorreu um erro aqui")

func GameOver(reason : StringName):
	if GameManager.is_game_over:
		return
	GameManager.is_game_over = true
	player.stop_working_sound()
	_hide_UI_and_levels()
	status_control.hide()
	end_screen.show_game_over(reason, TimeManager.days_survived())

func _hide_UI_and_levels():
	inside_space_shuttle.hide()
	save_load_screen.hide()
	cockpit.hide()
	radar_conditions_list.hide()
	constructions.hide()
	studies_ui.hide()
	sintetyzer_interface.hide()
	botanics_interface.hide()
	mechanics_interface.hide()
	electronic_interface.hide()
