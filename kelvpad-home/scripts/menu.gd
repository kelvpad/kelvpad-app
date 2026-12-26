# Kelvpad living home screen (owner's look, 2026-12-26): the host in the dark with a warm glow, and the consoles in
# a row you swipe across. The one in the middle is lit; its neighbors run off the edges, so people know to swipe.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# OPEN fades the host away while the console glides to where the game list shows it, so the app's next page takes
# over without a cut. Coming back plays the same thing in reverse. The older layouts are kept as backups
# (list_menu.tscn, pedestals.tscn).
extends Node3D

signal system_selected(system_key: String)

const HOST_POS := Vector3(0.95, 0, 0)
const SHORT_SIDE := 740
const LONG_SIDE := 1600
const AD_HEIGHT := 104.0
const DARK := KelvpadMenuBackdrop.DARK
const EMBER := Color(1.0, 0.54, 0.30)
const CONSOLE_DEPTH := 0.6           # the row floats this far in front of the camera
const SHADE_DEPTH := 0.85            # always between the row and the host
const TAP_MAX_MOVE := 18.0
const OPEN_SECONDS := 0.38

var camera: Camera3D
var host: KelvpadMannequinFighter
var backdrop: KelvpadMenuBackdrop
var sound: KelvpadMenuSound
var scroll := 0.0                    # which console is in the middle; may run past the ends, the row loops
var target := 0

var _tall := true
var _time := 0.0
var _row: Node3D
var _consoles := {}                  # place in the row -> its nodes
var _shade: MeshInstance3D
var _ring: MeshInstance3D
var _ui: Control
var _touch: Control
var _edges: TextureRect
var _name: Label
var _count: Label
var _open: Button
var _fight: Button
var _arrows: Array[Button] = []
var _round: Array[Button] = []
var _ad: Panel
var _toast: Label
var _light: Font = load("res://third_party/fonts/Montserrat-Light.ttf")
var _medium: Font = load("res://third_party/fonts/Montserrat-Medium.ttf")
var _center := Vector2.ZERO          # middle of the lit console, on the canvas
var _console_box := Vector2.ZERO     # the room it may fill
var _spacing := 400.0
var _float_line := 0.0               # every console floats with its lowest point here
var _ring_line := 0.0                # the middle of the ring, which lies on the floor below all of them
var _pressed := false
var _dragged := false
var _press := Vector2.ZERO
var _press_scroll := 0.0
var _velocity := 0.0
var _opening := 0.0                  # 0 = menu, 1 = handed over to the game list
var _busy := false


func _ready() -> void:
	_build_world()
	host = KelvpadMannequinFighter.new()
	host.position = HOST_POS
	add_child(host)
	sound = KelvpadMenuSound.new()
	add_child(sound)
	_build_row()
	_build_ui()
	var last := KelvpadBridge.last_system()
	for i in KelvpadSystems.LIST.size():
		if KelvpadSystems.LIST[i]["key"] == last:
			target = i
	scroll = target - 2.6            # rolls in when the app opens, so everyone sees that the row moves
	get_window().size_changed.connect(_fit_screen)
	_fit_screen()
	host.rotation.y = _host_yaw()
	_show_name()
	if OS.has_feature("kelvpad_test"):
		var phone_test := KelvpadPhoneTest.new()
		phone_test.host = host
		phone_test.host_position = HOST_POS
		add_child(phone_test)


func selected() -> int:
	return posmod(target, KelvpadSystems.LIST.size())


# --- the 3D scene ---

func _build_world() -> void:
	var back := CanvasLayer.new()
	back.layer = -1
	add_child(back)
	backdrop = KelvpadMenuBackdrop.new()
	back.add_child(backdrop)
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.50, 0.44, 0.55)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.glow_enabled = false         # hardly visible here, and it took a third of the drawing time
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38, -28, 0)
	key.light_color = Color(1.0, 0.88, 0.80)
	key.light_energy = 0.95
	key.shadow_enabled = true
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	key.directional_shadow_max_distance = 8.0
	add_child(key)
	var rim := DirectionalLight3D.new()      # the fire behind him outlines him in orange
	rim.rotation_degrees = Vector3(8, 158, 0)
	rim.light_color = Color(1.0, 0.42, 0.12)
	rim.light_energy = 2.3
	add_child(rim)
	var side := OmniLight3D.new()
	side.position = HOST_POS + Vector3(-1.1, 0.5, -0.4)
	side.light_color = Color(1.0, 0.36, 0.10)
	side.light_energy = 1.8
	side.omni_range = 3.5
	add_child(side)
	camera = Camera3D.new()
	camera.fov = 42.0
	add_child(camera)


