# Kelvpad home screen: the dark backdrop behind the host, with a warm glow and a few drifting embers.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# Everything is drawn in code. The lair scene will take its place later.
class_name KelvpadMenuBackdrop
extends Control

const DARK := Color8(6, 7, 11)      # also the background of the game list (Color 0xFF06070B), so the two pages blend
const EMBERS := 26

var tall := true
var _glow: GradientTexture2D
var _embers: Array[Dictionary] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	g.colors = PackedColorArray([Color(0.62, 0.21, 0.06, 0.95), Color(0.36, 0.10, 0.035, 0.75),
		Color(0.14, 0.045, 0.03, 0.35), Color(0.05, 0.03, 0.04, 0.0)])
	_glow = GradientTexture2D.new()
	_glow.gradient = g
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)
	_glow.width = 256
	_glow.height = 256
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in EMBERS:
		_embers.append({"x": rng.randf(), "y": rng.randf(), "speed": rng.randf_range(0.02, 0.07),
			"size": rng.randf_range(1.2, 3.4), "phase": rng.randf() * TAU, "heat": rng.randf_range(0.35, 1.0)})


func _process(delta: float) -> void:
	var screen := get_viewport_rect().size
	if size != screen:
		position = Vector2.ZERO
		size = screen
	for e in _embers:
		e.y -= e.speed * delta
		if e.y < -0.05:
			e.y = 1.0
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), DARK)
	var center := Vector2(0.55 * size.x, 0.30 * size.y) if tall else Vector2(0.74 * size.x, 0.42 * size.y)
	var reach := Vector2(1.75 * size.x, 0.95 * size.y) if tall else Vector2(0.95 * size.x, 1.7 * size.y)
	draw_texture_rect(_glow, Rect2(center - reach / 2.0, reach), false)
	var now := Time.get_ticks_msec() / 1000.0
	for e in _embers:
		var p := Vector2((e.x + sin(now * 0.5 + e.phase) * 0.015) * size.x, e.y * size.y * (0.62 if tall else 1.0))
		var c := Color(1.0, 0.55, 0.2, e.heat * (0.55 + 0.45 * sin(now * 2.0 + e.phase)) * clampf(e.y * 4.0, 0.0, 1.0))
		draw_circle(p, e.size, c, true, -1.0, true)
