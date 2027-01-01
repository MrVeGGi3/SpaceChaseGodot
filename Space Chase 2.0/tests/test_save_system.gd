extends TestCase
## SaveSystem (ADR-002): schema versionado, escrita atômica, migração e slots inválidos.

const TEST_SLOT := 2

var level : Node
var gm : Node
var saves : Node

func before_each() -> void:
	gm = tree.root.get_node("GameManager")
	saves = tree.root.get_node("SaveSystem")
	gm.slot_index = TEST_SLOT
	level = await load_level(true)
	# Relógio parado: nada decai nem produz entre salvar, carregar e conferir.
	tree.root.get_node("TimeManager").paused = true

func after_each() -> void:
	await free_level(level)
	saves.delete(TEST_SLOT)

func _write_raw(text : String) -> void:
	DirAccess.make_dir_recursive_absolute(saves.SAVE_DIR)
	var f := FileAccess.open(saves.slot_path(TEST_SLOT), FileAccess.WRITE)
	f.store_string(text)
	f.close()

func test_schema_has_version_and_sections() -> void:
	assert_true(saves.save(TEST_SLOT), "salvou")
	var data : Dictionary = saves.read(TEST_SLOT)
	assert_eq(int(data.version), saves.VERSION, "versão")
	for key in ["meta", "time", "resources", "victory", "constructions", "player", "studies"]:
		assert_true(data.has(key), "seção %s" % key)
	for key in ["botany", "electronics", "metallurgy"]:
		assert_true(data.studies.has(key), "estudo %s" % key)
	assert_false(FileAccess.file_exists(saves.slot_path(TEST_SLOT) + ".tmp"), "sem .tmp sobrando")

func test_roundtrip_restores_everything() -> void:
	var clock = tree.root.get_node("TimeManager")
	clock.set_time(3, 12, 14, 20.0)
	ResourceStore.set_all({&"oxygen": 1234, &"hydrogen": 55, &"metal": 4000, &"water": 7})
	gm.deposit(&"nozzle")
	level.player.position = Vector2(320, 96)
	level.player.vitals.set_value(&"satiety", 42)
	level.player.vitals.set_value(&"sanity", 0)
	level.player.vitals.depleted_minutes[&"sanity"] = 30.0
	gm.is_player_outside = false
	var botany = level.botany_panel
	botany.level = 2
	botany.xp = 300.0
	botany.bonus = 4.0
	var miner := add_construction(level, &"miner_robot", Construction.State.ACTIVE)
	miner.position = Vector2(64, 64)
	miner.stored = 3.5
	await wait_frames(1)
	saves.save(TEST_SLOT)

	# bagunça tudo e carrega
	clock.set_time(1, 1, 6, 0.0)
	ResourceStore.set_all({&"oxygen": 0, &"hydrogen": 0, &"metal": 0, &"water": 0})
	gm.reset_ship_repairs()
	level.player.position = Vector2.ZERO
	level.player.vitals.set_value(&"satiety", 100)
	gm.is_player_outside = true
	botany.reset_progress()
	ConstructionSystem.clear()
	await wait_frames(1)
	assert_true(saves.load_slot(TEST_SLOT), "carregou")
	await wait_frames(1)

	assert_eq([clock.month, clock.day, clock.hour, int(clock.minute)], [3, 12, 14, 20], "relógio")
	assert_eq(ResourceStore.amount(&"oxygen"), 1234.0, "oxigênio")
	assert_eq(ResourceStore.amount(&"metal"), 3900.0, "metal (100 foi para o bico)")
	assert_eq(gm.nozzle_metal, 100.0, "bico")
	assert_eq(level.player.position, Vector2(320, 96), "posição")
	assert_eq(level.player.vitals.value(&"satiety"), 42.0, "fome")
	assert_eq(level.player.vitals.depleted_minutes[&"sanity"], 30.0, "contagem de loucura")
	assert_false(gm.is_player_outside, "dentro da nave")
	assert_eq([botany.level, botany.xp, botany.bonus], [2, 300.0, 4.0], "botânica")
	assert_eq(botany.xp_to_next_level, StudyPanel.XP_PER_LEVEL[2], "XP do nível derivado")
	var miners := ConstructionSystem.placed(&"miner_robot")
	assert_eq(miners.size(), 1, "minerador recriado")
	if miners.size() == 1:
		assert_eq(miners[0].position, Vector2(64, 64), "posição do minerador")
		assert_eq(miners[0].stored, 3.5, "estoque do minerador")
		assert_eq(miners[0].get_parent(), level, "construção dentro do nível")

func test_missing_and_corrupt_slots_are_empty() -> void:
	saves.delete(TEST_SLOT)
	assert_true(saves.read(TEST_SLOT).is_empty(), "ausente")
	assert_false(saves.has_save(TEST_SLOT))
	_write_raw("{ isto não é json")
	assert_true(saves.read(TEST_SLOT).is_empty(), "corrompido")
	assert_false(saves.load_slot(TEST_SLOT), "não carrega corrompido")
	_write_raw('{"version": 999}')
	assert_true(saves.read(TEST_SLOT).is_empty(), "versão do futuro")

