# Kelvpad home screen: a plain stand-in mannequin, used only until the real fighter (.glb from Blender and
# Mixamo) is ready. It sets up the timing of idle, walk and the roundhouse kick. The real model replaces it and
# keeps the same API: play_kick(), set_walk(), turn_to(), foot_position(), signal kick_impact.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
class_name KelvpadStandInFighter
extends Node3D

signal kick_impact

const KICK_TIME := 0.62  # whole kick; impact lands at about 55%
const GI := Color(0.08, 0.11, 0.25)
const SKIN := Color(0.78, 0.8, 0.86)
const SASH := Color(0.9, 0.14, 0.18)

var _hips: Node3D
var _torso: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _hip_l: Node3D
var _hip_r: Node3D
var _knee_l: Node3D
var _knee_r: Node3D
var _foot_r: Node3D

var _t := 0.0
var _walk := 0.0
var _walk_phase := 0.0
var _kick_t := -1.0
var _impact_sent := false
var _yaw_target := 0.0


func _ready() -> void:
	_build()


func _mat(color: Color, rough := 0.7, emit := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emit
	return m


func _capsule(parent: Node3D, radius: float, height: float, offset: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mi.mesh = mesh
	mi.position = offset
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _pivot(parent: Node3D, pos: Vector3, node_name: String) -> Node3D:
	var p := Node3D.new()
	p.name = node_name
	p.position = pos
	parent.add_child(p)
	return p


func _build() -> void:
	var gi := _mat(GI, 0.8)
	var skin := _mat(SKIN, 0.5)
	var sash := _mat(SASH, 0.6, 0.6)
	_hips = _pivot(self, Vector3(0, 0.95, 0), "Hips")
	_torso = _pivot(_hips, Vector3.ZERO, "Torso")
	_capsule(_torso, 0.2, 0.62, Vector3(0, 0.3, 0), gi)
	var belt := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.17
	torus.outer_radius = 0.24
	belt.mesh = torus
	belt.material_override = sash
	belt.position = Vector3(0, 0.04, 0)
	_torso.add_child(belt)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.13
	sphere.height = 0.28
	head.mesh = sphere
	head.material_override = skin
	head.position = Vector3(0, 0.78, 0)
	_torso.add_child(head)
	# crest stand-in on the chest
	var crest := MeshInstance3D.new()
	var crest_mesh := SphereMesh.new()
	crest_mesh.radius = 0.035
	crest_mesh.height = 0.07
	crest.mesh = crest_mesh
	crest.material_override = _mat(SASH, 0.3, 3.0)
	crest.position = Vector3(0.08, 0.45, 0.19)
	_torso.add_child(crest)
	_arm_l = _pivot(_torso, Vector3(-0.27, 0.56, 0), "ArmL")
	_arm_r = _pivot(_torso, Vector3(0.27, 0.56, 0), "ArmR")
	for arm in [_arm_l, _arm_r]:
		_capsule(arm, 0.07, 0.55, Vector3(0, -0.25, 0), gi)
		_capsule(arm, 0.05, 0.12, Vector3(0, -0.55, 0), skin)
	_hip_l = _pivot(_hips, Vector3(-0.11, -0.02, 0), "HipL")
	_hip_r = _pivot(_hips, Vector3(0.11, -0.02, 0), "HipR")
	_knee_l = _pivot(_hip_l, Vector3(0, -0.44, 0), "KneeL")
	_knee_r = _pivot(_hip_r, Vector3(0, -0.44, 0), "KneeR")
	for hip in [_hip_l, _hip_r]:
		_capsule(hip, 0.09, 0.48, Vector3(0, -0.22, 0), gi)
	for knee in [_knee_l, _knee_r]:
		_capsule(knee, 0.075, 0.46, Vector3(0, -0.22, 0), gi)
	_foot_r = _pivot(_knee_r, Vector3(0, -0.47, 0.05), "FootR")


## Face this world-space yaw (radians), turning smoothly.
func turn_to(yaw: float) -> void:
	_yaw_target = yaw


## 0 = standing, 1 = walking at full speed (follows the wheel).
func set_walk(amount: float) -> void:
	_walk = clampf(amount, 0.0, 1.0)


func is_kicking() -> bool:
	return _kick_t >= 0.0


func play_kick() -> void:
	if is_kicking():
		return
	_kick_t = 0.0
	_impact_sent = false


func foot_position() -> Vector3:
	return _foot_r.global_position


func _process(delta: float) -> void:
	_t += delta
	rotation.y = lerp_angle(rotation.y, _yaw_target, 1.0 - exp(-8.0 * delta))
	# idle breathing stance
	var breathe := sin(_t * 2.2)
	_hips.position.y = 0.92 + breathe * 0.008
	_torso.rotation = Vector3(0.05 + breathe * 0.015, 0, 0)
	_arm_l.rotation = Vector3(-0.9, 0, 0.35)   # guard up
	_arm_r.rotation = Vector3(-1.1, 0, -0.3)
	_hip_l.rotation = Vector3(-0.15, 0, 0.12)
	_hip_r.rotation = Vector3(0.12, 0, -0.12)
	_knee_l.rotation = Vector3(0.25, 0, 0)
	_knee_r.rotation = Vector3(0.18, 0, 0)
	# walking with the wheel
	if _walk > 0.01:
		_walk_phase += delta * 9.0 * _walk
		var s := sin(_walk_phase) * 0.55 * _walk
		_hip_l.rotation.x = -s
		_hip_r.rotation.x = s
		_knee_l.rotation.x = maxf(0.0, s) * 1.1 + 0.15
		_knee_r.rotation.x = maxf(0.0, -s) * 1.1 + 0.15
		_hips.position.y += absf(cos(_walk_phase)) * 0.03 * _walk
	if is_kicking():
		_animate_kick(delta)


func _animate_kick(delta: float) -> void:
	_kick_t += delta
	var p := clampf(_kick_t / KICK_TIME, 0.0, 1.0)
	# 0-0.35 chamber and spin, 0.35-0.55 extend to impact, 0.55-1 return
	var chamber := smoothstep(0.0, 0.35, p) * (1.0 - smoothstep(0.7, 1.0, p))
	var extend := smoothstep(0.35, 0.55, p) * (1.0 - smoothstep(0.62, 0.95, p))
	_torso.rotation.z = 0.55 * chamber
	_torso.rotation.y = -0.6 * chamber
	# knee chambers up and out to the side, then the leg snaps straight out in front (toward the console)
	_hip_r.rotation = Vector3(-1.2 * chamber - 0.3 * extend, 0, 0.8 * chamber * (1.0 - extend))
	_knee_r.rotation.x = lerpf(1.9 * chamber, 0.0, extend)
	_hip_l.rotation.z = 0.25 * chamber
	_arm_l.rotation = Vector3(-0.6, 0, 0.9 * chamber + 0.3)
	_arm_r.rotation = Vector3(-0.3, 0, -1.0 * chamber - 0.3)
	if p >= 0.55 and not _impact_sent:
		_impact_sent = true
		kick_impact.emit()
	if p >= 1.0:
		_kick_t = -1.0
