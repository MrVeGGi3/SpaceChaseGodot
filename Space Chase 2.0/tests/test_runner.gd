extends SceneTree
## Executa todos os tests/test_*.gd. Uso:
##   godot --headless --path "Space Chase 2.0" -s res://tests/test_runner.gd [-- filtro [parte total]]
## "parte total" (ex.: 0 3) roda só um pedaço dos arquivos, para dividir entre processos.
## Sai com código = número de falhas.

const TESTS_DIR := "res://tests"

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var filter := ""
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		filter = args[0]

	var part := int(args[1]) if args.size() > 2 else 0
	var parts := int(args[2]) if args.size() > 2 else 1
	# Nunca nos saves do jogador; uma pasta por processo.
	var save_dir := "user://test_saves_%d" % part
	DirAccess.make_dir_recursive_absolute(save_dir)
	root.get_node("SaveSystem").save_dir = save_dir
	var total_failures := 0
	var total_tests := 0
	var files := _test_files()
	for i in files.size():
		if i % parts != part:
			continue
		var file := files[i]
		var script : Script = load(TESTS_DIR + "/" + file)
		if script == null or not script.can_instantiate():
			# Erro de parse: sem isto o arquivo sumia da suíte e ela dava "0 falhas".
			if filter == "" or filter in file:
				print("\n== ", file)
				print("  FALHA (não carregou: erro de parse?)")
				total_failures += 1
			continue
		var methods : Array = script.get_script_method_list().filter(
			func(m): return m.name.begins_with("test_") and (filter == "" or filter in file or filter in m.name))
		if methods.is_empty():
			continue
		print("\n== ", file)
		for m in methods:
			var test_case : TestCase = script.new()
			test_case.tree = self
			test_case._current_test = m.name
			await test_case.before_each()
			await test_case.call(m.name)
			await test_case.after_each()
			total_tests += 1
			if test_case.failures.is_empty():
				print("  ok    ", m.name)
			else:
				total_failures += 1
				print("  FALHA ", m.name)
				for f in test_case.failures:
					print("        - ", f)
			paused = false
	for leftover in DirAccess.get_files_at(save_dir):
		DirAccess.remove_absolute(save_dir + "/" + leftover)
	DirAccess.remove_absolute(save_dir)
	print("\n%d testes, %d falhas" % [total_tests, total_failures])
	quit(total_failures)

func _test_files() -> PackedStringArray:
	var files := PackedStringArray()
	for f in DirAccess.get_files_at(TESTS_DIR):
		if f.begins_with("test_") and f.ends_with(".gd") and f != "test_runner.gd" and f != "test_case.gd":
			files.append(f)
	files.sort()
	return files