func test_slot_view_handles_empty_slot() -> void:
	saves.delete(TEST_SLOT)
	var view = level.save_load_panel.slot_view_3
	view.show_slot(TEST_SLOT)
	assert_eq(view.GameTypeLabel.text, "SLOT_EMPTY")
	tree.root.get_node("TimeManager").set_time(2, 9, 7, 5.0)
	saves.save(TEST_SLOT)
	view.show_slot(TEST_SLOT)
	assert_eq(view.GameDateTimeLabel.text, "02-09", "data de jogo (não a real)")
	assert_eq(view.GameHourTimeLabel.text, "07:05", "hora de jogo")

func test_migrates_v0_save() -> void:
	var v0 := {
		"player": {"position": {"x": 10, "y": 20}, "thirsty": 30, "hungry": 40, "sleepy": 50,
			"crazyness": 60, "oxygen_tank": 70, "outside": false, "speed": 100},
		"resources": {"oxygen": 1, "hidrogen": 2, "energy": 3, "metal": 4, "water": 5, "organics": 6},
		"gametype": {"type": "moderate"},
		"gametime": {"month": 2, "day": 3, "hour": 4, "minute": 5},
		"time_var": {"t_day": 1, "t_month": 12, "t_year": 2026, "t_hour": 9, "t_minutes": 8},
		"constructions": [],
		"ship": {"nozzle_metal": 100, "reactor_metal": 50, "fuel_h2": 0},
		"botanics_studies": {"actual_level": 1, "actual_experience": 10, "current_time_focus": 5, "current_bonus": 2},
	}
	_write_raw(JSON.stringify(v0))
	var data : Dictionary = saves.read(TEST_SLOT)
	assert_eq(int(data.version), 1, "migrado para v1")
	assert_eq(data.meta.saved_at, "2026-12-01T09:08:00")
	assert_eq(data.resources.hydrogen, 2.0, "hidrogen → hydrogen")
	assert_true(saves.load_slot(TEST_SLOT), "carrega v0")
	await wait_frames(1)
	assert_eq(level.player.vitals.value(&"hydration"), 30.0, "sede")
	assert_eq(level.player.vitals.value(&"sanity"), 60.0, "loucura")
	assert_eq(level.player.position, Vector2(10, 20))
	assert_eq(gm.reactor_metal, 50.0)
	assert_eq(level.botany_panel.level, 1)
	assert_eq(gm.difficulty, "moderate")

## B37: as telas de slots abriam com os textos de exemplo da cena.
func test_slot_screens_show_real_saves_when_opened() -> void:
	tree.root.get_node("TimeManager").set_time(2, 9, 7, 5.0)
	saves.save(TEST_SLOT)
	level.pause_menu._on_load_game_pressed()
	assert_eq(level.save_load_panel.slot_view_3.GameDateTimeLabel.text, "02-09", "pausa")
	var menu = load("res://ui/menus/main_menu/main_menu.tscn").instantiate()
	tree.root.add_child(menu)
	await wait_frames(1)
	menu._on_continue_game_pressed()
	assert_eq(menu.slot_select_screen.slot_view_3.GameDateTimeLabel.text, "02-09", "menu")
	menu._on_continue_game_pressed()
	menu.slot_select_screen._close()
	saves.delete(TEST_SLOT)
	menu._on_continue_game_pressed()
	assert_eq(menu.slot_select_screen.slot_view_3.GameTypeLabel.text, "SLOT_EMPTY", "atualiza ao reabrir")
	menu.free()

## B38: Continuar/Carregar num slot vazio abria uma partida zerada.
func test_empty_slots_cannot_be_loaded() -> void:
	saves.delete(TEST_SLOT)
	var panel = level.save_load_panel
	level.pause_menu._on_load_game_pressed()
	assert_true(panel.saves_buttons[TEST_SLOT].disabled, "pausa: carregar vazio")
	panel._back_to_pause()
	level.pause_menu._on_save_game_pressed()
	assert_false(panel.saves_buttons[TEST_SLOT].disabled, "pausa: salvar em vazio")
	var menu = load("res://ui/menus/main_menu/main_menu.tscn").instantiate()
	tree.root.add_child(menu)
	await wait_frames(1)
	var slots = menu.slot_select_screen
	menu._on_continue_game_pressed()
	assert_true(slots.saves_buttons[TEST_SLOT].disabled, "menu: continuar vazio")
	slots._close()
	saves.save(TEST_SLOT)
	menu._on_continue_game_pressed()
	assert_false(slots.saves_buttons[TEST_SLOT].disabled, "menu: continuar com save")
	slots._close()
	saves.delete(TEST_SLOT)
	menu._on_start_new_game_pressed()
	assert_false(slots.saves_buttons[TEST_SLOT].disabled, "menu: novo jogo em vazio")
	menu.free()
