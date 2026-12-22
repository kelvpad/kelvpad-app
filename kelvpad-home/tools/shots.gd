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
var shots := {0.9: "idle", 1.6: "running", 2.6: "punch", 3.9: "opening", 4.15: "flying"}
var done := {}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	film = args.size() > 1 and args[1] == "film"
	home = load("res://pedestals.tscn").instantiate()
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
		home.run_to(Vector3(-2.5, 0, 0.5))  # like dragging him across the floor
	if t > 2.3 and not done.has("punch"):
		done["punch"] = true
		home.fighter.play_combo()  # like tapping him
	if t > 3.6 and not done.has("open"):
		done["open"] = true
		home.open_console(3)  # like tapping the PS1 console: opens right away
	if film:
		_save("f%04d.png" % frame)
		frame += 1
	else:
		for k in shots.keys():
			if t >= k and not done.has(k):
				done[k] = true
				_save("%s.png" % shots[k])
	return t > 5.0
