# Kelvpad home screen: talks to the Kotlin app.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# On Android, the app registers a Godot plugin named "KelvpadApp" (KelvpadBridge.java) with:
#   openSystem(key: String)  -> opens the game list for that console (a KelvpadSystems key; "gb" means Game Boy
#                               and Game Boy Color together, "ngp" both Neo Geo Pockets, "ws" both WonderSwans)
#   openScreen(name: String) -> opens the app's "search" or "settings" screen
#   soundOn(what: String)    -> whether "clicks" or "music" is switched on in Settings
#   lastSystem(): String     -> the key of the console played last, or ""
# and, for the "Run test" button in test builds:
#   switchGraphics()         -> restarts the 3D screen with the other renderer
#   phoneInfo(): String      -> phone model, memory, heat, opening time and recent crashes, as JSON
#   shareText(text: String)  -> opens Android's share menu
# On a computer (editor, tests) there is no plugin, so calls are just printed.
class_name KelvpadBridge

# Must not be the same as this script's class name: on Android the plugin would hide the script.
const PLUGIN := "KelvpadApp"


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


## Opens one of the app's own screens: "search" or "settings".
static func open_screen(screen: String) -> void:
	var p := _plugin()
	if p:
		p.call("openScreen", screen)
	else:
		print("[KelvpadBridge] open screen: ", screen)


## Whether the user has "clicks" or "music" switched on in Settings.
static func sound_on(what: String) -> bool:
	var p := _plugin()
	return p == null or OS.get_name() != "Android" or bool(p.call("soundOn", what))


## Test builds: restarts the 3D screen with the other renderer.
static func switch_graphics() -> void:
	var p := _plugin()
	if p:
		p.call("switchGraphics")


static func last_system() -> String:
	var p := _plugin()
	if p:
		return String(p.call("lastSystem"))
	return ""


static func phone_info() -> Dictionary:
	var p := _plugin()
	if p:
		var info: Variant = JSON.parse_string(String(p.call("phoneInfo")))
		if info is Dictionary:
			return info
	return {}


static func share_text(text: String) -> void:
	var p := _plugin()
	if p:
		p.call("shareText", text)
	else:
		print("[KelvpadBridge] share: ", text.length(), " letters")
