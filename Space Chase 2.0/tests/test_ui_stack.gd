extends TestCase
## UIStack: ESC fecha o painel do topo; pausa só com a pilha vazia (B15).

var level : Node
var stack : Node

func before_each() -> void:
	stack = tree.root.get_node("UIStack")

func after_each() -> void:
	if level:
		await free_level(level)
		level = null

func _esc() -> void:
	var ev := InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.pressed = true
	tree.root.push_input(ev)
	var up := ev.duplicate()
	up.pressed = false
	tree.root.push_input(up)
	await wait_frames(1)

func _panel() -> Control:
	var c := Control.new()
	c.visible = false
	tree.root.add_child(c)
	return c

# ---------------------------------------------------------------- unidade

func test_esc_closes_top_then_emits_empty() -> void:
	var a := _panel()
	var b := _panel()
	stack.register(a)
	stack.register(b)
	assert_true(stack.is_empty(), "registrar escondido não empilha")
	a.show(); b.show()
	assert_eq(stack.top(), b, "último aberto no topo")
	a.show() # reabrir o mesmo não duplica
	a.hide(); a.show()
	assert_eq(stack.top(), a, "reaberto vai ao topo")
	var emitted := [0]
	var on_empty := func(): emitted[0] += 1
	stack.cancel_on_empty.connect(on_empty)
	stack.cancel()
	assert_false(a.visible, "fechou o topo")
	assert_true(b.visible, "o de baixo continua")
	stack.cancel()
	assert_false(b.visible)
	assert_eq(emitted[0], 0, "não emitiu com painel aberto")
	stack.cancel()
	assert_eq(emitted[0], 1, "pilha vazia emite")
	stack.cancel_on_empty.disconnect(on_empty)
	a.free(); b.free()

func test_close_action_may_keep_panel_open() -> void:
	var a := _panel()
	var inner := [true]
	stack.register(a, func():
		if inner[0]:
			inner[0] = false
		else:
			a.hide())
	a.show()
	stack.cancel()
	assert_true(a.visible and stack.top() == a, "fechou só o interno")
	stack.cancel()
	assert_false(a.visible, "segundo ESC fecha o painel")
	a.free()

func test_freed_panel_leaves_stack() -> void:
	var a := _panel()
	stack.register(a)
	a.show()
	a.free()
	assert_true(stack.is_empty())

# ---------------------------------------------------------------- no nível

func test_esc_toggles_pause_when_nothing_open() -> void:
	level = await load_level(true)
	await _esc()
	assert_true(level.pause_menu.visible and tree.paused, "ESC abre a pausa")
	await _esc()
	assert_false(level.pause_menu.visible or tree.paused, "ESC fecha a pausa")

func test_esc_closes_panel_without_pausing() -> void:
	level = await load_level(true)
	level.constructions_panel.show()
	await _esc()
	assert_false(level.constructions_panel.visible, "fechou construções")
	assert_false(level.pause_menu.visible or tree.paused, "não pausou (B15)")

func test_esc_walks_back_study_panels() -> void:
	level = await load_level(true)
	level.studies_panel.show()
	level.studies_panel._on_botany_button_pressed()
	assert_true(level.botany_panel.visible)
	await _esc()
	assert_false(level.botany_panel.visible, "fechou botânica")
	assert_true(level.studies_panel.visible, "voltou para a lista de estudos")
	await _esc()
	assert_false(level.studies_panel.visible)
	assert_false(tree.paused, "não pausou")

func test_esc_from_save_screen_returns_to_pause() -> void:
	level = await load_level(true)
	await _esc()
	level.pause_menu._on_save_game_pressed()
	assert_true(level.save_load_panel.visible and not level.pause_menu.visible)
	await _esc()
	assert_false(level.save_load_panel.visible, "fechou slots")
	assert_true(level.pause_menu.visible and tree.paused, "voltou à pausa")
	await _esc()
	assert_false(tree.paused, "saiu da pausa")

func test_esc_cancels_placement_first() -> void:
	level = await load_level(true)
	ResourceStore.set_amount(&"metal", 9999)
	var placer = level.get_node("BuildPlacer")
	assert_true(placer.start(&"solar_panel"), "entrou em colocação")
	await _esc()
	assert_false(placer.is_placing(), "ESC cancelou a colocação")
	assert_false(tree.paused, "não pausou")

func test_no_pause_after_game_over() -> void:
	level = await load_level(true)
	tree.root.get_node("GameManager").is_game_over = true
	await _esc()
	assert_false(level.pause_menu.visible, "sem pausa no game over")
	tree.root.get_node("GameManager").is_game_over = false

func test_main_menu_esc_closes_slots_and_options() -> void:
	level = load("res://ui/menus/main_menu/main_menu.tscn").instantiate()
	tree.root.add_child(level)
	await wait_frames(2)
	level._on_start_new_game_pressed()
	var slots = level.slot_select_screen
	assert_true(slots.visible)
	slots._on_save_1_pressed()
	assert_true(slots.new_game_window.visible, "confirmação aberta")
	await _esc()
	assert_false(slots.new_game_window.visible, "ESC fecha a confirmação")
	assert_true(slots.visible, "slots continuam abertos")
	await _esc()
	assert_false(slots.visible, "ESC fecha os slots")
	assert_true(level.menu_buttons.visible, "botões do menu de volta")
	level._on_options_pressed()
	await _esc()
	assert_false(level.options_menu.visible, "ESC fecha opções")

func test_esc_in_game_confirmation_windows() -> void:
	level = await load_level(true)
	await _esc() # pausa
	level.pause_menu._on_main_menu_pressed()
	assert_true(level.pause_menu.go_main_menu_window.visible)
	await _esc()
	assert_false(level.pause_menu.go_main_menu_window.visible, "fechou 'voltar ao menu?'")
	assert_true(level.pause_menu.visible and tree.paused, "continua pausado")
	level.pause_menu._on_save_game_pressed()
	var screen = level.save_load_panel
	screen._on_save_1_pressed()
	assert_true(screen.save_load_window.visible)
	await _esc()
	assert_false(screen.save_load_window.visible, "fechou a confirmação de salvar")
	assert_true(screen.visible, "slots continuam")
	await _esc()
	assert_true(level.pause_menu.visible, "voltou à pausa")

## QA #7: ESC no meio do zoom fecha o radar; reabrir termina no tamanho cheio.
func test_esc_closes_radar_while_opening() -> void:
	level = await load_level(true)
	var radar = level.radar_conditions_list
	level.cockpit._on_cockpit_pressed()
	assert_true(radar.visible, "radar aberto")
	await _esc()
	await wait_frames(3)
	assert_false(radar.visible, "ESC fechou o radar")
	assert_false(tree.paused, "não pausou")
	level.cockpit._on_cockpit_pressed()
	radar.radar_conditions_animation_player.advance(1.0)
	assert_true(radar.visible, "reabriu")
	assert_eq(radar.scale, Vector2.ONE)
	assert_eq(radar.position, Vector2.ZERO)
	assert_true(level.takeoff_panel.visible, "o painel abre depois do zoom")
	await _esc()
	assert_false(level.takeoff_panel.visible, "ESC fecha o painel")
	radar.radar_conditions_animation_player.advance(0.6)
	assert_false(radar.visible, "e o radar volta para a cabine")
	assert_false(tree.paused, "não pausou")
