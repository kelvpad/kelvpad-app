#!/usr/bin/env python3
"""Checks native libraries against Google's 16 KB page-size rules
(https://developer.android.com/guide/practices/page-sizes):
every LOAD segment aligned to 16 KB, and the GNU_RELRO segment either ends on a 16 KB
boundary or is the last part of its LOAD segment (no writable data follows it there).
Usage: check-16kb.py READELF LIB.so... ; prints a Markdown table, exits 1 if any library fails."""
import subprocess, sys

readelf, libs = sys.argv[1], sys.argv[2:]
print("| library | LOAD alignment | RELRO | result |")
print("| --- | --- | --- | --- |")
failed = False
for lib in libs:
    out = subprocess.run([readelf, "-lW", lib], capture_output=True, text=True).stdout.splitlines()
    loads, relro = [], None
    for line in out:
        p = line.split()
        if p and p[0] == "LOAD":
            loads.append((int(p[2], 16), int(p[5], 16), int(p[-1], 16)))
        elif p and p[0] == "GNU_RELRO":
            relro = (int(p[2], 16), int(p[5], 16))
    load_ok = bool(loads) and all(a >= 0x4000 and a % 0x4000 == 0 for _, _, a in loads)
    if relro is None:
        relro_note, relro_ok = "none", True
    else:
        end = relro[0] + relro[1]
        seg = next((l for l in loads if l[0] <= relro[0] < l[0] + l[1]), None)
        if end % 0x4000 == 0:
            relro_note, relro_ok = "ends on 16 KB", True
        elif seg and end == seg[0] + seg[1]:
            relro_note, relro_ok = "fills its segment", True
        else:
            relro_note, relro_ok = "writable data after it", False
    ok = load_ok and relro_ok
    failed |= not ok
    align = " ".join(sorted({hex(a) for _, _, a in loads}))
    print(f"| {lib.rsplit('/', 1)[-1]} | {align} | {relro_note} | {'pass' if ok else 'FAIL'} |")
sys.exit(1 if failed else 0)
