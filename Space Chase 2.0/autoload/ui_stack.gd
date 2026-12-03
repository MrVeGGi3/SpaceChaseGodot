extends Node
## Pilha dos painéis abertos: único dono do ESC (B15).
##
## Cada painel se registra uma vez com `register(self, fechar)`. A pilha segue a
## visibilidade dele: ao aparecer vai para o topo, ao sumir sai. ESC chama o
## `fechar` do topo; com a pilha vazia emite `cancel_on_empty` (o nível usa para
## abrir a pausa). Quem precisa do ESC antes (ex.: BuildPlacer) o consome no
## próprio _unhandled_input, que roda antes do deste autoload.

signal cancel_on_empty

var _close_actions : Dictionary[CanvasItem, Callable] = {}
var _stack : Array[CanvasItem] = []
var _visibility_callbacks : Dictionary[CanvasItem, Callable] = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

## `close` padrão: `panel.hide`. Registrar de novo o mesmo painel não faz nada.
func register(panel : CanvasItem, close := Callable()) -> void:
	if _close_actions.has(panel):
		return
	_close_actions[panel] = close if close.is_valid() else panel.hide
	_visibility_callbacks[panel] = _on_visibility_changed.bind(panel)
	panel.visibility_changed.connect(_visibility_callbacks[panel])
	panel.tree_exiting.connect(_forget.bind(panel), CONNECT_ONE_SHOT)
	_on_visibility_changed(panel)

## Janelas (Window) embutidas recebem o teclado quando abertas e o ESC não chega
## ao _unhandled_input da raiz: repassa o ESC delas para a pilha. O painel dono
## decide, no seu `close`, fechar a janela primeiro.
func watch_window(window : Window) -> void:
	if window.has_meta(&"ui_stack_watched"):
		return
	window.set_meta(&"ui_stack_watched", true)
	window.window_input.connect(_on_window_input.bind(window))

func _on_window_input(event : InputEvent, window : Window) -> void:
	if _is_esc(event):
		window.set_input_as_handled()
		cancel()

func top() -> CanvasItem:
	return _stack.back() if not _stack.is_empty() else null

func is_empty() -> bool:
	return _stack.is_empty()

func is_open(panel : CanvasItem) -> bool:
	return panel in _stack

## Fecha o painel do topo. Falso se não havia nenhum.
func close_top() -> bool:
	var panel := top()
	if panel == null:
		return false
	# O `close` pode só fechar algo interno (ex.: uma confirmação) e manter o
	# painel aberto: aí ele continua no topo.
	_close_actions[panel].call()
	return true

## O mesmo que apertar ESC.
func cancel() -> void:
	if not close_top():
		cancel_on_empty.emit()

func _unhandled_input(event : InputEvent) -> void:
	if _is_esc(event):
		get_viewport().set_input_as_handled()
		cancel()

func _is_esc(event : InputEvent) -> bool:
	return event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.echo

func _on_visibility_changed(panel : CanvasItem) -> void:
	_stack.erase(panel)
	if panel.is_inside_tree() and panel.is_visible_in_tree():
		_stack.append(panel)

func _forget(panel : CanvasItem) -> void:
	_stack.erase(panel)
	_close_actions.erase(panel)
	panel.visibility_changed.disconnect(_visibility_callbacks[panel])
	_visibility_callbacks.erase(panel)
