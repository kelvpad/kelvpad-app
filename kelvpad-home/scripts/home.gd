# Kelvpad living home screen: an open white void with the consoles on glowing pedestals in the back.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
#
# Tap a console: it opens right away (it lifts off its pedestal and flies into the screen, then the app opens
# its games). The fighter is optional fun: tap or drag on the floor and he runs there, tap him and he throws a
# jab-cross; walking him up to a console moves the camera in over his shoulder. (Owner's calls, 2026-12-22:
# no kick, and opening a console never waits for the fighter.)
# On a computer: arrow keys pick a console, Enter goes.
extends Node3D

signal system_selected(system_key: String)

const ARC_RADIUS := 9.0
const ARC_CENTER := Vector3(0, 0, 1.0)
const ARC_SPAN := deg_to_rad(200.0)
const PEDESTAL_HEIGHT := 0.55
const FIGHTER_START := Vector3(0, 0, 3.0)
const AREA_RADIUS := 7.2           # how far from the middle the fighter can run
const RUN_SPEED := 9.0
# wide view: pulled back and up, so there is room to fight
const CAMERA_OFFSET := Vector3(0.0, 6.8, 9.6)
const CAMERA_LOOK_OFFSET := Vector3(0.0, 0.4, -2.2)
# close view: over the fighter's shoulder when he walks up to a console
const ZOOM_START := 4.0    # distance from a console's kick spot where the camera starts moving in
const ZOOM_FULL := 1.0     # fully over the shoulder at this distance
const SHOULDER_BACK := 3.3
const SHOULDER_UP := 2.2
const SHOULDER_SIDE := 2.3
const TAP_MAX_MOVE := 18.0
const TAP_MAX_TIME := 0.3
const PICK_RADIUS_PX := 120.0

var camera: Camera3D
var fighter: KelvpadMannequinFighter
var consoles: Array[KelvpadConsoleModel] = []
var pedestals: Array[Vector3] = []
var _pedestal_rings: Array[StandardMaterial3D] = []
var flash: ColorRect

var _time := 0.0
var _shake := 0.0
var _cam_focus := Vector3.ZERO
var _cam_pos := Vector3.ZERO
var _cam_look := Vector3.ZERO
var _zoom := 0.0
var _zoom_console := -1
var _move_target := Vector3.ZERO
var _moving := false
var _goal_console := -1        # console the fighter is running to (opens it on arrival)
var _keyboard_pick := -1
var _last_played := -1
var _pressed := false
var _press_pos := Vector2.ZERO
var _press_time := 0.0
var _dragged := false
var _launching := false
var _launch_console: KelvpadConsoleModel
var _launch_key := ""


func _ready() -> void:
	_build_world()
	_build_pedestals()
	fighter = KelvpadMannequinFighter.new()
	fighter.scale = Vector3.ONE * 1.5
	fighter.position = FIGHTER_START
	add_child(fighter)
	fighter.turn_to(0.0)  # face the camera
	_build_overlay()
	var last := KelvpadBridge.last_system()
	for i in consoles.size():
		if consoles[i].system["key"] == last:
			_last_played = i
			_keyboard_pick = i
	_cam_focus = Vector3(fighter.position.x * 0.4, 0, fighter.position.z * 0.25)
	_process(0.0)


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
	key.directional_shadow_max_distance = 30.0
	add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, -150, 0)
	fill.light_energy = 0.45
	fill.light_color = Color(0.75, 0.85, 1.0)
	add_child(fill)

	# the floor only shows shadows, so the void has no horizon line
	var floor_mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(80, 80)
	floor_mi.mesh = plane
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.965, 0.972, 0.99)
	floor_mat.shadow_to_opacity = true
	floor_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	floor_mi.material_override = floor_mat
	add_child(floor_mi)

	# a faint navy glow on the floor marks the space you can move around in
	var glow := MeshInstance3D.new()
	var gp := PlaneMesh.new()
	gp.size = Vector2(16, 16)
	glow.mesh = gp
	glow.position = Vector3(ARC_CENTER.x, 0.005, ARC_CENTER.z - 1.0)
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var g := Gradient.new()
	g.set_color(0, Color(0.1, 0.16, 0.42, 0.2))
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
	camera.fov = 50.0
	add_child(camera)


