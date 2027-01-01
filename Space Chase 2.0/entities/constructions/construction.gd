class_name Construction
extends Node2D
## Construção genérica. O balanceamento vem de `data` (ConstructionData), injetado
## por ConstructionSystem.create(). Simula por TimeManager.tick:
## obra e conserto avançam com o jogador trabalhando e/ou robôs de conserto designados
## (cada um vale 1×); produção e desgaste, sempre.

signal state_changed(state : State)

enum State { PLACING, PENDING, BUILDING, ACTIVE, BROKEN, REPAIRING }

const MIN_BUILD_TIME_RATIO := 0.25
const ROBOT_ICON : Texture2D = preload("res://assets/icons/tools/repair_robot.png")
## Lado do ícone e dos botões −/+ da linha de robôs.
const ROBOT_ROW_ICON_SIZE := 28
## Quanto o botão de obra/conserto sobe sobre a base do desenho (QA #5).
const BUILD_BUTTON_OVERLAP := 12.0
## Base do desenho (pixels opacos) por textura, para não ler a imagem a cada construção.
static var _art_bottom_cache := {}
var data : ConstructionData

@export_group("Nós")
@export var interaction_area : Area2D
@export var build_button : Button
@export var collect_button : Button
## Só o sintetizador: abre a interface.
@export var open_button : Button
@export var progress_bar : ProgressBar
## AnimationPlayer com "construction_progress_color" e "maintenance_progress_color".
@export var progress_color : AnimationPlayer
## Só o robô de conserto: animações "1".."4" durante a obra e "Constructed". As outras
## cenas têm só "Constructed" (os quadros de obra do condensador ainda não foram gerados).
@export var build_stage_sprite : AnimatedSprite2D

var state : State = State.PLACING
var build_progress := 0.0
var repair_progress := 0.0
var maintenance_timer := 0.0
var stored := 0.0
var production_rate := 0.0
var player_inside := false
## Parada por um imprevisto (EventDirector): sem produção e sem abrir. Não vai para o save;
## o EventDirector reaplica a partir dos eventos ativos.
var halted := false
## Robôs de conserto trabalhando nesta obra/conserto (ConstructionSystem.assign_robot).
var assigned_robots := 0
## Linha "− Robôs: n (livres: m) +" criada em código abaixo do botão de construir.
var robot_row : HBoxContainer
var _robot_label : Label
var _robot_minus : Button
var _robot_plus : Button
## Desenho de quebrada (data.broken_texture), filho do sprite principal; criado na
## primeira quebra.
var _broken_sprite : Sprite2D

@onready var player : Player = get_tree().get_first_node_in_group("player")

func _ready() -> void:
	if data and data.production and production_rate == 0.0:
		production_rate = data.production.roll_rate()
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	build_button.pressed.connect(_on_work_button_pressed)
	if collect_button:
		collect_button.pressed.connect(collect)
	if open_button:
		open_button.pressed.connect(_on_open_pressed)
	TimeManager.tick.connect(simulate)
	TimeManager.paused_changed.connect(func(_paused): _update_working_sound())
	GameManager.studying_changed.connect(_update_working_sound)
	ConstructionSystem.registry_changed.connect(_update_robot_row)
	_place_build_button()
	_build_robot_row()
	_hide_ui()
	_update_visuals()

# --- estado -----------------------------------------------------------------

func is_placed() -> bool:
	return state != State.PLACING

## Pronta e funcionando.
func is_ready() -> bool:
	return state == State.ACTIVE

func is_built() -> bool:
	return state in [State.ACTIVE, State.BROKEN, State.REPAIRING]

## O jogador está trabalhando aqui.
func is_working() -> bool:
	return state == State.BUILDING or state == State.REPAIRING

## Falta construir ou consertar.
func needs_work() -> bool:
	return state in [State.PENDING, State.BUILDING, State.BROKEN, State.REPAIRING]

## Trabalhadores nesta obra: o jogador (se estiver trabalhando e não estudando) + robôs designados.
func work_rate() -> float:
	return (1.0 if is_working() and not GameManager.studying else 0.0) + assigned_robots

func _set_state(new_state : State) -> void:
	if state == new_state:
		return
	state = new_state
	_update_visuals()
	state_changed.emit(state)

## Confirma a posição: gasta o custo e entra na fila de obra.
func place() -> void:
	ResourceStore.try_spend(data.cost)
	modulate = Color.WHITE
	_set_state(State.PENDING)
	ConstructionSystem.register(self)

## Tempo de construção com o bônus de Eletrônica aplicado (só robôs).
func get_build_time() -> float:
	return build_time_of(data)

