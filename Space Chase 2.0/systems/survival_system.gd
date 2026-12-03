class_name SurvivalSystem
extends Node
## Simula os status do jogador por minuto de jogo (TimeManager.tick):
## perdas, oxigênio dentro/fora da nave e contagem de tempo em zero até o Game Over.

signal game_over(reason : StringName)

## Ordem de checagem da morte e motivo mostrado na tela de fim.
const DEATH_REASONS : Dictionary[StringName, StringName] = {
	&"satiety": &"hunger",
	&"hydration": &"thirst",
	&"rest": &"sleep",
	&"oxygen_tank": &"oxygen",
	&"sanity": &"sanity",
}

@export var config : VitalsConfig = preload("res://data/balance/vitals.tres")

var vitals : Vitals
var is_sleeping := false
var is_dead := false

func _ready() -> void:
	TimeManager.tick.connect(simulate)

func simulate(minutes : float) -> void:
	if vitals == null or is_dead or GameManager.is_game_over:
		return
	var profile := GameManager.difficulty_profile()
	for id in config.loss_per_minute:
		var loss : float = config.loss_per_minute[id] * profile.vitals_loss * minutes
		if is_sleeping and id == &"rest":
			continue
		if is_sleeping and id == &"sanity":
			# Dormir recupera sanidade na mesma taxa em que ela cairia acordado.
			vitals.add(id, loss)
			continue
		vitals.add(id, -loss)
	_simulate_oxygen(minutes)
	_track_depletion(minutes)

func _simulate_oxygen(minutes : float) -> void:
	if GameManager.is_player_outside:
		vitals.add(&"oxygen_tank", -config.oxygen_tank_loss_outside \
				* GameManager.difficulty_profile().oxygen_tank_loss * minutes)
		return
	var used := config.ship_oxygen_use * GameManager.difficulty_profile().resource_use * minutes
	if not vitals.is_full(&"oxygen_tank"):
		vitals.add(&"oxygen_tank", config.oxygen_tank_gain_inside * minutes)
		used += config.oxygen_tank_gain_inside * minutes
	ResourceStore.add(&"oxygen", -used)

func _track_depletion(minutes : float) -> void:
	for id in DEATH_REASONS:
		if is_sleeping and id == &"rest":
			continue
		if not vitals.is_depleted(id):
			vitals.depleted_minutes[id] = 0.0
			continue
		vitals.depleted_minutes[id] += minutes
		if vitals.depleted_minutes[id] >= death_minutes(id):
			is_dead = true
			game_over.emit(DEATH_REASONS[id])
			return

## Minutos com o status em zero até morrer, já com a dificuldade.
func death_minutes(id : StringName) -> float:
	return config.death_minutes.get(id, INF) * GameManager.difficulty_profile().death_minutes

## Minutos de sono para recuperar todo o descanso.
func sleep_minutes() -> float:
	return (Vitals.MAX - vitals.value(&"rest")) * config.sleep_minutes_per_point

## Dorme: o tempo passa (construções e produção avançam juntas) e o descanso volta a 100.
func sleep() -> float:
	var minutes := sleep_minutes()
	is_sleeping = true
	TimeManager.advance(minutes)
	is_sleeping = false
	if not is_dead:
		vitals.set_value(&"rest", Vitals.MAX)
	return minutes

## Ações na nave. Retornam falso se o status já está cheio.
func eat() -> bool:
	return _consume(&"satiety", config.eat_gain, config.eat_cost)

func drink() -> bool:
	return _consume(&"hydration", config.drink_gain, config.drink_cost)

func play_music() -> bool:
	return _consume(&"sanity", config.music_gain, {})

func _consume(id : StringName, gain : float, cost : Dictionary) -> bool:
	if vitals.is_full(id):
		return false
	vitals.add(id, gain)
	for resource_id in cost:
		ResourceStore.add(resource_id, -cost[resource_id] * GameManager.difficulty_profile().resource_use)
	return true
