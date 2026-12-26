# Kelvpad home screen: the systems shown in the void, one console per system the app plays.
# Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
# "ids" are Lemuroid SystemID dbnames. Systems that share hardware are one console that opens both lists
# (Game Boy and Game Boy Color, the two Neo Geo Pockets, the two WonderSwans). Names are plain text, never logos.
class_name KelvpadSystems

# "lines": how a long name is split when it is the big selected one, so it never covers the console.
# "body", "panel", "accent": each console's own colors. They hint at the era (light grey, charcoal, purple...)
# without copying any real console's look; the ice-blue glow trim is the Kelvpad touch on all of them.
const LIST := [
	{"key": "nes", "ids": ["nes"], "name": "NES", "body": Color(0.78, 0.78, 0.76), "panel": Color(0.22, 0.22, 0.24), "accent": Color(0.9, 0.15, 0.15)},
	{"key": "snes", "ids": ["snes"], "name": "SNES", "body": Color(0.8, 0.8, 0.82), "panel": Color(0.42, 0.38, 0.6), "accent": Color(0.55, 0.4, 0.9)},
	{"key": "n64", "ids": ["n64"], "name": "N64", "body": Color(0.16, 0.16, 0.18), "panel": Color(0.3, 0.3, 0.33), "accent": Color(0.95, 0.75, 0.15)},
	{"key": "psx", "ids": ["psx"], "name": "PS1", "body": Color(0.72, 0.73, 0.75), "panel": Color(0.6, 0.61, 0.64), "accent": Color(0.2, 0.55, 0.95)},
	{"key": "psp", "ids": ["psp"], "name": "PSP", "body": Color(0.06, 0.06, 0.07), "panel": Color(0.18, 0.18, 0.2), "accent": Color(0.3, 0.7, 1.0)},
	{"key": "gb", "ids": ["gb", "gbc"], "name": "Game Boy", "lines": ["Game", "Boy"], "body": Color(0.8, 0.79, 0.74), "panel": Color(0.25, 0.25, 0.3), "accent": Color(0.75, 0.1, 0.4)},
	{"key": "gba", "ids": ["gba"], "name": "GBA", "body": Color(0.32, 0.26, 0.62), "panel": Color(0.2, 0.17, 0.42), "accent": Color(0.85, 0.85, 0.95)},
	{"key": "nds", "ids": ["nds"], "name": "DS", "body": Color(0.75, 0.77, 0.8), "panel": Color(0.3, 0.32, 0.36), "accent": Color(0.2, 0.6, 0.9)},
	{"key": "atari2600", "ids": ["atari2600"], "name": "Atari 2600", "lines": ["Atari", "2600"], "body": Color(0.08, 0.08, 0.08), "panel": Color(0.42, 0.26, 0.14), "accent": Color(0.95, 0.5, 0.1)},
	{"key": "atari7800", "ids": ["atari7800"], "name": "Atari 7800", "lines": ["Atari", "7800"], "body": Color(0.1, 0.1, 0.11), "panel": Color(0.6, 0.6, 0.63), "accent": Color(0.9, 0.2, 0.15)},
	{"key": "lynx", "ids": ["lynx"], "name": "Lynx", "body": Color(0.12, 0.12, 0.13), "panel": Color(0.35, 0.35, 0.38), "accent": Color(0.95, 0.8, 0.2)},
	{"key": "pce", "ids": ["pce"], "name": "PC Engine", "lines": ["PC", "Engine"], "body": Color(0.93, 0.93, 0.92), "panel": Color(0.3, 0.3, 0.32), "accent": Color(0.85, 0.2, 0.2)},
	{"key": "ngp", "ids": ["ngp", "ngc"], "name": "Neo Geo Pocket", "lines": ["Neo Geo", "Pocket"], "body": Color(0.55, 0.62, 0.72), "panel": Color(0.18, 0.2, 0.25), "accent": Color(0.95, 0.85, 0.3)},
	{"key": "ws", "ids": ["ws", "wsc"], "name": "WonderSwan", "lines": ["Wonder", "Swan"], "body": Color(0.35, 0.72, 0.7), "panel": Color(0.12, 0.3, 0.32), "accent": Color(0.95, 0.95, 0.95)},
]
