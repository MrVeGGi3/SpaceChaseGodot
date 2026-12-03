extends TestCase
## Regressão da Fase 1: comportamentos que não podem quebrar durante o refactor.

const TEST_SLOT := 2

var level : Node
var gm : Node

func before_each() -> void:
	gm = tree.root.get_node("GameManager")
	gm.slot_index = TEST_SLOT
	level = await load_level(true)

func after_each() -> void:
	await free_level(level)
	DirAccess.remove_absolute("user://saves/slot_%d.json" % (TEST_SLOT + 1))

func _add_construction(scene : PackedScene, constructed := false) -> Node:
	var c = scene.instantiate()
	level.add_child(c)
	c.is_instancied = true
	c.is_constructed = constructed
	return c

func test_status_are_clamped() -> void:
	var vitals : Vitals = level.player.vitals
	vitals.add(&"satiety", 500)
	assert_eq(vitals.value(&"satiety"), 100.0, "fome")
	vitals.add(&"hydration", -500)
	assert_eq(vitals.value(&"hydration"), 0.0, "sede")
	assert_true(vitals.is_depleted(&"hydration"), "sede zerada marca limite")
	assert_false(vitals.is_depleted(&"sanity"), "sede zerada não liga loucura")
	vitals.set_value(&"hydration", 50)
	assert_false(vitals.is_depleted(&"hydration"), "limite volta a falso")

func test_resources_never_negative() -> void:
	ResourceStore.set_amount(&"water", -10)
	assert_eq(ResourceStore.amount(&"water"), 0.0)

func test_sleep_advances_clock() -> void:
	var clock = tree.root.get_node("TimeManager")
	clock.set_time(1, 30, 23, 0.0)
	gm.is_player_outside = false # só se dorme dentro da nave
	level.player.vitals.set_value(&"rest", 50.0)
	level.inside_space_shuttle.sleep() # (100 - 50) × 16 = 800 min
	assert_eq([clock.day, clock.month, clock.hour, int(clock.minute)], [1, 2, 12, 20], "30/01 23:00 + 800 min")
	assert_eq(level.player.vitals.value(&"rest"), 100.0, "descansado")

func test_victory_deposits() -> void:
	ResourceStore.set_all({&"metal": 5000, &"hydrogen": 6000})
	gm.deposit(&"nozzle"); gm.deposit(&"reactor"); gm.deposit(&"fuel")
	assert_eq([gm.nozzle_metal, gm.reactor_metal, gm.fuel_h2], [100.0, 3500.0, 5000.0], "metas")
	assert_eq([ResourceStore.amount(&"metal"), ResourceStore.amount(&"hydrogen")], [1400.0, 1000.0], "estoque descontado")
	gm.deposit(&"nozzle")
	assert_eq(ResourceStore.amount(&"metal"), 1400.0, "não passa da meta")
	assert_false(gm.get_win_game_status(), "sem robôs não vence")

func test_victory_screen() -> void:
	var icm = tree.root.get_node("InstantiateConstructionsManager")
	for i in 10:
		_add_construction(icm.CONSTRUCT_ROBOT, true)
	ResourceStore.set_all({&"metal": 4000, &"hydrogen": 5000})
	for k in [&"nozzle", &"reactor", &"fuel"]:
		gm.deposit(k)
	await wait_frames(2)
	assert_true(gm.get_win_game_status(), "condições cumpridas")
	level.cockpit._on_to_take_over_pressed()
	assert_true(level.end_screen.visible, "tela de vitória")
	assert_eq(level.end_screen.title_label.text, tr("VICTORY_TITLE"))

func test_construction_counts_and_collect() -> void:
	var icm = tree.root.get_node("InstantiateConstructionsManager")
	_add_construction(icm.CONSTRUCT_ROBOT, true)
	_add_construction(icm.CONSTRUCT_ROBOT, true)
	_add_construction(icm.CONSTRUCT_ROBOT, false)
	var miner = _add_construction(icm.MINER_ROBOT)
	await wait_frames(2)
	assert_eq([gm.placed_fix_robots, gm.fix_robots], [3, 2], "robôs posicionados/prontos")
	assert_eq(gm.miner_robots, 1)
	miner.iron_earnt = 7.0
	var before : float = ResourceStore.amount(&"metal")
	miner._on_catch_iron_button_pressed()
	assert_almost(ResourceStore.amount(&"metal"), before + 7.0, "coleta de metal")

func test_electronics_bonus_only_robots() -> void:
	var icm = tree.root.get_node("InstantiateConstructionsManager")
	var miner = _add_construction(icm.MINER_ROBOT)
	var hydro = _add_construction(icm.HIDROPONICS)
	gm.bonus_electronic_increase = 1440.0
	assert_eq(miner.get_build_time(), 7200.0 - 1440.0, "robô")
	assert_eq(hydro.get_build_time(), 60.0, "hidropônica")
	gm.bonus_electronic_increase = 0.0

func test_studies_max_level() -> void:
	var botany = level.botanics_interface
	for i in 7:
		botany._upgrade_level()
	assert_eq(botany.actual_level, 5)
	assert_eq(botany.current_bonus, 15.0)
	botany.show_upgrades_bars() # não pode travar no nível máximo

func test_save_load_roundtrip() -> void:
	var icm = tree.root.get_node("InstantiateConstructionsManager")
	for i in 3:
		_add_construction(icm.CONSTRUCT_ROBOT)
	ResourceStore.set_amount(&"metal", 4000)
	gm.deposit(&"reactor")
	await wait_frames(1)
	var sm = level.save_load_screen.save_manager_3
	sm._save(TEST_SLOT)
	sm._save(TEST_SLOT)
	var data = sm.read_slot(TEST_SLOT)
	assert_true(data != null, "save gravado")
	assert_eq(data.fix_robot_status.positions.size(), 3, "salvar 2x não duplica")
	gm.reset_ship_repairs()
	sm._load(TEST_SLOT)
	await wait_frames(2)
	assert_eq(gm.reactor_metal, 3500.0, "consertos restaurados")
	assert_eq(gm.placed_fix_robots, 3, "robôs recriados")

func test_oxygen_game_over() -> void:
	level.player.vitals.set_value(&"oxygen_tank", 0)
	gm.is_player_outside = true
	level.player.vitals.depleted_minutes[&"oxygen_tank"] = 999
	tree.root.get_node("TimeManager").advance(1.0)
	assert_true(gm.is_game_over, "game over")
	assert_eq(level.end_screen.reason_label.text, tr("DEATH_OXYGEN"))
	gm.is_game_over = false
