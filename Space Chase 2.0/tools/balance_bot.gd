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
## - eletrólise com a energia e a água acima das reservas;
## - conserta o vazamento de O₂ assim que tiver metal; estufas primeiro se o O₂ acabar.
##
## Perfis (4º argumento): "perfeito" faz tudo acima na hora; "medio" imita um jogador
## comum — demora 2–10 h para notar o vazamento, não guarda metal para ele, só
## percebe o O₂ acabando com 2 dias de folga, esquece robôs livres metade das vezes,
## às vezes fica à toa 1–3 h e cuida das necessidades só abaixo de 35.

const LEVEL := "res://levels/main_level.tscn"
const BUILD_ORDER : Array[StringName] = [
	&"solar_panel", &"hydroponics", &"hydroponics", &"miner_robot", &"repair_robot",
	&"solar_panel", &"hydroponics", &"repair_robot", &"synthesizer", &"miner_robot",
	&"repair_robot", &"water_condenser", &"solar_panel", &"repair_robot", &"miner_robot",
	&"repair_robot", &"solar_panel", &"repair_robot", &"hydroponics", &"repair_robot",
	&"repair_robot", &"repair_robot", &"miner_robot", &"miner_robot", &"hydroponics",
]
## Abaixo disto o bot faz eletrólise para repor O₂ antes de juntar H₂.
const OXYGEN_LOW := 1500.0
const MAX_OPEN_WORKS := 2
## Metal guardado para o conserto do vazamento de O₂ (20 kg).
const LEAK_RESERVE := 20.0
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
var average := false
var rng := RandomNumberGenerator.new()
## Imprevisto com conserto -> minuto (relógio do EventDirector) em que o jogador nota.
var _noticed_at : Dictionary = {}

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
	average = args.size() > 3 and args[3] == "medio"
	print("# Simulação de balanceamento — jogador %s, %d sementes, até %d dias\n" % ["médio" if average else "perfeito", seeds, max_days])
	for difficulty in difficulties:
		print("## %s\n" % difficulty)
		print("| semente | resultado | dia | metal | água | energia | H₂ | orgânicos | O₂ | robôs | bico | reator | combustível |")
		print("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
		for s in seeds:
			await _play(difficulty, s + 1, max_days)
		print("")

func _play(difficulty : String, run_seed : int, max_days : int) -> void:
	seed(run_seed)
	rng.seed = run_seed * 7919
	_noticed_at.clear()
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
	if average and rng.randf() < 0.15:
		clock.advance(rng.randf_range(60.0, 180.0))
		return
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
	var low := 35.0 if average else 50.0
	for i in 2:
		if vitals.value(&"hydration") < low:
			survival.drink()
		if vitals.value(&"satiety") < low:
			survival.eat()
	if vitals.value(&"sanity") < low:
		survival.play_music()

func _manage_base() -> void:
	# Vazamento de O₂ só acaba com conserto (20 kg de metal).
	# Imprevistos que só acabam com conserto (vazamento, recicladora).
	var director : EventDirector = level.event_director
	for id in _noticed_at.keys():
		if not director.is_active(id):
			_noticed_at.erase(id)
	for event in director.repairable_active():
		if not _noticed_at.has(event.id):
			_noticed_at[event.id] = director.elapsed_minutes + (rng.randf_range(120.0, 600.0) if average else 0.0)
		if director.elapsed_minutes >= _noticed_at[event.id] and director.can_repair(event.id):
			director.repair(event.id)
	for c in cs.placed():
		if c.data.production and not c.data.production.auto_deposit and c.stored > 0.0:
			c.collect()
	_place_next()
	_assign_robots()
	_synthesize()
	_deposit()

func _place_next() -> void:
	var open : int = cs.placed().filter(func(c): return c.state in [Construction.State.PENDING, Construction.State.BUILDING]).size()
	# O₂ para menos de 4 dias: estufas antes de tudo (até o limite).
	if _oxygen_days() < (2.0 if average else 4.0) and _can_build(&"hydroponics") and open < MAX_OPEN_WORKS + 1:
		_place(&"hydroponics")
		open += 1
	# Lista acabou: completa os robôs de conserto da vitória.
	if _order_index >= BUILD_ORDER.size() and open < MAX_OPEN_WORKS \
			and cs.count(&"repair_robot") < gm.REPAIR_ROBOTS_GOAL and _can_build(&"repair_robot"):
		_place(&"repair_robot")
		return
	while _order_index < BUILD_ORDER.size() and open < MAX_OPEN_WORKS:
		var id := BUILD_ORDER[_order_index]
		if cs.is_at_limit(id):
			_order_index += 1
			continue
		if not _can_build(id):
			return
		_place(id)
		_order_index += 1
		open += 1

## Constrói só se sobrar metal para consertar um vazamento de O₂ (quando o modo tem).
func _can_build(id : StringName) -> bool:
	if not cs.can_build(id):
		return false
	var keep := LEAK_RESERVE if gm.difficulty_profile().max_event_severity >= 2 and not average else 0.0
	return store.amount(&"metal") - cs.data(id).cost.get(&"metal", 0.0) >= keep

func _place(id : StringName) -> void:
	var c : Construction = cs.create(id)
	level.add_child(c)
	c.position = Vector2(200 + 80 * (cs.count(&"") % 12), 200 + 80 * (cs.count(&"") / 12))
	c.place()

## Dias de O₂ no estoque no ritmo de ~350 L/dia × gasto da dificuldade.
func _oxygen_days() -> float:
	return store.amount(&"oxygen") / (350.0 * gm.difficulty_profile().resource_use)

func _needs_work() -> Array:
	var list : Array = cs.placed().filter(func(c): return c.needs_work())
	# Consertos primeiro, depois obras, na ordem de colocação.
	list.sort_custom(func(a, b): return int(a.state in [Construction.State.BROKEN, Construction.State.REPAIRING]) > int(b.state in [Construction.State.BROKEN, Construction.State.REPAIRING]))
	return list

func _assign_robots() -> void:
	if average and rng.randf() < 0.5:
		return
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
	# Metal só vai para a nave com 2 mineradores prontos; acima da reserva das obras.
	if cs.ready_count(&"miner_robot") < 2:
		return
	# Sempre sobra metal para consertar um vazamento de O₂.
	var reserve := METAL_RESERVE if _order_index < BUILD_ORDER.size() else LEAK_RESERVE * 2.0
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
