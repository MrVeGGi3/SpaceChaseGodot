extends Control
## Modo de tela (cheia/janela) e borda; grava em Settings.

func _on_fullscreen_pressed() -> void:
	Settings.set_fullscreen(true)

func _on_windowed_pressed() -> void:
	Settings.set_fullscreen(false)

func _on_borderless_pressed() -> void:
	Settings.set_borderless(true)

func _on_with_border_pressed() -> void:
	Settings.set_borderless(false)
