extends TestCase
## Imprevistos (EventDirector): frequência e gravidade pela dificuldade, efeitos e save.

var gm : Node
var level : Node
var director : Node
var store : Node

func before_each() -> void:
	gm = tree.root.get_node("GameManager")
	store = tree.root.get_node("ResourceStore")

func after_each() -> void:
	gm.difficulty = "moderate"
	gm.is_game_over = false
	if level:
		await free_level(level)
		level = null

func _load(difficulty : String) -> void:
	gm.difficulty = difficulty
	level = await load_level(true)
	tree.root.get_node("TimeManager").paused = true
	director = level.event_director
	director.rng.seed = 42
	director.elapsed_minutes = director.GRACE_MINUTES

func _count_starts(days : int) -> int:
	var started := [0]
	director.event_started.connect(func(_e): started[0] += 1)
	for i in days * 144:
		director._roll(10.0)
		director._active.clear()
	return started[0]

func test_catalog_has_the_four_gdd_events() -> void:
	await _load("moderate")
	for id in [&"wind_gust", &"power_outage", &"sandstorm", &"oxygen_leak", &"recycler_failure"]:
		var e = director.data(id)
		assert_true(e != null, "%s existe" % id)
		assert_true(e.duration_minutes > 0.0 or e.until_repaired, "%s dura ou espera conserto" % id)
		assert_true(e.name_key != "" and e.description_key != "", "%s tem textos" % id)

func test_relax_never_rolls_events() -> void:
	await _load("relax")
	assert_eq(_count_starts(60), 0, "relax: nenhum imprevisto")

func test_frequency_follows_events_per_day() -> void:
	await _load("interstellar")
	var per_day : float = gm.difficulty_profile().events_per_day
	var count := _count_starts(200)
	assert_true(absf(count - per_day * 200) < per_day * 200 * 0.25,
			"~%d imprevistos em 200 dias, obtido %d" % [per_day * 200, count])

func test_severity_is_capped_by_difficulty() -> void:
	await _load("moderate")
	for e in director.eligible():
		assert_true(e.severity <= 1, "moderado só tem imprevistos leves (%s)" % e.id)
	gm.difficulty = "interstellar"
	assert_eq(director.eligible().size(), director.CATALOG.filter(func(e): return e.allowed_in(&"interstellar")).size(), "interestelar libera todas as gravidades")

func test_active_event_is_not_rolled_again() -> void:
	await _load("interstellar")
	assert_true(director.start(&"sandstorm"))
	assert_false(director.start(&"sandstorm"), "já está acontecendo")
	assert_false(director.eligible().any(func(e): return e.id == &"sandstorm"))

func test_sandstorm_halts_solar_panels_until_it_ends() -> void:
	await _load("interstellar")
	var panel = add_construction(level, &"solar_panel", Construction.State.ACTIVE)
	var other = add_construction(level, &"water_condenser", Construction.State.ACTIVE)
	var event = director.data(&"sandstorm")
	event.break_chance = 0.0
	director.start(&"sandstorm")
	event.break_chance = 0.25
	assert_true(panel.halted, "painel parado")
	assert_false(other.halted, "condensador segue")
	var energy : float = store.amount(&"energy")
	tree.root.get_node("TimeManager").hour = 12
	panel.simulate(10.0)
	assert_almost(store.amount(&"energy"), energy, "painel parado não produz")
	director.simulate(event.duration_minutes)
	assert_false(director.is_active(&"sandstorm"), "acabou")
	assert_false(panel.halted, "painel volta")

func test_wind_gust_breaks_at_most_one_construction() -> void:
	await _load("moderate")
	var built := []
	for i in 4:
		built.append(add_construction(level, &"solar_panel", Construction.State.ACTIVE))
	var event = director.data(&"wind_gust")
	event.break_chance = 1.0
	director.start(&"wind_gust")
	event.break_chance = 0.5
	var broken := built.filter(func(c): return c.state == Construction.State.BROKEN).size()
	assert_eq(broken, 1, "uma quebra")

func test_power_outage_blocks_the_synthesizer() -> void:
	await _load("moderate")
	var synth = add_construction(level, &"synthesizer", Construction.State.ACTIVE)
	assert_true(synth.can_open())
	director.start(&"power_outage")
	assert_false(synth.can_open(), "sem energia não abre")
	assert_false(synth.open_button.visible)

