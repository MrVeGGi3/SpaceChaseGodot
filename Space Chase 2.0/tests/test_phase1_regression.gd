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

func _add(id : StringName, built := false) -> Construction:
	return add_construction(level, id, Construction.State.ACTIVE if built else Construction.State.PENDING)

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
	level.inside_space_shuttle.sleep() # (100 - 50) × 5 = 250 min
	assert_eq([clock.day, clock.month, clock.hour, int(clock.minute)], [1, 2, 3, 10], "30/01 23:00 + 250 min (vira o mês)")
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
	var saves = tree.root.get_node("SaveSystem")
	var real_path : String = saves.endings_path
	saves.endings_path = "user://test_endings.cfg"
	for i in 10:
		_add(&"repair_robot", true)
	ResourceStore.set_all({&"metal": 4000, &"hydrogen": 5000})
	for k in [&"nozzle", &"reactor", &"fuel"]:
		gm.deposit(k)
	await wait_frames(2)
	assert_true(gm.get_win_game_status(), "condições cumpridas")
	level.cockpit._on_take_off_button_pressed()
	assert_true(level.cockpit.is_launching, "sequência de decolagem")
	level.cockpit.finish_launch()
	assert_true(level.end_screen.visible, "tela de vitória")
	assert_eq(level.end_screen.title_label.text, tr("ENDING_NORMAL_TITLE"), "epílogo do final normal")
	DirAccess.remove_absolute(saves.endings_path)
	saves.endings_path = real_path

func test_construction_counts_and_collect() -> void:
	_add(&"repair_robot", true)
	_add(&"repair_robot", true)
	_add(&"repair_robot", false)
	var miner := _add(&"miner_robot")
	assert_eq([ConstructionSystem.count(&"repair_robot"), ConstructionSystem.ready_count(&"repair_robot")], [3, 2], "robôs posicionados/prontos")
	assert_eq(ConstructionSystem.count(&"miner_robot"), 1)
	miner.stored = 7.0
	var before : float = ResourceStore.amount(&"metal")
	miner.collect()
	assert_almost(ResourceStore.amount(&"metal"), before + 7.0, "coleta de metal")

func test_electronics_bonus_only_robots() -> void:
	var miner := _add(&"miner_robot")
	var hydro := _add(&"hydroponics")
	gm.electronics_bonus = 288.0
	assert_eq(miner.get_build_time(), 1440.0 - 288.0, "robô")
	assert_eq(hydro.get_build_time(), 60.0, "hidropônica")
	gm.electronics_bonus = 0.0

func test_studies_max_level() -> void:
	var botany = level.botany_panel
	for i in 7:
		botany.level_up()
	assert_eq(botany.level, 5)
	assert_eq(botany.bonus, 15.0)
	botany.refresh_effects() # não pode travar no nível máximo

func test_save_load_roundtrip() -> void:
	for i in 3:
		_add(&"repair_robot")
	ResourceStore.set_amount(&"metal", 4000)
	gm.deposit(&"reactor")
	await wait_frames(1)
	SaveSystem.save(TEST_SLOT)
	SaveSystem.save(TEST_SLOT)
	var data := SaveSystem.read(TEST_SLOT)
	assert_false(data.is_empty(), "save gravado")
	assert_eq(data.constructions.size(), 3, "salvar 2x não duplica")
	gm.reset_ship_repairs()
	SaveSystem.load_slot(TEST_SLOT)
	await wait_frames(2)
	assert_eq(gm.reactor_metal, 3500.0, "consertos restaurados")
	assert_eq(ConstructionSystem.count(&"repair_robot"), 3, "robôs recriados")

func test_oxygen_game_over() -> void:
	level.player.vitals.set_value(&"oxygen_tank", 0)
	gm.is_player_outside = true
	level.player.vitals.depleted_minutes[&"oxygen_tank"] = 999
	tree.root.get_node("TimeManager").advance(1.0)
	assert_true(gm.is_game_over, "game over")
	assert_eq(level.end_screen.reason_label.text, tr("DEATH_OXYGEN"))
	gm.is_game_over = false
