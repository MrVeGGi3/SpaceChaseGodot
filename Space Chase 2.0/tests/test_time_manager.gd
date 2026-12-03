extends TestCase
## TimeManager: relógio, ticks, velocidade e pausa.

var clock : Node
var ticked := 0.0
var ticks := 0

func before_each() -> void:
	clock = tree.root.get_node("TimeManager")
	clock.set_time(1, 1, 6, 0.0)
	clock.reset_flow()
	clock.paused = true # isola o teste do avanço por frame
	clock.tick.connect(_on_tick)

func after_each() -> void:
	clock.tick.disconnect(_on_tick)
	clock.reset_flow()

func _on_tick(minutes : float) -> void:
	ticked += minutes
	ticks += 1

func test_advance_crosses_day_and_month() -> void:
	clock.set_time(1, 30, 23, 0.0)
	clock.advance(800.0)
	assert_eq([clock.day, clock.month, clock.hour, int(clock.minute)], [1, 2, 12, 20])

func test_advance_emits_bounded_ticks() -> void:
	clock.advance(95.0)
	assert_almost(ticked, 95.0, "soma dos ticks")
	assert_eq(ticks, 10, "passos de até 10 min")

func test_speed_levels() -> void:
	assert_eq(clock.speed, 1.0)
	for expected in [2.0, 4.0, 8.0, 1.0]:
		clock.cycle_speed()
		assert_eq(clock.speed, expected)
	clock.speed_index = 99
	assert_eq(clock.speed, 8.0, "limite máximo")

func test_paused_does_not_advance() -> void:
	var before : float = clock.minute
	await wait_frames(3)
	assert_eq(clock.minute, before, "pausado")
	assert_eq(ticks, 0)

func test_unpaused_advances_with_speed() -> void:
	clock.speed_index = 3
	clock.paused = false
	await wait_frames(5)
	assert_true(ticked > 0.0, "avançou")
	assert_true(ticks >= 4, "um tick por frame")

func test_hour_and_day_signals() -> void:
	var hours := []
	var days := []
	var on_hour := func(h): hours.append(h)
	var on_day := func(d): days.append(d)
	clock.hour_changed.connect(on_hour)
	clock.day_changed.connect(on_day)
	clock.set_time(1, 1, 22, 30.0)
	clock.advance(120.0)
	clock.hour_changed.disconnect(on_hour)
	clock.day_changed.disconnect(on_day)
	assert_eq(hours, [23, 0])
	assert_eq(days, [2])

func test_save_dict_roundtrip() -> void:
	clock.set_time(3, 12, 17, 42.5)
	var data : Dictionary = clock.to_dict()
	clock.set_time(1, 1, 0, 0.0)
	clock.from_dict(JSON.parse_string(JSON.stringify(data)))
	assert_eq([clock.month, clock.day, clock.hour, clock.minute], [3, 12, 17, 42.5])

func test_constructions_simulate_by_tick() -> void:
	var level = await load_level(true)
	clock.paused = true
	var icm = tree.root.get_node("InstantiateConstructionsManager")
	var hydro = icm.HIDROPONICS.instantiate()
	level.add_child(hydro)
	hydro.is_instancied = true
	hydro.is_in_construction = true
	clock.advance(30.0)
	assert_almost(hydro.time_constructed, 30.0, "obra avança com o relógio, não com o frame")
	await free_level(level)