func _build_row() -> void:
	_row = Node3D.new()
	camera.add_child(_row)
	# a dark fade between the host and the consoles
	_shade = MeshInstance3D.new()
	_shade.mesh = QuadMesh.new()
	_shade.position.z = -SHADE_DEPTH
	_shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.add_child(_shade)
	# the thin glowing ring the lit console stands on
	_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.494
	torus.outer_radius = 0.5
	torus.rings = 96
	torus.ring_segments = 6
	_ring.mesh = torus
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = Color(1.0, 0.52, 0.24, 0.8)
	_ring.material_override = glow
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_row.add_child(_ring)


func _fade_material() -> StandardMaterial3D:
	var clear := DARK
	clear.a = 0.0
	var full := DARK
	full.a = 0.97
	var g := Gradient.new()
	if _tall:
		g.offsets = PackedFloat32Array([0.0, 0.42, 0.565, 1.0])
	else:
		g.offsets = PackedFloat32Array([0.0, 0.42, 0.66, 1.0])
	g.colors = PackedColorArray([clear, clear, full, full]) if _tall else PackedColorArray([full, full, clear, clear])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill_from = Vector2.ZERO
	tex.fill_to = Vector2(0, 1) if _tall else Vector2(1, 0)
	tex.width = 4 if _tall else 256
	tex.height = 256 if _tall else 4
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = tex
	return m


## Canvas pixels to meters, at this distance from the camera.
func _meters(depth: float) -> float:
	return 2.0 * depth * tan(deg_to_rad(camera.fov * 0.5)) / _screen().y


func _screen() -> Vector2:
	return get_viewport().get_visible_rect().size


func _at(p: Vector2, depth: float) -> Vector3:
	var s := _screen()
	return Vector3((p.x - s.x * 0.5) * _meters(depth), (s.y * 0.5 - p.y) * _meters(depth), -depth)


func _add_console(place: int) -> void:
	var model := KelvpadConsoleModel.make(KelvpadSystems.LIST[posmod(place, KelvpadSystems.LIST.size())])
	model.label.visible = false
	model.set_dark_glass()
	var box := AABB()
	var first := true
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var b: AABB = mi.transform * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	model.position = -box.get_center()
	var turner := Node3D.new()
	turner.add_child(model)
	var stand := Node3D.new()
	stand.rotation.x = 0.36          # tipped toward the camera, so its top and screen show
	stand.add_child(turner)
	_row.add_child(stand)
	_consoles[place] = {"stand": stand, "turner": turner, "box": box.size}


func _place_consoles() -> void:
	var middle := roundi(scroll)
	for place in range(middle - 2, middle + 3):
		if not _consoles.has(place):
			_add_console(place)
	for place in _consoles.keys():
		if absf(place - scroll) > 3.2:
			_consoles[place].stand.queue_free()
			_consoles.erase(place)
	var ease_open := smoothstep(0.0, 1.0, _opening)
	var goal := open_console_spot()
	for place in _consoles:
		var c: Dictionary = _consoles[place]
		var d: float = place - scroll
		var near := clampf(1.0 - absf(d), 0.0, 1.0)
		var room: Vector2 = _console_box * lerpf(0.62, 1.0, smoothstep(0.0, 1.0, near))
		var spot := _center + Vector2(d * _spacing, 0)
		var b: Vector3 = c.box
		var tall_one := b.y > b.x            # upright handhelds may stand a little higher
		if tall_one:
			room.y *= 1.18
		if place == target:
			room = room.lerp(goal[1], ease_open)
			spot = spot.lerp(goal[0], ease_open)
		var pixels := minf(room.x / (b.x * 0.92 + b.z * 0.42), room.y / (b.y * 0.94 + b.z * 0.36))
		c.stand.position = _at(spot, CONSOLE_DEPTH)
		c.stand.scale = Vector3.ONE * pixels * _meters(CONSOLE_DEPTH)
		# while opening it leaves the line and glides to its place in the game list
		var up := (_lowest(c, spot, pixels) - _float_line) * (1.0 - ease_open if place == target else 1.0)
		c.stand.position = _at(spot - Vector2(0, up), CONSOLE_DEPTH)
		c.turner.rotation.y = -0.42 + sin(_time * 0.8) * 0.16 * near * (1.0 - ease_open)
		c.stand.visible = place == target or (_opening < 0.6 and absf(d) < (1.7 if _tall else 1.25))
	_ring.position = _at(Vector2(_center.x, _ring_line), CONSOLE_DEPTH)
	# seen almost from the side, wherever it sits on the screen
	_ring.rotation.x = 0.075 - atan((_ring_line - _screen().y * 0.5) * _meters(1.0))
	_ring.scale = Vector3.ONE * _console_box.x * 0.86 * _meters(CONSOLE_DEPTH)
	_ring.visible = _opening < 0.05


