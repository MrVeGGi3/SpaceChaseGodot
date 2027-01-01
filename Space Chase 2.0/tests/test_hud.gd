extends TestCase
## HUD: cores por faixa de status, contagem até a morte, aviso de sem energia e
## cards de construção com resumo de estados.

var level : Node
var hud : Control
var clock : Node
var gm : Node

func before_each() -> void:
	gm = tree.root.get_node("GameManager")
	clock = tree.root.get_node("TimeManager")
	level = await load_level(true)
	clock.paused = true
	clock.tick.disconnect(level.event_director.simulate)
	hud = level.status_hud

func after_each() -> void:
	gm.is_game_over = false
	await free_level(level)

func test_bands() -> void:
	var script = hud.get_script()
	assert_eq(script.band(100.0), &"ok")
	assert_eq(script.band(51.0), &"ok")
	assert_eq(script.band(50.0), &"warning")
	assert_eq(script.band(25.0), &"warning")
	assert_eq(script.band(24.9), &"danger")
	assert_eq(script.band(0.5), &"danger")
	assert_eq(script.band(0.0), &"critical")

func test_format_remaining() -> void:
	var script = hud.get_script()
	assert_eq(script.format_remaining(3 * 1440 + 14 * 60), "3d 14h")
	assert_eq(script.format_remaining(5 * 60 + 20), "5h 20min")
	assert_eq(script.format_remaining(6.2), "7 min")
	assert_eq(script.format_remaining(-3), "0 min")

func test_bar_color_follows_value() -> void:
	var vitals = level.survival_system.vitals
	vitals.set_value(&"satiety", 40)
	assert_eq(hud.bar_band(&"satiety"), &"warning")
	var fill : StyleBoxFlat = hud.satiety_bar.get_theme_stylebox("fill")
	assert_eq(fill.bg_color, hud.BAND_COLORS[&"warning"], "barra amarela")
	vitals.set_value(&"satiety", 10)
	assert_eq(hud.bar_band(&"satiety"), &"danger")
	vitals.set_value(&"satiety", 80)
	assert_eq(hud.bar_band(&"satiety"), &"ok")

func test_black_bar_shows_time_left() -> void:
	var survival = level.survival_system
	survival.vitals.set_value(&"hydration", 0)
	survival.vitals.depleted_minutes[&"hydration"] = 1440.0
	assert_eq(hud.bar_band(&"hydration"), &"critical")
	hud._update_countdowns()
	var label : Label = hud.hydration_bar.get_node("Countdown")
	assert_true(label.visible, "contagem aparece")
	assert_eq(label.text, hud.get_script().format_remaining(survival.death_minutes(&"hydration") - 1440.0))
	survival.vitals.set_value(&"hydration", 30)
	assert_false(label.visible, "some ao sair do zero")

func test_no_power_warning() -> void:
	tree.root.get_node("ResourceStore").set_amount(&"energy", 0.0)
	clock.set_time(1, 1, 23, 0.0)
	level.survival_system.simulate(1.0)
	assert_true(hud.event_label.visible, "aviso de sem energia")
	assert_true(hud.event_label.get_parsed_text().contains(hud.tr("WARNING_NO_POWER")))
	clock.set_time(1, 1, 8, 0.0)
	level.survival_system.simulate(1.0)
	assert_false(hud.event_label.visible, "some de dia")

func test_construction_card_summary() -> void:
	var S = Construction.State
	var panel = level.constructions_panel
	add_construction(level, &"solar_panel", S.ACTIVE)
	add_construction(level, &"solar_panel", S.ACTIVE)
	var building = add_construction(level, &"solar_panel", S.PENDING)
	building.build_progress = building.get_build_time() * 0.4
	var broken = add_construction(level, &"solar_panel", S.BROKEN)
	broken.repair_progress = broken.repair_minutes() * 0.5
	var s : Dictionary = panel.summary(&"solar_panel")
	assert_eq(s.ready.count, 2, "2 prontas")
	assert_eq([s.building.count, s.building.percent], [1, 40], "1 em obra, 40%")
	assert_eq([s.broken.count, s.broken.percent], [1, 50], "1 quebrada, 50% consertado")
	assert_false(s.has(&"ready") and panel.summary(&"hydroponics").size() > 0, "tipo sem construções não tem resumo")
	panel.refresh()
	var text : String = panel.cards[&"solar_panel"].status_label.text
	assert_true(text.contains(panel.tr("CONS_STATUS_READY") % 2), "texto das prontas no card")

