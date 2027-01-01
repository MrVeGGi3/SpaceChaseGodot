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
	synth._on_hydrogen_input_text_changed("2") # combustão: 2 L H2 → 4 A/h
	synth.convert_materials()
	assert_almost(store.amount(&"hydrogen"), 8.0, "combustão gasta H2")
	assert_almost(store.amount(&"energy"), 1004.0, "combustão gera energia")
	synth._on_water_input_text_changed("4") # eletrólise: 4 L água + 12 A/h → 4 L H2 + 2 L O2
	synth.convert_materials()
	assert_almost(store.amount(&"water"), 6.0)
	assert_almost(store.amount(&"hydrogen"), 12.0, "eletrólise gera H2")
	assert_almost(store.amount(&"oxygen"), 2.0)
	assert_almost(store.amount(&"energy"), 1004.0 - 12.0)
	synth._on_hydrogen_input_2_text_changed("2") # síntese: 2 L H2 + 1 L O2 → 2 L água
	synth.convert_materials()
	assert_almost(store.amount(&"hydrogen"), 10.0, "síntese gasta H2")
	assert_almost(store.amount(&"oxygen"), 1.0)
	assert_almost(store.amount(&"water"), 8.0)
	await free_level(level)

## B35: o painel tinha taxas próprias e o ciclo água → H2 → energia dava lucro.
func test_synthesizer_loop_loses_energy() -> void:
	var level = await load_level(true)
	var synth = level.synthesizer_panel
	store.set_all({&"oxygen": 0, &"hydrogen": 0, &"energy": 100, &"metal": 0, &"water": 10, &"organics": 0})
	synth._on_water_input_text_changed("10")
	synth.convert_materials()
	synth._on_hydrogen_input_text_changed("10")
	synth.convert_materials()
	assert_almost(store.amount(&"hydrogen"), 0.0)
	assert_almost(store.amount(&"energy"), 90.0, "gasta 30, devolve 20")
	await free_level(level)

func test_synthesizer_ignores_negative_and_empty_input() -> void:
	var level = await load_level(true)
	var synth = level.synthesizer_panel
	store.set_all({&"oxygen": 10, &"hydrogen": 10, &"energy": 10, &"metal": 0, &"water": 10, &"organics": 0})
	var before : Dictionary = store.to_dict()
	assert_false(synth.can_convert(), "nada preenchido")
	for handler in [synth._on_hydrogen_input_text_changed, synth._on_water_input_text_changed,
			synth._on_hydrogen_input_2_text_changed, synth._on_oxygen_input_text_changed]:
		handler.call("-5")
		assert_false(synth.can_convert(), "%s com negativo" % handler.get_method())
		synth.convert_materials()
	assert_eq(store.to_dict(), before)
	await free_level(level)

func test_synthesizer_oxygen_fills_hydrogen_and_water() -> void:
	var level = await load_level(true)
	var synth = level.synthesizer_panel
	synth.oxygen_input.text = "1."
	synth._on_oxygen_input_text_changed("1.")
	await wait_frames(2)
	assert_eq(synth.oxygen_input.text, "1.", "não reescreve o que está sendo digitado")
	assert_almost(synth.hydrogen_input_2.text.to_float(), 2.0)
	assert_almost(synth.water_output.text.to_float(), 2.0)
	synth.reset_values()
	assert_eq([synth.oxygen_input.text, synth.hydrogen_input_2.text], ["", ""])
	assert_almost(synth.water_output.text.to_float(), 0.0)
	await free_level(level)
