# Test helper (not shipped): runs the home screen, turns the wheel and kicks a console.
#   Screenshots: godot --path kelvpad-home --fixed-fps 30 -s res://tools/shots.gd -- <out_dir>
#   Film frames: godot --path kelvpad-home --fixed-fps 30 -s res://tools/shots.gd -- <out_dir> film
#   Smoke test:  godot --headless --path kelvpad-home --fixed-fps 30 -s res://tools/shots.gd
extends SceneTree

var home: Node
var t := 0.0
var out := ""
var film := false
var frame := 0
var shots := {0.8: "idle", 1.75: "turning", 3.6: "selected", 4.05: "kick", 4.18: "dragon", 4.25: "dragon2",
		4.42: "impact", 4.62: "flying"}
var done := {}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	film = args.size() > 1 and args[1] == "film"
	home = load("res://main.tscn").instantiate()
	root.add_child(home)

func _save(file_name: String) -> void:
	if out == "" or DisplayServer.get_name() == "headless":
		return
	var img := root.get_texture().get_image()
	if img:
		img.save_png(out.path_join(file_name))

func _process(_delta: float) -> bool:
	t += 1.0 / 30.0
	if t > 1.0 and not done.has("turn"):
		done["turn"] = true
		home._wheel_target -= home._step * 3
	if t > 3.8 and not done.has("kick"):
		done["kick"] = true
		home.launch_selected()
	if film:
		_save("f%04d.png" % frame)
		frame += 1
	else:
		for k in shots.keys():
			if t >= k and not done.has(k):
				done[k] = true
				_save("%s.png" % shots[k])
	return t > 5.2