static func build_time_of(d : ConstructionData) -> float:
	if d.is_robot:
		return maxf(d.build_minutes - GameManager.electronics_bonus,
				d.build_minutes * MIN_BUILD_TIME_RATIO)
	return d.build_minutes

# --- simulação --------------------------------------------------------------

func simulate(minutes : float) -> void:
	match state:
		State.PENDING, State.BUILDING:
			if work_rate() <= 0.0:
				return
			build_progress += minutes * work_rate()
			if build_progress >= get_build_time():
				build_progress = get_build_time()
				GameManager.add_stat("constructions_built")
				_finish_work(State.ACTIVE)
			_update_progress()
		State.BROKEN, State.REPAIRING:
			if work_rate() <= 0.0:
				return
			repair_progress += minutes * work_rate()
			if repair_progress >= repair_minutes():
				repair_progress = 0.0
				_finish_work(State.ACTIVE)
			_update_progress()
		State.ACTIVE:
			_produce(minutes)
			maintenance_timer += minutes
			if maintenance_timer >= maintenance_interval():
				maintenance_timer = 0.0
				_set_state(State.BROKEN)

func _finish_work(next : State) -> void:
	if is_working():
		player.stop_working_sound()
	if progress_bar:
		progress_bar.hide()
	build_button.hide()
	ConstructionSystem.release_robots(self)
	_set_state(next)
	if player_inside and open_button and can_open():
		open_button.show()

## Imprevisto: uma construção pronta quebra e precisa de conserto.
func break_down() -> void:
	if state != State.ACTIVE:
		return
	maintenance_timer = 0.0
	_set_state(State.BROKEN)
	if player_inside:
		build_button.text = "CONS_FIX"
		build_button.show()
		if open_button:
			open_button.hide()

func set_halted(value : bool) -> void:
	if halted == value:
		return
	halted = value
	if open_button:
		open_button.visible = player_inside and can_open()

## Só o sintetizador: pronto e sem imprevisto parando.
func can_open() -> bool:
	return is_ready() and not halted

func _produce(minutes : float) -> void:
	var production := data.production
	if production == null or halted or not production.is_active_at(TimeManager.hour):
		return
	for id in production.extra_outputs:
		ResourceStore.add(id, production.extra_outputs[id] * minutes)
	# Cheia: não produz nem gasta.
	if not production.auto_deposit and stored >= max_storage():
		return
	if not production.consumption.is_empty():
		var cost := {}
		for id in production.consumption:
			cost[id] = production.consumption[id] * minutes
		if not ResourceStore.try_spend(cost):
			return
	var amount := production_rate * rate_multiplier() * minutes
	if production.auto_deposit:
		ResourceStore.add(production.resource_id, amount)
		return
	stored = minf(stored + amount, max_storage())
	if collect_button and stored >= production.min_collect:
		collect_button.show()

## Multiplicador da produção pelo estudo (só com `bonus_boosts_rate`): sobe junto com o teto.
func rate_multiplier() -> float:
	var production := data.production
	if not production.bonus_boosts_rate or production.max_storage <= 0.0:
		return 1.0
	return max_storage() / production.max_storage

## Teto acumulado, somando o bônus do estudo ligado à produção.
func max_storage() -> float:
	var production := data.production
	return production.max_storage + GameManager.study_bonus(production.bonus_study)

func collect() -> void:
	ResourceStore.add(data.production.resource_id, stored)
	stored = 0.0
	if collect_button:
		collect_button.hide()

# --- interação --------------------------------------------------------------

func _on_body_entered(body : Node2D) -> void:
	if not body is Player or not is_placed():
		return
	player_inside = true
	if state in [State.PENDING, State.BROKEN]:
		build_button.text = _work_button_key()
		build_button.show()
	if progress_bar and assigned_robots > 0:
		progress_bar.show()
		_update_progress()
	if open_button and can_open():
		open_button.show()
	_update_robot_row()

func _on_body_exited(body : Node2D) -> void:
	if not body is Player or not is_placed():
		return
	player_inside = false
	build_button.hide()
	robot_row.hide()
	if open_button:
		open_button.hide()
	if progress_bar:
		progress_bar.hide()
	stop_work()

## O botão da obra: começa (Construir/Consertar) ou para, guardando o progresso.
func _on_work_button_pressed() -> void:
	if is_working():
		stop_work()
	else:
		start_work()

func stop_work() -> void:
	if not is_working():
		return
	_set_state(State.PENDING if state == State.BUILDING else State.BROKEN)
	build_button.text = _work_button_key()
	player.stop_working_sound()

