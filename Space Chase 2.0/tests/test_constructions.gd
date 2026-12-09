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
	# Sem imprevistos sorteados no meio dos testes de tempo.
	clock.tick.disconnect(level.event_director.simulate)
	gm.metallurgy_bonus = 0.0
	gm.botany_bonus = 0.0
	gm.electronics_bonus = 0.0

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

## Quebrada mostra o desenho de quebrada no lugar do sprite; consertada volta ao normal.
func test_broken_sprite_swaps_with_state() -> void:
	for id in [&"hydroponics", &"miner_robot", &"repair_robot", &"solar_panel", &"synthesizer", &"water_condenser"]:
		var c := add_construction(level, id, S.ACTIVE)
		assert_true(c.data.broken_texture != null, "%s tem desenho de quebrada" % id)
		c._set_state(S.BROKEN)
		var body : AnimatedSprite2D = c._body_sprite()
		assert_true(c._broken_sprite.visible, "%s: quebrada aparece" % id)
		assert_eq(body.self_modulate.a, 0.0, "%s: sprite normal some" % id)
		assert_eq(c._broken_sprite.global_scale.x, c._broken_sprite.global_scale.y, "%s: sem achatar" % id)
		c._set_state(S.ACTIVE)
		assert_false(c._broken_sprite.visible, "%s: consertada esconde" % id)
		assert_eq(body.self_modulate.a, 1.0)

## QA #4: o botão recebe a chave de tradução, não texto fixo em inglês.
func test_build_button_uses_translation_keys() -> void:
	var c := add_construction(level, &"hydroponics", S.PENDING)
	c._on_body_entered(level.player)
	assert_eq(c.build_button.text, "CONS_BUILD", "pendente: construir")
	c._set_state(S.ACTIVE)
	c.break_down()
	assert_eq(c.build_button.text, "CONS_FIX", "quebrou com o jogador perto: consertar")
	c._on_body_exited(level.player)
	c._on_body_entered(level.player)
	assert_eq(c.build_button.text, "CONS_FIX", "voltou perto da quebrada: consertar")

## QA #5: o botão fica na base do desenho, não no meio, e a linha de robôs logo abaixo.
func test_build_button_sits_at_art_base() -> void:
	for id in [&"hydroponics", &"miner_robot", &"repair_robot", &"solar_panel", &"synthesizer", &"water_condenser"]:
		var c := add_construction(level, id, S.ACTIVE)
		var body : AnimatedSprite2D = c._body_sprite()
		var tex : Texture2D = body.sprite_frames.get_frame_texture(&"Constructed" if body.sprite_frames.has_animation(&"Constructed") else body.animation, 0)
		var art_bottom : float = body.position.y + Construction._art_bottom(tex) * body.scale.y
		var b : Button = c.build_button
		assert_true(b.position.y > body.position.y, "%s: botão abaixo do centro do desenho" % id)
		assert_true(absf(b.position.y - (art_bottom - Construction.BUILD_BUTTON_OVERLAP)) < 0.01, "%s: encosta na base" % id)
		assert_true(absf(b.position.x + b.size.x / 2.0 - body.position.x) < 1.0, "%s: centrado" % id)
		assert_true(c.robot_row.position.y >= b.position.y + b.size.y, "%s: robôs abaixo do botão" % id)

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
	gm.metallurgy_bonus = 4.0
	clock.advance(100.0)
	assert_eq(miner.stored, 24.0, "teto + bônus de Metalurgia")
	assert_true(miner.collect_button.visible, "botão de coleta aparece")

func test_botany_bonus_speeds_up_hydroponics() -> void:
	var hydro := add_construction(level, &"hydroponics", S.ACTIVE)
	clock.advance(100.0)
	assert_almost(hydro.stored, 0.3, "sem bônus: 0,003 kg/min")
	gm.botany_bonus = 7.0
	hydro.stored = 0.0
	clock.advance(100.0)
	assert_almost(hydro.stored, 0.45, "teto 14 + 7 → produz 1,5×")
	var miner := add_construction(level, &"miner_robot", S.ACTIVE)
	gm.metallurgy_bonus = 4.0
	assert_eq(miner.rate_multiplier(), 1.0, "Metalurgia só sobe o teto")