## The lowest point of a console on the canvas, however far it sways, so that it does not bob up and down.
func _lowest(c: Dictionary, spot: Vector2, pixels: float) -> float:
	var half: Vector3 = c.box * 0.5
	var middle := _at(spot, CONSOLE_DEPTH)
	var size := pixels * _meters(CONSOLE_DEPTH)
	var low := -INF
	for yaw in [-0.58, -0.42, -0.26]:
		var turn: Basis = c.stand.basis.orthonormalized() * Basis(Vector3.UP, yaw)
		for corner in 4:
			var p := middle + turn * Vector3(half.x * (1 if corner & 1 else -1), -half.y, half.z * (1 if corner & 2 else -1)) * size
			low = maxf(low, _screen().y * 0.5 + p.y / p.z / _meters(1.0))
	return low


## Where the game list shows the console (middle and size, on this canvas). Keep in step with KelvpadGamesScreen.kt.
func open_console_spot() -> Array:
	var s := _screen()
	if _tall:
		return [Vector2(s.x * 0.745, s.x * 0.31), Vector2(s.x * 0.42, s.x * 0.24)]
	return [Vector2(s.y * 0.30, s.y * 0.36), Vector2(s.y * 0.44, s.y * 0.26)]


# --- the flat parts: name, buttons, ad space ---

func _build_ui() -> void:
	var front := CanvasLayer.new()
	front.layer = 1
	add_child(front)
	_ui = Control.new()
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.add_child(_ui)
	_touch = Control.new()
	_touch.mouse_filter = Control.MOUSE_FILTER_STOP
	_touch.gui_input.connect(_on_touch)
	_ui.add_child(_touch)
	_edges = TextureRect.new()       # the row fades into the dark at both ends
	_edges.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edges.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var dim := Color8(1, 1, 6, 235)
	var clear := Color(dim, 0.0)
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.26, 0.74, 1.0])
	g.colors = PackedColorArray([dim, clear, clear, dim])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 256
	tex.height = 4
	_edges.texture = tex
	_ui.add_child(_edges)
	_name = _label(_light, 50, Color.WHITE)
	var wide := FontVariation.new()
	wide.base_font = _light
	wide.spacing_glyph = 8
	_name.add_theme_font_override("font", wide)
	_count = _label(_medium, 21, Color(1, 1, 1, 0.55))
	_open = _pill("OPEN", true)
	_open.pressed.connect(open_selected)
	_fight = _pill("FIGHT", false)
	_fight.pressed.connect(func():
		sound.click()
		_say("The fight is coming soon"))
	for step in [-1, 1]:
		var a := _icon_button(_draw_arrow.bind(step), false)
		a.pressed.connect(func(): _step(step))
		_arrows.append(a)
	var search := _icon_button(_draw_search, true)
	search.pressed.connect(_open_screen.bind("search"))
	var settings := _icon_button(_draw_settings, true)
	settings.pressed.connect(_open_screen.bind("settings"))
	_round = [search, settings]
	_ad = Panel.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.102, 0.110, 0.145)
	_ad.add_theme_stylebox_override("panel", s)
	_ui.add_child(_ad)
	var note := _label(_medium, 20, Color(1, 1, 1, 0.35))
	note.text = "Space for the ad"
	note.reparent(_ad)
	note.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_toast = _label(_medium, 24, EMBER)
	_toast.modulate.a = 0.0


