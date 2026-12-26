# Kelvpad menu sounds: soft clicks and the music. Each has its own switch in the app's Settings.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
class_name KelvpadMenuSound
extends Node

const MUSIC := "res://audio/menu_music.ogg"     # without the file there is simply no music
const QUIET := -60.0
const MUSIC_DB := -14.0
const TICK_GAP_MS := 55                        # a fast spin ticks softly instead of rattling

var _click := _player(preload("res://audio/click.wav"))
var _open := _player(preload("res://audio/open.wav"))
var _music: AudioStreamPlayer
var _clicks_on := true
var _last_tick := 0
var _fade: Tween


func _ready() -> void:
	add_child(_click)
	add_child(_open)
	if ResourceLoader.exists(MUSIC):
		var stream: AudioStream = load(MUSIC)
		stream.set("loop", true)
		_music = _player(stream)
		_music.volume_db = QUIET
		add_child(_music)
	refresh()


func _player(stream: AudioStream) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	return p


## Reads the switches again; called at the start and whenever the menu comes back.
func refresh() -> void:
	_clicks_on = KelvpadBridge.sound_on("clicks")
	if _music == null:
		return
	if KelvpadBridge.sound_on("music"):
		if not _music.playing:
			_music.play()
		_fade_to(MUSIC_DB, 0.9)
	else:
		if _fade:
			_fade.kill()
		_music.stop()
	print("[KelvpadSound] music playing: ", _music.playing)


func fade_out(seconds: float) -> void:
	if _music and _music.playing:
		_fade_to(QUIET, seconds)


func _fade_to(db: float, seconds: float) -> void:
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(_music, "volume_db", db, seconds)


## The soft tick when another console comes to the middle, and for the buttons.
func click() -> void:
	var now := Time.get_ticks_msec()
	if _clicks_on and now - _last_tick >= TICK_GAP_MS:
		_last_tick = now
		_click.play()


func open() -> void:
	if _clicks_on:
		_open.play()
