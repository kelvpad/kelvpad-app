# Kelvpad home screen: the systems on the wheel.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# "id" matches Lemuroid's SystemID dbname, so the Kotlin app can open that system's game list.
# "shape" picks an original stand-in model: home (cartridge console), disc, handheld, wide (wide handheld),
# dual (two-screen handheld). Names are plain text labels only, never logos.
class_name KelvpadSystems

const LIST := [
	{"id": "nes", "name": "NES", "shape": "home", "era": 1985},
	{"id": "snes", "name": "SNES", "shape": "home", "era": 1990},
	{"id": "n64", "name": "N64", "shape": "home", "era": 1996},
	{"id": "psx", "name": "PS1", "shape": "disc", "era": 1994},
	{"id": "psp", "name": "PSP", "shape": "wide", "era": 2004},
	{"id": "gb", "name": "Game Boy", "shape": "handheld", "era": 1989},
	{"id": "gbc", "name": "Game Boy Color", "shape": "handheld", "era": 1998},
	{"id": "gba", "name": "GBA", "shape": "wide", "era": 2001},
	{"id": "nds", "name": "DS", "shape": "dual", "era": 2004},
	{"id": "atari2600", "name": "Atari 2600", "shape": "home", "era": 1977},
	{"id": "atari7800", "name": "Atari 7800", "shape": "home", "era": 1986},
	{"id": "lynx", "name": "Lynx", "shape": "wide", "era": 1989},
	{"id": "pce", "name": "PC Engine", "shape": "home", "era": 1987},
	{"id": "ngp", "name": "Neo Geo Pocket", "shape": "handheld", "era": 1998},
	{"id": "ngc", "name": "Neo Geo Pocket Color", "shape": "handheld", "era": 1999},
	{"id": "ws", "name": "WonderSwan", "shape": "handheld", "era": 1999},
	{"id": "wsc", "name": "WonderSwan Color", "shape": "handheld", "era": 2000},
]
