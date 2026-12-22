# Kelvpad home screen: dragon fire effects (all procedural, no outside assets).
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# dragon_strike(): a fiery dragon trail spirals from the fighter's foot to the console, then bursts on impact.
class_name KelvpadFireFx
extends Node3D

signal dragon_hit

const DRAGON_TIME := 0.2

static var _flame_tex: Texture2D


static func flame_texture() -> Texture2D:
	if _flame_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.35, Color(1, 1, 1, 0.75))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(0.5, 0.0)
		t.width = 64
		t.height = 64
		_flame_tex = t
	return _flame_tex


static func fire_ramp(hot: Color = Color(1.0, 0.82, 0.35, 0.95), mid: Color = Color(1.0, 0.38, 0.04, 0.85),
		cool: Color = Color(0.75, 0.06, 0.03, 0.6)) -> GradientTexture1D:
	var g := Gradient.new()
	g.set_color(0, hot)
	g.set_color(1, Color(0.25, 0.04, 0.04, 0.0))
	g.add_point(0.25, mid)
	g.add_point(0.6, cool)
	var t := GradientTexture1D.new()
	t.gradient = g
	return t


static func draw_mesh(size: float) -> QuadMesh:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# normal blending, not additive: additive fire vanishes against Kelvpad's white void
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.albedo_texture = flame_texture()
	mat.albedo_color = Color(1.5, 1.5, 1.5)  # a little over-bright so the glow picks it up
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	q.material = mat
	return q


# CPU particles: they look the same on every phone, including the simple renderer used as the fallback,
# and a few hundred of them are cheap.
static func make_fire(amount: int, lifetime: float, size: float, speed: float, one_shot: bool) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.one_shot = one_shot
	p.explosiveness = 0.92 if one_shot else 0.0
	p.local_coords = false
	p.emitting = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.08
	p.direction = Vector3(0, 1, 0)
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, 1.6, 0)
	p.damping_min = 2.0
	p.damping_max = 4.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.5))
	sc.add_point(Vector2(0.2, 1.0))
	sc.add_point(Vector2(1, 0.0))
	p.scale_amount_curve = sc
	p.color_ramp = fire_ramp().gradient
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.mesh = draw_mesh(size)
	return p


var _head: Node3D
var _trail: KelvpadFlameRibbon
var _head_light: OmniLight3D
var _head_fire: CPUParticles3D
var _last_p := 0.0
var _burst: CPUParticles3D
var _sparks: CPUParticles3D
var _burst_light: OmniLight3D
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _t := -1.0


func _ready() -> void:
	_head = Node3D.new()
	add_child(_head)
	# the dragon's body: particles laid down along the whole path every frame, so it is one smooth ribbon
	_trail = KelvpadFlameRibbon.new(0.34)
	add_child(_trail)
	_head_fire = make_fire(120, 0.25, 0.55, 1.2, false)
	_head.add_child(_head_fire)
	_head_light = OmniLight3D.new()
	_head_light.light_color = Color(1.0, 0.5, 0.15)
	_head_light.omni_range = 3.5
	_head_light.light_energy = 0.0
	_head.add_child(_head_light)
	_burst = make_fire(260, 0.55, 0.55, 4.5, true)
	add_child(_burst)
	_sparks = make_fire(90, 0.5, 0.12, 9.0, true)
	_sparks.gravity = Vector3(0, -6, 0)
	add_child(_sparks)
	_burst_light = OmniLight3D.new()
	_burst_light.light_color = Color(1.0, 0.45, 0.12)
	_burst_light.omni_range = 5.0
	_burst_light.light_energy = 0.0
	add_child(_burst_light)


## Fire the dragon from `from` to `to` (world positions).
func dragon_strike(from: Vector3, to: Vector3) -> void:
	_from = from
	_to = to
	_t = 0.0
	_head.global_position = from
	_last_p = 0.0
	_head_fire.emitting = true


func _dragon_point(p: float) -> Vector3:
	# a coiling path: straight line plus a spiral that shrinks as it reaches the target, like a dragon lunging
	var line := _from.lerp(_to, p)
	var dir := (_to - _from).normalized()
	var side := dir.cross(Vector3.UP).normalized()
	var up := side.cross(dir).normalized()
	var coil := (1.0 - p) * 0.55
	var a := p * TAU * 1.6
	return line + side * cos(a) * coil + up * (sin(a) * coil + sin(p * PI) * 0.35)


func _process(delta: float) -> void:
	if _burst_light.light_energy > 0.0:
		_burst_light.light_energy = maxf(0.0, _burst_light.light_energy - delta * 14.0)
	if _t < 0.0:
		_head_light.light_energy = maxf(0.0, _head_light.light_energy - delta * 10.0)
		return
	_t += delta
	var p := clampf(_t / DRAGON_TIME, 0.0, 1.0)
	_head.global_position = _dragon_point(p)
	_head_light.light_energy = 4.0
	var steps := 36
	for k in steps:
		var q := lerpf(_last_p, p, float(k + 1) / steps)
		# thick near the head, thinner toward the tail
		var jitter := Vector3(randf_range(-0.25, 0.25), randf_range(0.0, 0.45), randf_range(-0.25, 0.25))
		_trail.emit(_dragon_point(q), jitter, randf_range(0.22, 0.4), lerpf(0.6, 1.25, q))
	_last_p = p
	if p >= 1.0:
		_t = -1.0
		_head_fire.emitting = false
		burst_at(_to)
		dragon_hit.emit()


func burst_at(pos: Vector3) -> void:
	_burst.global_position = pos
	_sparks.global_position = pos
	_burst.restart()
	_sparks.restart()
	_burst.emitting = true
	_sparks.emitting = true
	_burst_light.global_position = pos
	_burst_light.light_energy = 7.0