## QA #11: painel opaco entre as barras do HUD, sem sobreposição e com as setas alinhadas.
func test_synthesizer_panel_fits_between_huds() -> void:
	const FREE_AREA := Rect2(94, 58, 1058, 470) # entre status, topo e barra de recursos
	var previous := TranslationServer.get_locale()
	var synth = level.synthesizer_panel
	add_construction(level, &"synthesizer", Construction.State.ACTIVE)
	gm.synthesizer_requested = true
	var panel : PanelContainer = synth.get_node("Center/Panel")
	var store = tree.root.get_node("ResourceStore")
	for locale in ["en", "pt_BR", "cmn", "es", "ru"]:
		TranslationServer.set_locale(locale)
		for stock in [9999.0, 0.0]:
			for id in [&"water", &"hydrogen", &"oxygen", &"energy"]:
				store.set_amount(id, stock)
			for id in synth.rows:
				synth.rows[id].set_amount(9999.0)
			await wait_frames(4)
			assert_true(synth.visible, "painel aberto")
			assert_true(FREE_AREA.encloses(panel.get_global_rect()), "%s: %s sobre o HUD" % [locale, panel.get_global_rect()])
			for box in panel.find_children("*", "BoxContainer", true, false):
				var children : Array = box.get_children()
				for i in children.size():
					var rect : Rect2 = children[i].get_global_rect()
					assert_true(panel.get_global_rect().encloses(rect), "%s: %s sai do painel" % [locale, children[i].name])
					for k in i:
						assert_false(rect.intersects(children[k].get_global_rect()), "%s: %s sobre %s" % [locale, children[i].name, children[k].name])
			var arrows : Array = panel.find_children("Arrow", "TextureRect", true, false)
			assert_eq(arrows.size(), 3, "uma seta por conversão")
			for arrow in arrows:
				assert_almost(arrow.global_position.x, arrows[0].global_position.x, "%s: setas alinhadas" % locale)
	gm.synthesizer_requested = false
	TranslationServer.set_locale(previous)

## B46: pane ou quebra fecha o painel; e uma coisa por vez, como nos estudos.
func test_synthesizer_closes_when_unavailable_and_keeps_the_player_busy() -> void:
	var c := add_construction(level, &"synthesizer", Construction.State.ACTIVE)
	for stop in [c.set_halted.bind(true), c.break_down, hud._on_construction_button_pressed, hud._on_studies_button_pressed]:
		c.halted = false
		c.state = Construction.State.ACTIVE
		c._on_open_pressed()
		await wait_frames(2)
		assert_true(level.synthesizer_panel.visible, "abriu")
		assert_false(level.player.can_walk(), "não anda usando o sintetizador")
		stop.call()
		await wait_frames(2)
		assert_false(level.synthesizer_panel.visible, "fechou: %s" % stop.get_method())
		assert_true(level.player.can_walk(), "livre de novo")

const LOCALES := ["en", "pt_BR", "cmn", "es", "ru"]

func test_hud_is_visible_when_the_level_starts() -> void:
	assert_true(hud.visible, "HUD aparece mesmo salvo oculto na cena")

## Nada vaza da barra de cima e ela não cobre o botão de entrar no foguete.
func test_top_bar_holds_its_content_in_every_language() -> void:
	var before := TranslationServer.get_locale()
	var bar : Control = hud.get_node("TopBarArea/TopBar")
	var enter : Control = level.get_node("SpaceShuttle/CanInteractUI/EnterShipButton")
	for locale in LOCALES:
		TranslationServer.set_locale(locale)
		await wait_frames(3)
		var rect := bar.get_global_rect()
		assert_almost(rect.get_center().x, 589.0, "%s: centrada sobre a barra de recursos" % locale, 1.0)
		assert_true(rect.position.x >= 94.0 and rect.end.x <= 1152.0, "%s: barra na tela %s" % [locale, rect])
		for child : Control in bar.get_node("Row").get_children():
			assert_true(rect.encloses(child.get_global_rect()), "%s: %s dentro da barra" % [locale, child.name])
		assert_true(rect.end.y <= enter.get_global_rect().position.y, "%s: não cobre Entrar (%s, %s)" % [locale, rect.end.y, enter.get_global_rect()])
	TranslationServer.set_locale(before)

func test_takeoff_panel_fits_between_huds() -> void:
	var previous := TranslationServer.get_locale()
	var panel : TakeoffPanel = level.takeoff_panel
	var box : Control = panel.get_node("Center/Panel")
	var store = tree.root.get_node("ResourceStore")
	panel.show()
	for locale in LOCALES:
		TranslationServer.set_locale(locale)
		for stock in [9999.0, 0.0]:
			store.set_amount(&"metal", stock)
			store.set_amount(&"hydrogen", stock)
			await wait_frames(4)
			var rect := box.get_global_rect()
			assert_true(Rect2(94, 58, 1058, 470).encloses(rect), "%s: %s" % [locale, rect])
			for kind in panel.rows:
				var row := panel.rows[kind]
				assert_almost(row.mark.global_position.x, panel.rows[&"nozzle"].mark.global_position.x, "%s %s: colunas alinhadas" % [locale, kind])
	TranslationServer.set_locale(previous)

