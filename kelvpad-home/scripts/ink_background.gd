# Kelvpad home screen (list layout): the painted background behind the 3D scene.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# The white void with a big navy ink stroke behind the list, a lighter wash, and a few red flecks.
# Drawn in code (no image files), with fixed random seeds so it looks the same every time.
class_name KelvpadInkBackground
extends Control

const PAPER := Color(1, 1, 1)
const NAVY := Color(0.07, 0.1, 0.24)
const NAVY_SOFT := Color(0.16, 0.24, 0.5, 0.16)
const RED := Color(0.86, 0.11, 0.17)

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	_time += delta
	# under a CanvasLayer there is no parent Control to stretch to, so follow the screen size directly
	var screen := get_viewport_rect().size
	if size != screen:
		position = Vector2.ZERO
		size = screen
	queue_redraw()


func _stroke(rng: RandomNumberGenerator, a: Vector2, b: Vector2, width: float, rough: float) -> PackedVector2Array:
	# a thick brush stroke from a to b with ragged edges
	var dir := (b - a).normalized()
	var n := Vector2(-dir.y, dir.x)
	var pts := PackedVector2Array()
	var steps := 26
	for k in steps + 1:
		var t := float(k) / steps
		var taper := sin(t * PI) * 0.35 + 0.65
		pts.append(a.lerp(b, t) + n * (width * 0.5 * taper + rng.randf_range(-rough, rough)))
	for k in steps + 1:
		var t := 1.0 - float(k) / steps
		var taper := sin(t * PI) * 0.35 + 0.65
		pts.append(a.lerp(b, t) - n * (width * 0.5 * taper + rng.randf_range(-rough, rough)))
	return pts


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	if h > w:
		_draw_tall(rng, w, h)
		return
	# a soft wash and the main navy stroke sweeping down behind the list
	draw_colored_polygon(_stroke(rng, Vector2(0.12 * w, 1.15 * h), Vector2(0.44 * w, -0.15 * h), 0.62 * w, 26), NAVY_SOFT)
	draw_colored_polygon(_stroke(rng, Vector2(0.08 * w, 1.15 * h), Vector2(0.33 * w, -0.15 * h), 0.46 * w, 18), NAVY)
	# a thinner accent stroke
	var accent := NAVY
	accent.a = 0.85
	draw_colored_polygon(_stroke(rng, Vector2(0.02 * w, 1.08 * h), Vector2(0.4 * w, 0.62 * h), 0.07 * h, 6), accent)
	# splatter
	for k in 40:
		var p := Vector2(rng.randf_range(0.0, 0.62) * w, rng.randf_range(0.0, 1.0) * h)
		var r := rng.randf_range(2.0, 9.0)
		var c := NAVY if rng.randf() < 0.8 else RED
		c.a = rng.randf_range(0.5, 0.95)
		draw_circle(p, r, c)
	# a red slash on the far right, behind the host
	var red := RED
	red.a = 0.9
	draw_colored_polygon(_stroke(rng, Vector2(0.98 * w, -0.05 * h), Vector2(0.82 * w, 1.05 * h), 0.05 * h, 5), red)
	# a faint light beam behind the host, gently breathing
	var beam := Color(1, 1, 1, 0.35 + 0.05 * sin(_time * 1.2))
	draw_circle(Vector2(0.74 * w, 0.42 * h), 0.42 * h, Color(0.86, 0.91, 1.0, 0.25))
	draw_circle(Vector2(0.74 * w, 0.42 * h), 0.28 * h, beam)


## Phone held upright: white behind the host, and one big navy stroke across the bottom, behind the names.
func _draw_tall(rng: RandomNumberGenerator, w: float, h: float) -> void:
	draw_circle(Vector2(0.62 * w, 0.24 * h), 0.62 * w, Color(0.86, 0.91, 1.0, 0.3))
	var red := RED
	red.a = 0.9
	draw_colored_polygon(_stroke(rng, Vector2(1.02 * w, -0.05 * h), Vector2(0.72 * w, 0.75 * h), 0.09 * w, 5), red)
	draw_colored_polygon(_stroke(rng, Vector2(-0.5 * w, 0.80 * h), Vector2(1.5 * w, 0.68 * h), 0.52 * h, 16), NAVY_SOFT)
	draw_colored_polygon(_stroke(rng, Vector2(-0.6 * w, 0.86 * h), Vector2(1.6 * w, 0.74 * h), 0.50 * h, 14), NAVY)
	draw_rect(Rect2(0, 0.8 * h, w, 0.2 * h), NAVY)
	for k in 34:
		var p := Vector2(rng.randf_range(0.0, 1.0) * w, rng.randf_range(0.34, 1.0) * h)
		var c := NAVY if rng.randf() < 0.75 else RED
		c.a = rng.randf_range(0.5, 0.95)
		draw_circle(p, rng.randf_range(2.0, 8.0), c)
