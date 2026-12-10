#!/usr/bin/env python3
"""V68 BULLTRACK patcher: 4 insert-only hooks in fps/v58/vehicle_v58.gd + copies files/. Fiction: a video game.
usage: patch_bulltrack_v68.py <source_root> [--check]   (idempotent; refuses if an anchor is missing or not unique)"""
import sys, os, shutil, hashlib
root = sys.argv[1]; check = '--check' in sys.argv
T = os.path.join(root, 'fps/v58/vehicle_v58.gd')
TAG = 'V68 BULLTRACK'
PAIRS = [
 ('const ClimbV61 := preload("res://fps/v61/veh/climb.gd")',
  None,
  'const SlopeHugV68 := preload("res://fps/v68/bulltrack/slopehug.gd")   # V68 BULLTRACK (slopehug_v68)\nconst TreadRollV68 := preload("res://fps/v68/bulltrack/treadroll.gd")   # V68 BULLTRACK (treadroll_v68)\n'),
 ('func _vd_springs(space: PhysicsDirectSpaceState3D, g: float, kp: float, kd: float, throttle: float) -> void:\n',
  'after',
  '\tif SlopeHugV68.springs(self, space, g, kp, kd, throttle):   # V68 BULLTRACK (slopehug_v68): a slope is ground, only a step above it lifts the tank (off: false)\n\t\treturn\n'),
 ('\tvar tilt: Vector3 = global_basis.y.cross(Vector3.UP)\n',
  'replace',
  '\tvar tilt: Vector3 = global_basis.y.cross(SlopeHugV68.up(self))   # V68 BULLTRACK (slopehug_v68): level toward the fitted ground (off: Vector3.UP)\n'),
 ('\t_vd_treads(dt)   # V58 VEHDRIVE (veh_treads_v58)\n',
  'after',
  '\tTreadRollV68.tick(self, dt)   # V68 BULLTRACK (treadroll_v68): R5 tread bands + road wheels roll (off: nothing built)\n'),
 ('\tif V58.flag("veh_treads_v58"):\n\t\t_vd_build_treads()\n',
  'after',
  '\tTreadRollV68.build(self)   # V68 BULLTRACK (treadroll_v68)\n'),
]
raw = open(T, encoding='utf-8', newline='').read()
crlf = '\r\n' in raw
src = raw.replace('\r\n', '\n')
print('vehicle_v58.gd sha256 before', hashlib.sha256(raw.encode()).hexdigest(), '(CRLF)' if crlf else '(LF)')
already = TAG in src
if already:
    print('hooks already in vehicle_v58.gd (v1): copying files only')
for a, mode, ins in ([] if already else PAIRS):
    n = src.count(a)
    if n != 1:
        print('ANCHOR FAIL (%d): %r' % (n, a[:70])); sys.exit(2)
    if check:
        continue
    if mode is None:
        line_end = src.index('\n', src.index(a)) + 1
        src = src[:line_end] + ins + src[line_end:]
    elif mode == 'after':
        src = src.replace(a, a + ins)
    else:
        src = src.replace(a, ins)
if check:
    print('CHECK OK: ' + ('already patched' if already else '5 anchors unique')); sys.exit(0)
if not already:
  open(T, 'w', encoding='utf-8', newline='').write(src.replace('\n', '\r\n') if crlf else src)
here = os.path.dirname(os.path.abspath(__file__))
files = os.path.join(here, '..', 'files')
for dp, dn, fn in os.walk(files):
    for f in fn:
        s = os.path.join(dp, f); rel = os.path.relpath(s, files); d = os.path.join(root, rel)
        os.makedirs(os.path.dirname(d), exist_ok=True); shutil.copy2(s, d); print('copied', rel)
print('vehicle_v58.gd sha256 after', hashlib.sha256(src.encode()).hexdigest())
print('PATCHED')
