# Kelvpad home screen: the "Run test" button and results page, for test builds only (export feature "kelvpad_test").
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# Adds more and more fighters, then switches the costly effects off one at a time, and measures each step. The
# results page says in plain words what is fine and what is not. Nothing leaves the phone unless Share is pressed.
class_name KelvpadPhoneTest
extends CanvasLayer

const TEST_VERSION := 6
const SETTLE_SECONDS := 1.5
const MEASURE_SECONDS := 4.0
const REAL_FIGHTER_LEVEL := 4        # four mannequins are about as detailed as the real fighter
const FIGHTERS := [1, 4, 8, 14]
const EFFECTS := {
	"shadows": "Shadows", "glow": "Glow", "edges": "Edge smoothing", "sharpness": "Full sharpness",
	"background": "Moving background"}
const MARKER := "user://test_running.txt"

const NAVY := Color(0.05, 0.07, 0.17)
const ICE := Color(0.75, 0.86, 1.0)
const COLORS := {"GOOD": Color(0.1, 0.5, 0.25), "OKAY": Color(0.68, 0.42, 0.0), "PROBLEM": Color(0.78, 0.1, 0.15),
	"NO DATA": Color(0.32, 0.36, 0.46)}

var host_position := Vector3.ZERO
var host: Node3D
var _speed: Label
var _run: Button
var _graphics: Button                # restarts the menu with Godot's other renderer, to compare
var _page: Control
var _blocker: Control                # catches taps during the test, so the list does not react
var _extras: Array[Node3D] = []
var _triangles_each := 0
var _running := false
var _cancelled := false
var _opening_ms := -1
var _stopped_at := ""                # the step the last test was on, if the app died during it
var _report := ""

var _last_usec := 0
var _window: Array[float] = []       # real seconds each picture took, since the last clear
var _gpu_ms := 0.0
var _cpu_ms := 0.0


func _ready() -> void:
	layer = 10
	if FileAccess.file_exists(MARKER):
		_stopped_at = FileAccess.get_file_as_string(MARKER)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(MARKER))
	_triangles_each = _count_triangles(host)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	_blocker = Control.new()
	_blocker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_blocker.visible = false
	add_child(_blocker)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	box.offset_top = 62 if _is_tall() else 28
	box.offset_left = 34
	add_child(box)
	_run = _button("Run test", _start)
	box.add_child(_run)
	_speed = Label.new()
	_speed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speed.add_theme_font_size_override("font_size", 24)
	_speed.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	box.add_child(_speed)
	if OS.get_name() == "Android":
		var light := RenderingServer.get_current_rendering_method() == "gl_compatibility"
		_graphics = _button("Graphics: light" if light else "Graphics: full", KelvpadBridge.switch_graphics)
		_graphics.custom_minimum_size = Vector2(190, 52)
		_graphics.add_theme_font_size_override("font_size", 20)
		box.add_child(_graphics)
	await get_tree().process_frame
	await get_tree().process_frame
	_opening_ms = int(KelvpadBridge.phone_info().get("since_start_ms", -1))
	print("[KelvpadTest] ready, run button at ", _run.get_global_rect())


func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(190, 76)
	b.add_theme_font_size_override("font_size", 32)
	for state in ["normal", "hover", "pressed"]:
		var s := StyleBoxFlat.new()
		s.bg_color = Color(0.86, 0.11, 0.17) if state != "pressed" else Color(0.6, 0.06, 0.1)
		s.set_corner_radius_all(10)
		s.set_content_margin_all(14)
		b.add_theme_stylebox_override(state, s)
	b.add_theme_stylebox_override("disabled", b.get_theme_stylebox("pressed"))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(c, Color.WHITE)
	b.pressed.connect(action)
	return b


func _count_triangles(node: Node) -> int:
	var indices := 0
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh as ArrayMesh
		if mesh:
			for s in mesh.get_surface_count():
				indices += mesh.surface_get_array_index_len(s)
	return indices / 3


func _notification(what: int) -> void:
	# the phone was locked or another app came up: the numbers would be wrong
	if what == NOTIFICATION_APPLICATION_PAUSED and _running:
		_cancelled = true


