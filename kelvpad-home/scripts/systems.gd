# Kelvpad home screen: the systems shown in the void, one console per system the app plays.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# "ids" are Lemuroid SystemID dbnames. Systems that share hardware are one console that opens both lists
# (Game Boy and Game Boy Color, the two Neo Geo Pockets, the two WonderSwans). Names are plain text, never logos.
class_name KelvpadSystems

const LIST := [
	{"key": "nes", "ids": ["nes"], "name": "NES"},
	{"key": "snes", "ids": ["snes"], "name": "SNES"},
	{"key": "n64", "ids": ["n64"], "name": "N64"},
	{"key": "psx", "ids": ["psx"], "name": "PS1"},
	{"key": "psp", "ids": ["psp"], "name": "PSP"},
	{"key": "gb", "ids": ["gb", "gbc"], "name": "Game Boy"},
	{"key": "gba", "ids": ["gba"], "name": "GBA"},
	{"key": "nds", "ids": ["nds"], "name": "DS"},
	{"key": "atari2600", "ids": ["atari2600"], "name": "Atari 2600"},
	{"key": "atari7800", "ids": ["atari7800"], "name": "Atari 7800"},
	{"key": "lynx", "ids": ["lynx"], "name": "Lynx"},
	{"key": "pce", "ids": ["pce"], "name": "PC Engine"},
	{"key": "ngp", "ids": ["ngp", "ngc"], "name": "Neo Geo Pocket"},
	{"key": "ws", "ids": ["ws", "wsc"], "name": "WonderSwan"},
]