func _build_pedestals() -> void:
	var n := KelvpadSystems.LIST.size()
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.1, 0.14, 0.3)
	stone.roughness = 0.25
	stone.metallic = 0.6
	for i in n:
		var a := -ARC_SPAN / 2.0 + ARC_SPAN * i / (n - 1)
		var base := ARC_CENTER + Vector3(sin(a) * ARC_RADIUS, 0, -cos(a) * ARC_RADIUS)
		pedestals.append(base)
		var ped := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.52
		cyl.bottom_radius = 0.6
		cyl.height = PEDESTAL_HEIGHT
		cyl.radial_segments = 48
		ped.mesh = cyl
		ped.material_override = stone
		ped.position = base + Vector3(0, PEDESTAL_HEIGHT / 2.0, 0)
		add_child(ped)
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.5
		torus.outer_radius = 0.56
		torus.rings = 48
		ring.mesh = torus
		var ring_mat := StandardMaterial3D.new()
		ring_mat.albedo_color = KelvpadConsoleModel.ICE
		ring_mat.emission_enabled = true
		ring_mat.emission = KelvpadConsoleModel.ICE
		ring_mat.emission_energy_multiplier = 1.0
		ring.material_override = ring_mat
		ring.position = base + Vector3(0, PEDESTAL_HEIGHT + 0.01, 0)
		add_child(ring)
		_pedestal_rings.append(ring_mat)
		var c := KelvpadConsoleModel.make(KelvpadSystems.LIST[i])
		add_child(c)
		consoles.append(c)


