# Kelvpad home screen: the placeholder fighter, a CC0 mannequin with real animations
# (Quaternius Universal Animation Library, see third_party/quaternius-ual/README.md).
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING). The mannequin model itself is CC0.
# The real fighter (.glb from Blender, Mixamo-style rig) can replace the model and keep this API:
# turn_to(), set_walk(), play_combo(), is_busy().
class_name KelvpadMannequinFighter
extends Node3D

const MODEL := "res://third_party/quaternius-ual/AnimationLibrary_Godot_Standard.gltf"
# Godot's importer drops the "_Loop" ending from clip names and makes those clips loop.
const IDLE := "Idle"
const WALK := "Walk"
const JOG := "Jog_Fwd"
const SPRINT := "Sprint"
const COMBO := ["Punch_Jab", "Punch_Cross"]

var anim: AnimationPlayer
var _yaw_target := 0.0
var _walk := 0.0
var _current := ""
var _combo_queue: Array[String] = []


func _ready() -> void:
	var scene: PackedScene = load(MODEL)
	var model := scene.instantiate()
	add_child(model)
	anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	# Kelvpad navy instead of the pack's yellow, so he reads against the white void
	var body := StandardMaterial3D.new()
	body.albedo_color = Color(0.12, 0.16, 0.34)
	body.roughness = 0.45
	body.metallic = 0.1
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = body
	for loop_name in [IDLE, WALK, JOG, SPRINT]:
		if anim.has_animation(loop_name):
			anim.get_animation(loop_name).loop_mode = Animation.LOOP_LINEAR
	anim.animation_finished.connect(_on_finished)
	_play(IDLE)


## Face this world-space yaw (radians), turning smoothly.
func turn_to(yaw: float) -> void:
	_yaw_target = yaw


## 0 = standing, up to 1 = sprinting.
func set_walk(amount: float) -> void:
	_walk = clampf(amount, 0.0, 1.0)


## A quick jab-cross, for when the player pokes him.
func play_combo() -> void:
	if is_busy():
		return
	_combo_queue.assign(COMBO)
	_play(_combo_queue.pop_front(), 0.08)


func is_busy() -> bool:
	return _current in COMBO


func _play(anim_name: String, blend := 0.2, speed := 1.0) -> void:
	if _current == anim_name:
		anim.speed_scale = speed
		return
	_current = anim_name
	anim.play(anim_name, blend)
	anim.speed_scale = speed


func _on_finished(anim_name: StringName) -> void:
	if not _combo_queue.is_empty():
		_play(_combo_queue.pop_front(), 0.08)
	elif String(anim_name) in COMBO:
		_current = ""
		_play(IDLE, 0.25)


func _process(delta: float) -> void:
	rotation.y = lerp_angle(rotation.y, _yaw_target, 1.0 - exp(-10.0 * delta))
	if is_busy():
		return
	if _walk < 0.05:
		_play(IDLE)
	elif _walk < 0.45:
		_play(WALK, 0.2, lerpf(0.9, 1.3, _walk / 0.45))
	elif _walk < 0.85:
		_play(JOG)
	else:
		_play(SPRINT)
