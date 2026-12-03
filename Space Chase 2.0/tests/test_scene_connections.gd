extends TestCase
## Toda conexão de sinal salva nas cenas aponta para um método que existe.
## (Um método renomeado ou apagado só falha no clique, sem erro ao carregar.)

func _scenes(dir : String) -> PackedStringArray:
	var out := PackedStringArray()
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_scenes(dir + "/" + d))
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".tscn"):
			out.append(dir + "/" + f)
	return out

func test_connections_target_existing_methods() -> void:
	var checked := 0
	for dir in ["res://entities", "res://levels", "res://ui"]:
		for path in _scenes(dir):
			var packed : PackedScene = load(path)
			var state := packed.get_state()
			var root := packed.instantiate()
			for i in state.get_connection_count():
				var target := root.get_node_or_null(state.get_connection_target(i))
				var method := state.get_connection_method(i)
				checked += 1
				if target == null:
					fail("%s: alvo %s não existe" % [path.get_file(), state.get_connection_target(i)])
				elif not target.has_method(method):
					fail("%s: %s não tem %s()" % [path.get_file(), state.get_connection_target(i), method])
			root.free()
	assert_true(checked > 50, "esperava muitas conexões, achou %d" % checked)
