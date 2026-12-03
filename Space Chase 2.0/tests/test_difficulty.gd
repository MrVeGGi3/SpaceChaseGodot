extends TestCase
## Perfis de dificuldade (GDD): carregam, ficam em ordem e mudam o balanceamento.

var gm : Node
var level : Node

func before_each() -> void:
	gm = tree.root.get_node("GameManager")

func after_each() -> void:
	gm.difficulty = "moderate"
	gm.is_game_over = false
	if level:
		await free_level(level)
		level = null

func test_profiles_exist_and_are_ordered() -> void:
	var previous : DifficultyProfile
	for id in gm.DIFFICULTIES:
		var p : DifficultyProfile = gm.load_difficulty(id)
		assert_true(p != null, "perfil %s existe" % id)
		assert_eq(p.id, id)
		assert_true(p.name_key != "" and p.description_key != "", "%s tem chaves de texto" % id)
		if previous:
			assert_true(p.vitals_loss > previous.vitals_loss, "%s perde status mais rápido" % id)
			assert_true(p.start_resources < previous.start_resources, "%s começa com menos" % id)
			assert_true(p.events_per_day > previous.events_per_day, "%s tem mais imprevistos" % id)
		previous = p

func test_moderate_is_the_base_balance() -> void:
	var p : DifficultyProfile = gm.load_difficulty(&"moderate")
	for f in ["vitals_loss", "oxygen_tank_loss", "death_minutes", "start_resources",
			"resource_use", "repair_minutes", "maintenance_interval"]:
		assert_eq(p.get(f), 1.0, "moderado: %s = 1" % f)

func test_relax_has_no_events_and_extra_endings_on_hard_modes() -> void:
	assert_eq(gm.load_difficulty(&"relax").events_per_day, 0.0)
	assert_eq(gm.load_difficulty(&"realistic").extra_ending, &"true_ending")
	assert_eq(gm.load_difficulty(&"interstellar").extra_ending, &"bonus_ending")

func test_unknown_or_empty_falls_back_to_moderate() -> void:
	gm.difficulty = ""
	assert_eq(gm.difficulty, "moderate", "save antigo sem dificuldade")
	gm.difficulty = "impossible"
	assert_eq(gm.difficulty, "moderate")
	gm.difficulty = "relax"
	assert_eq(gm.difficulty_profile().id, &"relax", "o perfil acompanha a troca")

func test_vitals_loss_scales_with_difficulty() -> void:
	gm.difficulty = "interstellar"
	level = await load_level(true)
	tree.root.get_node("TimeManager").paused = true
	var survival : SurvivalSystem = level.survival_system
	survival.vitals.set_value(&"satiety", 100)
	survival.simulate(10)
	var expected : float = 100 - survival.config.loss_per_minute[&"satiety"] * 2.5 * 10
	assert_almost(survival.vitals.value(&"satiety"), expected, "interestelar perde 2,5×")

func test_start_resources_scale_with_difficulty() -> void:
	gm.difficulty = "relax"
	level = await load_level(true)
	var base : float = load("res://data/balance/game_start.tres").resources[&"metal"]
	assert_almost(tree.root.get_node("ResourceStore").amount(&"metal"), base * 1.5, "relax começa com 1,5× de metal")

func test_repair_time_scales_with_difficulty() -> void:
	gm.difficulty = "relax"
	level = await load_level(true)
	var c = add_construction(level, &"solar_panel")
	assert_almost(c.repair_minutes(), c.data.repair_minutes * 0.5, "relax conserta na metade do tempo")
	assert_almost(c.maintenance_interval(), c.data.maintenance_interval * 1.5)

func test_difficulty_is_saved_and_loaded() -> void:
	gm.difficulty = "realistic"
	level = await load_level(true)
	var saves = tree.root.get_node("SaveSystem")
	assert_true(saves.save(2), "salva")
	assert_eq(saves.read(2).meta.difficulty, "realistic")
	gm.difficulty = "relax"
	assert_true(saves.load_slot(2), "carrega")
	assert_eq(gm.difficulty, "realistic")
	saves.delete(2)

func test_new_game_window_lists_profiles_and_sets_difficulty() -> void:
	var screen = load("res://ui/menus/main_menu/slot_select_screen.tscn").instantiate()
	tree.root.add_child(screen)
	await wait_frames(1)
	var option : OptionButton = screen.get_node("NewGameWindow/DifficultyOption")
	assert_eq(option.item_count, 4, "quatro dificuldades")
	gm.is_new_game = true
	screen._window_management()
	assert_eq(gm.difficulty, "moderate", "novo jogo começa no Moderado")
	option.item_selected.emit(3)
	assert_eq(gm.difficulty, "interstellar")
	assert_eq(screen.get_node("NewGameWindow/DifficultyDescription").text, "DIFFICULTY_INTERSTELLAR_DES")
	screen.free()
	await wait_frames(1)
