extends SceneTree
## Lança o bot de balanceamento (tools/balance_bot.gd). O bot é carregado em tempo de
## execução porque usa os autoloads, que ainda não existem quando este script compila.

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var bot = load("res://tools/balance_bot.gd").new()
	await bot.run(self)
	quit()
