# Kelvpad living home screen: the white void, the console wheel, the host fighter and the kick.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
#
# Swipe left or right to turn the wheel (the fighter walks with it). Tap the glowing console, or press Enter,
# and the fighter kicks it: a fire dragon hits it and it flies at the camera, then the app opens its games.
# A tap during the kick skips straight to the games. Arrow keys also turn the wheel on a computer.
extends Node3D

signal system_selected(system_id: String)

const RADIUS := 3.9
const WHEEL_Y := 1.25
const WHEEL_TILT := 0.75  # front of the wheel dips, back rises, so the fighter is never hidden
const SELECT_ANGLE := deg_to_rad(32.0)  # the selected console sits front-right of the fighter
const CAMERA_POS := Vector3(0.0, 2.85, 7.7)
const CAMERA_LOOK := Vector3(0.0, 1.05, 0.0)
const DRAG_RADIANS_PER_PIXEL := 0.0045
const TAP_MAX_MOVE := 18.0
const TAP_MAX_TIME := 0.3

var camera: Camera3D
var fighter: KelvpadStandInFighter
var fx: KelvpadFireFx
var consoles: Array[KelvpadConsoleModel] = []
var flash: ColorRect

var _step := 0.0
var _wheel := 0.0          # current wheel angle
var _wheel_target := 0.0   # where it is easing to
var _wheel_speed := 0.0
var _selected := 0
var _dragging := false
var _drag_start := Vector2.ZERO
var _drag_start_time := 0.0
var _drag_wheel_start := 0.0
var _last_drag_x := 0.0
var _fling := 0.0
var _launching := false
var _launch_console: KelvpadConsoleModel
var _launch_id := ""
var _time := 0.0
var _shake := 0.0


func _ready() -> void:
	_build_world()
	_build_wheel()
	fighter = KelvpadStandInFighter.new()
	fighter.scale = Vector3.ONE * 1.3
	add_child(fighter)
	fighter.kick_impact.connect(_on_kick_impact)
	fx = KelvpadFireFx.new()
	add_child(fx)
	fx.dragon_hit.connect(_on_dragon_hit)
	_build_overlay()
	# start on the console played last
	var last := KelvpadBridge.last_system()
	for i in consoles.size():
		if consoles[i].system["id"] == last:
			_wheel = -i * _step
			_wheel_target = _wheel
	_update_wheel(0.0)


