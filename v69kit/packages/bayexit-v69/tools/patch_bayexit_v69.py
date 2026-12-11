#!/usr/bin/env python3
"""V69 BAYEXIT (bayexit_v69) patcher: 6 insert-only hook edits (possession.gd, crew_v58.gd, soldier.gd x2, squad_v58.gd x2) and the new files copied in.
Usage: python3 patch_bayexit_v69.py <tree> [--check] [--revert]   (idempotent; --check changes nothing; --revert takes the edits back out byte for byte)
Fiction: a video game."""
import os, shutil, sys

BX = 'load("res://fps/v69/bayexit/bayexit.gd")'
EDITS = [
    ("fps/systems/possession.gd",
     '\tif p_v66 == null and not moving_v58:\n\t\tp_v66 = load("res://fps/v66/bfflight/walkin.gd").exit_pose(game.player,seat)',
     '\tif p_v66 == null and not moving_v58:   # V69 BAYEXIT (bayexit_v69, Costa 10 Dec): a walk-in craft resting on its gear: stand up inside the bay (pilot at its front, a passenger beside his seat); null otherwise\n\t\tp_v66 = ' + BX + '.player_pose(game.player,seat)\n'
     '\tif p_v66 == null and not moving_v58:\n\t\tp_v66 = load("res://fps/v66/bfflight/walkin.gd").exit_pose(game.player,seat)'),
    ("fps/v58/crew_v58.gd",
     '\td.emit(s.id, "control", {"event": "crew_leave", "vehicle": c.vid, "role": role, "reason": reason})\n',
     '\t' + BX + '.after_unseat(v, s, si.get("seat") if not si.is_empty() else null)   # V69 BAYEXIT (bayexit_v69): out of a resting walk-in craft the Marine stands in the bay aisle and walks out the back ramp\n'
     '\td.emit(s.id, "control", {"event": "crew_leave", "vehicle": c.vid, "role": role, "reason": reason})\n'),
    ("fps/merge02/soldier.gd",
     'const Motion := preload("res://fps/merge021/motion.gd")',
     'const BayExitV69 := preload("res://fps/v69/bayexit/bayexit.gd")   # V69 BAYEXIT (bayexit_v69)\n'
     'const Motion := preload("res://fps/merge021/motion.gd")'),
    ("fps/merge02/soldier.gd",
     '\tflinch_t = maxf(0.0, flinch_t - dt)\n',
     '\tif BayExitV69.n_active > 0:   # V69 BAYEXIT (bayexit_v69): walking out of a bay: the walk gives the move this tick (0 walking = nothing)\n\t\tBayExitV69.steer(self, dt)\n'
     '\tflinch_t = maxf(0.0, flinch_t - dt)\n'),
    ("fps/v58/squad_v58.gd",
     '\tvar ring := float(val("spawn_ring_m", 2.5))\n',
     '\tvar ring := float(val("spawn_ring_m", 2.5))\n'
     '\tvar g_v69 = _game()\n\tvar bay_v69: Array = ' + BX + '.squad_spots(g_v69.player if g_v69 != null and g_v69.get("player") != null else null, n)   # V69 BAYEXIT (bayexit_v69): the player stands in a resting walk-in bay: the squad in the aisle behind him ([] = as before)\n'),
    ("fps/v58/squad_v58.gd",
     '\t\tif d.nav != null and d.nav.built:\n\t\t\tp = d.nav.nearest_free(p)\n\t\tvar s: Node = d.spawn(String(val("soldier_type", "unsc_marine")), String(lo[i % lo.size()]), Vector3(p.x, at.y + 0.05, p.z), yaw, String(val("squad_id", "player_squad")), false)\n\t\tif s == null:\n\t\t\tcontinue\n',
     '\t\tif d.nav != null and d.nav.built:\n\t\t\tp = d.nav.nearest_free(p)\n'
     '\t\tif not bay_v69.is_empty():   # V69 BAYEXIT\n\t\t\tp = bay_v69[i]\n'
     '\t\tvar s: Node = d.spawn(String(val("soldier_type", "unsc_marine")), String(lo[i % lo.size()]), Vector3(p.x, at.y + 0.05, p.z), yaw, String(val("squad_id", "player_squad")), false)\n\t\tif s == null:\n\t\t\tcontinue\n'
     '\t\tif not bay_v69.is_empty():   # V69 BAYEXIT: aboard, walking out\n\t\t\t' + BX + '.after_spawn(s, bay_v69[i])\n'),
]
FILES = ["data/v69/bayexit.json", "fps/v69/bayexit/bayexit.gd", "tests/v69bayexit/ri_bayexit.gd"]

def main():
    if len(sys.argv) < 2:
        print(__doc__); return 2
    tree = sys.argv[1]; check = "--check" in sys.argv; revert = "--revert" in sys.argv
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "files")
    bad = 0
    for rel, old, new in EDITS:
        p = os.path.join(tree, rel)
        s = open(p, encoding="utf-8", newline="").read()
        if "\r\n" in s:   # some tree files are CRLF (squad_v58.gd): keep each file's own line endings
            old, new = old.replace("\n", "\r\n"), new.replace("\n", "\r\n")
        a, b = (new, old) if revert else (old, new)
        if (new in s) != revert:   # (a hook's new text holds its anchor, so "applied" is read from the new text alone)
            print("already: %s" % rel); continue
        if s.count(a) != 1:
            print("ANCHOR NOT FOUND (or not unique) in %s: %r" % (rel, a[:70])); bad += 1; continue
        if not check:
            s = s.replace(a, b); open(p, "w", encoding="utf-8", newline="").write(s)
        print("%s: %s" % ("would edit" if check else ("reverted" if revert else "edited"), rel))
    if not revert:
        for rel in FILES:
            src = os.path.join(here, rel)
            if not os.path.exists(src):
                print("MISSING in package: %s" % rel); bad += 1; continue
            if not check:
                os.makedirs(os.path.dirname(os.path.join(tree, rel)), exist_ok=True)
                shutil.copyfile(src, os.path.join(tree, rel))
            print("%s: %s" % ("would copy" if check else "copied", rel))
    print("BAYEXIT patch %s" % ("FAILED (%d)" % bad if bad else ("checked" if check else ("reverted" if revert else "applied"))))
    return 1 if bad else 0

if __name__ == "__main__":
    sys.exit(main())
