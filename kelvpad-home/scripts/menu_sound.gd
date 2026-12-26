# Kelvpad menu sounds: soft clicks, with a switch in the app's Settings. The music is played by the app itself
# (KelvpadMusic.kt), so that it goes on while the game lists are open.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
class_name KelvpadMenuSound
extends Node

const TICK_GAP_MS := 55                        # a fast spin ticks softly instead of rattling

var _click := _player(preload("res://audio/click.wav"))
var _open := _player(preload("res://audio/open.wav"))
var _clicks_on := true
var _last_tick := 0


func _ready() -> void:
	add_child(_click)
	add_child(_open)
	refresh()


func _player(stream: AudioStream) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	return p


## Reads the switch again; called at the start and whenever the menu comes back.
func refresh() -> void:
	_clicks_on = KelvpadBridge.clicks_on()


## The soft tick when another console comes to the middle, and for the buttons.
func click() -> void:
	var now := Time.get_ticks_msec()
	if _clicks_on and now - _last_tick >= TICK_GAP_MS:
		_last_tick = now
		_click.play()


func open() -> void:
	if _clicks_on:
		_open.play()
