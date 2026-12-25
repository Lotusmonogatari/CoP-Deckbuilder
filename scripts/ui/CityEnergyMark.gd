class_name CityEnergyMark
extends Control
## One point of energy in the shape of the city the player is in (2026-12-25): the UI Styles token shape/energy names it. Tokyo's is a lamp,
## lit while the point can be spent and an empty ring once it is. A city whose shape is not drawn yet shows the lamp.

const SIZE := 17.0

var lit := true:
	set(value):
		if lit != value:
			lit = value
			queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2.ONE * LevelBriefingStyles.len_px(SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var middle := size / 2.0
	var radius := LevelBriefingStyles.len_px(5.4)
	var line := LevelBriefingStyles.len_px(1.6)
	if not lit:
		draw_arc(middle, radius, 0.0, TAU, 40, CityLook.colour("energy_off"), line, true)
		return
	var light := CityLook.colour("energy_on")
	# The light round the lamp: a few faint discs, widest first.
	for step: int in 4:
		draw_circle(middle, radius + LevelBriefingStyles.len_px(4.2 - step), Color(light.r, light.g, light.b, 0.13), true, -1.0, true)
	draw_circle(middle, radius - line, light.lightened(0.35), true, -1.0, true)
	draw_arc(middle, radius, 0.0, TAU, 40, light, line, true)
