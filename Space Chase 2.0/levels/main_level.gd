extends Node2D

@onready var player = get_tree().get_first_node_in_group("player")

@export_category("Level Scenes")
@onready var save_load_panel: SaveLoadPanel = $SaveLoadPanel
@onready var space_shuttle: Node2D = $SpaceShuttle
@onready var inside_space_shuttle: Node2D = $InsideSpaceShuttle
@onready var cockpit: Node2D = $Cockpit
@onready var radar_conditions_list: Node2D = $RadarConditionsList
@onready var takeoff_panel: TakeoffPanel = $TakeoffPanel
@onready var constructions_panel: Control = $ConstructionsPanel
@onready var synthesizer_panel: SynthesizerPanel = $SynthesizerPanel
@onready var studies_panel: Control = $StudiesPanel
@onready var botany_panel: BotanyPanel = $BotanyPanel
@onready var metallurgy_panel: MetallurgyPanel = $MetallurgyPanel
@onready var electronics_panel: ElectronicsPanel = $ElectronicsPanel
@onready var status_hud: Control = $StatusHUD
@onready var end_screen: EndScreen = $EndScreen
@onready var survival_system: SurvivalSystem = $SurvivalSystem
@onready var event_director: EventDirector = $EventDirector
@onready var pause_menu: PauseMenu = $PauseMenu

@onready var slot_index = GameManager.slot_index

# Called when the node enters the scene tree for the first time.
const GAME_START : GameStartConfig = preload("res://data/balance/game_start.tres")

func _ready() -> void:
	add_to_group(SaveSystem.WORLD_GROUP)
	TimeManager.reset_flow()
	survival_system.vitals = player.vitals
	survival_system.game_over.connect(_on_game_over)
	status_hud.panel_opening.connect(takeoff_panel.hide)
	takeoff_panel.constructions_requested.connect(status_hud._on_construction_button_pressed)
	event_director.changed.connect(func(): status_hud.show_events(event_director.active_events()))
	GameManager.is_game_over = false
	GameManager.is_paused = false
	GameManager.is_player_outside = true
	GameManager.studying = false
	GameManager.synthesizer_requested = false
	if GameManager.is_new_game:
		TimeManager.set_time(GAME_START.month, GAME_START.day, GAME_START.hour, GAME_START.minute)
		var start_resources := GAME_START.resources.duplicate()
		for id in start_resources:
			start_resources[id] *= GameManager.difficulty_profile().start_resources
		ResourceStore.set_all(start_resources)
		GameManager.reset_ship_repairs()
		GameManager.reset_stats()
		GameManager.metallurgy_bonus = 0.0
		GameManager.botany_bonus = 0.0
		GameManager.electronics_bonus = 0.0
	else:
		SaveSystem.load_slot(slot_index)
	hide_ui_and_levels()
	if not GameManager.is_player_outside:
		space_shuttle.enter() # save feito dentro da nave
	status_hud.show() # pode estar oculto na cena, para editar o que fica atrás dele

func _on_game_over(reason : StringName):
	if GameManager.is_game_over:
		return
	GameManager.is_game_over = true
	player.stop_working_sound()
	hide_ui_and_levels()
	status_hud.hide()
	end_screen.show_game_over(reason, TimeManager.days_survived())

func hide_ui_and_levels():
	inside_space_shuttle.hide()
	save_load_panel.hide()
	cockpit.hide()
	radar_conditions_list.hide() # antes do painel, para não tocar o zoom de saída
	takeoff_panel.hide()
	constructions_panel.hide()
	studies_panel.hide()
	synthesizer_panel.hide()
	botany_panel.hide()
	metallurgy_panel.hide()
	electronics_panel.hide()
