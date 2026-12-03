extends Node

## Fora da nave o O₂ vem do tanque do traje (SurvivalSystem).
var is_player_outside : bool = false
## Ids dos perfis em data/difficulty/, do mais fácil ao mais difícil.
const DIFFICULTIES : Array[StringName] = [&"relax", &"moderate", &"realistic", &"interstellar"]
const DEFAULT_DIFFICULTY := &"moderate"
## Dificuldade da partida (id de DIFFICULTIES). Saves antigos sem dificuldade contam como Moderado.
var difficulty : String = "moderate":
	set(value):
		difficulty = value if StringName(value) in DIFFICULTIES else String(DEFAULT_DIFFICULTY)
		_profile = null
var _profile : DifficultyProfile
## A construção do sintetizador pede para o painel abrir.
var synthesizer_requested : bool = false

@export_category("Studies Variables")
var metallurgy_bonus : float
var botany_bonus : float
var electronics_bonus : float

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

## Deposita metal ou H2 nos consertos da nave. Retorna quanto foi depositado.
## Bônus atual de um estudo (&"metallurgy", &"botany", &"electronics"); 0 para outros ids.
func study_bonus(study : StringName) -> float:
	match study:
		&"metallurgy":
			return metallurgy_bonus
		&"botany":
			return botany_bonus
		&"electronics":
			return electronics_bonus
	return 0.0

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

## Perfil da dificuldade atual (multiplicadores de balanceamento).
func difficulty_profile() -> DifficultyProfile:
	if _profile == null:
		_profile = load_difficulty(StringName(difficulty))
	return _profile

static func load_difficulty(id : StringName) -> DifficultyProfile:
	return load("res://data/difficulty/%s.tres" % id)
