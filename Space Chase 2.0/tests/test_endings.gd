extends TestCase
## Decolagem (fig. 2.12) e finais: janela do que falta, sequência de decolagem,
## final por dificuldade, estatísticas e finais desbloqueados.

var level : Node
var gm : Node
var store : Node

func before_each() -> void:
	gm = tree.root.get_node("GameManager")
	store = tree.root.get_node("ResourceStore")
	level = await load_level(true)
	tree.root.get_node("TimeManager").paused = true

func after_each() -> void:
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
	var cockpit = level.cockpit
	cockpit._on_take_off_button_pressed()
	assert_true(cockpit.missing_panel.visible, "janela do que falta")
	assert_false(cockpit.is_launching)
	assert_false(level.end_screen.visible, "não vence")
	assert_eq(cockpit._missing_list.get_child_count(), 4, "4 condições listadas")
	assert_true(cockpit._missing_list.get_child(0).text.begins_with("✘"))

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