func _build_overlay() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	flash = ColorRect.new()
	flash.color = Color(1, 1, 1, 0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(flash)


func console_rest_position(i: int) -> Vector3:
	return pedestals[i] + Vector3(0, PEDESTAL_HEIGHT + 0.3 + sin(_time * 1.3 + i * 1.7) * 0.06, 0)


## The spot in front of a pedestal where the fighter stops in front of it.
func stand_spot(i: int) -> Vector3:
	var toward_middle := ARC_CENTER - pedestals[i]
	toward_middle.y = 0
	toward_middle = toward_middle.normalized()
	# stand a little to one side, so in the close-up he and the console are both in view
	var side := toward_middle.cross(Vector3.UP)
	return pedestals[i] + toward_middle * 1.45 + side * 0.6


func _clamp_to_area(p: Vector3) -> Vector3:
	var flat := Vector3(p.x - ARC_CENTER.x, 0, p.z - ARC_CENTER.z)
	if flat.length() > AREA_RADIUS:
		flat = flat.normalized() * AREA_RADIUS
	return Vector3(ARC_CENTER.x + flat.x, 0, ARC_CENTER.z + flat.z)


## Run to a floor point.
func run_to(p: Vector3) -> void:
	_goal_console = -1
	_move_target = _clamp_to_area(p)
	_moving = true


## Open a console right away: the fighter turns to watch it fly into the screen.
func open_console(i: int) -> void:
	if _launching:
		return
	_moving = false
	_goal_console = -1
	_start_open(i)


## Walk the fighter up to a console (used by tests; tapping a console opens it right away instead).
func go_to_console(i: int) -> void:
	if _launching:
		return
	_goal_console = i
	_move_target = stand_spot(i)
	_moving = true


func _process(delta: float) -> void:
	_time += delta
	_update_fighter(delta)
	_update_consoles()
	_update_camera(delta)


func _update_fighter(delta: float) -> void:
	if not _moving:
		fighter.set_walk(0.0)
		return
	var to := _move_target - fighter.position
	to.y = 0
	var dist := to.length()
	if dist < 0.05:
		_moving = false
		fighter.set_walk(0.0)
		if _goal_console >= 0:
			_start_open(_goal_console)
		else:
			fighter.turn_to(0.0)
		return
	var step := minf(dist, RUN_SPEED * delta)
	fighter.position += to / dist * step
	fighter.turn_to(atan2(to.x, to.z))
	fighter.set_walk(clampf(dist / 2.5, 0.3, 1.0))


func _update_consoles() -> void:
	var near := -1
	var near_d := 2.2
	for i in consoles.size():
		var d := fighter.position.distance_to(stand_spot(i))
		if d < near_d:
			near_d = d
			near = i
	for i in consoles.size():
		var c := consoles[i]
		if c == _launch_console:
			continue
		c.position = console_rest_position(i)
		var to_cam := camera.global_position - c.position
		c.rotation.y = atan2(to_cam.x, to_cam.z) + sin(_time * 0.8 + i) * 0.3
		var h := 0.0
		if i == _goal_console or i == near:
			h = 1.0
		elif i == _keyboard_pick:
			h = 0.7
		elif i == _last_played:
			h = 0.45 + 0.15 * sin(_time * 3.0)  # the console played last pulses gently
		c.set_highlight(h)
		c.label.visible = true
		c.label.modulate.a = lerpf(0.8, 1.0, h)
		c.scale = Vector3.ONE * lerpf(1.25, 1.45, h)
		_pedestal_rings[i].emission_energy_multiplier = lerpf(0.8, 4.0, h)


func _update_camera(delta: float) -> void:
	var k := 1.0 - exp(-4.0 * delta) if delta > 0.0 else 1.0
	# wide view follows the fighter loosely
	var follow := Vector3(fighter.position.x * 0.4, 0, fighter.position.z * 0.25)
	_cam_focus = _cam_focus.lerp(follow, k)
	var wide_pos := _cam_focus + CAMERA_OFFSET
	var wide_look := _cam_focus + CAMERA_LOOK_OFFSET
	# close view: the console he is heading to (or standing near) fills the screen over his shoulder
	var target := _goal_console
	if _launching and _launch_console != null:
		target = consoles.find(_launch_console)
	if target < 0:
		var best := ZOOM_START
		for i in consoles.size():
			var d := fighter.position.distance_to(stand_spot(i))
			if d < best:
				best = d
				target = i
	var want := 0.0
	if target >= 0:
		var d := fighter.position.distance_to(stand_spot(target))
		want = clampf((ZOOM_START - d) / (ZOOM_START - ZOOM_FULL), 0.0, 1.0)
		want = want * want * (3.0 - 2.0 * want)
		_zoom_console = target
	_zoom = lerpf(_zoom, want, k) if delta > 0.0 else want
	var pos := wide_pos
	var look := wide_look
	if _zoom_console >= 0 and _zoom > 0.001:
		var console_pos := pedestals[_zoom_console] + Vector3(0, PEDESTAL_HEIGHT + 0.5, 0)
		var dir := console_pos - stand_spot(_zoom_console)
		dir.y = 0
		dir = dir.normalized()
		var side := dir.cross(Vector3.UP).normalized()
		var spot := stand_spot(_zoom_console).lerp(fighter.position, 0.5)
		var close_pos := spot - dir * SHOULDER_BACK + Vector3.UP * SHOULDER_UP - side * SHOULDER_SIDE
		pos = wide_pos.lerp(close_pos, _zoom)
		look = wide_look.lerp(console_pos - side * 0.5, _zoom)
	_cam_pos = pos
	_cam_look = look
	var shake := Vector3.ZERO
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 3.0)
		shake = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake * 0.08
	camera.position = _cam_pos + shake
	camera.look_at(_cam_look)


