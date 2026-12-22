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
	m.name = "Console_" + String(sys["id"])
	m._build()
	return m


func _body_mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.55
	mat.roughness = 0.28
	mat.clearcoat_enabled = true
	mat.clearcoat = 0.6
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
	var body := _body_mat(NAVY)
	var panel := _body_mat(NAVY_LIGHT)
	var trim := _glow_mat(ICE, 1.6)
	var accent := _glow_mat(RED, 2.2)
	match String(system["shape"]):
		"home":
			_box(Vector3(1.1, 0.26, 0.8), Vector3(0, 0.13, 0), body)
			_box(Vector3(1.0, 0.04, 0.7), Vector3(0, 0.28, 0), panel)
			# cartridge sticking out of the top slot
			_box(Vector3(0.5, 0.36, 0.08), Vector3(0, 0.42, -0.08), panel)
			_box(Vector3(0.46, 0.02, 0.09), Vector3(0, 0.55, -0.08), trim)
			_box(Vector3(1.12, 0.02, 0.02), Vector3(0, 0.2, 0.41), trim)
			_cyl(0.035, 0.02, Vector3(0.42, 0.2, 0.41), accent, Vector3(PI / 2, 0, 0))
		"disc":
			_box(Vector3(1.15, 0.22, 0.85), Vector3(0, 0.11, 0), body)
			_cyl(0.3, 0.03, Vector3(0.12, 0.235, -0.02), panel)
			_cyl(0.31, 0.012, Vector3(0.12, 0.25, -0.02), trim)
			_cyl(0.05, 0.03, Vector3(-0.4, 0.235, 0.25), accent)
			_box(Vector3(1.17, 0.02, 0.02), Vector3(0, 0.15, 0.43), trim)
		"handheld":
			_box(Vector3(0.52, 0.86, 0.12), Vector3(0, 0.43, 0), body)
			_box(Vector3(0.4, 0.34, 0.02), Vector3(0, 0.6, 0.065), trim)
			_box(Vector3(0.16, 0.05, 0.03), Vector3(-0.12, 0.25, 0.07), panel)
			_box(Vector3(0.05, 0.16, 0.03), Vector3(-0.12, 0.25, 0.07), panel)
			_cyl(0.04, 0.03, Vector3(0.12, 0.27, 0.07), accent, Vector3(PI / 2, 0, 0))
			_cyl(0.04, 0.03, Vector3(0.2, 0.22, 0.07), accent, Vector3(PI / 2, 0, 0))
		"wide":
			_box(Vector3(1.05, 0.46, 0.12), Vector3(0, 0.23, 0), body)
			_box(Vector3(0.5, 0.3, 0.02), Vector3(0, 0.25, 0.065), trim)
			_box(Vector3(0.14, 0.045, 0.03), Vector3(-0.38, 0.25, 0.07), panel)
			_box(Vector3(0.045, 0.14, 0.03), Vector3(-0.38, 0.25, 0.07), panel)
			_cyl(0.035, 0.03, Vector3(0.36, 0.27, 0.07), accent, Vector3(PI / 2, 0, 0))
			_cyl(0.035, 0.03, Vector3(0.43, 0.22, 0.07), accent, Vector3(PI / 2, 0, 0))
		"dual":
			_box(Vector3(0.7, 0.42, 0.07), Vector3(0, 0.21, 0), body)
			var lid := _box(Vector3(0.7, 0.42, 0.06), Vector3(0, 0.62, -0.12), body)
			lid.rotation.x = -0.35
			_box(Vector3(0.42, 0.3, 0.02), Vector3(0, 0.22, 0.04), trim)
			var top_screen := _box(Vector3(0.44, 0.3, 0.02), Vector3(0, 0.63, -0.08), trim)
			top_screen.rotation.x = -0.35
			_cyl(0.03, 0.02, Vector3(0.28, 0.1, 0.04), accent, Vector3(PI / 2, 0, 0))
	label = Label3D.new()
	label.text = String(system["name"]).to_upper()
	label.font_size = 64
	label.pixel_size = 0.0028
	label.outline_size = 0
	label.modulate = NAVY
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = false
	label.position = Vector3(0, -0.28, 0)
	add_child(label)


## 0 = resting on the wheel, 1 = the selected console.
func set_highlight(amount: float) -> void:
	_highlight = amount
	for mat in _trim_materials:
		mat.emission_energy_multiplier = lerpf(1.2, 4.0, amount)
	label.modulate = NAVY.lerp(Color(0.85, 0.12, 0.18), amount)
	# only the selected console (and a hint of its neighbours) shows its name, so labels never pile up
	label.modulate.a = clampf((amount - 0.15) * 1.4, 0.0, 1.0)
	label.visible = label.modulate.a > 0.01
