extends TestCase
## Decolagem (fig. 2.12) e finais: janela do que falta, sequência de decolagem,
## final por dificuldade, estatísticas e finais desbloqueados.

var level : Node
var gm : Node
var store : Node

var saves : Node
var _real_endings_path : String

func before_each() -> void:
	gm = tree.root.get_node("GameManager")
	saves = tree.root.get_node("SaveSystem")
	_real_endings_path = saves.endings_path
	saves.endings_path = saves.save_dir + "/endings.cfg"
	DirAccess.remove_absolute(saves.endings_path)
	store = tree.root.get_node("ResourceStore")
	level = await load_level(true)
	tree.root.get_node("TimeManager").paused = true

func after_each() -> void:
	DirAccess.remove_absolute(saves.endings_path)
	saves.endings_path = _real_endings_path
	tree.paused = false
	gm.difficulty = "moderate"
	gm.is_game_over = false
	gm.reset_ship_repairs()
	await free_level(level)

func _meet_all_conditions() -> void:
	for i in gm.REPAIR_ROBOTS_GOAL:
		add_construction(level, &"repair_robot", Construction.State.ACTIVE)
	store.set_all({&"metal": 4000, &"hydrogen": 5000})
	for k in [&"nozzle", &"reactor", &"fuel"]:
		gm.deposit(k)

func test_missing_conditions() -> void:
	assert_eq(gm.missing_conditions(), [&"nozzle", &"reactor", &"fuel", &"robots"] as Array[StringName])
	store.set_all({&"metal": 200})
	gm.deposit(&"nozzle")
	assert_false(&"nozzle" in gm.missing_conditions(), "bico pronto")
	assert_eq(gm.condition_progress(gm.conditions()[0]), "100/100 kg")
	assert_eq(gm.condition_progress(gm.conditions()[1]), "0/3500 kg")

func test_takeoff_without_conditions_shows_what_is_missing() -> void:
	var panel : TakeoffPanel = level.takeoff_panel
	level.cockpit._on_take_off_button_pressed()
	assert_true(panel.visible, "painel de preparação")
	assert_false(level.cockpit.is_launching)
	assert_false(level.end_screen.visible, "não vence")
	assert_true(panel.launch_button.disabled, "Decolar desligado")
	assert_eq(panel.rows.size(), 4, "4 condições listadas")
	for kind in panel.rows:
		var row : RequirementRow = panel.rows[kind]
		assert_false(row.mark.done, "%s falta" % kind)
		assert_true(row.icon.texture != null, "%s com ícone" % kind)
		assert_true(tr(row.HINTS[kind]) != row.HINTS[kind], "%s explicado" % kind)

func test_deposit_from_the_panel() -> void:
	var panel : TakeoffPanel = level.takeoff_panel
	store.set_all({&"metal": 450.5, &"hydrogen": 0})
	panel.show()
	var reactor := panel.rows[&"reactor"]
	reactor.step_button.pressed.emit()
	assert_almost(gm.reactor_metal, 100.0, "+100")
	assert_almost(store.amount(&"metal"), 350.5, "o resto fica no estoque")
	panel.refresh()
	assert_true("350 kg" in reactor.all_button.text, "diz quanto vai gastar: %s" % reactor.all_button.text)
	panel.rows[&"nozzle"].all_button.pressed.emit()
	assert_almost(gm.nozzle_metal, 100.0, "não passa da meta")
	reactor.all_button.pressed.emit()
	assert_almost(store.amount(&"metal"), 0.0)
	panel.refresh()
	assert_true(panel.rows[&"nozzle"].mark.done)
	assert_true(reactor.all_button.disabled and reactor.step_button.disabled, "sem metal")
	assert_true(panel.tr("METAL") in reactor.all_button.text, "diz o que falta")
	assert_true(panel.rows[&"fuel"].all_button.disabled, "sem hidrogênio")

func test_launch_from_the_panel_and_shortcut_to_constructions() -> void:
	var panel : TakeoffPanel = level.takeoff_panel
	panel.show()
	panel.rows[&"robots"].all_button.pressed.emit()
	assert_true(level.constructions_panel.visible, "Abrir Obras")
	assert_false(panel.visible, "um painel por vez")
	level.constructions_panel.hide()
	_meet_all_conditions()
	panel.show()
	assert_false(panel.launch_button.disabled, "tudo pronto")
	panel.launch_button.pressed.emit()
	assert_true(level.cockpit.is_launching, "decolou pelo painel")
	assert_false(panel.visible)
	level.cockpit.finish_launch()

