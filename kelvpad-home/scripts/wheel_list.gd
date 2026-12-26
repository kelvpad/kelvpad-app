# Kelvpad home screen (list layout): the scrolling wheel of console names on the left.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# Big slanted names; the selected one is large and white on a red brush stroke, the rest shrink and fade above
# and below. Swipe up or down (or use the mouse wheel / arrow keys) to scroll, tap the selected name to open it,
# tap another name to scroll to it.
class_name KelvpadWheelList
extends Control

signal selection_changed(index: int)
signal activated(index: int)
signal tapped_outside(screen_pos: Vector2)

const ROW := 74.0             # distance between rows
const SELECTED_GAP := 52.0    # extra space around the selected row
const SIZE_SELECTED := 118
const SIZE_TWO_LINES := 84    # selected names that are split onto two lines
const TWO_LINES_GAP := 38.0   # and the extra space around them
const MAX_TEXT_WIDTH := 240.0 # the selected name never gets wider, so the console beside it stays clear
const SIZE_NEAR := 54
const SIZE_FAR := 40
const SLANT := -0.11          # rotation of the whole list (radians)
const SKEW := -0.22           # italic lean
const TAP_MAX_MOVE := 16.0
const TAP_MAX_TIME := 0.3
const RED := Color(0.86, 0.11, 0.17)
const WHITE := Color(1, 1, 1)
const ICE := Color(0.72, 0.86, 1.0)

var items: Array = []         # Array of {"name": String, ...}
var last_played := -1
var font: Font
var small_font: Font
var scroll := 0.0             # current position (fractional while moving)
var target := 0               # selected index it settles on
var list_width_ratio := 0.62  # the list area: taps further right go to the host
var left_margin := 0.0        # extra room on the left
var center_ratio := 0.5       # where the selected name sits, from the top of the screen
var top_limit := -1000.0      # names fade out above this line, and taps above it go to the host
var _pressed := false
var _press_pos := Vector2.ZERO
var _press_time := 0.0
var _press_scroll := 0.0
var _dragged := false
var _velocity := 0.0
var _last_y := 0.0
var _time := 0.0
var _brush_seed := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	font = load("res://third_party/fonts/Anton-Regular.ttf")
	var osw := FontVariation.new()
	osw.base_font = load("res://third_party/fonts/Oswald-Variable.ttf")
	osw.variation_opentype = {"wght": 600}
	small_font = osw


func selected() -> int:
	return target


func select(i: int) -> void:
	i = clampi(i, 0, items.size() - 1)
	if i != target:
		target = i
		_brush_seed += 1
		selection_changed.emit(i)


func jump_to(i: int) -> void:
	select(i)
	scroll = float(target)


func _process(delta: float) -> void:
	_time += delta
	# under a CanvasLayer there is no parent Control to stretch to, so follow the screen size directly
	var screen := get_viewport_rect().size
	if size != screen:
		position = Vector2.ZERO
		size = screen
	if not _pressed:
		scroll = lerpf(scroll, float(target), 1.0 - exp(-12.0 * delta))
	queue_redraw()


func _row_offset(d: float) -> float:
	var ad := absf(d)
	# blend the extra space while scrolling from a short name to a long one
	var low := clampi(int(floorf(scroll)), 0, items.size() - 1)
	var high := mini(low + 1, items.size() - 1)
	var tall := lerpf(float(items[low].has("lines")), float(items[high].has("lines")), clampf(scroll - low, 0.0, 1.0))
	return signf(d) * (ad * ROW + minf(ad, 1.0) * (SELECTED_GAP + TWO_LINES_GAP * tall))


func _row_size(d: float) -> float:
	var ad := absf(d)
	if ad <= 1.0:
		return lerpf(SIZE_SELECTED, SIZE_NEAR, ad)
	return maxf(SIZE_FAR, SIZE_NEAR - (ad - 1.0) * 5.0)


