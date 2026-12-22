# Kelvpad home screen: talks to the Kotlin app.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# On Android, the app registers a Godot plugin named "KelvpadBridge" (to be added on the Kotlin side) with:
#   openSystem(systemId: String)  -> opens Lemuroid's game list for that system
#   lastSystem(): String          -> the system played last, or ""
# On a computer (editor, tests) there is no plugin, so calls are just printed.
class_name KelvpadBridge

const PLUGIN := "KelvpadBridge"


static func _plugin() -> Object:
	if Engine.has_singleton(PLUGIN):
		return Engine.get_singleton(PLUGIN)
	return null


static func open_system(system_id: String) -> void:
	var p := _plugin()
	if p:
		p.call("openSystem", system_id)
	else:
		print("[KelvpadBridge] open system: ", system_id)


static func last_system() -> String:
	var p := _plugin()
	if p:
		return String(p.call("lastSystem"))
	return ""