func _label(font: Font, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(l)
	return l


func _pill(text: String, filled: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	var f := FontVariation.new()
	f.base_font = _medium
	f.spacing_glyph = 3
	b.add_theme_font_override("font", f)
	b.add_theme_font_size_override("font_size", 25)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(36)
		s.corner_detail = 16
		s.anti_aliasing = true
		var down: bool = state == "pressed"
		if filled:
			s.bg_color = Color(0.8, 0.8, 0.84) if down else Color.WHITE
		else:
			s.bg_color = Color(1.0, 0.5, 0.25, 0.25) if down else Color(0.07, 0.08, 0.12, 0.6)
			s.border_color = Color(1.0, 0.51, 0.24, 0.8)
			s.set_border_width_all(2)
		b.add_theme_stylebox_override(state, s)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(c, Color(0.08, 0.085, 0.11) if filled else Color(1.0, 0.72, 0.54))
	_ui.add_child(b)
	return b


func _icon_button(drawing: Callable, framed: bool) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed"]:
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(32)
		s.corner_detail = 16
		s.bg_color = Color(0.07, 0.08, 0.12, 0.5) if framed else Color(1, 1, 1, 0.0)
		if state == "pressed":
			s.bg_color = Color(1, 1, 1, 0.16)
		if framed:
			s.border_color = Color(1, 1, 1, 0.17)
			s.set_border_width_all(1)
		b.add_theme_stylebox_override(state, s)
	b.draw.connect(func(): drawing.call(b))
	_ui.add_child(b)
	return b


func _draw_arrow(b: Button, step: int) -> void:
	var c := b.size * 0.5
	b.draw_polyline(PackedVector2Array([c + Vector2(-5 * step, -11), c + Vector2(6 * step, 0), c + Vector2(-5 * step, 11)]),
		Color(1, 1, 1, 0.75), 2.2, true)


func _draw_search(b: Button) -> void:
	var c := b.size * 0.5
	b.draw_arc(c + Vector2(-2, -2), 8.5, 0, TAU, 40, Color.WHITE, 1.9, true)
	b.draw_line(c + Vector2(4.4, 4.4), c + Vector2(11, 11), Color.WHITE, 1.9, true)


func _draw_settings(b: Button) -> void:
	var c := b.size * 0.5
	for row in [[-5.5, 4.0], [5.5, -4.0]]:
		var y: float = row[0]
		var knob: float = row[1]
		b.draw_line(c + Vector2(-11, y), c + Vector2(knob - 3.4, y), Color.WHITE, 1.9, true)
		b.draw_line(c + Vector2(knob + 3.4, y), c + Vector2(11, y), Color.WHITE, 1.9, true)
		b.draw_arc(c + Vector2(knob, y), 3.4, 0, TAU, 24, Color.WHITE, 1.9, true)


## Lays everything out for the way the phone is held. Runs at the start and every time the phone turns.
func _fit_screen() -> void:
	var window := get_window()
	_tall = window.size.y > window.size.x
	window.content_scale_size = Vector2i(SHORT_SIDE, LONG_SIDE) if _tall else Vector2i(LONG_SIDE, SHORT_SIDE)
	var s := _screen()
	backdrop.tall = _tall
	camera.position = Vector3(0.70, 1.22, 2.45) if _tall else Vector3(0.30, 1.40, 1.32)
	camera.look_at(Vector3(0.90, 0.99, 0) if _tall else Vector3(0.47, 1.37, 0))
	host.turn_to(_host_yaw())
	var view := 2.0 * SHADE_DEPTH * tan(deg_to_rad(camera.fov * 0.5))
	(_shade.mesh as QuadMesh).size = Vector2(view * s.x / s.y, view) * 1.01
	_shade.material_override = _fade_material()
	_ui.size = s
	_touch.size = s
	var middle := s.x * 0.5 if _tall else s.x * 0.27
	var bottom := s.y - AD_HEIGHT
	var half := s.x * 0.5 if _tall else s.x * 0.27
	_console_box = Vector2(430, 230) if _tall else Vector2(380, 200)
	_spacing = 385.0 if _tall else 340.0
	_center = Vector2(middle, bottom - 442.0) if _tall else Vector2(middle, bottom - 405.0)
	_float_line = bottom - (344.0 if _tall else 332.0)
	_ring_line = bottom - (322.0 if _tall else 310.0)
	var y := bottom - (274.0 if _tall else 262.0)
	_put(_name, Vector2(middle, y), Vector2(half * 2.0, 70))
	_put(_count, Vector2(middle, y + 50), Vector2(half * 2.0, 30))
	_put(_arrows[0], Vector2(middle - half + 58, y), Vector2(84, 84))
	_put(_arrows[1], Vector2(middle + half - 58, y), Vector2(84, 84))
	_put(_open, Vector2(middle - 114, bottom - 97), Vector2(210, 72))
	_put(_fight, Vector2(middle + 114, bottom - 97), Vector2(210, 72))
	_put(_toast, Vector2(middle, bottom - 36), Vector2(half * 2.0, 34))
	_put(_edges, Vector2(middle, _center.y), Vector2(half * 2.0, 330))
	var top := 94.0 if _tall else 60.0
	_put(_round[1], Vector2(s.x - 66, top), Vector2(64, 64))
	_put(_round[0], Vector2(s.x - 144, top), Vector2(64, 64))
	_ad.position = Vector2(middle - half, bottom)
	_ad.size = Vector2(half * 2.0, AD_HEIGHT)


func _put(c: Control, middle: Vector2, box: Vector2) -> void:
	c.size = box
	c.position = middle - box * 0.5


func _host_yaw() -> float:
	return -0.30 if _tall else -0.62


# --- swiping and tapping ---

func _on_touch(event: InputEvent) -> void:
	if _busy:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_pressed = true
			_dragged = false
			_press = event.position
			_press_scroll = scroll
			_velocity = 0.0
		elif _pressed:
			_pressed = false
			if _dragged:
				# a quick swipe spins past several consoles
				_choose(roundi(scroll - clampf(_velocity * 0.16, -4.0, 4.0)))
			else:
				_tap(event.position)
	elif event is InputEventScreenDrag and _pressed:
		if event.position.distance_to(_press) >= TAP_MAX_MOVE:
			_dragged = true
		if _dragged:
			scroll = _press_scroll - (event.position.x - _press.x) / _spacing
			_velocity = event.velocity.x / _spacing
			_choose(roundi(scroll))


func _tap(p: Vector2) -> void:
	if absf(p.y - _center.y) > _console_box.y * 0.7:
		return
	var step := roundi((p.x - _center.x) / _spacing)
	if step == 0:
		open_selected()
	elif absf(p.x - _center.x) < _edges.size.x * 0.5:
		_step(step)


func _step(step: int) -> void:
	if not _busy:
		_choose(target + step)


func _choose(place: int) -> void:
	if place == target:
		return
	target = place
	_show_name()
	sound.click()
	if OS.get_name() == "Android":
		Input.vibrate_handheld(12)


func _show_name() -> void:
	_name.text = String(KelvpadSystems.LIST[selected()]["name"]).to_upper()
	# long names get smaller instead of touching the arrows
	var font := _name.get_theme_font("font")
	var wide := font.get_string_size(_name.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x
	_name.add_theme_font_size_override("font_size", int(50.0 * minf(1.0, 520.0 / wide)))
	_count.text = "%d of %d" % [selected() + 1, KelvpadSystems.LIST.size()]


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed):
		return
	match event.keycode:
		KEY_LEFT:
			_step(-1)
		KEY_RIGHT:
			_step(1)
		KEY_ENTER, KEY_SPACE:
			open_selected()


func _say(text: String) -> void:
	_toast.text = text
	var tw := create_tween()
	tw.tween_property(_toast, "modulate:a", 1.0, 0.15)
	tw.tween_interval(1.6)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.4)


# --- into the game list and back ---

func _open_screen(screen: String) -> void:
	if not _busy:
		sound.click()
		KelvpadBridge.open_screen(screen)


func open_selected() -> void:
	if _busy:
		return
	_busy = true
	sound.open()
	sound.fade_out(OPEN_SECONDS)
	var key := String(KelvpadSystems.LIST[selected()]["key"])
	var tw := create_tween()
	tw.tween_property(self, "_opening", 1.0, OPEN_SECONDS)
	tw.tween_callback(func():
		system_selected.emit(key)
		KelvpadBridge.open_system(key)
		if OS.get_name() != "Android":
			_come_back())


func _come_back() -> void:
	var tw := create_tween()
	tw.tween_property(self, "_opening", 0.0, OPEN_SECONDS)
	tw.tween_callback(func(): _busy = false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED:
		if sound:
			sound.refresh()
		if _busy and _opening >= 1.0:
			_come_back()


func _process(delta: float) -> void:
	_time += delta
	if not _pressed:
		scroll = lerpf(scroll, float(target), 1.0 - exp(-7.0 * delta))
	_place_consoles()
	# the host and the flat parts fade into the dark while the console glides away
	var gone := smoothstep(0.0, 0.8, _opening)
	_ui.modulate.a = 1.0 - gone
	_veil(gone)


var _veil_mesh: MeshInstance3D

func _veil(amount: float) -> void:
	if _veil_mesh == null:
		_veil_mesh = MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2.ONE * 6.0
		_veil_mesh.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.render_priority = 1
		_veil_mesh.material_override = m
		_veil_mesh.position.z = -(SHADE_DEPTH - 0.01)
		_veil_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		camera.add_child(_veil_mesh)
	_veil_mesh.visible = amount > 0.001
	_veil_mesh.material_override.albedo_color = Color(DARK, amount)