func test_hydroponics_releases_oxygen() -> void:
	var hydro := add_construction(level, &"hydroponics", S.ACTIVE)
	var rate : float = hydro.data.production.extra_outputs[&"oxygen"]
	ResourceStore.set_amount(&"oxygen", 0.0)
	hydro.stored = hydro.max_storage()
	clock.advance(60.0)
	assert_almost(ResourceStore.amount(&"oxygen"), rate * 60.0, "O₂ direto no estoque, mesmo cheia")

func test_condenser_uses_energy() -> void:
	var condenser := add_construction(level, &"water_condenser", S.ACTIVE)
	ResourceStore.set_amount(&"energy", 1.0)
	clock.advance(60.0)
	assert_almost(ResourceStore.amount(&"energy"), 0.9, "0,1 A/h por hora")
	assert_almost(condenser.stored, condenser.data.production.rate_min * 60.0, "produz com energia")
	ResourceStore.set_amount(&"energy", 0.0)
	var before : float = condenser.stored
	clock.advance(60.0)
	assert_eq(condenser.stored, before, "sem energia, para")
	ResourceStore.set_amount(&"energy", 10.0)
	condenser.stored = condenser.max_storage()
	clock.advance(60.0)
	assert_eq(ResourceStore.amount(&"energy"), 10.0, "cheio não gasta")

func test_solar_panel_only_by_day() -> void:
	var panel := add_construction(level, &"solar_panel", S.ACTIVE)
	ResourceStore.set_amount(&"energy", 0)
	clock.set_time(1, 1, 20, 0.0)
	clock.advance(60.0)
	assert_eq(ResourceStore.amount(&"energy"), 0.0, "noite")
	clock.set_time(1, 1, 10, 0.0)
	clock.advance(60.0)
	assert_almost(ResourceStore.amount(&"energy"), panel.data.production.rate_min * 60.0, "dia")
	assert_eq(panel.stored, 0.0, "deposita direto")

func test_assigned_robots_work_at_player_speed() -> void:
	for i in 2:
		add_construction(level, &"repair_robot", S.ACTIVE)
	add_construction(level, &"repair_robot", S.BROKEN)
	assert_eq(ConstructionSystem.free_robots(), 2, "só os prontos ficam livres")
	var c := add_construction(level, &"hydroponics", S.BUILDING)
	clock.advance(10.0)
	assert_almost(c.build_progress, 10.0, "robôs livres não ajudam")
	assert_true(ConstructionSystem.assign_robot(c))
	assert_true(ConstructionSystem.assign_robot(c))
	assert_false(ConstructionSystem.assign_robot(c), "sem robô livre")
	assert_eq(ConstructionSystem.free_robots(), 0)
	clock.advance(10.0)
	assert_almost(c.build_progress, 40.0, "jogador + 2 robôs = 3×")
	clock.advance(10.0)
	assert_eq(c.state, S.ACTIVE, "terminou")
	assert_eq(c.assigned_robots, 0, "robôs liberados ao terminar")
	assert_eq(ConstructionSystem.free_robots(), 2)

func test_robots_build_and_repair_alone() -> void:
	add_construction(level, &"repair_robot", S.ACTIVE)
	var c := add_construction(level, &"hydroponics", S.PENDING)
	clock.advance(10.0)
	assert_eq(c.build_progress, 0.0, "sem ninguém, parada")
	ConstructionSystem.assign_robot(c)
	clock.advance(30.0)
	assert_almost(c.build_progress, 30.0, "robô sozinho = 1×")
	assert_eq(c.state, S.PENDING, "jogador não está trabalhando")
	var broken := add_construction(level, &"solar_panel", S.BROKEN)
	assert_false(ConstructionSystem.assign_robot(broken), "o único robô está ocupado")
	ConstructionSystem.unassign_robot(c)
	assert_true(ConstructionSystem.assign_robot(broken))
	clock.advance(broken.repair_minutes())
	assert_eq(broken.state, S.ACTIVE, "robô consertou sozinho")

