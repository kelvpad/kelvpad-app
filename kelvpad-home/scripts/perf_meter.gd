# Kelvpad home screen: speed meter for test builds only (export feature "kelvpad_test").
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# Shows how smoothly the screen runs. Tap the meter to add more moving fighters behind the host, to learn how
# much 3D detail a phone can handle before the real fighter is finished.
class_name KelvpadPerfMeter
extends CanvasLayer

const EXTRA_FIGHTERS := [0, 3, 7, 13]

var host_position := Vector3.ZERO
var _button: Button
var _extras: Array[Node3D] = []
var _level := 0
var _triangles_each := 0
var _elapsed := 0.0
var _frames := 0
var _slowest := 0.0
var _last_usec := 0


func _ready() -> void:
	layer = 10
	_button = Button.new()
	_button.focus_mode = Control.FOCUS_NONE
	_button.add_theme_font_size_override("font_size", 22)
	_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_button.offset_top = 16
	_button.offset_right = -60
	_button.text = "Measuring..."
	_button.pressed.connect(_next_level)
	add_child(_button)
	_triangles_each = _count_triangles(get_parent().host)


func _count_triangles(node: Node) -> int:
	var indices := 0
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh as ArrayMesh
		if mesh:
			for s in mesh.get_surface_count():
				indices += mesh.surface_get_array_index_len(s)
	return indices / 3


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		print("[KelvpadTouch] %s at %s, screen %s" % ["down" if event.pressed else "up", event.position,
			_button.get_viewport_rect().size])


func _next_level() -> void:
	_level = (_level + 1) % EXTRA_FIGHTERS.size()
	for f in _extras:
		f.queue_free()
	_extras.clear()
	for i in EXTRA_FIGHTERS[_level]:
		var f := KelvpadMannequinFighter.new()
		# rows behind the host, spread out so every one of them is on screen
		f.position = host_position + Vector3(-1.2 + (i % 5) * 0.55, 0, -1.2 - floorf(i / 5.0) * 0.8)
		get_parent().add_child(f)
		_extras.append(f)
	_elapsed = 0.0
	_frames = 0
	_slowest = 0.0
	_button.text = "Measuring..."


func _process(_delta: float) -> void:
	# real clock: Godot shortens "delta" when frames are very slow, which would make the phone look faster
	var now := Time.get_ticks_usec()
	if _last_usec == 0:
		_last_usec = now
		return
	var delta := (now - _last_usec) / 1000000.0
	_last_usec = now
	_elapsed += delta
	_frames += 1
	_slowest = maxf(_slowest, delta)
	if _elapsed < 2.0:
		return
	var fighters := 1 + _extras.size()
	var text := "%.0f FPS  (slowest frame %d ms)\n%d fighter%s, %s triangles\n%s, %s\nTap here to make it harder" % [
		_frames / _elapsed, roundi(_slowest * 1000.0), fighters, "" if fighters == 1 else "s",
		String.num_int64(fighters * _triangles_each), RenderingServer.get_video_adapter_name(),
		RenderingServer.get_current_rendering_method()]
	_button.text = text
	print("[KelvpadPerf] ", text.replace("\n", " | "))
	_elapsed = 0.0
	_frames = 0
	_slowest = 0.0
