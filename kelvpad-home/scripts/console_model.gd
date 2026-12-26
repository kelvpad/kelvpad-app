# Kelvpad home screen: original stand-in console models, built from simple parts.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# These hint at an era (cartridge console, disc console, handheld) in Kelvpad colors. They are not copies of
# real hardware. Final models will come from Blender as .glb files and replace these.
class_name KelvpadConsoleModel
extends Node3D

const NAVY := Color(0.07, 0.10, 0.22)
const NAVY_LIGHT := Color(0.13, 0.18, 0.36)
const ICE := Color(0.55, 0.78, 1.0)
const RED := Color(0.95, 0.18, 0.22)

var system: Dictionary
var label: Label3D
var _trim_materials: Array[StandardMaterial3D] = []
var _highlight := 0.0


static func make(sys: Dictionary) -> KelvpadConsoleModel:
	var m := KelvpadConsoleModel.new()
	m.system = sys
	m.name = "Console_" + String(sys["key"])
	m._build()
	return m


func _body_mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.05
	mat.roughness = 0.42
	mat.clearcoat_enabled = true
	mat.clearcoat = 0.35
	return mat


func _glow_mat(color: Color, energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	_trim_materials.append(mat)
	return mat


func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	add_child(mi)
	return mi


func _cyl(radius: float, height: float, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 40
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	add_child(mi)
	return mi


func _build() -> void:
	var body := _body_mat(system.get("body", NAVY))
	var panel := _body_mat(system.get("panel", NAVY_LIGHT))
	var trim := _glow_mat(ICE, 1.6)
	var accent := _glow_mat(system.get("accent", RED), 2.2)
	# every system gets its own silhouette (original shapes that only hint at the era)
	match String(system["key"]):
		"nes":  # flat boxy console with a front-loading door
			_box(Vector3(1.0, 0.3, 0.85), Vector3(0, 0.15, 0), body)
			_box(Vector3(0.6, 0.14, 0.02), Vector3(0, 0.17, 0.43), panel)
			_box(Vector3(1.02, 0.02, 0.6), Vector3(0, 0.31, -0.1), trim)
			_cyl(0.03, 0.02, Vector3(-0.38, 0.1, 0.43), accent, Vector3(PI / 2, 0, 0))
		"snes":  # wider, two-tone, cartridge on top
			_box(Vector3(1.15, 0.2, 0.8), Vector3(0, 0.1, 0), panel)
			_box(Vector3(0.7, 0.08, 0.6), Vector3(0, 0.24, -0.02), body)
			_box(Vector3(0.48, 0.28, 0.07), Vector3(0, 0.38, -0.05), body)
			_box(Vector3(0.44, 0.02, 0.08), Vector3(0, 0.52, -0.05), trim)
			_cyl(0.045, 0.03, Vector3(-0.42, 0.21, 0.25), accent)
			_cyl(0.045, 0.03, Vector3(0.42, 0.21, 0.25), trim)
		"n64":  # wide body with a raised hump and a tall cartridge
			_box(Vector3(1.2, 0.18, 0.85), Vector3(0, 0.09, 0), body)
			_box(Vector3(0.62, 0.14, 0.62), Vector3(0, 0.25, -0.05), panel)
			_box(Vector3(0.38, 0.34, 0.07), Vector3(0, 0.45, -0.05), body)
			_box(Vector3(0.34, 0.02, 0.08), Vector3(0, 0.62, -0.05), trim)
			_box(Vector3(1.22, 0.02, 0.02), Vector3(0, 0.12, 0.43), trim)
			_cyl(0.035, 0.02, Vector3(0.45, 0.19, 0.3), accent)
		"psx":  # disc console with a round lid
			_box(Vector3(1.15, 0.22, 0.85), Vector3(0, 0.11, 0), body)
			_cyl(0.3, 0.03, Vector3(0.12, 0.235, -0.02), panel)
			_cyl(0.31, 0.012, Vector3(0.12, 0.25, -0.02), trim)
			_cyl(0.05, 0.03, Vector3(-0.4, 0.235, 0.25), accent)
			_box(Vector3(1.17, 0.02, 0.02), Vector3(0, 0.15, 0.43), trim)
		"atari2600":  # low wedge with a ridged front and switches on top
			var wedge := _box(Vector3(1.1, 0.2, 0.75), Vector3(0, 0.12, 0), body)
			wedge.rotation.x = -0.12
			for k in 5:
				_box(Vector3(1.0, 0.015, 0.02), Vector3(0, 0.08 + k * 0.03, 0.39), panel)
			for k in 4:
				_box(Vector3(0.05, 0.08, 0.05), Vector3(-0.3 + k * 0.2, 0.27, -0.15), trim)
			_box(Vector3(0.35, 0.05, 0.25), Vector3(0, 0.25, 0.05), accent)
		"atari7800":  # flatter wedge, wide accent stripe
			var w2 := _box(Vector3(1.2, 0.16, 0.85), Vector3(0, 0.1, 0), body)
			w2.rotation.x = -0.08
			_box(Vector3(1.22, 0.04, 0.12), Vector3(0, 0.15, 0.38), accent)
			_box(Vector3(0.4, 0.04, 0.2), Vector3(0.1, 0.2, -0.15), panel)
			_box(Vector3(0.38, 0.015, 0.02), Vector3(0.1, 0.225, -0.05), trim)
		"pce":  # tiny square console
			_box(Vector3(0.55, 0.14, 0.55), Vector3(0, 0.07, 0), body)
			_box(Vector3(0.45, 0.02, 0.2), Vector3(0, 0.15, 0.12), trim)
			_box(Vector3(0.3, 0.06, 0.03), Vector3(0, 0.12, -0.27), panel)
			_cyl(0.03, 0.02, Vector3(0.18, 0.15, -0.15), accent)
		"gb":  # tall handheld, screen on top, cross pad and two buttons
			_box(Vector3(0.52, 0.86, 0.12), Vector3(0, 0.43, 0), body)
			_box(Vector3(0.4, 0.34, 0.02), Vector3(0, 0.6, 0.065), trim)
			_box(Vector3(0.16, 0.05, 0.03), Vector3(-0.12, 0.25, 0.07), panel)
			_box(Vector3(0.05, 0.16, 0.03), Vector3(-0.12, 0.25, 0.07), panel)
			_cyl(0.04, 0.03, Vector3(0.12, 0.27, 0.07), accent, Vector3(PI / 2, 0, 0))
			_cyl(0.04, 0.03, Vector3(0.2, 0.22, 0.07), accent, Vector3(PI / 2, 0, 0))
		"gba":  # wide handheld, rounded grips
			_box(Vector3(0.7, 0.42, 0.12), Vector3(0, 0.21, 0), body)
			_cyl(0.21, 0.12, Vector3(-0.35, 0.21, 0), body, Vector3(PI / 2, 0, 0))
			_cyl(0.21, 0.12, Vector3(0.35, 0.21, 0), body, Vector3(PI / 2, 0, 0))
			_box(Vector3(0.44, 0.3, 0.02), Vector3(0, 0.22, 0.065), trim)
			_box(Vector3(0.12, 0.04, 0.03), Vector3(-0.38, 0.22, 0.07), panel)
			_box(Vector3(0.04, 0.12, 0.03), Vector3(-0.38, 0.22, 0.07), panel)
			_cyl(0.035, 0.03, Vector3(0.36, 0.24, 0.07), accent, Vector3(PI / 2, 0, 0))
			_cyl(0.035, 0.03, Vector3(0.43, 0.19, 0.07), accent, Vector3(PI / 2, 0, 0))
		"psp":  # long slim handheld with a big screen
			_box(Vector3(0.9, 0.36, 0.08), Vector3(0, 0.18, 0), body)
			_cyl(0.18, 0.08, Vector3(-0.45, 0.18, 0), body, Vector3(PI / 2, 0, 0))
			_cyl(0.18, 0.08, Vector3(0.45, 0.18, 0), body, Vector3(PI / 2, 0, 0))
			_box(Vector3(0.66, 0.3, 0.02), Vector3(0, 0.18, 0.045), trim)
			_cyl(0.03, 0.02, Vector3(-0.5, 0.18, 0.045), accent, Vector3(PI / 2, 0, 0))
			_cyl(0.03, 0.02, Vector3(0.5, 0.18, 0.045), accent, Vector3(PI / 2, 0, 0))
		"nds":  # two-screen clamshell
			_box(Vector3(0.7, 0.42, 0.07), Vector3(0, 0.21, 0), body)
			var lid := _box(Vector3(0.7, 0.42, 0.06), Vector3(0, 0.62, -0.12), body)
			lid.rotation.x = -0.35
			_box(Vector3(0.42, 0.3, 0.02), Vector3(0, 0.22, 0.04), trim)
			var top_screen := _box(Vector3(0.44, 0.3, 0.02), Vector3(0, 0.63, -0.08), trim)
			top_screen.rotation.x = -0.35
			_cyl(0.03, 0.02, Vector3(0.28, 0.1, 0.04), accent, Vector3(PI / 2, 0, 0))
		"lynx":  # very wide handheld with the screen in the middle
			_box(Vector3(1.25, 0.4, 0.16), Vector3(0, 0.2, 0), body)
			_box(Vector3(0.48, 0.28, 0.02), Vector3(0, 0.21, 0.085), trim)
			_box(Vector3(0.14, 0.045, 0.03), Vector3(-0.45, 0.21, 0.09), panel)
			_box(Vector3(0.045, 0.14, 0.03), Vector3(-0.45, 0.21, 0.09), panel)
			_cyl(0.04, 0.03, Vector3(0.42, 0.24, 0.09), accent, Vector3(PI / 2, 0, 0))
			_cyl(0.04, 0.03, Vector3(0.52, 0.18, 0.09), accent, Vector3(PI / 2, 0, 0))
		"ngp":  # small handheld with a round thumb stick
			_box(Vector3(0.6, 0.6, 0.12), Vector3(0, 0.3, 0), body)
			_box(Vector3(0.36, 0.26, 0.02), Vector3(0, 0.42, 0.065), trim)
			_cyl(0.08, 0.05, Vector3(-0.17, 0.15, 0.08), panel, Vector3(PI / 2, 0, 0))
			_cyl(0.035, 0.03, Vector3(0.14, 0.17, 0.07), accent, Vector3(PI / 2, 0, 0))
			_cyl(0.035, 0.03, Vector3(0.22, 0.13, 0.07), accent, Vector3(PI / 2, 0, 0))
		"ws":  # slim handheld with buttons on both sides of the screen
			_box(Vector3(0.95, 0.4, 0.1), Vector3(0, 0.2, 0), body)
			_box(Vector3(0.42, 0.28, 0.02), Vector3(0.02, 0.22, 0.055), trim)
			for k in 4:
				var a := k * PI / 2
				_cyl(0.025, 0.03, Vector3(-0.36 + cos(a) * 0.06, 0.2 + sin(a) * 0.06, 0.06), panel, Vector3(PI / 2, 0, 0))
			_cyl(0.035, 0.03, Vector3(0.36, 0.24, 0.06), accent, Vector3(PI / 2, 0, 0))
			_cyl(0.035, 0.03, Vector3(0.4, 0.16, 0.06), accent, Vector3(PI / 2, 0, 0))
	label = Label3D.new()
	label.text = String(system["name"]).to_upper()
	label.font_size = 96
	label.pixel_size = 0.0025
	label.outline_size = 14
	label.outline_modulate = Color(1, 1, 1, 0.9)
	label.modulate = NAVY
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = false
	label.position = Vector3(0, -0.18, 0.55)
	add_child(label)


## A calmer finish for the dark menu: screens and trim become dark glass instead of glowing.
func set_dark_glass() -> void:
	var glass := _trim_materials[0]
	glass.albedo_color = Color(0.07, 0.11, 0.18)
	glass.metallic = 0.35
	glass.roughness = 0.18
	for mat in _trim_materials:
		mat.emission_energy_multiplier = 0.06


## 0 = resting on the wheel, 1 = the selected console.
func set_highlight(amount: float) -> void:
	_highlight = amount
	for mat in _trim_materials:
		mat.emission_energy_multiplier = lerpf(1.2, 4.0, amount)
	label.modulate = NAVY.lerp(Color(0.85, 0.12, 0.18), amount)
	# only the selected console (and a hint of its neighbours) shows its name, so labels never pile up
	label.modulate.a = clampf((amount - 0.15) * 1.4, 0.0, 1.0)
	label.visible = label.modulate.a > 0.01
