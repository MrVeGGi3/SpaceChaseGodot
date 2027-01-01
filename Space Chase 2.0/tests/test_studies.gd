extends TestCase
## Telas de estudo: dados dos .tres, textos, tempo até o nível e navegação.

var level : Node

func before_each() -> void:
	level = await load_level(true)

func after_each() -> void:
	if is_instance_valid(level):
		level.queue_free()
		await wait_frames(1)

func _panels() -> Array:
	return [level.metallurgy_panel, level.botany_panel, level.electronics_panel]

## B45: o painel usava uma cópia antiga da tabela (Eletrônica até 1440 min).
func test_bonus_comes_from_the_data() -> void:
	var electronics = level.electronics_panel
	for expected in [80.0, 160.0, 200.0, 240.0, 288.0]:
		electronics.level_up()
		assert_almost(electronics.bonus, expected, "Eletrônica nível %d" % electronics.level)
	electronics.from_dict({"level": 5, "bonus": 1440.0})
	assert_almost(electronics.bonus, 288.0, "save antigo volta para a faixa")

func test_time_to_next_level_counts_the_focus() -> void:
	var p = level.botany_panel
	p.xp = 1400.0
	assert_almost(p.minutes_to_next_level(), 40.0, "antes do foco, 1 XP por minuto")
	p.xp = 0.0
	assert_almost(p.minutes_to_next_level(), 50.0 + 1390.0 / 2.0, "depois do foco, 2 por minuto")
	p.show()
	p._on_time_tick(50.0)
	assert_true(p.has_focus_boost())
	var before : float = p.xp
	p._on_time_tick(10.0)
	assert_almost(p.xp - before, 20.0, "XP em dobro")

func test_texts_and_fit_in_all_languages() -> void:
	var previous := TranslationServer.get_locale()
	var free_area := Rect2(94, 60, 1058, 470)
	for locale in ["en", "pt_BR", "cmn", "es", "ru"]:
		TranslationServer.set_locale(locale)
		level.studies_panel.show()
		await wait_frames(3)
		var box : Rect2 = level.studies_panel.get_node("Center/Panel").get_global_rect()
		assert_true(free_area.encloses(box), "%s: lista %s" % [locale, box])
		level.studies_panel.hide()
		for p in _panels():
			for key in [p.title_key(), p.description_key()]:
				assert_true(tr(key) != key, "%s sem %s" % [locale, key])
			for lv in [0, 1, 5]:
				p.from_dict({"level": lv, "bonus": 999.0})
				p.show()
				await wait_frames(3)
				box = p.get_node("Center/Panel").get_global_rect()
				assert_true(free_area.encloses(box), "%s: %s nível %d %s" % [locale, p.name, lv, box])
				assert_false("%" in p.current_effects_text.text + p.next_level_effects_text.text, "%s: texto com %%" % locale)
				assert_eq(p.focus_bar.visible, lv < 5, "foco some no nível máximo")
				p.hide()
	TranslationServer.set_locale(previous)

func test_top_bar_opens_one_panel_at_a_time() -> void:
	var hud = level.status_hud
	level.botany_panel.show()
	hud._on_studies_button_pressed()
	assert_false(level.studies_panel.visible, "já está estudando")
	hud._on_construction_button_pressed()
	assert_false(level.botany_panel.visible, "abrir Obras encerra o estudo")
	assert_false(tree.root.get_node("GameManager").studying, "e libera o Barry")
	hud._on_studies_button_pressed()
	assert_true(level.studies_panel.visible)
	assert_false(level.constructions_panel.visible, "abrir Estudos fecha Obras")
