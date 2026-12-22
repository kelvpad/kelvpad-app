# Test helper (not shipped) for the list layout: scrolls the wheel, taps the host, opens a console.
#   Screenshots: godot --path kelvpad-home --fixed-fps 30 -s res://tools/list_shots.gd -- <out_dir>
#   Film frames: godot --path kelvpad-home --fixed-fps 30 -s res://tools/list_shots.gd -- <out_dir> film
#   Smoke test:  godot --headless --path kelvpad-home --fixed-fps 30 -s res://tools/list_shots.gd
extends SceneTree

var menu: Node
var t := 0.0
var out := ""
var film := false
var frame := 0
var shots := {0.9: "start", 1.6: "scrolling", 2.4: "psx", 3.2: "punch", 3.95: "open"}
var done := {}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	film = args.size() > 1 and args[1] == "film"
	menu = load("res://list_menu.tscn").instantiate()
	root.add_child(menu)

func _save(file_name: String) -> void:
	if out == "" or DisplayServer.get_name() == "headless":
		return
	var img := root.get_texture().get_image()
	if img:
		img.save_png(out.path_join(file_name))

func _process(_delta: float) -> bool:
	t += 1.0 / 30.0
	for step in [[1.1, 1], [1.4, 2], [1.7, 3]]:  # like swiping down the list, one name at a time
		if t > step[0] and not done.has(step):
			done[step] = true
			menu.wheel.select(step[1])
	if t > 2.8 and not done.has("punch"):
		done["punch"] = true
		menu.host.play_combo()  # like tapping the host
	if t > 3.7 and not done.has("open"):
		done["open"] = true
		menu.wheel.activated.emit(menu.wheel.selected())  # like tapping the selected name (PS1)
	if film:
		_save("f%04d.png" % frame)
		frame += 1
	else:
		for k in shots.keys():
			if t >= k and not done.has(k):
				done[k] = true
				_save("%s.png" % shots[k])
	return t > 4.8
