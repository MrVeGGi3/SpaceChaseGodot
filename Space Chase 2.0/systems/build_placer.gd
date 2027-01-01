class_name BuildPlacer
extends Node2D
## Modo de colocação: a construção escolhida segue o mouse (grade de 32 px),
## fica verde/vermelha conforme o lugar e o custo, e é colocada com o clique.
## ESC cancela.

const GRID := Vector2(32, 32)

@export var status_hud : Control
@export var constructions_panel : Control
## Onde as construções colocadas ficam na árvore.
@export var world : Node

var current : Construction
var can_put_here := false

func is_placing() -> bool:
	return current != null

## Entra no modo de colocação para o tipo `id`. Retorna falso se não puder construir.
func start(id : StringName) -> bool:
	if is_placing() or ConstructionSystem.is_at_limit(id):
		return false
	current = ConstructionSystem.create(id)
	world.add_child(current)
	_follow_mouse()
	status_hud.hide()
	constructions_panel.hide()
	# Obra é do lado de fora: sem isto ele ficava "dentro", invisível e sem andar (B47).
	if not GameManager.is_player_outside:
		world.inside_space_shuttle.leave()
	world.hide_ui_and_levels()
	return true

func cancel() -> void:
	if not is_placing():
		return
	current.queue_free()
	_finish()

func _finish() -> void:
	current = null
	can_put_here = false
	status_hud.show()

func _process(_delta : float) -> void:
	if not is_placing():
		return
	_follow_mouse()
	can_put_here = not current.is_blocked() and ResourceStore.can_afford(current.data.cost)
	current.modulate = Color.GREEN if can_put_here else Color.RED

func _follow_mouse() -> void:
	current.global_position = get_global_mouse_position().snapped(GRID)

func _unhandled_input(event : InputEvent) -> void:
	if not is_placing():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if can_put_here:
			current.place()
			_finish()
	elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		get_viewport().set_input_as_handled()
		cancel()
