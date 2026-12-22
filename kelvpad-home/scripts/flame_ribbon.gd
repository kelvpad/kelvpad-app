# Kelvpad home screen: a light, hand-rolled flame emitter used for the dragon's body.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# Built-in particle nodes emit from one point per frame, which turns a fast-moving dragon into separate blobs.
# This one can drop flames anywhere along a path every frame, so the dragon is one smooth ribbon.
class_name KelvpadFlameRibbon
extends MultiMeshInstance3D

var max_flames := 700
var _pos := PackedVector3Array()
var _vel := PackedVector3Array()
var _age := PackedFloat32Array()
var _life := PackedFloat32Array()
var _size := PackedFloat32Array()
var _ramp: Gradient
var _next := 0


func _init(flame_size := 0.32) -> void:
	_ramp = KelvpadFireFx.fire_ramp().gradient
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = KelvpadFireFx.draw_mesh(flame_size)
	mm.instance_count = max_flames
	mm.visible_instance_count = max_flames
	multimesh = mm
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	_pos.resize(max_flames)
	_vel.resize(max_flames)
	_age.resize(max_flames)
	_life.resize(max_flames)
	_size.resize(max_flames)
	for i in max_flames:
		_age[i] = 1.0
		_life[i] = 1.0
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))
	custom_aabb = AABB(Vector3(-20, -20, -20), Vector3(40, 40, 40))


func emit(pos: Vector3, vel: Vector3, life: float, size_scale := 1.0) -> void:
	_pos[_next] = pos
	_vel[_next] = vel
	_age[_next] = 0.0
	_life[_next] = life
	_size[_next] = size_scale
	_next = (_next + 1) % max_flames


func _process(delta: float) -> void:
	var mm := multimesh
	for i in max_flames:
		var t := _age[i] / _life[i]
		if t >= 1.0:
			continue
		_age[i] += delta
		_vel[i] = _vel[i] * (1.0 - 3.0 * delta) + Vector3(0, 1.4, 0) * delta
		_pos[i] += _vel[i] * delta
		t = minf(_age[i] / _life[i], 1.0)
		var s := _size[i] * (1.0 - t) * (0.55 + 0.45 * minf(t * 5.0, 1.0))
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * maxf(s, 0.0001)), _pos[i]))
		mm.set_instance_color(i, _ramp.sample(t))