func _build_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.965, 0.972, 0.99)
	env.background_energy_multiplier = 1.3
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.92, 0.95, 1.0)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 6.0
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_strength = 1.1
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-62, 28, 0)
	key.light_energy = 1.25
	key.shadow_enabled = true
	key.shadow_blur = 2.5
	key.directional_shadow_max_distance = 25.0
	add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, -150, 0)
	fill.light_energy = 0.45
	fill.light_color = Color(0.75, 0.85, 1.0)
	add_child(fill)

	# the floor only shows shadows, so the void has no horizon line
	var floor_mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	floor_mi.mesh = plane
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.965, 0.972, 0.99)
	floor_mat.shadow_to_opacity = true
	floor_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	floor_mi.material_override = floor_mat
	add_child(floor_mi)

	# a faint navy glow on the floor under the fighter ties the void to the Kelvpad brand
	var glow := MeshInstance3D.new()
	var gp := PlaneMesh.new()
	gp.size = Vector2(9, 9)
	glow.mesh = gp
	glow.position.y = 0.005
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var g := Gradient.new()
	g.set_color(0, Color(0.1, 0.16, 0.42, 0.22))
	g.set_color(1, Color(0.1, 0.16, 0.42, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	gm.albedo_texture = gt
	glow.material_override = gm
	add_child(glow)

	camera = Camera3D.new()
	camera.fov = 44.0
	camera.position = CAMERA_POS
	add_child(camera)
	camera.look_at(CAMERA_LOOK)


func _build_wheel() -> void:
	for sys in KelvpadSystems.LIST:
		var c := KelvpadConsoleModel.make(sys)
		add_child(c)
		consoles.append(c)
	_step = TAU / consoles.size()


func _build_overlay() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	flash = ColorRect.new()
	flash.color = Color(1, 1, 1, 0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(flash)


func console_angle(i: int) -> float:
	return _wheel + i * _step + SELECT_ANGLE


func console_rest_position(i: int) -> Vector3:
	var a := console_angle(i)
	var bob := sin(_time * 1.3 + i * 1.7) * 0.06
	return Vector3(sin(a) * RADIUS, WHEEL_Y + bob - cos(a) * WHEEL_TILT, cos(a) * RADIUS)


func _update_wheel(delta: float) -> void:
	_time += delta
	if not _dragging:
		if absf(_fling) > 0.0001:
			_wheel_target += _fling
			_fling = 0.0
			_wheel_target = roundf(_wheel_target / _step) * _step
		var before := _wheel
		_wheel = lerpf(_wheel, _wheel_target, 1.0 - exp(-7.0 * delta)) if delta > 0.0 else _wheel_target
		_wheel_speed = absf(_wheel - before) / maxf(delta, 0.0001)
	else:
		_wheel_speed *= 0.85
	_selected = posmod(int(roundf(-_wheel / _step)), consoles.size())
	for i in consoles.size():
		var c := consoles[i]
		if c == _launch_console:
			continue
		c.position = console_rest_position(i)
		# each console turns to show its face toward the camera, with a slow idle spin
		var to_cam := (camera.global_position - c.position)
		c.rotation.y = atan2(to_cam.x, to_cam.z) + sin(_time * 0.8 + i) * 0.25
		var d := absf(angle_difference(console_angle(i), SELECT_ANGLE))
		var h := clampf(1.0 - d / (_step * 0.8), 0.0, 1.0)
		c.set_highlight(h)
		c.scale = Vector3.ONE * lerpf(0.62, 0.95, h)
	fighter.turn_to(SELECT_ANGLE)
	fighter.set_walk(clampf(_wheel_speed * 0.9, 0.0, 1.0))


func _process(delta: float) -> void:
	_update_wheel(delta)
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 3.0)
		camera.position = CAMERA_POS + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.08
	else:
		camera.position = CAMERA_POS


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _launching:
				_finish_launch()  # a tap during the kick skips straight to the games
				return
			_dragging = true
			_drag_start = event.position
			_drag_start_time = _time
			_drag_wheel_start = _wheel_target
			_last_drag_x = event.position.x
		else:
			_dragging = false
			var moved: float = event.position.distance_to(_drag_start)
			if moved < TAP_MAX_MOVE and _time - _drag_start_time < TAP_MAX_TIME:
				_on_tap(event.position)
	elif event is InputEventScreenDrag and _dragging and not _launching:
		var dx: float = event.position.x - _drag_start.x
		_wheel = _drag_wheel_start + dx * DRAG_RADIANS_PER_PIXEL
		_wheel_target = _wheel
		_wheel_speed = absf(event.relative.x) * DRAG_RADIANS_PER_PIXEL * 60.0
		_fling = event.velocity.x * DRAG_RADIANS_PER_PIXEL * 0.12
	elif event is InputEventKey and event.pressed and not event.echo and not _launching:
		match event.keycode:
			KEY_LEFT:
				_wheel_target += _step
			KEY_RIGHT:
				_wheel_target -= _step
			KEY_ENTER, KEY_SPACE:
				launch_selected()


func _on_tap(pos: Vector2) -> void:
	# find the console closest to the tap on screen
	var best := -1
	var best_d := 110.0
	for i in consoles.size():
		if camera.is_position_behind(consoles[i].global_position):
			continue
		var sp := camera.unproject_position(consoles[i].global_position + Vector3(0, 0.25, 0))
		var d := sp.distance_to(pos)
		if d < best_d:
			best_d = d
			best = i
	if best == -1:
		return
	if best == _selected:
		launch_selected()
	else:
		# turn the wheel the short way round to the tapped console
		var diff := angle_difference(console_angle(best), SELECT_ANGLE)
		_wheel_target = roundf((_wheel_target + diff) / _step) * _step


func launch_selected() -> void:
	if _launching:
		return
	_launching = true
	_launch_console = consoles[_selected]
	_launch_id = String(_launch_console.system["id"])
	_wheel_target = roundf(_wheel_target / _step) * _step
	fighter.play_kick()


func _on_kick_impact() -> void:
	if not _launching:
		return
	fx.dragon_strike(fighter.foot_position(), _launch_console.global_position + Vector3(0, 0.25, 0))


func _on_dragon_hit() -> void:
	if not _launching:
		return
	_shake = 1.0
	var c := _launch_console
	var tw := create_tween().set_parallel(true)
	var target := camera.global_position + (CAMERA_LOOK - camera.global_position).normalized() * 1.8
	tw.tween_property(c, "position", target, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(c, "rotation", c.rotation + Vector3(TAU * 1.5, TAU, 0.4), 0.36)
	tw.tween_property(c, "scale", Vector3.ONE * 1.5, 0.36)
	tw.tween_property(flash, "color:a", 1.0, 0.16).set_delay(0.22)
	tw.chain().tween_callback(_finish_launch)


func _finish_launch() -> void:
	if not _launching:
		return
	var id := _launch_id
	system_selected.emit(id)
	KelvpadBridge.open_system(id)
	# reset, so the screen is ready when the player comes back
	_launching = false
	_launch_console = null
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.0, 0.35).set_delay(0.25)
