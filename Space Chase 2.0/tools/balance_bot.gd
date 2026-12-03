extends RefCounted
## Simulação de balanceamento (Fase 4): um bot joga a partida real, sem janela,
## com uma estratégia simples e razoável, e relata quando vence ou do que morre.
##
## Rodado por tools/balance_runner.gd. Uso (pela raiz do repositório): tools/simulate.sh [dificuldades] [sementes] [dias]
##   ex.: tools/simulate.sh moderate,realistic 5 120
##
## Estratégia do bot (sem estudos, sem o loop combustão/eletrólise):
## - dentro da nave: come, bebe e ouve música abaixo de 50; dorme com descanso < 25;
## - constrói na ordem de BUILD_ORDER quando tem metal (no máximo 2 obras abertas);
## - trabalha fora em blocos (até o tanque de O₂ pedir volta), na obra mais urgente;
## - põe todos os robôs livres em consertos e obras;
## - coleta tudo, deposita metal (acima da reserva) no bico/reator e H₂ no combustível;
## - eletrólise com a energia e a água acima das reservas.

const LEVEL := "res://levels/main_level.tscn"
const BUILD_ORDER : Array[StringName] = [
	&"solar_panel", &"miner_robot", &"hydroponics", &"repair_robot", &"solar_panel",
	&"repair_robot", &"synthesizer", &"miner_robot", &"repair_robot", &"solar_panel",
	&"repair_robot", &"water_condenser", &"miner_robot", &"repair_robot", &"solar_panel",
	&"repair_robot", &"repair_robot", &"hydroponics", &"solar_panel", &"repair_robot",
	&"repair_robot", &"miner_robot", &"miner_robot",
]
## Abaixo disto o bot faz eletrólise para repor O₂ antes de juntar H₂.
const OXYGEN_LOW := 1500.0
const MAX_OPEN_WORKS := 2
const WORK_BLOCK_MINUTES := 240.0
const METAL_RESERVE := 160.0
const WATER_RESERVE := 300.0
const ENERGY_RESERVE := 60.0
const CHECKPOINT_DAYS := [5, 10, 20, 30, 45, 60, 90, 120]

var gm : Node
var clock : Node
var store : Node
var cs : Node
var level : Node
var survival : SurvivalSystem
var vitals : Vitals
var _order_index := 0
var _death_reason := &""
var _electrolysis : SynthesisRecipe = load("res://data/synthesis/electrolysis.tres")

var tree : SceneTree

