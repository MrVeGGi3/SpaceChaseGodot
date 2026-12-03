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
	level.get_node("StatusHUD/ToolsControl/ConstructionButton").pressed.emit()
	assert_true(level.constructions_panel.visible, "HUD abre o painel de construções")
	level.get_node("ConstructionsPanel/ConstructButtons/SolarPanelBuild").pressed.emit()
	var placer = level.get_node("BuildPlacer")
	assert_true(placer.is_placing(), "botão Construir entra em colocação")
	if not placer.is_placing():
		return
	# lugar livre longe da nave
	placer.current.global_position = Vector2(64, 64)
	await wait_frames(1)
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