func test_cannot_assign_to_finished_construction() -> void:
	add_construction(level, &"repair_robot", S.ACTIVE)
	var c := add_construction(level, &"solar_panel", S.ACTIVE)
	assert_false(ConstructionSystem.assign_robot(c))

func test_broken_robot_leaves_its_job() -> void:
	var robots := []
	for i in 2:
		robots.append(add_construction(level, &"repair_robot", S.ACTIVE))
	var c := add_construction(level, &"hydroponics", S.PENDING)
	ConstructionSystem.assign_robot(c)
	ConstructionSystem.assign_robot(c)
	robots[0].break_down()
	assert_eq(c.assigned_robots, 1, "o robô quebrado sai da obra")
	assert_eq(ConstructionSystem.free_robots(), 0)

func test_assignments_are_saved() -> void:
	add_construction(level, &"repair_robot", S.ACTIVE)
	var c := add_construction(level, &"hydroponics", S.PENDING)
	ConstructionSystem.assign_robot(c)
	var saved := ConstructionSystem.to_array()
	ConstructionSystem.load_array(saved, level)
	await wait_frames(1)
	var loaded := ConstructionSystem.placed(&"hydroponics")[0]
	assert_eq(loaded.assigned_robots, 1, "designação volta do save")
	assert_eq(ConstructionSystem.free_robots(), 0)

func test_robot_row_shows_near_unfinished_work() -> void:
	add_construction(level, &"repair_robot", S.ACTIVE)
	var c := add_construction(level, &"hydroponics", S.PENDING)
	c.player_inside = true
	c._update_robot_row()
	assert_true(c.robot_row.visible, "linha de robôs aparece")
	c._robot_plus.pressed.emit()
	assert_eq(c.assigned_robots, 1, "botão + designa")
	assert_true(c._robot_plus.disabled, "sem mais robôs livres")
	c._robot_minus.pressed.emit()
	assert_eq(c.assigned_robots, 0, "botão − libera")

func test_robot_row_is_centered_under_build_button() -> void:
	add_construction(level, &"repair_robot", S.ACTIVE)
	var c := add_construction(level, &"hydroponics", S.PENDING)
	c.player_inside = true
	c._update_robot_row()
	await wait_frames(1)  # o contêiner só cresce com o texto no frame seguinte
	var row_center : float = c.robot_row.position.x + c.robot_row.size.x / 2.0
	var button_center : float = c.build_button.position.x + c.build_button.size.x / 2.0
	assert_true(absf(row_center - button_center) < 1.0, "linha centrada sob o botão")

func test_limits_and_cost() -> void:
	ResourceStore.set_amount(&"metal", 1000)
	assert_true(ConstructionSystem.can_build(&"water_condenser"))
	add_construction(level, &"water_condenser")
	assert_true(ConstructionSystem.is_at_limit(&"water_condenser"), "só 1 condensador")
	assert_false(ConstructionSystem.can_build(&"water_condenser"))
	ResourceStore.set_amount(&"metal", 40)
	assert_false(ConstructionSystem.can_build(&"miner_robot"), "custa 50 kg")

func test_place_spends_cost_and_registers() -> void:
	ResourceStore.set_amount(&"metal", 500)
	var placer : BuildPlacer = tree.get_first_node_in_group(&"build_placer")
	assert_true(placer.start(&"miner_robot"))
	assert_eq(ConstructionSystem.count(&"miner_robot"), 0, "seguindo o mouse não conta")
	placer.current.place()
	placer._finish()
	assert_eq(ConstructionSystem.count(&"miner_robot"), 1)
	assert_eq(ResourceStore.amount(&"metal"), 450.0)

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