func test_oxygen_leak_drains_until_repaired() -> void:
	await _load("realistic")
	director.start(&"oxygen_leak")
	var before : float = store.amount(&"oxygen")
	director.simulate(60.0)
	var drain : float = director.data(&"oxygen_leak").resource_drain[&"oxygen"]
	assert_almost(store.amount(&"oxygen"), before - drain * 60.0 * gm.difficulty_profile().resource_use, "vazamento drena O₂")
	director.simulate(3 * 1440.0)
	assert_true(director.is_active(&"oxygen_leak"), "não acaba sozinho")
	store.set_amount(&"metal", 0)
	assert_false(director.repair(&"oxygen_leak"), "sem metal não conserta")
	store.set_amount(&"metal", 100)
	var button : Button = level.inside_space_shuttle.repair_button
	assert_true(button.visible and not button.disabled, "botão de conserto na nave")
	var clock = tree.root.get_node("TimeManager")
	var day : int = clock.day
	var hour : int = clock.hour
	button.pressed.emit()
	assert_false(director.is_active(&"oxygen_leak"), "consertado")
	assert_almost(store.amount(&"metal"), 80.0, "custa 20 kg")
	assert_true(clock.hour != hour or clock.day != day, "o conserto leva tempo")
	assert_false(button.visible, "botão some")

func test_recycler_failure_drains_water_until_repaired() -> void:
	await _load("realistic")
	var event : GameEventData = director.data(&"recycler_failure")
	assert_eq(event.severity, 2, "aparece a partir do Realístico")
	assert_true(event in director.eligible(), "elegível no Realístico")
	director.start(&"recycler_failure")
	var before : float = store.amount(&"water")
	director.simulate(60.0)
	assert_almost(store.amount(&"water"), before - event.resource_drain[&"water"] * 60.0 * gm.difficulty_profile().resource_use, "drena água")
	assert_true(director.is_active(&"recycler_failure"), "não acaba sozinho")
	store.set_amount(&"metal", 100)
	var button : Button = level.inside_space_shuttle.repair_button
	assert_true(button.visible and not button.disabled, "botão de conserto")
	assert_true(button.text.contains(button.tr("EVENT_RECYCLER_FAILURE")), "botão diz o que conserta")
	button.pressed.emit()
	assert_false(director.is_active(&"recycler_failure"), "consertado")
	assert_almost(store.amount(&"metal"), 100.0 - event.repair_cost[&"metal"])

func test_recycler_failure_only_in_realistic() -> void:
	await _load("interstellar")
	assert_false(director.data(&"recycler_failure") in director.eligible(), "fora do Interestelar")

func test_repair_button_handles_two_failures_in_order() -> void:
	await _load("interstellar")
	store.set_amount(&"metal", 100)
	director.start(&"oxygen_leak")
	director.start(&"recycler_failure")
	var button : Button = level.inside_space_shuttle.repair_button
	button.pressed.emit()
	assert_false(director.is_active(&"oxygen_leak"), "primeiro o que começou antes")
	assert_true(button.visible, "ainda falta a recicladora")
	button.pressed.emit()
	assert_false(button.visible, "tudo consertado")

func test_no_events_during_grace_period() -> void:
	await _load("interstellar")
	director.elapsed_minutes = 0.0
	director.rng.seed = 1
	var started := [0]
	director.event_started.connect(func(_e): started[0] += 1)
	for i in 2 * 144 - 1:
		director.simulate(10.0)
	assert_eq(started[0], 0, "2 dias sem imprevistos")
	assert_true(director.is_inside_grace(), "ainda na carência")
	director.simulate(10.0)
	assert_false(director.is_inside_grace(), "carência acabou no fim do 2º dia")

func test_old_saves_skip_grace() -> void:
	await _load("moderate")
	director.from_dict({})
	assert_false(director.is_inside_grace(), "save sem o campo já passou da carência")

func test_hud_shows_active_events() -> void:
	await _load("moderate")
	var label : RichTextLabel = level.status_hud.event_label
	assert_false(label.visible)
	director.start(&"power_outage")
	assert_true(label.visible, "aviso aparece")
	assert_true(label.tr("EVENT_POWER_OUTAGE") in label.get_parsed_text(), "nome traduzido no aviso")
	director.simulate(director.data(&"power_outage").duration_minutes)
	assert_false(label.visible, "aviso some")

func test_events_have_hud_icons() -> void:
	await _load("moderate")
	for id in [&"wind_gust", &"power_outage", &"sandstorm", &"oxygen_leak", &"recycler_failure"]:
		assert_true(director.data(id).icon != null, "%s tem ícone" % id)

func test_active_events_are_saved_and_loaded() -> void:
	await _load("interstellar")
	var panel = add_construction(level, &"solar_panel", Construction.State.ACTIVE)
	var event = director.data(&"sandstorm")
	event.break_chance = 0.0
	director.start(&"sandstorm")
	event.break_chance = 0.25
	director.simulate(100.0)
	var remaining : float = director.remaining_minutes(&"sandstorm")
	var saves = tree.root.get_node("SaveSystem")
	assert_true(saves.save(2))
	director.from_dict({})
	assert_false(director.is_active(&"sandstorm"))
	assert_true(saves.load_slot(2))
	assert_almost(director.remaining_minutes(&"sandstorm"), remaining, "tempo restante volta")
	director.simulate(1.0)
	var loaded = tree.root.get_node("ConstructionSystem").placed(&"solar_panel")[0]
	assert_true(loaded.halted, "painel carregado volta parado")
	saves.delete(2)
