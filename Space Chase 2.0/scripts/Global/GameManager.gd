extends Node

# Recursos nunca ficam negativos (setters com maxf).
@export_category("Control Variables")
@export var oxigen : float = 0.0: #Liters
	set(value):
		oxigen = maxf(value, 0.0)
@export var hidrogen : float = 0.0: #Liters
	set(value):
		hidrogen = maxf(value, 0.0)
@export var energy : float = 0.0: #A/h
	set(value):
		energy = maxf(value, 0.0)
@export var metal : float = 0.0: #Kg
	set(value):
		metal = maxf(value, 0.0)
@export var water : float = 0.0: #Liters
	set(value):
		water = maxf(value, 0.0)
@export var organics : float = 0.0: #Kg
	set(value):
		organics = maxf(value, 0.0)

##Check if player is outside to adjust Oxigen loss
@onready var is_player_outside : bool = false
@onready var is_player_touching_interaction_area = false
##Check the Game's Difficulty
@onready var game_type

@onready var can_activate_sint_ui : bool = false

@export_category("Game Time Adjustment")
const DAYS_PER_MONTH := 30
@export var day : int = 1
@export var month : int = 1
@export var hour : int = 6
@export var minutes : float = 0

# Contagens recalculadas a partir das construções posicionadas no mapa.
@export_category("Number of Constructions")
@onready var fix_robots : int = 0 ## Robôs de conserto prontos e funcionando
@onready var placed_fix_robots : int = 0 ## Robôs de conserto posicionados (prontos ou em obra)
@onready var hidroponics : int = 0
@onready var miner_robots : int = 0
@onready var solar_panel : int = 0

@export_category("Max Number Allowed of Constructions")
@export var max_fix_robots : int = 10
@export var max_miner_robots : int = 5
@export var max_hidroponics : int = 5
@export var max_solar_panel : int = 5

@export_category("Booleans of Equipment Status")
var has_sint = false
var has_water_cond = false


var boost_construction : float = 1.0
var minute_per_second : float = 1.0

@export_category("Studies Variables")
var bonus_metal_increase : float
var bonus_organic_increase : float
var bonus_electronic_increase : float


@export_category("Control")
var slot_index : int
var is_new_game : bool
var is_paused : bool = false
var is_game_over : bool = false

# Condições de vitória (GDD): consertar bico e reator, abastecer com H2
# e ter 10 robôs de conserto prontos. Metal e H2 são depositados na cabine.
@export_category("Win Game Conditions")
const NOZZLE_METAL_GOAL := 100.0
const REACTOR_METAL_GOAL := 3500.0
const FUEL_H2_GOAL := 5000.0
const REPAIR_ROBOTS_GOAL := 10
var nozzle_metal : float = 0.0
var reactor_metal : float = 0.0
var fuel_h2 : float = 0.0

func get_player_outside():
	return is_player_outside

func _process(_delta: float) -> void:
	_refresh_construction_counts()
	update_boost_construction()

func update_boost_construction():
	boost_construction = 1.0 + fix_robots * 5

## Avança o relógio corretamente mesmo quando muitos minutos são somados de
## uma vez (ex.: ao dormir).
func normalize_time() -> void:
	while minutes >= 60.0:
		minutes -= 60.0
		hour += 1
	while hour >= 24:
		hour -= 24
		day += 1
	while day > DAYS_PER_MONTH:
		day -= DAYS_PER_MONTH
		month += 1

func get_days_survived() -> int:
	return (month - 1) * DAYS_PER_MONTH + day

func _refresh_construction_counts() -> void:
	var ready_robots := 0
	var robots := _placed_in_group("FixRobot")
	for robot in robots:
		if robot.is_constructed and not robot.is_broken:
			ready_robots += 1
	fix_robots = ready_robots
	placed_fix_robots = robots.size()
	hidroponics = _placed_in_group("Hidroponics").size()
	miner_robots = _placed_in_group("MinerRobot").size()
	solar_panel = _placed_in_group("SolarPanel").size()
	has_sint = not _placed_in_group("Syntetizor").is_empty()
	has_water_cond = not _placed_in_group("WaterCondenser").is_empty()

## Construções já posicionadas no mapa (ignora a que está seguindo o mouse
## e as que estão sendo apagadas).
func _placed_in_group(group : StringName) -> Array:
	return get_tree().get_nodes_in_group(group).filter(
		func(node): return node.is_instancied and not node.is_queued_for_deletion())

## Deposita metal ou H2 nos consertos da nave. Retorna quanto foi depositado.
func deposit(kind : StringName) -> float:
	var amount := 0.0
	match kind:
		&"nozzle":
			amount = minf(metal, NOZZLE_METAL_GOAL - nozzle_metal)
			nozzle_metal += amount
			metal -= amount
		&"reactor":
			amount = minf(metal, REACTOR_METAL_GOAL - reactor_metal)
			reactor_metal += amount
			metal -= amount
		&"fuel":
			amount = minf(hidrogen, FUEL_H2_GOAL - fuel_h2)
			fuel_h2 += amount
			hidrogen -= amount
	return amount

func get_win_game_status() -> bool:
	return nozzle_metal >= NOZZLE_METAL_GOAL \
		and reactor_metal >= REACTOR_METAL_GOAL \
		and fuel_h2 >= FUEL_H2_GOAL \
		and fix_robots >= REPAIR_ROBOTS_GOAL

func reset_ship_repairs() -> void:
	nozzle_metal = 0.0
	reactor_metal = 0.0
	fuel_h2 = 0.0
