#!/usr/bin/env python3
"""R2D error-log sweep: group every ERROR / SCRIPT ERROR / WARNING in a Godot log by message + first GDScript frame, count, and split
cloud-asset noise (missing imports, .ctex/.scn caches, missing glb/png, missing GDExtension .so) from code errors. Fiction: a video game."""
import re, sys, collections, json
p = sys.argv[1]
lines = open(p, encoding='utf-8', errors='replace').read().splitlines()
ASSET = re.compile(r'\.godot/imported|\.ctex|\.scn\b|Failed loading resource|Cannot open file|non-existent resource|GDExtension|dynamic library|'
                   r'Error loading extension|placeholder body|\.glb|\.png|\.r16|\.wav|\.ogg|import', re.I)
groups = collections.Counter()
frames = {}
i = 0
while i < len(lines):
    l = lines[i]
    m = re.match(r'^(SCRIPT ERROR|ERROR|WARNING|USER ERROR|USER WARNING): (.*)$', l)
    if m:
        kind, msg = m.group(1), m.group(2).strip()
        msg = re.sub(r'\d+(\.\d+)?', 'N', msg)[:160]
        fr = ''
        for j in range(i + 1, min(i + 8, len(lines))):
            mm = re.search(r'\[0\] (\S+) \((res://[^)]+)\)', lines[j])
            if mm:
                fr = '%s %s' % (mm.group(1), mm.group(2)); break
            mm = re.search(r'at: (\S+) \(([^)]+)\)', lines[j])
            if mm and not fr:
                fr = '%s %s' % (mm.group(1), mm.group(2))
        key = (kind, msg, fr)
        groups[key] += 1
    i += 1
code = [(k, n) for k, n in groups.items() if not ASSET.search(k[1]) and not ASSET.search(k[2])]
asset = [(k, n) for k, n in groups.items() if (k, n) not in code]
code.sort(key=lambda x: -x[1]); asset.sort(key=lambda x: -x[1])
print('ERRSWEEP groups %d (code %d, cloud-asset %d), lines code %d, asset %d' % (len(groups), len(code), len(asset), sum(n for _, n in code), sum(n for _, n in asset)))
for (k, n) in code[:40]:
    print('CODE %6d  %-12s %s  @ %s' % (n, k[0], k[1], k[2]))
for (k, n) in asset[:10]:
    print('ASSET %5d  %-12s %s  @ %s' % (n, k[0], k[1], k[2]))
json.dump({'code': [[n] + list(k) for k, n in code], 'asset': [[n] + list(k) for k, n in asset]}, open(p + '.groups.json', 'w'), indent=1)
