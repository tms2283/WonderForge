#!/usr/bin/env python3
"""Simple source hygiene checks, NOT a GDScript parser or engine replacement."""
from pathlib import Path
import re,sys
ROOT=Path(__file__).resolve().parents[1]
ERRORS=[]
GODOT=ROOT/'godot'
for f in sorted(GODOT.glob('*.gd')):
    raw=f.read_text(encoding='utf8')
    for i,line in enumerate(raw.splitlines(),1):
        if line.lstrip().startswith(' '):ERRORS.append(f'{f.name}:{i}: spaces at start of indented line')
        if '\x00' in line:ERRORS.append(f'{f.name}:{i}: invalid NUL')
        if re.search(r'user://genesis_save_v1\.json',line):ERRORS.append(f'{f.name}:{i}: core-save write risk')
        if 'OS.execute(' in line or 'Shell.open(' in line:ERRORS.append(f'{f.name}:{i}: unsafe process/network function')
        if line.rstrip()!=line:ERRORS.append(f'{f.name}:{i}: trailing whitespace')
    # Keep every runtime loader path valid in the deliverable structure.
    for path in re.findall(r'res://expansions/impossible_almanac/([A-Za-z0-9_./-]+)',raw):
        if not (ROOT/path).exists():ERRORS.append(f'{f.name}: missing loaded path {path}')
if not (ROOT/'scenes/AlmanacMain.tscn').is_file():ERRORS.append('missing scene')
print('GDScript text hygiene:', 'PASS' if not ERRORS else 'FAIL',len(list(GODOT.glob('*.gd'))),'scripts')
for e in ERRORS: print(e)
sys.exit(bool(ERRORS))
