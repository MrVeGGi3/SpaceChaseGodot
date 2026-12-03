class_name SurvivalSystem
extends Node
## Simula os status do jogador por minuto de jogo (TimeManager.tick):
## perdas, oxigênio dentro/fora da nave, energia da nave à noite e no sono
## e contagem de tempo em zero até o Game Over.

signal game_over(reason : StringName)
## A nave ficou sem energia à noite (ou voltou a ter).
signal power_changed(without_power : bool)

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
## Noite sem energia na nave (frio e escuro): a sanidade cai mais rápido.
var is_without_power := false

func _ready() -> void:
	TimeManager.tick.connect(simulate)

func simulate(minutes : float) -> void:
	if vitals == null or is_dead or GameManager.is_game_over:
		return
	var profile := GameManager.difficulty_profile()
	_simulate_night_power(minutes)
	for id in config.loss_per_minute:
		var loss : float = config.loss_per_minute[id] * profile.vitals_loss * minutes
		if id == &"sanity" and is_without_power and not is_sleeping:
			loss *= config.no_power_sanity_multiplier
		if is_sleeping and id == &"rest":
			continue
		if is_sleeping and id == &"sanity":
			# Dormir recupera sanidade na mesma taxa em que ela cairia acordado.
			vitals.add(id, loss)
			continue
		vitals.add(id, -loss)
	_simulate_oxygen(minutes)
	_track_depletion(minutes)

## À noite a nave gasta energia; se não houver, fica sem energia até amanhecer.
func _simulate_night_power(minutes : float) -> void:
	var without := false
	if config.is_night(TimeManager.hour):
		var use := config.night_energy_use * GameManager.difficulty_profile().resource_use * minutes
		without = not ResourceStore.try_spend({&"energy": use})
		if without:
			ResourceStore.set_amount(&"energy", 0.0)
	if without != is_without_power:
		is_without_power = without
		power_changed.emit(is_without_power)

func _simulate_oxygen(minutes : float) -> void:
	if GameManager.is_player_outside:
		vitals.add(&"oxygen_tank", -config.oxygen_tank_loss_outside \
				* GameManager.difficulty_profile().oxygen_tank_loss * minutes)
		return
	var used := config.ship_oxygen_use * GameManager.difficulty_profile().resource_use * minutes
	var stock := ResourceStore.amount(&"oxygen")
	if stock < used:
		# Nave sem O₂: respira do tanque como lá fora até o estoque voltar.
		ResourceStore.set_amount(&"oxygen", 0.0)
		vitals.add(&"oxygen_tank", -config.oxygen_tank_loss_outside \
				* GameManager.difficulty_profile().oxygen_tank_loss * minutes)
		return
	if not vitals.is_full(&"oxygen_tank"):
		# A recarga só usa o que o estoque tem.
		var refill := minf(config.oxygen_tank_gain_inside * minutes, stock - used)
		vitals.add(&"oxygen_tank", refill)
		used += refill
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

## Minutos de sono para o descanso chegar a `target`.
func sleep_minutes(target : float = Vitals.MAX) -> float:
	return maxf(target - vitals.value(&"rest"), 0.0) * config.sleep_minutes_per_point

## Energia que o sono completo gasta.
func sleep_energy_cost() -> float:
	return sleep_minutes() * config.sleep_energy_use * GameManager.difficulty_profile().resource_use

## Dorme: o equipamento gasta energia, o tempo passa (construções e produção avançam
## juntas) e o descanso volta a 100. Sem energia para o sono todo, gasta o que houver
## e o descanso só chega a `no_power_rest_cap`.
func sleep() -> float:
	var target := Vitals.MAX
	var cost := sleep_energy_cost()
	if not ResourceStore.try_spend({&"energy": cost}):
		ResourceStore.set_amount(&"energy", 0.0)
		target = minf(config.no_power_rest_cap, Vitals.MAX)
	var minutes := sleep_minutes(target)
	is_sleeping = true
	TimeManager.advance(minutes)
	is_sleeping = false
	if not is_dead:
		vitals.set_value(&"rest", maxf(vitals.value(&"rest"), target))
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
