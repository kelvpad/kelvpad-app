# Draws the pictures of the consoles for the game list, exactly as the 3D menu leaves them when a console opens.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING). The pictures themselves: see ASSETS-LICENSE.md.
# Usage (once upright, once sideways): godot --path kelvpad-home --resolution 1480x3176 --fixed-fps 30
#   -s res://tools/console_shots.gd -- <folder for the PNGs>
extends SceneTree

const MARGIN := 1.25     # must match KelvpadGamesScreen.kt
var _menu: Node
var _frame := 0
var _index := 0


func _initialize() -> void:
	_menu = load("res://menu.tscn").instantiate()
	root.add_child(_menu)
	root.transparent_bg = true


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 2:
		for we in _menu.find_children("*", "WorldEnvironment", true, false):
			we.environment.background_mode = Environment.BG_CLEAR_COLOR
			we.environment.glow_enabled = false
		_menu.host.visible = false
		_menu.backdrop.visible = false
		_menu._ui.visible = false
		_menu._shade.visible = false
		_menu.set_process(false)
	if _frame < 3:
		return false
	var step := (_frame - 3) % 4
	if step == 0:
		if _index >= KelvpadSystems.LIST.size():
			return true
		_menu.target = _index
		_menu.scroll = float(_index)
		_menu._time = 0.0
		_menu._opening = 1.0
		_menu._place_consoles()
	elif step == 3:
		var img := root.get_texture().get_image()
		var spot: Array = _menu.open_console_spot()
		var scale: float = img.get_width() / _menu._screen().x
		var box: Vector2 = spot[1] * scale * MARGIN
		var corner: Vector2 = spot[0] * scale - box * 0.5
		var out := img.get_region(Rect2i(Vector2i(corner.round()), Vector2i(box.round())))
		out.save_png("%s/%s.png" % [OS.get_cmdline_user_args()[0], KelvpadSystems.LIST[_index]["key"]])
		_index += 1
	return false

# After that, the colors were toned down a little (all of them to about half as bright, dark glass slightly bluer),
# to match how phones draw the menu; the desktop renderer used here is brighter.
