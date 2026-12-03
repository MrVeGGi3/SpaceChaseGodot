extends Node

##Check if player is outside to adjust Oxigen loss
@onready var is_player_outside : bool = false
@onready var is_player_touching_interaction_area = false
##Check the Game's Difficulty
@onready var game_type

@onready var can_activate_sint_ui : bool = false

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

## Deposita metal ou H2 nos consertos da nave. Retorna quanto foi depositado.
func deposit(kind : StringName) -> float:
	var amount := 0.0
	match kind:
		&"nozzle":
			amount = minf(ResourceStore.amount(&"metal"), NOZZLE_METAL_GOAL - nozzle_metal)
			nozzle_metal += amount
			ResourceStore.add(&"metal", -amount)
		&"reactor":
			amount = minf(ResourceStore.amount(&"metal"), REACTOR_METAL_GOAL - reactor_metal)
			reactor_metal += amount
			ResourceStore.add(&"metal", -amount)
		&"fuel":
			amount = minf(ResourceStore.amount(&"hydrogen"), FUEL_H2_GOAL - fuel_h2)
			fuel_h2 += amount
			ResourceStore.add(&"hydrogen", -amount)
	return amount

func get_win_game_status() -> bool:
	return nozzle_metal >= NOZZLE_METAL_GOAL \
		and reactor_metal >= REACTOR_METAL_GOAL \
		and fuel_h2 >= FUEL_H2_GOAL \
		and ConstructionSystem.ready_count(&"repair_robot") >= REPAIR_ROBOTS_GOAL

func victory_to_dict() -> Dictionary:
	return {"nozzle_metal": nozzle_metal, "reactor_metal": reactor_metal, "fuel_h2": fuel_h2}

func victory_from_dict(data : Dictionary) -> void:
	nozzle_metal = float(data.get("nozzle_metal", 0.0))
	reactor_metal = float(data.get("reactor_metal", 0.0))
	fuel_h2 = float(data.get("fuel_h2", 0.0))

func reset_ship_repairs() -> void:
	nozzle_metal = 0.0
	reactor_metal = 0.0
	fuel_h2 = 0.0
