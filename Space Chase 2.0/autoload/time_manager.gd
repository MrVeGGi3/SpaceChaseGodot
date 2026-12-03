extends Node
## Relógio do jogo. 1 segundo real = 1 minuto de jogo na velocidade 1×.
## Sistemas de simulação escutam `tick(minutes)` em vez de usar `delta`;
## assim acelerar, pausar ou dormir (advance) afeta só a simulação, não a UI.
## Fica congelado quando a árvore está pausada (menu de pausa, tela de fim).

signal tick(minutes : float)
signal hour_changed(hour : int)
signal day_changed(day : int)
signal speed_changed(speed : float)
signal paused_changed(paused : bool)

const SPEEDS : Array[float] = [1.0, 2.0, 4.0, 8.0]
## Maior passo de simulação; advance() longos são quebrados em passos desse tamanho.
const MAX_TICK_MINUTES := 10.0
const DAYS_PER_MONTH := 30

var month : int = 1
var day : int = 1
var hour : int = 6
var minute : float = 0.0

var speed_index : int = 0:
	set(value):
		speed_index = clampi(value, 0, SPEEDS.size() - 1)
		speed_changed.emit(speed)

var speed : float:
	get:
		return SPEEDS[speed_index]

## Pausa de jogo (botão ⏸ do HUD). Não pausa a árvore: a UI continua viva.
var paused : bool = false:
	set(value):
		if paused == value:
			return
		paused = value
		paused_changed.emit(paused)

func _process(delta : float) -> void:
	if not paused:
		advance(delta * speed)

## Avança o relógio emitindo `tick` em passos de até MAX_TICK_MINUTES.
func advance(minutes : float) -> void:
	while minutes > 0.0:
		var step := minf(minutes, MAX_TICK_MINUTES)
		_add_minutes(step)
		tick.emit(step)
		minutes -= step

func _add_minutes(minutes : float) -> void:
	minute += minutes
	while minute >= 60.0:
		minute -= 60.0
		hour += 1
		if hour >= 24:
			hour -= 24
			day += 1
			if day > DAYS_PER_MONTH:
				day -= DAYS_PER_MONTH
				month += 1
			day_changed.emit(day)
		hour_changed.emit(hour)

func cycle_speed() -> void:
	speed_index = (speed_index + 1) % SPEEDS.size()

func set_time(new_month : int, new_day : int, new_hour : int, new_minute : float) -> void:
	month = new_month
	day = new_day
	hour = new_hour
	minute = new_minute

## Reinicia velocidade e pausa (início de partida).
func reset_flow() -> void:
	speed_index = 0
	paused = false

func days_survived() -> int:
	return (month - 1) * DAYS_PER_MONTH + day

func to_dict() -> Dictionary:
	return {"month": month, "day": day, "hour": hour, "minute": minute}

func from_dict(data : Dictionary) -> void:
	set_time(int(data.get("month", 1)), int(data.get("day", 1)), int(data.get("hour", 6)), float(data.get("minute", 0.0)))
