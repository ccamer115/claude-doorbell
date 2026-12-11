#!/usr/bin/env python3
"""V68 WRECKREST patcher: 3 hooks (fps/v66/crash/mgr.gd 2, fps/v66/crash/deadstick.gd 1). Usage: patch_wreckrest_v68.py SOURCE_ROOT [--check]. Copies files/ and hooks; safe to run twice."""
import os, shutil, sys
TAG = 'V68 WRECKREST'
WR = 'load("res://fps/v68/wreckrest/wreckrest.gd")'
DS = [
 ('\ts.ds_v = v\n\ts.ds_s = sk\n\tif a <= flare_agl * 1.5:\n',
  '\ts.ds_v = v\n\ts.ds_s = sk\n'
  '\t' + WR + '.hold(c, s)   # V68 WRECKREST (wreckrest_v68): disabled while parked = no glide speed, it stays where it stands (off: nothing)\n'
  '\tif a <= flare_agl * 1.5:\n'),
]
HOOKS = [
 ('\t\tlog_rows.append({"ev": "grounded_blew", "craft": String(c.name), "player_was_in": gone_g})\n',
  '\t\tlog_rows.append({"ev": "grounded_blew", "craft": String(c.name), "player_was_in": gone_g})\n'
  '\t\t' + WR + '.stand(c)   # V68 WRECKREST (wreckrest_v68): blown up while parked = the hull stands where it was, no slide (off: nothing)\n'),
 ('\t\te.age = float(e.age) + dt\n\t\t_wreck_fx(e, dt)\n',
  '\t\t' + WR + '.tick(self, e, dt)   # V68 WRECKREST (wreckrest_v68): a hull at rest sinks off its parking pads onto its real hull (off: nothing)\n'
  '\t\te.age = float(e.age) + dt\n\t\t_wreck_fx(e, dt)\n'),
]
def main():
    root = sys.argv[1]
    check = '--check' in sys.argv
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'files')
    for rel, hooks in (('fps/v66/crash/mgr.gd', HOOKS), ('fps/v66/crash/deadstick.gd', DS)):
        p = os.path.join(root, rel)
        src = open(p, encoding='utf-8', newline='').read()
        nl = '\r\n' if '\r\n' in src else '\n'
        s = src.replace('\r\n', '\n')
        if TAG in s:
            print(rel, 'already hooked'); continue
        for old, new in hooks:
            if s.count(old) != 1:
                print('ANCHOR MISSING or not unique (%d) in %s: %r' % (s.count(old), rel, old[:70])); sys.exit(2)
            s = s.replace(old, new)
        if not check:
            open(p, 'w', encoding='utf-8', newline='').write(s.replace('\n', nl))
        print(rel, 'hooked (%d)' % len(hooks))
    if not check:
        for d, _, fs in os.walk(here):
            for f in fs:
                a = os.path.join(d, f); rel = os.path.relpath(a, here); b = os.path.join(root, rel)
                os.makedirs(os.path.dirname(b), exist_ok=True); shutil.copyfile(a, b); print('copied', rel)
    print('CHECK OK' if check else 'PATCHED')
main()
