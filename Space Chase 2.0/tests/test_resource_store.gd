extends TestCase
## ResourceStore: estoque, custos, trocas e sinal.

var store : Node
var events := []

func before_each() -> void:
	store = tree.root.get_node("ResourceStore")
	store.set_all({&"oxygen": 0, &"hydrogen": 0, &"energy": 0, &"metal": 0, &"water": 0, &"organics": 0})
	store.changed.connect(_on_changed)

func after_each() -> void:
	store.changed.disconnect(_on_changed)

func _on_changed(id, value) -> void:
	events.append([id, value])

func test_floor_at_zero() -> void:
	store.add(&"water", -50.0)
	assert_eq(store.amount(&"water"), 0.0)
	assert_eq(events, [], "sem mudança, sem sinal")

func test_changed_signal() -> void:
	store.add(&"metal", 12.5)
	assert_eq(events, [[&"metal", 12.5]])

func test_try_spend_all_or_nothing() -> void:
	store.set_all({&"metal": 100, &"water": 5})
	assert_false(store.try_spend({&"metal": 50, &"water": 10}), "falta água")
	assert_eq([store.amount(&"metal"), store.amount(&"water")], [100.0, 5.0], "nada foi gasto")
	assert_true(store.try_spend({&"metal": 50, &"water": 5}))
	assert_eq([store.amount(&"metal"), store.amount(&"water")], [50.0, 0.0])

func test_dict_roundtrip() -> void:
	store.set_all({&"oxygen": 10, &"hydrogen": 20, &"energy": 30, &"metal": 40, &"water": 50, &"organics": 60})
	var data : Dictionary = JSON.parse_string(JSON.stringify(store.to_dict()))
	store.set_all({&"oxygen": 0, &"metal": 0})
	store.from_dict(data)
	assert_eq(store.to_dict(), {"oxygen": 10.0, "hydrogen": 20.0, "energy": 30.0, "metal": 40.0, "water": 50.0, "organics": 60.0})

func test_new_game_uses_start_config() -> void:
	var level = await load_level(true)
	var start : GameStartConfig = load("res://data/balance/game_start.tres")
	for id in start.resources:
		assert_almost(store.amount(id), start.resources[id], String(id), 1.0)
	await free_level(level)

## B27: as conversões do sintetizador consomem as entradas e geram as saídas.
func test_synthesizer_conversions() -> void:
	var level = await load_level(true)
	var synth = level.find_children("*", "SynthesizerPanel", true, false)[0]
	store.set_all({&"oxygen": 0, &"hydrogen": 10, &"energy": 1000, &"metal": 0, &"water": 10, &"organics": 0})
	synth.rows[&"combustion"].set_amount(2.0) # combustão: 2 L H2 → 4 A/h
	synth.rows[&"combustion"].convert_materials()
	assert_almost(store.amount(&"hydrogen"), 8.0, "combustão gasta H2")
	assert_almost(store.amount(&"energy"), 1004.0, "combustão gera energia")
	synth.rows[&"electrolysis"].set_amount(4.0) # eletrólise: 4 L água + 12 A/h → 4 L H2 + 2 L O2
	synth.rows[&"electrolysis"].convert_materials()
	assert_almost(store.amount(&"water"), 6.0)
	assert_almost(store.amount(&"hydrogen"), 12.0, "eletrólise gera H2")
	assert_almost(store.amount(&"oxygen"), 2.0)
	assert_almost(store.amount(&"energy"), 1004.0 - 12.0)
	synth.rows[&"water_synthesis"].set_amount(2.0) # síntese: 2 L H2 + 1 L O2 → 2 L água
	synth.rows[&"water_synthesis"].convert_materials()
	assert_almost(store.amount(&"hydrogen"), 10.0, "síntese gasta H2")
	assert_almost(store.amount(&"oxygen"), 1.0)
	assert_almost(store.amount(&"water"), 8.0)
	await free_level(level)

## B35: o painel tinha taxas próprias e o ciclo água → H2 → energia dava lucro.
func test_synthesizer_loop_loses_energy() -> void:
	var level = await load_level(true)
	var synth = level.synthesizer_panel
	store.set_all({&"oxygen": 0, &"hydrogen": 0, &"energy": 100, &"metal": 0, &"water": 10, &"organics": 0})
	synth.rows[&"electrolysis"].set_amount(10.0)
	synth.rows[&"electrolysis"].convert_materials()
	synth.rows[&"combustion"].set_amount(10.0)
	synth.rows[&"combustion"].convert_materials()
	assert_almost(store.amount(&"hydrogen"), 0.0)
	assert_almost(store.amount(&"energy"), 90.0, "gasta 30, devolve 20")
	await free_level(level)

func test_synthesizer_ignores_negative_and_empty_input() -> void:
	var level = await load_level(true)
	store.set_all({&"oxygen": 10, &"hydrogen": 10, &"energy": 10, &"metal": 0, &"water": 10, &"organics": 0})
	var before : Dictionary = store.to_dict()
	for row in level.synthesizer_panel.rows.values():
		for text in ["", "-5", "abc", "inf"]:
			row._on_field_changed(text)
			assert_false(row.can_convert(), "%s com \"%s\"" % [row.name, text])
			row.convert_materials()
	assert_eq(store.to_dict(), before)
	await free_level(level)

func test_synthesizer_row_limits_and_messages() -> void:
	var level = await load_level(true)
	store.set_all({&"oxygen": 0, &"hydrogen": 0, &"energy": 20, &"metal": 0, &"water": 100, &"organics": 0})
	var row : SynthesisRow = level.synthesizer_panel.rows[&"electrolysis"]
	assert_almost(row.max_amount(), 6.66, "20 A/h dão para 6,66 L")
	assert_eq(row.limiting_input(), &"energy")
	row.refresh()
	assert_true(row.message.text.contains(row.tr("ENERGY")), "diz o que limita")
	row.field.text = "1,"
	row._on_field_changed("1,5")
	assert_almost(row.amount, 1.5, "vírgula decimal")
	assert_eq(row.field.text, "1,", "não reescreve o que está sendo digitado")
	row._on_field_changed("50")
	assert_true(row.convert_button.disabled, "não dá para 50 L")
	assert_eq(row.message.text, row.tr("SYNTH_MISSING") % row.tr("ENERGY"))
	row.slider.value = 3.4
	assert_almost(row.amount, 3.0, "controle deslizante em inteiros")
	row.slider.value = row.slider.max_value
	assert_almost(row.amount, 6.66, "no fim, o máximo exato")
	row.max_button.pressed.emit()
	row.convert_button.pressed.emit()
	assert_almost(store.amount(&"hydrogen"), 6.66, "converteu o máximo")
	assert_true(store.amount(&"energy") >= 0.0)
	assert_true(row.message.text.contains(row.tr("HYDROGEN")), "mostra o que rendeu")
	assert_eq(row.amount, 0.0)
	var empty : SynthesisRow = level.synthesizer_panel.rows[&"water_synthesis"]
	store.set_amount(&"oxygen", 0)
	empty.refresh()
	assert_true(empty.max_button.disabled and not empty.slider.editable, "sem oxigênio, nada a escolher")
	await free_level(level)
