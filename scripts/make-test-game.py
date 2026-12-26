#!/usr/bin/env python3
"""Writes a tiny Game Boy program made for Kelvpad (a scrolling pattern), so the emulator check can play something
without using anyone's game.  Usage: make-test-game.py <out.gb>
Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING)."""
import sys

rom = bytearray(0x8000)
rom[0x100:0x104] = bytes.fromhex("00c35001")            # start: jump to 0x150
rom[0x134:0x140] = b"KELVPAD TEST"
code = "f3" + "f044fe9020fa" + "afe040"                 # wait for the screen to be idle, then switch it off
code += "210080" + "7d227cfe8820f9"                     # draw stripes into the tiles
code += "210098" + "7de67f227cfe9c20f7"                 # lay the tiles out over the background
code += "3ee4e047" + "3e91e040"                         # four shades, screen on
code += "f044fe9020fa" + "f0433ce043" + "f044fe9028fa" + "18ed"  # forever: move one dot to the side per picture
rom[0x150:0x150 + len(code) // 2] = bytes.fromhex(code)
x = 0
for b in rom[0x134:0x14D]:
    x = (x - b - 1) & 0xFF
rom[0x14D] = x
total = sum(rom) & 0xFFFF
rom[0x14E], rom[0x14F] = total >> 8, total & 0xFF
open(sys.argv[1], "wb").write(rom)