func _process(_delta: float) -> void:
	# real clock: Godot shortens "delta" when frames are very slow, which would make the phone look faster
	var now := Time.get_ticks_usec()
	if _last_usec > 0:
		_window.append((now - _last_usec) / 1000000.0)
		var rid := get_viewport().get_viewport_rid()
		_gpu_ms += RenderingServer.viewport_get_measured_render_time_gpu(rid)
		_cpu_ms += RenderingServer.viewport_get_measured_render_time_cpu(rid) \
			+ RenderingServer.get_frame_setup_time_cpu()
	_last_usec = now
	if not _running and _seconds() >= 2.0:
		_speed.text = "%.0f FPS" % (_window.size() / _seconds())
		print("[KelvpadPerf] ", _speed.text)
		_clear_window()


func _seconds() -> float:
	var total := 0.0
	for s in _window:
		total += s
	return total


func _clear_window() -> void:
	_window.clear()
	_gpu_ms = 0.0
	_cpu_ms = 0.0


func _set_fighters(count: int) -> void:
	for f in _extras:
		f.queue_free()
	_extras.clear()
	for i in count - 1:
		var f := KelvpadMannequinFighter.new()
		# rows behind the host, spread out so every one of them is on screen
		f.position = host_position + Vector3(-1.2 + (i % 5) * 0.55, 0, -1.2 - floorf(i / 5.0) * 0.8)
		get_parent().add_child(f)
		_extras.append(f)


## Switches one effect off (or back on) and returns nothing; the scene is put back after every step.
func _set_effect(effect: String, on: bool) -> void:
	match effect:
		"shadows":
			for l in get_parent().find_children("*", "DirectionalLight3D", true, false):
				if on and l.has_meta("had_shadow"):
					l.shadow_enabled = true
				elif not on and l.shadow_enabled:
					l.set_meta("had_shadow", true)
					l.shadow_enabled = false
		"glow":
			for w in get_parent().find_children("*", "WorldEnvironment", true, false):
				w.environment.glow_enabled = on
		"edges":
			get_viewport().msaa_3d = ProjectSettings.get_setting("rendering/anti_aliasing/quality/msaa_3d") \
				if on else Viewport.MSAA_DISABLED
		"sharpness":
			get_viewport().scaling_3d_scale = 1.0 if on else 0.7
		"background":
			for c in get_parent().find_children("*", "Control", true, false):
				if c is KelvpadMenuBackdrop or c is KelvpadInkBackground:
					c.set_process(on)


func _measure(title: String, step: int, steps: int) -> Dictionary:
	_run.text = "Testing %d of %d" % [step, steps]
	_speed.text = title
	var marker := FileAccess.open(MARKER, FileAccess.WRITE)
	if marker:
		marker.store_string(title)
		marker.close()
	_clear_window()
	while _seconds() < SETTLE_SECONDS and not _cancelled:
		await get_tree().process_frame
	_clear_window()
	while _seconds() < MEASURE_SECONDS and not _cancelled:
		await get_tree().process_frame
	var n := maxi(_window.size(), 1)
	var sorted := _window.duplicate()
	sorted.sort()
	var slow: float = sorted[mini(int(n * 0.95), n - 1)] if not sorted.is_empty() else 0.0
	var r := {"title": title, "fps": n / maxf(_seconds(), 0.001), "frame_ms": _seconds() * 1000.0 / n,
		"slow_ms": slow * 1000.0, "gpu_ms": _gpu_ms / n, "cpu_ms": _cpu_ms / n}
	print("[KelvpadTest] ", _line(r))
	return r


func _line(r: Dictionary) -> String:
	return "%s: %.0f FPS, picture %.1f ms, slow ones %.1f ms, graphics %.2f ms, processor %.2f ms" % [
		r.title, r.fps, r.frame_ms, r.slow_ms, r.gpu_ms, r.cpu_ms]


func _start() -> void:
	if _running:
		return
	_running = true
	_cancelled = false
	_run.disabled = true
	_blocker.visible = true
	var before := KelvpadBridge.phone_info()
	# let the phone draw as fast as it can, so the numbers show how much room is left
	var vsync := DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var steps := FIGHTERS.size() + EFFECTS.size() + 1
	var step := 0
	var levels := {}
	for count in FIGHTERS:
		step += 1
		if not _cancelled:
			_set_fighters(count)
			levels[count] = await _measure("%d fighter%s" % [count, "" if count == 1 else "s"], step, steps)
	_set_fighters(REAL_FIGHTER_LEVEL)
	step += 1
	var base := {}
	if not _cancelled:
		base = await _measure("everything on", step, steps)
	var effects := {}
	for e in EFFECTS:
		step += 1
		if not _cancelled:
			_set_effect(e, false)
			effects[e] = await _measure("%s off" % EFFECTS[e].to_lower(), step, steps)
			_set_effect(e, true)
	_set_fighters(1)
	DisplayServer.window_set_vsync_mode(vsync)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MARKER))
	_run.disabled = false
	_blocker.visible = false
	_run.text = "Run test"
	_speed.text = ""
	_clear_window()
	_running = false
	if _cancelled:
		_speed.text = "Test stopped.\nKeep the app open and try again."
		print("[KelvpadTest] cancelled")
		return
	_show_results(levels, base, effects, before, KelvpadBridge.phone_info())