func _work_button_key() -> String:
	if is_working():
		return "CONS_STOP"
	return "CONS_BUILD" if state == State.PENDING else "CONS_FIX"

func start_work() -> void:
	var other := ConstructionSystem.player_work()
	if other and other != self:
		other.stop_work()
	if state == State.PENDING:
		_set_state(State.BUILDING)
	elif state == State.BROKEN:
		_set_state(State.REPAIRING)
	else:
		return
	build_button.text = _work_button_key()
	_update_working_sound()
	if progress_bar:
		progress_bar.show()
	_update_progress()

func _on_open_pressed() -> void:
	# Uma coisa por vez: para a obra que estiver em andamento.
	var work := ConstructionSystem.player_work()
	if work:
		work.stop_work()
	GameManager.synthesizer_requested = true

func _update_working_sound() -> void:
	if is_working():
		if TimeManager.paused or GameManager.studying:
			player.stop_working_sound()
		else:
			player.play_working_sound()

# --- robôs -------------------------------------------------------------------

## Põe o botão de obra/conserto na base do desenho, centrado: no meio ele cobria a
## fumaça e as rachaduras da quebrada (QA #5). A linha de robôs vem logo abaixo.
func _place_build_button() -> void:
	var body := _body_sprite()
	if body == null:
		return
	var anim : StringName = &"Constructed" if body.sprite_frames.has_animation(&"Constructed") else body.animation
	var tex := body.sprite_frames.get_frame_texture(anim, 0)
	if tex == null:
		return
	var bottom := _art_bottom(tex)
	if not body.centered:
		bottom += tex.get_size().y / 2.0
	var art_bottom := body.position.y + (body.offset.y + bottom) * body.scale.y
	build_button.position = Vector2(body.position.x - build_button.size.x / 2.0,
			art_bottom - BUILD_BUTTON_OVERLAP)

## Base dos pixels opacos da textura, relativa ao centro (sem escala).
static func _art_bottom(tex : Texture2D) -> float:
	if not _art_bottom_cache.has(tex):
		var img := tex.get_image()
		var used := img.get_used_rect() if img else Rect2i(Vector2i.ZERO, tex.get_size())
		_art_bottom_cache[tex] = used.end.y - tex.get_size().y / 2.0
	return _art_bottom_cache[tex]

func _build_robot_row() -> void:
	robot_row = HBoxContainer.new()
	robot_row.name = "RobotRow"
	robot_row.position = build_button.position + Vector2(0, build_button.size.y + 4)
	robot_row.custom_minimum_size.x = build_button.size.x
	robot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_robot_minus = _make_robot_button("−")
	_robot_minus.pressed.connect(func(): ConstructionSystem.unassign_robot(self))
	var robot_icon := TextureRect.new()
	robot_icon.texture = ROBOT_ICON
	robot_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	robot_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	robot_icon.custom_minimum_size = Vector2(ROBOT_ROW_ICON_SIZE, ROBOT_ROW_ICON_SIZE)
	_robot_label = Label.new()
	# Contorno para ler sobre a armação branca das obras (QA #3).
	_robot_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_robot_label.add_theme_constant_override("outline_size", 4)
	_robot_plus = _make_robot_button("+")
	_robot_plus.pressed.connect(func(): ConstructionSystem.assign_robot(self))
	for node in [_robot_minus, robot_icon, _robot_label, _robot_plus]:
		robot_row.add_child(node)
	add_child(robot_row)

