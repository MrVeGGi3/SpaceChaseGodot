class_name TestCase
extends RefCounted
## Base dos testes. Cada função `test_*` de uma subclasse é executada pelo
## tests/test_runner.gd. Funções podem usar `await`.

var tree : SceneTree
var failures : Array[String] = []
var _current_test := ""

func before_each() -> void:
	pass

func after_each() -> void:
	pass

func fail(msg : String) -> void:
	failures.append("%s: %s" % [_current_test, msg])

func assert_true(cond : bool, msg := "esperava verdadeiro") -> void:
	if not cond:
		fail(msg)

func assert_false(cond : bool, msg := "esperava falso") -> void:
	if cond:
		fail(msg)

func assert_eq(actual, expected, msg := "") -> void:
	if typeof(actual) != typeof(expected) and not (_is_number(actual) and _is_number(expected)):
		fail("%s esperado %s (%s), obtido %s (%s)" % [msg, expected, type_string(typeof(expected)), actual, type_string(typeof(actual))])
	elif actual != expected:
		fail("%s esperado %s, obtido %s" % [msg, expected, actual])

func assert_almost(actual : float, expected : float, msg := "", tolerance := 0.001) -> void:
	if absf(actual - expected) > tolerance:
		fail("%s esperado ~%s, obtido %s" % [msg, expected, actual])

func _is_number(v) -> bool:
	return typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT

func wait_frames(count := 1) -> void:
	for i in count:
		await tree.process_frame

## Instancia o nível principal como novo jogo (ou carregando o slot atual).
func load_level(new_game := true) -> Node:
	var session = tree.root.get_node("GameManager")
	session.is_new_game = new_game
	var level = load("res://scenes/level/MainLevel.tscn").instantiate()
	tree.root.add_child(level)
	await wait_frames(3)
	return level

## Remove o nível e tudo que foi colocado na árvore pelo teste.
func free_level(level : Node) -> void:
	if is_instance_valid(level):
		level.queue_free()
	tree.paused = false
	await wait_frames(2)
