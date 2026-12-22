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
var shots := {0.9: "wide", 2.3: "near_gb", 3.3: "running", 4.1: "close", 4.4: "kick", 4.6: "dragon",
		4.8: "impact", 5.6: "back_wide"}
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
	if t > 1.0 and not done.has("run"):
		done["run"] = true
		home.run_to(home.stand_spot(5) + Vector3(0, 0, 0.6))  # like dragging him up close to the Game Boy
	if t > 2.6 and not done.has("pick"):
		done["pick"] = true
		home.go_to_console(3)  # like tapping the PS1 console
	if film:
		_save("f%04d.png" % frame)
		frame += 1
	else:
		for k in shots.keys():
			if t >= k and not done.has(k):
				done[k] = true
				_save("%s.png" % shots[k])
	return t > 6.0