func test_takeoff_with_conditions_launches() -> void:
	_meet_all_conditions()
	var cockpit = level.cockpit
	cockpit._on_take_off_button_pressed()
	assert_true(cockpit.is_launching, "contagem começou")
	assert_true(gm.is_game_over, "jogo parado durante a decolagem")
	assert_true(tree.root.get_node("TimeManager").paused)
	assert_false(level.end_screen.visible, "final só depois da sequência")
	cockpit._on_take_off_button_pressed()
	cockpit.finish_launch()
	assert_true(level.end_screen.visible, "tela de final")
	assert_false(cockpit.is_launching)

func test_ending_follows_difficulty() -> void:
	for pair in [["relax", &"normal"], ["moderate", &"normal"],
			["realistic", &"true_ending"], ["interstellar", &"bonus_ending"]]:
		gm.difficulty = pair[0]
		assert_eq(gm.ending_id(), pair[1], "final em %s" % pair[0])

func test_epilogue_pages_then_summary() -> void:
	gm.difficulty = "realistic"
	gm.stats = {"events_faced": 4, "constructions_built": 9}
	var screen = level.end_screen
	screen.show_victory(42)
	assert_eq(screen.title_label.text, screen.tr("ENDING_TRUE_TITLE"))
	assert_eq(screen.reason_label.text, screen.tr("ENDING_TRUE_1"), "primeira tela")
	assert_true(screen.continue_button.visible and not screen.main_menu_button.visible)
	screen._on_continue_button_pressed()
	screen._on_continue_button_pressed()
	assert_eq(screen.reason_label.text, screen.tr("ENDING_TRUE_3"), "terceira tela")
	screen._on_continue_button_pressed()
	assert_true(screen.main_menu_button.visible and not screen.continue_button.visible, "resumo")
	assert_eq(screen.reason_label.text, screen.tr("ENDING_TRUE_NAME"))
	assert_true(screen.stats_label.text.contains("4") and screen.stats_label.text.contains("9"), "estatísticas")
	tree.paused = false

func test_every_ending_has_its_texts() -> void:
	var script = level.end_screen.get_script()
	for id in script.ENDING_KEYS:
		for suffix in ["NAME", "TITLE"] + range(1, script.ENDING_PAGES + 1).map(func(n): return str(n)):
			var k : String = script.key(id, suffix)
			assert_true(TranslationServer.translate(k) != k, "chave %s traduzida" % k)

func test_stats_count_events_and_builds() -> void:
	assert_eq(gm.stats.events_faced, 0, "novo jogo zera")
	level.event_director.start(&"power_outage")
	assert_eq(gm.stats.events_faced, 1)
	var c = add_construction(level, &"hydroponics", Construction.State.BUILDING)
	c.simulate(c.get_build_time())
	assert_eq(gm.stats.constructions_built, 1, "obra concluída conta")
	assert_true(saves.save(2))
	gm.reset_stats()
	assert_true(saves.load_slot(2))
	assert_eq([gm.stats.events_faced, gm.stats.constructions_built], [1, 1], "voltam do save")
	saves.delete(2)

func test_unlocked_endings_are_remembered() -> void:
	assert_eq(saves.unlocked_endings().size(), 0, "nenhum final visto")
	gm.difficulty = "interstellar"
	level.end_screen.show_victory(10)
	tree.paused = false
	assert_eq(saves.unlocked_endings(), [&"bonus_ending"] as Array[StringName])
	assert_true(saves.unlock_ending(&"normal"))
	assert_true(saves.unlock_ending(&"normal"), "repetir não duplica")
	assert_eq(saves.unlocked_endings().size(), 2)

func test_main_menu_shows_unlocked_endings() -> void:
	var menu = load("res://ui/menus/main_menu/main_menu.tscn").instantiate()
	tree.root.add_child(menu)
	await wait_frames(1)
	assert_false(menu.endings_label.visible, "sem finais, escondido")
	saves.unlock_ending(&"true_ending")
	menu.refresh_endings()
	assert_true(menu.endings_label.visible)
	assert_true(menu.endings_label.text.contains("1/3"), "1 de 3")
	assert_true(menu.endings_label.text.contains(menu.tr("ENDING_TRUE_NAME")))
	menu.free()
	await wait_frames(1)