## Chamado por tools/balance_runner.gd depois que os autoloads existem.
func run(scene_tree : SceneTree) -> void:
	tree = scene_tree
	var root := tree.root
	gm = root.get_node("GameManager")
	clock = root.get_node("TimeManager")
	store = root.get_node("ResourceStore")
	cs = root.get_node("ConstructionSystem")
	var args := OS.get_cmdline_user_args()
	var difficulties := (args[0] if args.size() > 0 and args[0] != "" else "relax,moderate,realistic,interstellar").split(",")
	var seeds := int(args[1]) if args.size() > 1 else 3
	var max_days := int(args[2]) if args.size() > 2 else 120
	print("# Simulação de balanceamento — %d sementes, até %d dias\n" % [seeds, max_days])
	for difficulty in difficulties:
		print("## %s\n" % difficulty)
		print("| semente | resultado | dia | metal | água | energia | H₂ | orgânicos | O₂ | robôs | bico | reator | combustível |")
		print("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
		for s in seeds:
			await _play(difficulty, s + 1, max_days)
		print("")

func _play(difficulty : String, run_seed : int, max_days : int) -> void:
	seed(run_seed)
	gm.difficulty = difficulty
	gm.is_new_game = true
	level = load(LEVEL).instantiate()
	tree.root.add_child(level)
	for i in 3:
		await tree.process_frame
	clock.paused = true
	level.event_director.rng.seed = run_seed
	survival = level.survival_system
	vitals = survival.vitals
	_order_index = 0
	_death_reason = &""
	survival.game_over.connect(func(r): _death_reason = r)
	var checkpoints := CHECKPOINT_DAYS.duplicate()
	var result := "tempo esgotado"
	while true:
		var day : int = clock.days_survived() - 1
		while not checkpoints.is_empty() and day >= checkpoints[0]:
			_print_row(run_seed, "(dia %d)" % checkpoints.pop_front(), day)
		if _death_reason != &"":
			result = "**morte: %s**" % _death_reason
			break
		if gm.get_win_game_status():
			result = "**vitória**"
			break
		if day >= max_days:
			break
		_step()
	_print_row(run_seed, result, clock.days_survived() - 1)
	level.queue_free()
	await tree.process_frame
	await tree.process_frame
	gm.is_game_over = false

# --- um passo de decisão -----------------------------------------------------------

func _step() -> void:
	_go_inside()
	_take_care()
	if vitals.value(&"rest") < 25.0:
		survival.sleep()
		return
	_manage_base()
	var target := _pick_work()
	if target == null:
		clock.advance(60.0)
		return
	_work_on(target)

func _go_inside() -> void:
	gm.is_player_outside = false
	if not vitals.is_full(&"oxygen_tank"):
		clock.advance(20.0)

func _take_care() -> void:
	for i in 2:
		if vitals.value(&"hydration") < 50.0:
			survival.drink()
		if vitals.value(&"satiety") < 50.0:
			survival.eat()
	if vitals.value(&"sanity") < 50.0:
		survival.play_music()

func _manage_base() -> void:
	for c in cs.placed():
		if c.data.production and not c.data.production.auto_deposit and c.stored > 0.0:
			c.collect()
	_place_next()
	_assign_robots()
	_synthesize()
	_deposit()

func _place_next() -> void:
	var open : int = cs.placed().filter(func(c): return c.state in [Construction.State.PENDING, Construction.State.BUILDING]).size()
	while _order_index < BUILD_ORDER.size() and open < MAX_OPEN_WORKS:
		var id := BUILD_ORDER[_order_index]
		if cs.is_at_limit(id):
			_order_index += 1
			continue
		if not cs.can_build(id):
			return
		var c : Construction = cs.create(id)
		level.add_child(c)
		c.position = Vector2(200 + 80 * (cs.count(&"") % 12), 200 + 80 * (cs.count(&"") / 12))
		c.place()
		_order_index += 1
		open += 1

func _needs_work() -> Array:
	var list : Array = cs.placed().filter(func(c): return c.needs_work())
	# Consertos primeiro, depois obras, na ordem de colocação.
	list.sort_custom(func(a, b): return int(a.state in [Construction.State.BROKEN, Construction.State.REPAIRING]) > int(b.state in [Construction.State.BROKEN, Construction.State.REPAIRING]))
	return list

func _assign_robots() -> void:
	var works := _needs_work()
	var i := 0
	while cs.free_robots() > 0 and not works.is_empty():
		cs.assign_robot(works[i % works.size()])
		i += 1

func _pick_work() -> Construction:
	var works := _needs_work()
	return works[0] if not works.is_empty() else null

func _work_on(c : Construction) -> void:
	gm.is_player_outside = true
	c._on_body_entered(level.player)
	c.start_work()
	# Volta antes do tanque acabar (perde 0,27/min × dificuldade).
	var loss : float = survival.config.oxygen_tank_loss_outside * gm.difficulty_profile().oxygen_tank_loss
	var minutes := minf(WORK_BLOCK_MINUTES, vitals.value(&"oxygen_tank") / loss * 0.85)
	clock.advance(maxf(minutes, 10.0))
	if is_instance_valid(c) and c.player_inside:
		c._on_body_exited(level.player)
	gm.is_player_outside = false

func _synthesize() -> void:
	var synth : Array = cs.placed(&"synthesizer").filter(func(c): return c.can_open())
	if synth.is_empty():
		return
	var water : float = store.amount(&"water") - WATER_RESERVE
	var energy : float = store.amount(&"energy") - ENERGY_RESERVE
	var amount := minf(water, energy / _electrolysis.inputs[&"energy"])
	# Com O₂ baixo, toda a energia vai para a eletrólise (O₂ é o que mata primeiro).
	if store.amount(&"oxygen") > OXYGEN_LOW and _order_index < BUILD_ORDER.size():
		amount = minf(amount, 50.0)
	if amount >= 1.0:
		store.try_exchange(_electrolysis.scaled_inputs(amount), _electrolysis.scaled_outputs(amount))

func _deposit() -> void:
	if store.amount(&"hydrogen") > 0.0:
		gm.deposit(&"fuel")
	# Metal acima da reserva vai para a nave depois de tudo construído ou com sobra.
	var reserve := METAL_RESERVE if _order_index < BUILD_ORDER.size() else 0.0
	var spare : float = store.amount(&"metal") - reserve
	if spare <= 0.0:
		return
	for kind in [&"nozzle", &"reactor"]:
		var metal : float = store.amount(&"metal")
		store.set_amount(&"metal", minf(metal, spare))
		var used : float = gm.deposit(kind)
		store.set_amount(&"metal", metal - used)
		spare -= used

# --- relatório -----------------------------------------------------------------------

func _print_row(run_seed : int, result : String, day : int) -> void:
	print("| %d | %s | %d | %d | %d | %d | %d | %d | %d | %d/%d | %d/%d | %d/%d | %d/%d |" % [
		run_seed, result, day,
		store.amount(&"metal"), store.amount(&"water"), store.amount(&"energy"),
		store.amount(&"hydrogen"), store.amount(&"organics"), store.amount(&"oxygen"),
		cs.ready_count(&"repair_robot"), gm.REPAIR_ROBOTS_GOAL,
		gm.nozzle_metal, gm.NOZZLE_METAL_GOAL, gm.reactor_metal, gm.REACTOR_METAL_GOAL,
		gm.fuel_h2, gm.FUEL_H2_GOAL])
