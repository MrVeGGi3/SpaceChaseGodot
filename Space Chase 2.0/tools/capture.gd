extends SceneTree
## Renderiza cenas e salva PNGs (conferência visual da arte). Uso:
##   godot --path "Space Chase 2.0" -s res://tools/capture.gd -- PASTA_SAIDA cena1.tscn cena2.tscn ...

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0]
	for path in args.slice(1):
		var scene : Node = load(path).instantiate()
		root.add_child(scene)
		for i in 20:
			await process_frame
		var img := root.get_texture().get_image()
		img.save_png("%s/%s.png" % [out, path.get_file().get_basename()])
		scene.queue_free()
		await process_frame
	quit()