func _floor_point(screen_pos: Vector2) -> Variant:
	var from := camera.project_ray_origin(screen_pos)
	var dir := camera.project_ray_normal(screen_pos)
	if absf(dir.y) < 0.0001:
		return null
	var t := -from.y / dir.y
	if t < 0.0:
		return null
	return from + dir * t


func _hits_fighter(screen_pos: Vector2) -> bool:
	var chest := fighter.global_position + Vector3(0, 1.4, 0)
	if camera.is_position_behind(chest):
		return false
	return camera.unproject_position(chest).distance_to(screen_pos) < 90.0


func _pick_console(screen_pos: Vector2) -> int:
	var best := -1
	var best_d := PICK_RADIUS_PX
	for i in consoles.size():
		var p := consoles[i].global_position + Vector3(0, 0.2, 0)
		if camera.is_position_behind(p):
			continue
		var d := camera.unproject_position(p).distance_to(screen_pos)
		if d < best_d:
			best_d = d
			best = i
	return best


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _launching or _goal_console >= 0:
				if _goal_console >= 0 and not _launching:
					# tapped again while he runs to a console: skip straight to its games
					_launch_console = consoles[_goal_console]
					_launch_key = String(_launch_console.system["key"])
					_launching = true
				_finish_launch()
				return
			_pressed = true
			_dragged = false
			_press_pos = event.position
			_press_time = _time
		else:
			if not _pressed:
				return
			_pressed = false
			var moved: float = event.position.distance_to(_press_pos)
			if not _dragged and moved < TAP_MAX_MOVE and _time - _press_time < TAP_MAX_TIME:
				var i := _pick_console(event.position)
				if i >= 0:
					open_console(i)
				elif _hits_fighter(event.position):
					fighter.play_combo()
				else:
					var p: Variant = _floor_point(event.position)
					if p != null:
						run_to(p)
	elif event is InputEventScreenDrag and _pressed and not _launching:
		if event.position.distance_to(_press_pos) >= TAP_MAX_MOVE:
			_dragged = true
		if _dragged:
			var p: Variant = _floor_point(event.position)
			if p != null:
				run_to(p)
	elif event is InputEventKey and event.pressed and not event.echo and not _launching:
		match event.keycode:
			KEY_LEFT:
				_keyboard_pick = maxi(0, _keyboard_pick - 1) if _keyboard_pick >= 0 else 0
			KEY_RIGHT:
				_keyboard_pick = mini(consoles.size() - 1, _keyboard_pick + 1)
			KEY_ENTER, KEY_SPACE:
				if _keyboard_pick >= 0:
					open_console(_keyboard_pick)


func _start_open(i: int) -> void:
	_launching = true
	_launch_console = consoles[i]
	_launch_key = String(_launch_console.system["key"])
	var to := pedestals[i] - fighter.position
	fighter.turn_to(atan2(to.x, to.z))
	var c := _launch_console
	c.set_highlight(1.0)
	var lift := c.position + Vector3(0, 0.6, 0)
	var to_cam := camera.global_position - lift
	var target := camera.global_position - camera.global_transform.basis.z * 1.6
	var tw := create_tween()
	# lift off the pedestal and turn to face the player
	tw.tween_property(c, "position", lift, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(c, "rotation", Vector3(0, atan2(to_cam.x, to_cam.z), 0), 0.25)
	# then fly into the screen
	tw.tween_property(c, "position", target, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(c, "scale", Vector3.ONE * 1.8, 0.32)
	tw.parallel().tween_property(flash, "color:a", 1.0, 0.14).set_delay(0.2)
	tw.tween_callback(_finish_launch)


func _finish_launch() -> void:
	if not _launching:
		return
	var key := _launch_key
	system_selected.emit(key)
	KelvpadBridge.open_system(key)
	# reset, so the screen is ready when the player comes back
	_launching = false
	_launch_console = null
	_goal_console = -1
	_moving = false
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.0, 0.35).set_delay(0.25)