## The part of the drawing time saved when the effect is off, from 0 to 1.
func _saved(base: Dictionary, off: Dictionary) -> float:
	# Some phones never draw faster than the screen refreshes. Then the real time per picture cannot show a
	# saving, so use the graphics chip's own clock instead.
	var hz := _refresh_rate()
	var capped: bool = hz > 0.0 and base.fps > hz * 0.93 and base.fps < hz * 1.05
	var clock := "gpu_ms" if capped and base.gpu_ms > 0.01 else "frame_ms"
	return clampf(1.0 - off[clock] / maxf(base[clock], 0.001), 0.0, 1.0)


func _refresh_rate() -> float:
	var hz := DisplayServer.screen_get_refresh_rate()
	return hz if is_finite(hz) and hz > 0.0 else 0.0


func _speed_grade(r: Dictionary) -> String:
	if r.fps >= 55.0 and r.slow_ms <= 25.0:
		return "GOOD"
	return "OKAY" if r.fps >= 30.0 else "PROBLEM"


func _grades(levels: Dictionary, base: Dictionary, before: Dictionary, after: Dictionary) -> Array:
	var rows := []
	# "base" is the same number of fighters, measured after they have all been loaded: the first time has a hiccup
	var real := base
	rows.append([_speed_grade(real), "Speed, detailed fighter", "%.0f FPS" % real.fps])
	var heavy: Dictionary = levels[FIGHTERS[-1]]
	rows.append([_speed_grade(heavy), "Speed, far too much", "%.0f FPS" % heavy.fps])
	if _opening_ms >= 0:
		var s := _opening_ms / 1000.0
		rows.append(["GOOD" if s <= 3.0 else ("OKAY" if s <= 6.0 else "PROBLEM"), "Opening time", "%.1f seconds" % s])
	else:
		rows.append(["NO DATA", "Opening time", "not measured"])
	var used := float(after.get("app_mb", 0))
	var total := float(after.get("phone_mb", 0))
	if used > 0.0 and total > 0.0:
		var share := used / total
		rows.append(["GOOD" if share <= 0.1 else ("OKAY" if share <= 0.2 else "PROBLEM"), "Memory",
			"%.0f MB of %.1f GB" % [used, total / 1024.0]])
	else:
		rows.append(["NO DATA", "Memory", "not measured"])
	var heat := int(after.get("heat", -1))
	var degrees := ""
	if after.get("battery_c", 0.0) > 0.0:
		degrees = ", battery %.0f to %.0f C" % [before.get("battery_c", 0.0), after.get("battery_c", 0.0)]
	if heat >= 0:
		rows.append(["GOOD" if heat <= 1 else ("OKAY" if heat == 2 else "PROBLEM"), "Heat",
			["normal", "slightly warm", "warm", "hot", "too hot", "too hot", "too hot"][mini(heat, 6)] + degrees])
	else:
		rows.append(["NO DATA", "Heat", "not measured" + degrees])
	var crashes: Array = after.get("crashes", [])
	if _stopped_at != "":
		rows.append(["PROBLEM", "Crashes", "last test died at: " + _stopped_at])
	elif not after.has("crashes"):
		rows.append(["NO DATA", "Crashes", "this phone does not say"])
	elif crashes.is_empty():
		rows.append(["GOOD", "Crashes", "none in the last 3 days"])
	else:
		rows.append(["PROBLEM", "Crashes", "%d in the last 3 days" % crashes.size()])
	return rows


