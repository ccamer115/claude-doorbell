#!/usr/bin/env python3
"""MOTHP3 V69 patch: copies files/ into a game tree and adds 4 anchored hooks. Usage:
  python3 -I patch_mothp3_v69.py <tree> [--check | --revert]
--check changes nothing and says what it would do. Each hook is added once (safe to re-run). --revert takes the hooks out and removes the copied files."""
import sys, os, shutil
HERE = os.path.dirname(os.path.abspath(__file__)); FILES = os.path.join(HERE, '..', 'files')
M = 'load("res://fps/v69/mothp3/mothp3.gd")'
HOOKS = [
 ('fps/v59/banshee/loader.gd',
  "\t\t\tif d is Dictionary:\n\t\t\t\t_doc = d\n",
  "\t\t\tif d is Dictionary:\n\t\t\t\t_doc = d\n\t\t\t\t_doc = " + M + ".overlay(_doc)   # V69 MOTHP3 (mothp3_v69): the approved Moth's rows laid over; the same document when off\n"),
 ('fps/v61/look2/loader.gd',
  '\tvar f := FileAccess.open("res://assets/v59/banshee/%s-collision.json" % craft_id, FileAccess.READ)\n',
  '\tvar f := FileAccess.open(' + M + '.collision_path(craft_id, "res://assets/v59/banshee/%s-collision.json" % craft_id), FileAccess.READ)   # V69 MOTHP3 (mothp3_v69): the bound model\'s collision file; the default when off\n'),
 ('fps/v65/vfx2/glue.gd',
  '\tvar row: Dictionary = _row("craft", row_id)\n\tvar locals: Array = row.get("sockets_local_m", [])\n',
  '\tvar mp3: Array = ' + M + '.gun_sockets(craft, row_id, standin)   # V69 MOTHP3 (mothp3_v69): the Moth fires from its own barrels; [] when off\n\tif not mp3.is_empty():\n\t\treturn mp3\n\tvar row: Dictionary = _row("craft", row_id)\n\tvar locals: Array = row.get("sockets_local_m", [])\n'),
 ('fps/v67/flightdmg/flightdmg.gd',
  '\tvar hull_kg := float(row.get("hull_kg", 9000.0))\n',
  '\tvar mp3: Array = ' + M + '.mass_boxes(actor)   # V69 MOTHP3 (mothp3_v69): the hull mass stays on the old model\'s pieces, so the new hitbox changes no flight number; [] when off\n\tif not mp3.is_empty():\n\t\tvols = mp3\n\t\tvtot = 0.0\n\t\tfor it in mp3:\n\t\t\tvtot += float(it[1])\n\tvar hull_kg := float(row.get("hull_kg", 9000.0))\n'),
]
def main():
    if len(sys.argv) < 2: print(__doc__); return 2
    tree = sys.argv[1]; mode = sys.argv[2] if len(sys.argv) > 2 else ''
    bad = 0
    for rel, old, new in HOOKS:
        p = os.path.join(tree, rel)
        if not os.path.isfile(p): print('MISSING', rel); bad += 1; continue
        s = open(p, encoding='utf-8', newline='').read(); crlf = '\r\n' in s; t = s.replace('\r\n', '\n')
        if mode == '--revert':
            if new in t: t = t.replace(new, old, 1); state = 'hook removed'
            else: state = 'no hook (nothing to do)'
        elif new in t: state = 'hook already in'
        elif t.count(old) == 1: t = t.replace(old, new, 1); state = 'hook added' if mode != '--check' else 'anchor found (would add)'
        else: print('ANCHOR NOT FOUND (%d matches)' % t.count(old), rel); bad += 1; continue
        if mode != '--check' and t != s.replace('\r\n', '\n'):
            open(p, 'w', encoding='utf-8', newline='').write(t.replace('\n', '\r\n') if crlf else t)
        print('%-28s %s' % (rel, state))
    n = 0
    for root, _, fs in os.walk(FILES):
        for f in fs:
            src = os.path.join(root, f); rel = os.path.relpath(src, FILES); dst = os.path.join(tree, rel)
            if mode == '--check': n += 1; continue
            if mode == '--revert':
                if os.path.isfile(dst): os.remove(dst); n += 1
                for extra in (dst + '.import', dst + '.uid'):
                    if os.path.isfile(extra): os.remove(extra)
            else:
                os.makedirs(os.path.dirname(dst), exist_ok=True); shutil.copyfile(src, dst); n += 1
    print('%d files %s' % (n, {'--check': 'would be copied', '--revert': 'removed'}.get(mode, 'copied')))
    print('MOTHP3 PATCH: ' + ('FAIL' if bad else 'OK') + (' (check only)' if mode == '--check' else ''))
    return 1 if bad else 0
if __name__ == '__main__': sys.exit(main())