func _make_robot_button(text : String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(ROBOT_ROW_ICON_SIZE, ROBOT_ROW_ICON_SIZE)
	button.add_theme_font_size_override("font_size", 20)
	return button

## Centraliza a linha sob o botão de obra/conserto; o texto muda de largura por idioma.
func _center_robot_row() -> void:
	robot_row.reset_size()
	robot_row.position.x = build_button.position.x + (build_button.size.x - robot_row.size.x) / 2.0

## Mostra a linha de robôs com o jogador perto de uma obra/conserto.
func _update_robot_row() -> void:
	if robot_row == null:
		return
	robot_row.visible = player_inside and is_placed() and needs_work()
	if not robot_row.visible:
		return
	_robot_label.text = tr("CONS_ROBOTS_ASSIGNED") % [assigned_robots, ConstructionSystem.free_robots()]
	_robot_minus.disabled = assigned_robots <= 0
	_robot_plus.disabled = ConstructionSystem.free_robots() <= 0
	_center_robot_row()

# --- visual -----------------------------------------------------------------

func _hide_ui() -> void:
	build_button.hide()
	robot_row.hide()
	if progress_bar:
		progress_bar.hide()
	if collect_button:
		collect_button.visible = data != null and data.production != null and stored >= data.production.min_collect
	if open_button:
		open_button.hide()

func build_ratio() -> float:
	return build_progress / get_build_time() if data else 0.0

func _update_progress() -> void:
	if progress_bar == null:
		return
	if state in [State.PENDING, State.BUILDING]:
		progress_bar.value = build_ratio() * 100.0
		_play_progress_color("construction_progress_color")
	elif state in [State.BROKEN, State.REPAIRING]:
		progress_bar.value = repair_progress / repair_minutes() * 100.0
		_play_progress_color("maintenance_progress_color")
	_update_visuals()

## A cena do sintetizador não tem as animações de cor da barra.
func _play_progress_color(animation : String) -> void:
	if progress_color and progress_color.has_animation(animation):
		progress_color.play(animation)

func _update_visuals() -> void:
	_update_broken_sprite()
	if build_stage_sprite == null:
		return
	if is_built():
		build_stage_sprite.play("Constructed")
	else:
		build_stage_sprite.play(str(clampi(floori(build_ratio() * 4.0) + 1, 1, 4)))

## Quebrada (ou em conserto): o sprite principal some e o desenho de quebrada aparece
## no mesmo lugar. Filho do sprite para herdar posição e ordem de desenho; a escala
## é uniforme (a menor das duas), caso alguma cena achate o sprite principal.
func _update_broken_sprite() -> void:
	var body := _body_sprite()
	if body == null or data == null or data.broken_texture == null:
		return
	var broken := state in [State.BROKEN, State.REPAIRING]
	if broken and _broken_sprite == null:
		_broken_sprite = Sprite2D.new()
		_broken_sprite.name = "BrokenSprite"
		_broken_sprite.texture = data.broken_texture
		var uniform := minf(absf(body.scale.x), absf(body.scale.y))
		_broken_sprite.scale = Vector2(uniform / body.scale.x, uniform / body.scale.y)
		_broken_sprite.centered = body.centered
		_broken_sprite.offset = body.offset
		body.add_child(_broken_sprite)
	if _broken_sprite:
		_broken_sprite.visible = broken
	body.self_modulate.a = 0.0 if broken else 1.0

## O AnimatedSprite2D da construção (cada cena tem um).
func _body_sprite() -> AnimatedSprite2D:
	if build_stage_sprite:
		return build_stage_sprite
	for child in get_children():
		if child is AnimatedSprite2D:
			return child
	return null

## Tempos de conserto e manutenção já com a dificuldade.
func repair_minutes() -> float:
	return data.repair_minutes * GameManager.difficulty_profile().repair_minutes

func maintenance_interval() -> float:
	return data.maintenance_interval * GameManager.difficulty_profile().maintenance_interval

# --- colocação --------------------------------------------------------------

## Há algo de fora (outra construção, a nave, o jogador) sobre a área desta construção.
## O corpo e as áreas da própria cena não contam: estão na mesma camada da máscara.
func is_blocked() -> bool:
	for other in interaction_area.get_overlapping_bodies() + interaction_area.get_overlapping_areas():
		if not is_ancestor_of(other):
			return true
	return false

# --- save -------------------------------------------------------------------

func to_dict() -> Dictionary:
	return {
		"id": String(data.id),
		"x": position.x,
		"y": position.y,
		"state": State.keys()[state],
		"build_progress": build_progress,
		"repair_progress": repair_progress,
		"maintenance_timer": maintenance_timer,
		"stored": stored,
		"production_rate": production_rate,
		"assigned_robots": assigned_robots,
	}

## Restaura uma construção já colocada (chamar antes de add_child ou logo depois).
func from_dict(d : Dictionary) -> void:
	position = Vector2(float(d.get("x", 0.0)), float(d.get("y", 0.0)))
	var loaded_state := State.keys().find(str(d.get("state", "PENDING")))
	# Ninguém está trabalhando ao carregar.
	if loaded_state == State.BUILDING:
		loaded_state = State.PENDING
	elif loaded_state == State.REPAIRING:
		loaded_state = State.BROKEN
	state = State.PENDING if loaded_state < 0 else loaded_state as State
	build_progress = float(d.get("build_progress", 0.0))
	repair_progress = float(d.get("repair_progress", 0.0))
	maintenance_timer = float(d.get("maintenance_timer", 0.0))
	stored = float(d.get("stored", 0.0))
	production_rate = float(d.get("production_rate", 0.0))
	assigned_robots = int(d.get("assigned_robots", 0)) if needs_work() else 0
	if is_inside_tree():
		_hide_ui()
		_update_visuals()
