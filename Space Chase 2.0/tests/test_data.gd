extends TestCase
## Os .tres de data/ batem com a Tabela de Balanceamento (docs/05 - Balanceamento).

const CONSTRUCTIONS := {
	# id: [metal, build, maintenance, repair, max, is_robot]
	&"repair_robot": [100.0, 1440.0, 8000.0, 100.0, 10, true],
	&"miner_robot": [100.0, 1440.0, 20000.0, 500.0, 5, true],
	&"solar_panel": [22.0, 360.0, 10000.0, 100.0, 5, false],
	&"water_condenser": [20.0, 1440.0, 14000.0, 100.0, 1, false],
	&"hydroponics": [20.0, 60.0, 20000.0, 20.0, 5, false],
	&"synthesizer": [150.0, 2880.0, 20000.0, 500.0, 1, false],
}

func test_constructions() -> void:
	for id in CONSTRUCTIONS:
		var d : ConstructionData = load("res://data/constructions/%s.tres" % id)
		var e : Array = CONSTRUCTIONS[id]
		assert_eq(d.id, id, "id")
		assert_eq(d.cost.get(&"metal"), e[0], "%s custo" % id)
		assert_eq(d.build_minutes, e[1], "%s construção" % id)
		assert_eq(d.maintenance_interval, e[2], "%s manutenção" % id)
		assert_eq(d.repair_minutes, e[3], "%s conserto" % id)
		assert_eq(d.max_count, e[4], "%s máximo" % id)
		assert_eq(d.is_robot, e[5], "%s robô" % id)
		assert_true(d.scene != null, "%s cena" % id)

func test_production() -> void:
	var miner : ConstructionData = load("res://data/constructions/miner_robot.tres")
	assert_eq([miner.production.resource_id, miner.production.rate_min, miner.production.rate_max], [&"metal", 0.05, 0.15])
	assert_eq(miner.production.bonus_study, &"metallurgy")
	var solar : ConstructionData = load("res://data/constructions/solar_panel.tres")
	assert_true(solar.production.auto_deposit, "painel deposita direto")
	assert_true(solar.production.is_active_at(6) and not solar.production.is_active_at(18), "painel 06h–18h")
	var hydro : ConstructionData = load("res://data/constructions/hydroponics.tres")
	assert_eq([hydro.production.rate_min, hydro.production.min_collect, hydro.production.max_storage], [0.003, 2.0, 14.0])
	assert_eq(load("res://data/constructions/repair_robot.tres").production, null, "robô não produz")

func test_studies() -> void:
	var expected := {
		&"metallurgy": [Vector2i(2, 4), Vector2i(14, 18)],
		&"botany": [Vector2i(1, 2), Vector2i(15, 15)],
		&"electronics": [Vector2i(80, 80), Vector2i(288, 288)],
	}
	for id in expected:
		var s : StudyData = load("res://data/studies/%s.tres" % id)
		assert_eq(s.max_level(), 5, "%s nível máximo" % id)
		assert_eq(s.bonus_ranges[1], expected[id][0], "%s nível 1" % id)
		assert_eq(s.bonus_ranges[5], expected[id][1], "%s nível 5" % id)
		assert_eq(s.xp_for_level(0), 1440.0)
		assert_eq(s.xp_for_level(9), 2500.0, "xp após o fim da tabela")

func test_synthesis() -> void:
	var electrolysis : SynthesisRecipe = load("res://data/synthesis/electrolysis.tres")
	assert_eq(electrolysis.scaled_inputs(2.0), {&"water": 2.0, &"energy": 6.0})
	assert_eq(electrolysis.scaled_outputs(2.0), {&"hydrogen": 2.0, &"oxygen": 1.0})
	var combustion : SynthesisRecipe = load("res://data/synthesis/combustion.tres")
	assert_almost(combustion.scaled_outputs(2.0)[&"energy"], 4.0)
	# Sem energia de graça: eletrólise + combustão sempre perde energia.
	assert_true(combustion.outputs[&"energy"] < electrolysis.inputs[&"energy"], "loop H₂ não gera energia")
	var water : SynthesisRecipe = load("res://data/synthesis/water_synthesis.tres")
	assert_eq(water.scaled_outputs(2.0), {&"water": 2.0})

func test_balance() -> void:
	var v : VitalsConfig = load("res://data/balance/vitals.tres")
	assert_eq(v.loss_per_minute[&"hydration"], 0.4)
	assert_eq(v.death_minutes[&"oxygen_tank"], 10.0)
	assert_eq(v.eat_cost[&"organics"], 0.5)
	var g : GameStartConfig = load("res://data/balance/game_start.tres")
	assert_eq(g.resources[&"oxygen"], 5000.0)
	assert_eq([g.day, g.month, g.hour], [1, 1, 6])
	var w : VictoryConfig = load("res://data/balance/victory.tres")
	assert_eq([w.nozzle_metal, w.reactor_metal, w.fuel_hydrogen, w.repair_robots], [100.0, 3500.0, 5000.0, 10])