func _show_results(levels: Dictionary, base: Dictionary, effects: Dictionary, before: Dictionary, after: Dictionary) -> void:
	var grades := _grades(levels, base, before, after)
	var costs := []
	for e in effects:
		costs.append([EFFECTS[e], _saved(base, effects[e])])
	costs.sort_custom(func(a, b): return a[1] > b[1])

	# the text that Share sends
	var t := "KELVPAD PHONE TEST %d\n%s, Android %s\n%s, %s\nScreen %s, %.0f Hz\n\n" % [TEST_VERSION,
		after.get("model", "unknown phone"), after.get("android", "?"), RenderingServer.get_video_adapter_name(),
		RenderingServer.get_current_rendering_method(), DisplayServer.window_get_size(),
		_refresh_rate()]
	for g in grades:
		t += "%s: %s, %s\n" % [g[0], g[1], g[2]]
	t += "\nPart of the drawing time each effect takes\n"
	for c in costs:
		t += "%s: %.0f%%\n" % [c[0], c[1] * 100.0]
	t += "\nDetails (one fighter is %d triangles)\n" % _triangles_each
	for count in levels:
		t += _line(levels[count]) + "\n"
	t += _line(base) + "\n"
	for e in effects:
		t += _line(effects[e]) + "\n"
	t += "Free memory: %s MB before, %s MB after\n" % [before.get("free_mb", "?"), after.get("free_mb", "?")]
	for part in after.get("memory_parts", {}):
		t += "Memory, %s: %s MB before, %s MB after\n" % [part, before.get("memory_parts", {}).get(part, "?"),
			after.memory_parts[part]]
	t += "Memory, 3D pictures and shapes: %.0f MB\n" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)
	for c in after.get("crashes", []):
		t += "Crash: %s\n" % c
	for c in after.get("closed", []):
		t += "Closed by Android to free memory: %s\n" % c
	_report = t
	for line in t.split("\n", false):
		print("[KelvpadReport] ", line)

	_page = ColorRect.new()
	(_page as ColorRect).color = NAVY
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_page)
	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		outer.add_theme_constant_override("margin_" + side, 34 if _is_tall() else 90)
	for side in ["top", "bottom"]:
		outer.add_theme_constant_override("margin_" + side, 90 if _is_tall() else 28)
	_page.add_child(outer)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 14)
	outer.add_child(rows)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 20)
	rows.add_child(top)
	var title := _text("Test results", 50, Color.WHITE)
	title.add_theme_font_override("font", load("res://third_party/fonts/Anton-Regular.ttf"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	top.add_child(_button("Share", func(): KelvpadBridge.share_text(_report)))
	top.add_child(_button("Close", _close_page))
	var columns := BoxContainer.new()
	columns.vertical = _is_tall()
	columns.add_theme_constant_override("separation", 70)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows.add_child(columns)

	var left := GridContainer.new()
	left.columns = 3
	left.add_theme_constant_override("h_separation", 22)
	left.add_theme_constant_override("v_separation", 18)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left)
	for g in grades:
		left.add_child(_badge(g[0]))
		left.add_child(_text(g[1], 27, Color.WHITE))
		var value := _text(g[2], 27, ICE)
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		left.add_child(value)

	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 440
	right.add_theme_constant_override("separation", 10)
	columns.add_child(right)
	right.add_child(_text("What slows it down most", 30, Color.WHITE))
	var most := maxf(costs[0][1], 0.001)
	var small := 0.05      # smaller than this is just noise
	for c in costs:
		var says := "%.0f%% of the time" % (c[1] * 100.0) if c[1] > small else "hardly anything"
		var row := HBoxContainer.new()
		var name_label := _text(c[0], 24, ICE)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		row.add_child(_text(says, 24, ICE))
		right.add_child(row)
		var bar := ColorRect.new()
		bar.color = Color(0.86, 0.11, 0.17)
		bar.custom_minimum_size = Vector2(440.0 * clampf(c[1] / most, 0.0, 1.0) if c[1] > small else 4.0, 8)
		bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		right.add_child(bar)
	var note := _text("Press Share and send this to Claude. Nothing is sent unless you do.", 24, ICE)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(note)
	await get_tree().process_frame
	await get_tree().process_frame
	print("[KelvpadTest] results page shown")


func _is_tall() -> bool:
	var screen := get_viewport().get_visible_rect().size
	return screen.y > screen.x


func _text(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l


func _badge(grade: String) -> Label:
	var l := _text(grade, 22, Color.WHITE)
	l.custom_minimum_size = Vector2(130, 42)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var s := StyleBoxFlat.new()
	s.bg_color = COLORS[grade]
	s.set_corner_radius_all(8)
	l.add_theme_stylebox_override("normal", s)
	return l


func _close_page() -> void:
	_page.queue_free()
	_page = null
	_clear_window()
