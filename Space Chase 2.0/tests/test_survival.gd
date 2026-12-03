extends TestCase
## SurvivalSystem + Vitals: perdas, oxigênio, morte e sono.

var level : Node
var survival : SurvivalSystem
var vitals : Vitals
var config : VitalsConfig
var gm : Node
var clock : Node
var reasons := []

func before_each() -> void:
	gm = tree.root.get_node("GameManager")
	clock = tree.root.get_node("TimeManager")
	level = await load_level(true)
	clock.paused = true
	survival = level.survival_system
	vitals = survival.vitals
	config = survival.config
	survival.game_over.connect(func(r): reasons.append(r))
	for id in Vitals.IDS:
		vitals.set_value(id, Vitals.MAX)
		vitals.depleted_minutes[id] = 0.0

func after_each() -> void:
	gm.is_game_over = false
	await free_level(level)

func test_losses_per_minute() -> void:
	gm.is_player_outside = true
	survival.simulate(10.0)
	for id in config.loss_per_minute:
		assert_almost(vitals.value(id), 100.0 - config.loss_per_minute[id] * 10.0, String(id))
	assert_almost(vitals.value(&"oxygen_tank"), 100.0 - config.oxygen_tank_loss_outside * 10.0, "tanque fora")

func test_oxygen_inside_refills_from_stock() -> void:
	gm.is_player_outside = false
	ResourceStore.set_amount(&"oxygen", 1000)
	vitals.set_value(&"oxygen_tank", 50)
	survival.simulate(2.0)
	assert_almost(vitals.value(&"oxygen_tank"), 60.0, "recarga 5/min")
	assert_almost(ResourceStore.amount(&"oxygen"), 1000.0 - (5.0 + 0.1) * 2.0, "gasta recarga + consumo")
	vitals.set_value(&"oxygen_tank", 100)
	survival.simulate(10.0)
	assert_almost(ResourceStore.amount(&"oxygen"), 1000.0 - 10.2 - 1.0, "tanque cheio: só consumo")

func test_empty_ship_oxygen_drains_the_tank() -> void:
	gm.is_player_outside = false
	ResourceStore.set_amount(&"oxygen", 0)
	vitals.set_value(&"oxygen_tank", 50)
	survival.simulate(10.0)
	assert_almost(vitals.value(&"oxygen_tank"), 50.0 - config.oxygen_tank_loss_outside * 10.0, "sem O₂ na nave, o tanque cai")
	assert_eq(ResourceStore.amount(&"oxygen"), 0.0)
	ResourceStore.set_amount(&"oxygen", 3.0)
	vitals.set_value(&"oxygen_tank", 50)
	survival.simulate(1.0)
	assert_almost(vitals.value(&"oxygen_tank"), 50.0 + 2.9, "recarga limitada ao estoque")
	assert_almost(ResourceStore.amount(&"oxygen"), 0.0)

func test_oxygen_death_after_limit() -> void:
	gm.is_player_outside = true
	vitals.set_value(&"oxygen_tank", 0)
	survival.simulate(9.0)
	assert_eq(reasons, [], "ainda vivo aos 9 min")
	survival.simulate(1.0)
	assert_eq(reasons, [&"oxygen"])
	assert_true(gm.is_game_over, "nível tratou o Game Over")
	assert_true(level.end_screen.visible)

func test_depletion_counter_resets() -> void:
	vitals.set_value(&"hydration", 0)
	survival.simulate(100.0)
	assert_almost(vitals.depleted_minutes[&"hydration"], 100.0)
	vitals.set_value(&"hydration", 50)
	survival.simulate(1.0)
	assert_eq(vitals.depleted_minutes[&"hydration"], 0.0)

func test_sleep_advances_time_and_restores_rest() -> void:
	gm.is_player_outside = false
	ResourceStore.set_amount(&"oxygen", 5000)
	vitals.set_value(&"rest", 50)
	vitals.set_value(&"sanity", 50)
	vitals.set_value(&"satiety", 100)
	vitals.set_value(&"hydration", 100)
	var minutes := survival.sleep()
	var expected := 50.0 * config.sleep_minutes_per_point
	assert_eq(minutes, expected)
	assert_eq(vitals.value(&"rest"), 100.0)
	assert_almost(vitals.value(&"satiety"), 100.0 - config.loss_per_minute[&"satiety"] * expected, "fome cai durante o sono")
	assert_almost(vitals.value(&"hydration"), 100.0 - config.loss_per_minute[&"hydration"] * expected, "sede cai durante o sono")
	assert_almost(vitals.value(&"sanity"), 50.0 + 0.01 * expected, "sono recupera sanidade")
	assert_eq(reasons, [])

