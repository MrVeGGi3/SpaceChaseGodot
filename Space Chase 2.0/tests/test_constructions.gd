extends TestCase
## Construction + ConstructionSystem + BuildPlacer.

const S := Construction.State

var level : Node
var gm : Node
var clock : Node

func before_each() -> void:
	gm = tree.root.get_node("GameManager")
	clock = tree.root.get_node("TimeManager")
	level = await load_level(true)
	clock.paused = true
	gm.bonus_metal_increase = 0.0
	gm.bonus_organic_increase = 0.0
	gm.bonus_electronic_increase = 0.0

func after_each() -> void:
	await free_level(level)

func test_lifecycle() -> void:
	var c := add_construction(level, &"hydroponics")
	assert_eq(c.state, S.PENDING)
	clock.advance(30.0)
	assert_eq(c.build_progress, 0.0, "sem jogador trabalhando não avança")
	c.start_work()
	assert_eq(c.state, S.BUILDING)
	clock.advance(60.0)
	assert_eq(c.state, S.ACTIVE, "60 min de obra")
	clock.advance(c.data.maintenance_interval)
	assert_eq(c.state, S.BROKEN, "quebra após o intervalo de manutenção")
	c.start_work()
	assert_eq(c.state, S.REPAIRING)
	clock.advance(c.data.repair_minutes)
	assert_eq(c.state, S.ACTIVE, "consertada")

## B28: quebrada não produz.
func test_broken_does_not_produce() -> void:
	var c := add_construction(level, &"hydroponics", S.BROKEN)
	clock.advance(600.0)
	assert_eq(c.stored, 0.0)

func test_leaving_area_pauses_work() -> void:
	var c := add_construction(level, &"solar_panel")
	c.start_work()
	c._on_body_exited(level.player)
	assert_eq(c.state, S.PENDING)

func test_production_capped_with_study_bonus() -> void:
	var miner := add_construction(level, &"miner_robot", S.ACTIVE)
	miner.production_rate = 1.0
	clock.advance(100.0)
	assert_eq(miner.stored, 20.0, "teto do minerador")
	gm.bonus_metal_increase = 4.0
	clock.advance(100.0)
	assert_eq(miner.stored, 24.0, "teto + bônus de Metalurgia")
	assert_true(miner.collect_button.visible, "botão de coleta aparece")

func test_solar_panel_only_by_day() -> void:
	var panel := add_construction(level, &"solar_panel", S.ACTIVE)
	ResourceStore.set_amount(&"energy", 0)
	clock.set_time(1, 1, 20, 0.0)
	clock.advance(60.0)
	assert_eq(ResourceStore.amount(&"energy"), 0.0, "noite")
	clock.set_time(1, 1, 10, 0.0)
	clock.advance(60.0)
	assert_almost(ResourceStore.amount(&"energy"), 0.15 * 60.0, "dia")
	assert_eq(panel.stored, 0.0, "deposita direto")

func test_boost_from_repair_robots() -> void:
	for i in 2:
		add_construction(level, &"repair_robot", S.ACTIVE)
	add_construction(level, &"repair_robot", S.BROKEN)
	assert_eq(ConstructionSystem.boost(), 11.0, "1 + 2 prontos × 5")
	var c := add_construction(level, &"hydroponics", S.BUILDING)
	clock.advance(5.0)
	assert_eq(c.state, S.BUILDING, "5 min × 11 = 55 < 60")
	clock.advance(1.0)
	assert_eq(c.state, S.ACTIVE, "6 min × 11 ≥ 60")

func test_limits_and_cost() -> void:
	ResourceStore.set_amount(&"metal", 1000)
	assert_true(ConstructionSystem.can_build(&"water_condenser"))
	add_construction(level, &"water_condenser")
	assert_true(ConstructionSystem.is_at_limit(&"water_condenser"), "só 1 condensador")
	assert_false(ConstructionSystem.can_build(&"water_condenser"))
	ResourceStore.set_amount(&"metal", 50)
	assert_false(ConstructionSystem.can_build(&"miner_robot"), "custa 100 kg")

func test_place_spends_cost_and_registers() -> void:
	ResourceStore.set_amount(&"metal", 500)
	var placer : BuildPlacer = tree.get_first_node_in_group(&"build_placer")
	assert_true(placer.start(&"miner_robot"))
	assert_eq(ConstructionSystem.count(&"miner_robot"), 0, "seguindo o mouse não conta")
	placer.current.place()
	placer._finish()
	assert_eq(ConstructionSystem.count(&"miner_robot"), 1)
	assert_eq(ResourceStore.amount(&"metal"), 400.0)

func test_placer_cancel() -> void:
	var placer : BuildPlacer = tree.get_first_node_in_group(&"build_placer")
	placer.start(&"hydroponics")
	var c := placer.current
	placer.cancel()
	await wait_frames(1)
	assert_false(is_instance_valid(c), "apagada")
	assert_false(placer.is_placing())

func test_dict_roundtrip() -> void:
	var c := add_construction(level, &"miner_robot", S.BROKEN)
	c.position = Vector2(64, 96)
	c.stored = 3.5
	c.production_rate = 0.9
	c.repair_progress = 12.0
	var saved : Array = JSON.parse_string(JSON.stringify(ConstructionSystem.to_array()))
	ConstructionSystem.load_array(saved, level)
	await wait_frames(1)
	var loaded := ConstructionSystem.placed(&"miner_robot")
	assert_eq(loaded.size(), 1)
	assert_true(loaded[0] != c, "recriada")
	assert_eq([loaded[0].state, loaded[0].position, loaded[0].stored, loaded[0].production_rate], [S.BROKEN, Vector2(64, 96), 3.5, 0.9])

func test_registry_leaves_on_free() -> void:
	var c := add_construction(level, &"hydroponics")
	assert_eq(ConstructionSystem.count(&"hydroponics"), 1)
	c.queue_free()
	await wait_frames(1)
	assert_eq(ConstructionSystem.count(&"hydroponics"), 0)
