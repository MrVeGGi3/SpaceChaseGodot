class_name CheckMark
extends Control
## ✔ ou ✘ desenhado. Nenhuma fonte do jogo tem esses símbolos: no navegador, sem
## as fontes do sistema, viravam quadradinhos (B43).

const DONE_COLOR := Color(0.4, 0.9, 0.4)
const MISSING_COLOR := Color(0.95, 0.35, 0.3)

var done := false:
	set(value):
		if done == value:
			return
		done = value
		queue_redraw()

func _init() -> void:
	custom_minimum_size = Vector2(22, 22)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var side := minf(size.x, size.y)
	var origin := (size - Vector2(side, side)) / 2.0
	var width := side * 0.16
	if done:
		draw_polyline([origin + Vector2(0.1, 0.55) * side, origin + Vector2(0.4, 0.85) * side,
				origin + Vector2(0.92, 0.18) * side], DONE_COLOR, width, true)
	else:
		draw_line(origin + Vector2(0.15, 0.15) * side, origin + Vector2(0.85, 0.85) * side, MISSING_COLOR, width, true)
		draw_line(origin + Vector2(0.85, 0.15) * side, origin + Vector2(0.15, 0.85) * side, MISSING_COLOR, width, true)
