class_name StreetWeatherLayer
extends Control
## Falling snow or rain, or fog, over a street scene (2026-12-26), drawn in code. `kind` is a Weather Effects ID; a clear or cloudy sky draws nothing.

const FLAKES := {"light_snow": 50, "snow": 110, "blizzard": 220}
const DROPS := 90

var kind := ""
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(FLAKES.has(kind) or kind == "rain")


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if kind == "fog":
		for i in 6:
			var top := size.y * i / 6.0
			draw_rect(Rect2(0, top, size.x, size.y / 6.0), Color(0.90, 0.92, 0.94, 0.58 - i * 0.07))
	elif kind == "bitter":
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.62, 0.78, 1.0, 0.14))
	elif kind == "rain":
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.20, 0.26, 0.36, 0.28))
		for i in DROPS:
			var x := fposmod(i * 137.0 - _time * 60.0, size.x)
			var y := fposmod(i * 311.0 + _time * 1100.0, size.y)
			draw_line(Vector2(x, y), Vector2(x - 6.0, y + 46.0), Color(0.85, 0.92, 1.0, 0.45), 3.0)
	elif FLAKES.has(kind):
		var wind := 160.0 if kind == "blizzard" else 26.0
		for i in int(FLAKES[kind]):
			var drift := sin(_time * 0.8 + i) * 18.0
			var x := fposmod(i * 211.0 + drift - _time * wind, size.x)
			var y := fposmod(i * 97.0 + _time * (90.0 + (i % 5) * 26.0), size.y)
			draw_circle(Vector2(x, y), 3.0 + (i % 4) * 1.6, Color(1, 1, 1, 0.82))