## The size of the big selected name: as large as fits, and smaller when it has two lines.
func _selected_size(i: int) -> float:
	var lines: Array = items[i].get("lines", [items[i]["name"]])
	var most := float(SIZE_TWO_LINES if lines.size() > 1 else SIZE_SELECTED)
	var widest := 1.0
	for line in lines:
		widest = maxf(widest, font.get_string_size(String(line).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x)
	return minf(most, MAX_TEXT_WIDTH / widest * 100.0)


## Where the red brush stroke ends at its widest, so the console can stand clear of it.
func brush_right() -> float:
	return left_margin + size.x * 0.07 + MAX_TEXT_WIDTH + 96.0


func _row_origin(d: float) -> Vector2:
	var cy := size.y * center_ratio
	var y := cy + _row_offset(d)
	# names cascade on a gentle diagonal, like a wheel seen from the side
	var x := left_margin + size.x * 0.07 - d * 22.0 + d * d * 4.0
	return Vector2(x, y)


func _row_xform(d: float) -> Transform2D:
	return Transform2D(SLANT, Vector2.ONE, SKEW, _row_origin(d))


func _draw() -> void:
	if items.is_empty() or font == null:
		return
	# draw far rows first so the selected one sits on top
	var order: Array = []
	for i in items.size():
		var d := float(i) - scroll
		if absf(d) < 5.5:
			order.append([absf(d), i, d])
	order.sort_custom(func(a, b): return a[0] > b[0])
	for entry in order:
		var i: int = entry[1]
		var d: float = entry[2]
		var ad := absf(d)
		var lines: Array = items[i].get("lines", [items[i]["name"]])
		var first := String(lines[0]).to_upper()
		var second := String(lines[1]).to_upper() if lines.size() > 1 else ""
		var fs := int(lerpf(_selected_size(i), SIZE_NEAR, ad) if ad <= 1.0 else _row_size(d))
		var sel := clampf(1.0 - ad * 1.6, 0.0, 1.0)
		var alpha := clampf(1.0 - (ad - 1.0) * 0.24, 0.0, 1.0) if ad > 1.0 else 1.0
		alpha *= clampf((_row_origin(d).y - top_limit - 40.0) / 50.0, 0.0, 1.0)
		if alpha <= 0.01:
			continue
		draw_set_transform_matrix(_row_xform(d))
		var w1 := font.get_string_size(first, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var w2 := font.get_string_size(second, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		# the second word stands beside the first in small names, and slides under it as the name grows
		var fold := smoothstep(0.0, 1.0, sel) if second != "" else 0.0
		var space := fs * (0.0 if String(items[i]["name"]).find(" ") < 0 else 0.22)
		var at1 := Vector2(0, -fs * 0.62 * fold)
		var at2 := Vector2(lerpf(w1 + space, 0.0, fold), fs * 0.42 * fold)
		if sel > 0.01:
			_draw_brush(lerpf(w1 + space + w2, maxf(w1, w2), fold) if second != "" else w1, at1.y - fs * 0.86,
				at2.y + fs * 0.12 + 46.0, sel)
		var col := ICE.lerp(WHITE, sel)
		col.a = alpha * lerpf(0.78, 1.0, sel)
		# a soft navy shadow keeps names readable on any background
		var shadow := Color(0.03, 0.05, 0.14, 0.35 * col.a)
		for part in [[first, at1], [second, at2]]:
			if part[0] != "":
				draw_string(font, part[1] + Vector2(4, 4), part[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, shadow)
				draw_string(font, part[1], part[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		if ad < 0.5:
			var pulse := 0.65 + 0.35 * sin(_time * 4.0)
			var hint := "PLAY AGAIN  ›" if i == last_played else "TAP TO PLAY  ›"
			draw_string(small_font, Vector2(6, at2.y + 40), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 24,
					Color(1, 1, 1, pulse * (1.0 - ad * 2.0)))
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_brush(text_w: float, top: float, bottom: float, amount: float) -> void:
	# a red paint stroke behind the selected name, with rough edges
	var rng := RandomNumberGenerator.new()
	rng.seed = 1000 + _brush_seed
	var left := -34.0
	var right := text_w + 70.0
	var pts := PackedVector2Array()
	var steps := 18
	for k in steps + 1:
		var x := lerpf(left, right, float(k) / steps)
		pts.append(Vector2(x, top + rng.randf_range(-7, 7)))
	for k in 6:
		pts.append(Vector2(right + rng.randf_range(0, 26), lerpf(top, bottom, float(k + 1) / 7.0)))
	for k in steps + 1:
		var x := lerpf(right, left, float(k) / steps)
		pts.append(Vector2(x, bottom + rng.randf_range(-9, 9)))
	for k in 6:
		pts.append(Vector2(left - rng.randf_range(0, 22), lerpf(bottom, top, float(k + 1) / 7.0)))
	var c := RED
	c.a = amount
	draw_colored_polygon(pts, c)
	# a few drips and flecks
	for k in 5:
		var p := Vector2(rng.randf_range(left, right), bottom + rng.randf_range(4, 26))
		draw_circle(p, rng.randf_range(2.5, 6.0), c)


func _row_at(screen_pos: Vector2) -> int:
	# which row was tapped: compare the tap against each visible row's band
	var best := -1
	var best_d := 1e9
	for i in items.size():
		var d := float(i) - scroll
		if absf(d) > 5.5:
			continue
		var local := _row_xform(d).affine_inverse() * screen_pos
		var fs := _row_size(d)
		if absf(d) < 0.5 and items[i].has("lines"):
			fs *= 1.35      # two lines are taller
		if local.y > -fs * 0.9 - 8.0 and local.y < fs * 0.25 + 24.0 and local.x > -40.0 and local.x < size.x * list_width_ratio:
			var dist := absf(local.y + fs * 0.35)
			if dist < best_d:
				best_d = dist
				best = i
	return best


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_pressed = true
			_dragged = false
			_press_pos = event.position
			_press_time = _time
			_press_scroll = scroll
			_last_y = event.position.y
			_velocity = 0.0
		else:
			if not _pressed:
				return
			_pressed = false
			var moved: float = event.position.distance_to(_press_pos)
			if not _dragged and moved < TAP_MAX_MOVE and _time - _press_time < TAP_MAX_TIME:
				_on_tap(event.position)
			else:
				# fling: keep some momentum, then settle on a name
				select(int(roundf(scroll - _velocity * 0.12)))
		accept_event()
	elif event is InputEventScreenDrag and _pressed:
		if event.position.distance_to(_press_pos) >= TAP_MAX_MOVE:
			_dragged = true
		if _dragged:
			var dy: float = event.position.y - _press_pos.y
			scroll = clampf(_press_scroll - dy / ROW, -0.4, items.size() - 0.6)
			_velocity = event.velocity.y / ROW
			var nearest := clampi(int(roundf(scroll)), 0, items.size() - 1)
			if nearest != target:
				target = nearest
				_brush_seed += 1
				selection_changed.emit(nearest)
		accept_event()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			select(target - 1)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			select(target + 1)
			accept_event()


func _on_tap(pos: Vector2) -> void:
	if pos.x > size.x * list_width_ratio or pos.y < top_limit:
		tapped_outside.emit(pos)
		return
	var i := _row_at(pos)
	if i == -1:
		tapped_outside.emit(pos)
	elif i == target:
		activated.emit(i)
	else:
		select(i)


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed):
		return
	match event.keycode:
		KEY_UP:
			select(target - 1)
		KEY_DOWN:
			select(target + 1)
		KEY_ENTER, KEY_SPACE:
			activated.emit(target)
