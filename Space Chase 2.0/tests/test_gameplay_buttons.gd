extends TestCase
## Fluxos pelos botões de verdade (emitindo `pressed`), não chamando os sistemas direto.
## Pegam conexões de sinal quebradas e nós renomeados que os testes de sistema não veem.

var level : Node

func before_each() -> void:
	level = await load_level(true)

func after_each() -> void:
	await free_level(level)

func _click_at(pos : Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = pos
	ev.global_position = pos
	tree.root.push_input(ev)
	await wait_frames(1)

func test_build_from_hud_places_construction() -> void:
	ResourceStore.set_amount(&"metal", 9999)
	level.get_node("StatusHUD/TopBarArea/TopBar/Row/ConstructionButton").pressed.emit()
	assert_true(level.constructions_panel.visible, "HUD abre o painel de construções")
	level.get_node("ConstructionsPanel/ConstructButtons/SolarPanelBuild").pressed.emit()
	var placer = level.get_node("BuildPlacer")
	assert_true(placer.is_placing(), "botão Construir entra em colocação")
	if not placer.is_placing():
		return
	# lugar livre longe da nave
	placer.current.global_position = Vector2(64, 64)
	# sobreposições da física só existem depois de alguns frames de física
	for i in 3:
		await tree.physics_frame
	await wait_frames(1)
	assert_false(placer.current.is_blocked(), "lugar livre não conta a própria construção como obstáculo")
	assert_true(placer.can_put_here, "lugar livre e com metal fica verde")
	var before := ConstructionSystem.count(&"solar_panel")
	await _click_at(placer.get_viewport().get_mouse_position())
	assert_eq(ConstructionSystem.count(&"solar_panel"), before + 1, "clique coloca a construção")

func test_eat_and_drink_buttons() -> void:
	var vitals : Vitals = level.player.vitals
	vitals.set_value(&"satiety", 40)
	vitals.set_value(&"hydration", 40)
	ResourceStore.set_all({&"organics": 100, &"water": 100})
	level.inside_space_shuttle.get_node("EatButton").pressed.emit()
	level.inside_space_shuttle.get_node("DrinkButton").pressed.emit()
	assert_true(vitals.value(&"satiety") > 40.0, "Comer aumenta a saciedade")
	assert_true(vitals.value(&"hydration") > 40.0, "Beber aumenta a hidratação")

func test_placement_blocked_by_other_construction() -> void:
	ResourceStore.set_amount(&"metal", 9999)
	var placer = level.get_node("BuildPlacer")
	var existing := add_construction(level, &"solar_panel")
	assert_true(placer.start(&"hydroponics"), "entrou em colocação")
	# o BuildPlacer move a construção para o mouse a cada frame: põe a existente lá
	existing.global_position = placer.current.global_position
	for i in 3:
		await tree.physics_frame
	await wait_frames(1)
	assert_true(placer.current.is_blocked(), "sobre outra construção fica bloqueado (B20)")
	assert_false(placer.can_put_here, "e vermelho")
	placer.cancel()

func test_interior_hotspots_are_transparent_with_cyan_hover() -> void:
	for name in ["EatButton", "DrinkButton", "SleepButton", "FunButton"]:
		var button : Button = level.inside_space_shuttle.get_node(name)
		assert_true(button.get_theme_stylebox(&"normal") is StyleBoxEmpty, "%s transparente" % name)
		var hover := button.get_theme_stylebox(&"hover") as StyleBoxFlat
		assert_true(hover != null and hover.border_color == level.inside_space_shuttle.HOTSPOT_COLOR, "%s brilho ciano" % name)
		assert_true(button.tooltip_text.begins_with("INTERIOR_"), "%s dica traduzível" % name)
		assert_false(button.flat, "%s: flat não desenha o brilho" % name)
	for name in ["Cockpit", "TakeOffButton"]:
		var button : Button = level.cockpit.get_node(name)
		assert_true(button.get_theme_stylebox(&"normal") is StyleBoxEmpty, "%s transparente" % name)
		assert_true(button.get_theme_stylebox(&"hover") is StyleBoxFlat and not button.flat, "%s brilho ciano" % name)
		assert_true(button.tooltip_text.begins_with("COCKPIT_"), "%s dica traduzível" % name)


## B26: o destino do clique-para-andar é um ponto do mapa, não da tela.
func test_click_to_walk_follows_camera() -> void:
	tree.root.get_node("TimeManager").paused = true
	var camera := Camera2D.new()
	level.add_child(camera)
	for setup in [[Vector2(576, 324), Vector2.ONE], [Vector2(900, 500), Vector2(2, 2)]]:
		camera.position = setup[0]
		camera.zoom = setup[1]
		camera.make_current()
		camera.force_update_scroll()
		await wait_frames(2)
		var goal := Vector2(850, 450)
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_RIGHT
		ev.pressed = true
		ev.position = tree.root.canvas_transform * goal
		tree.root.push_input(ev, true)
		assert_almost(level.player.target_position.distance_to(goal), 0.0, "zoom %s" % setup[1], 0.1)
	assert_true(level.player.is_moving)
	tree.root.get_node("TimeManager").paused = false
	camera.free()
	tree.root.canvas_transform = Transform2D.IDENTITY

## B41: cada clique sorteava uma música sem parar a anterior.
func test_only_one_piano_music_plays_at_a_time() -> void:
	var inside = level.inside_space_shuttle
	for i in 12:
		inside.get_node("FunButton").pressed.emit()
		await wait_frames(1)
		var playing : int = inside.musics.filter(func(m): return m.playing).size()
		assert_eq(playing, 1, "músicas tocando no clique %d" % (i + 1))
	for music in inside.musics:
		music.stop()

## B42: a descrição do robô passava da borda e sumia atrás do card vizinho.
func test_construction_descriptions_fit_their_cards() -> void:
	var panel : Control = level.constructions_panel
	var before := TranslationServer.get_locale()
	panel.show()
	for locale in ["en", "pt_BR", "cmn", "es", "ru"]:
		TranslationServer.set_locale(locale)
		await wait_frames(2)
		for id in panel._status_parents:
			var card : Control = panel._status_parents[id]
			var label : Label = card.find_children("*Description", "Label", false)[0]
			var needed := label.get_minimum_size()
			assert_true(label.position.x >= 0.0 and label.position.x + maxf(label.size.x, needed.x) <= card.size.x
				and label.size.y <= 125.0, "%s em %s cabe no card: %s em %s" % [id, locale, label.get_rect(), card.size])
	TranslationServer.set_locale(before)
	panel.hide()

func _right_click(at : Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	event.pressed = true
	event.position = at
	level.player._input(event)

## B44: uma coisa por vez. Estudando, o Barry não anda e a obra dele para.
func test_studying_keeps_the_player_busy() -> void:
	var c := add_construction(level, &"solar_panel")
	c.start_work()
	level.botany_panel.show()
	assert_almost(c.work_rate(), 0.0, "obra do jogador parada")
	c.assigned_robots = 2
	assert_almost(c.work_rate(), 2.0, "robôs continuam")
	c.assigned_robots = 0
	c.stop_work()
	_right_click(Vector2(700, 400))
	assert_false(level.player.is_moving, "não anda estudando")
	level.botany_panel.hide()
	_right_click(Vector2(700, 400))
	assert_true(level.player.is_moving, "volta a andar ao fechar")

func test_working_keeps_the_player_in_place_until_stopped() -> void:
	var c := add_construction(level, &"solar_panel")
	c.build_button.pressed.emit()
	assert_true(c.is_working(), "obra começou")
	assert_eq(c.build_button.text, "CONS_STOP", "o botão passa a parar")
	_right_click(Vector2(700, 400))
	assert_false(level.player.is_moving, "não anda trabalhando")
	c.build_progress = 30.0
	c.build_button.pressed.emit()
	assert_false(c.is_working(), "parou")
	assert_almost(c.build_progress, 30.0, "sem perder o progresso")
	_right_click(Vector2(700, 400))
	assert_true(level.player.is_moving, "livre para andar")

func test_only_one_work_at_a_time() -> void:
	var a := add_construction(level, &"solar_panel")
	var b := add_construction(level, &"solar_panel")
	a.start_work()
	b.start_work()
	assert_false(a.is_working(), "a primeira obra para")
	assert_true(b.is_working())
