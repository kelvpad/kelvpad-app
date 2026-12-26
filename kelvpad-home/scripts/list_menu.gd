# Kelvpad living home screen, "list" layout (owner's direction, 2026-12-22): a scrolling wheel of console names
# on the left, the host standing big in frame on the right, and the selected console floating beside him.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# Inspired by the feel of big console-game menus, in Kelvpad's own look (own layout, colors and open fonts).
extends Node3D

signal system_selected(system_key: String)

const HOST_POS := Vector3(0.95, 0, 0)
# close and slightly low, so the host fills the right side from about the waist up
const CAMERA_POS := Vector3(0.3, 1.32, 1.4)
const CAMERA_LOOK := Vector3(0.5, 1.4, 0.0)
const CONSOLE_POS := Vector3(0.1, 1.42, 0.5)

var camera: Camera3D
var host: KelvpadMannequinFighter
var wheel: KelvpadWheelList
var flash: ColorRect
var showcase: Node3D            # holds the 3D model of the selected console
var _console: KelvpadConsoleModel
var _time := 0.0
var _opening := false
var _open_key := ""


func _ready() -> void:
	_build_world()
	host = KelvpadMannequinFighter.new()
	host.position = HOST_POS
	add_child(host)
	host.turn_to(-0.95)   # turned toward the list, three-quarter view
	showcase = Node3D.new()
	showcase.position = CONSOLE_POS
	showcase.rotation.x = 0.5   # tipped toward the camera so its top and screen show
	add_child(showcase)
	_build_ui()
	wheel.items = KelvpadSystems.LIST
	var last := KelvpadBridge.last_system()
	for i in KelvpadSystems.LIST.size():
		if KelvpadSystems.LIST[i]["key"] == last:
			wheel.last_played = i
	wheel.jump_to(maxi(wheel.last_played, 0))
	_show_console(wheel.selected())
	if OS.has_feature("kelvpad_test"):
		var phone_test := KelvpadPhoneTest.new()
		phone_test.host = host
		phone_test.host_position = HOST_POS
		add_child(phone_test)


func _build_world() -> void:
	var env := Environment.new()
	# the painted 2D background (layer -1) shows behind the 3D scene
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.9, 0.93, 1.0)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.1
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, -30, 0)
	key.light_energy = 1.4
	key.shadow_enabled = true
	add_child(key)
	var rim := DirectionalLight3D.new()     # cool light from behind outlines the host
	rim.rotation_degrees = Vector3(-15, 160, 0)
	rim.light_energy = 1.6
	rim.light_color = Color(0.65, 0.8, 1.0)
	add_child(rim)
	var red_rim := OmniLight3D.new()        # a touch of red from the right
	red_rim.position = HOST_POS + Vector3(1.4, 1.6, -0.6)
	red_rim.light_color = Color(1.0, 0.25, 0.25)
	red_rim.light_energy = 1.2
	red_rim.omni_range = 4.0
	add_child(red_rim)
	camera = Camera3D.new()
	camera.fov = 42.0
	camera.position = CAMERA_POS
	add_child(camera)
	camera.look_at(CAMERA_LOOK)


func _build_ui() -> void:
	var back := CanvasLayer.new()
	back.layer = -1
	add_child(back)
	back.add_child(KelvpadInkBackground.new())
	var front := CanvasLayer.new()
	front.layer = 1
	add_child(front)
	wheel = KelvpadWheelList.new()
	front.add_child(wheel)
	wheel.selection_changed.connect(_on_selection_changed)
	wheel.activated.connect(_on_activated)
	wheel.tapped_outside.connect(_on_tapped_outside)
	flash = ColorRect.new()
	flash.color = Color(1, 1, 1, 0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	front.add_child(flash)


func _show_console(i: int) -> void:
	if _console:
		_console.queue_free()
	_console = KelvpadConsoleModel.make(KelvpadSystems.LIST[i])
	_console.label.visible = false   # the big name in the list already says what it is
	_console.set_highlight(0.35)
	showcase.add_child(_console)
	# pop in
	_console.scale = Vector3.ONE * 0.2
	var tw := create_tween()
	tw.tween_property(_console, "scale", Vector3.ONE * 0.16, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	_time += delta
	_place_console()
	if _console and not _opening:
		_console.rotation.y = -0.5 + sin(_time * 0.9) * 0.35
		_console.position.y = sin(_time * 1.6) * 0.04
		_console.label.visible = false


## Keeps the console just right of the red brush stroke on every screen shape.
func _place_console() -> void:
	var depth := (CONSOLE_POS - camera.global_position).dot(-camera.global_basis.z)
	var y := camera.unproject_position(CONSOLE_POS).y
	showcase.position = camera.project_position(Vector2(wheel.brush_right() + 125.0, y), depth)


func _on_selection_changed(i: int) -> void:
	_show_console(i)


func _on_tapped_outside(_pos: Vector2) -> void:
	host.play_combo()


func _on_activated(i: int) -> void:
	if _opening:
		_finish_open()  # a second tap skips the rest
		return
	_opening = true
	_open_key = String(KelvpadSystems.LIST[i]["key"])
	var tw := create_tween()
	tw.tween_property(_console, "scale", Vector3.ONE * 0.2, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_console, "scale", Vector3.ONE * 0.16, 0.1)
	tw.parallel().tween_property(flash, "color:a", 1.0, 0.2)
	tw.tween_callback(_finish_open)


func _finish_open() -> void:
	if not _opening:
		return
	_opening = false
	system_selected.emit(_open_key)
	KelvpadBridge.open_system(_open_key)
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.0, 0.35).set_delay(0.25)