func test_sleep_with_zero_rest_does_not_kill() -> void:
	gm.is_player_outside = false
	ResourceStore.set_amount(&"oxygen", 5000)
	vitals.set_value(&"rest", 0)
	survival.sleep() # 1600 min > limite de 480 min com descanso zerado
	assert_eq(reasons, [], "não morre de sono dormindo")
	assert_eq(vitals.value(&"rest"), 100.0)

func test_night_uses_ship_energy() -> void:
	ResourceStore.set_amount(&"energy", 10.0)
	clock.set_time(1, 1, 12, 0.0)
	survival.simulate(60.0)
	assert_eq(ResourceStore.amount(&"energy"), 10.0, "de dia a nave não gasta")
	clock.set_time(1, 1, 22, 0.0)
	survival.simulate(60.0)
	assert_almost(ResourceStore.amount(&"energy"), 10.0 - config.night_energy_use * 60.0, "à noite gasta")
	assert_false(survival.is_without_power)

func test_night_without_power_doubles_sanity_loss() -> void:
	ResourceStore.set_amount(&"energy", 0.0)
	clock.set_time(1, 1, 2, 0.0)
	vitals.set_value(&"sanity", 50)
	survival.simulate(10.0)
	assert_true(survival.is_without_power, "noite sem energia")
	assert_almost(vitals.value(&"sanity"), 50.0 - config.loss_per_minute[&"sanity"] * 2.0 * 10.0, "sanidade cai 2×")
	clock.set_time(1, 1, 7, 0.0)
	survival.simulate(1.0)
	assert_false(survival.is_without_power, "amanheceu")

func test_sleep_uses_energy() -> void:
	gm.is_player_outside = false
	ResourceStore.set_amount(&"oxygen", 5000)
	ResourceStore.set_amount(&"energy", 100.0)
	clock.set_time(1, 1, 8, 0.0)
	vitals.set_value(&"rest", 90)
	var minutes := survival.sleep() # de dia
	assert_almost(ResourceStore.amount(&"energy"), 100.0 - minutes * config.sleep_energy_use, "equipamento gasta")
	assert_eq(vitals.value(&"rest"), 100.0)

func test_sleep_without_energy_rests_only_to_half() -> void:
	gm.is_player_outside = false
	ResourceStore.set_amount(&"oxygen", 5000)
	ResourceStore.set_amount(&"energy", 0.0)
	clock.set_time(1, 1, 8, 0.0)
	vitals.set_value(&"rest", 20)
	var minutes := survival.sleep()
	assert_eq(minutes, 30.0 * config.sleep_minutes_per_point, "dorme só até 50")
	assert_eq(vitals.value(&"rest"), 50.0)
	vitals.set_value(&"rest", 60)
	assert_eq(survival.sleep(), 0.0, "acima de 50, sem energia não adianta")

func test_ship_actions() -> void:
	ResourceStore.set_all({&"water": 10, &"organics": 10})
	vitals.set_value(&"hydration", 30)
	vitals.set_value(&"satiety", 30)
	assert_true(survival.drink())
	assert_true(survival.eat())
	assert_eq([vitals.value(&"hydration"), vitals.value(&"satiety")], [80.0, 80.0])
	assert_eq([ResourceStore.amount(&"water"), ResourceStore.amount(&"organics")], [9.0, 9.5])
	vitals.set_value(&"sanity", 100)
	assert_false(survival.play_music(), "cheio não ganha")

func test_vitals_dict_roundtrip() -> void:
	vitals.set_value(&"rest", 12.5)
	vitals.depleted_minutes[&"rest"] = 7.0
	var data : Dictionary = JSON.parse_string(JSON.stringify(vitals.to_dict()))
	var other := Vitals.new()
	other.from_dict(data)
	assert_eq(other.value(&"rest"), 12.5)
	assert_eq(other.depleted_minutes[&"rest"], 7.0)
