"""V68 BASERESPAWN patcher (fiction: a video game). Usage: python -I patch_baserespawn_v68.py <source> [--check|--revert]
Hooks the two death doors (fps/systems/vitals.gd, fps/v58/foefire_v58.gd) after the Elephant respawn, copies the module, data and gauge.
Anchored, idempotent, keeps CRLF, backs up *.baserespawn_v68.bak."""
import sys, os, shutil, hashlib
HERE = os.path.dirname(os.path.abspath(__file__))
TREE = os.path.join(os.path.dirname(HERE), "tree")
MARK = "# V68 BASERESPAWN"
OLD = ('\tif load("res://fps/v66/elephantdeploy/deploy.gd").respawn_player(game, died_at):   # J-90 ELEPHANTDEPLOY (elephantspawn_v66; off: false, the firebase respawn stands)\r\n'
       '\t\tgame.possession.message = "Respawned at the deployed Elephant"\r\n')
NEW = ('\tvar ele_br68 := false   ' + MARK + ': did the Elephant respawn move him\r\n'
       '\tif load("res://fps/v66/elephantdeploy/deploy.gd").respawn_player(game, died_at):   # J-90 ELEPHANTDEPLOY (elephantspawn_v66; off: false, the firebase respawn stands)\r\n'
       '\t\tgame.possession.message = "Respawned at the deployed Elephant"\r\n'
       '\t\tele_br68 = true\r\n'
       '\tload("res://fps/v68/baserespawn/baserespawn.gd").apply(game, died_at, ele_br68)   ' + MARK + ' (baserespawn_v68; off: nothing): always the base start, never the death spot\r\n')
TARGETS = ["fps/systems/vitals.gd", "fps/v58/foefire_v58.gd"]
COPIES = ["fps/v68/baserespawn/baserespawn.gd", "data/v68/baserespawn.json", "tests/v68baserespawn/probe_baserespawn.gd"]

def main():
    if len(sys.argv) < 2:
        print(__doc__); return 2
    src = sys.argv[1]; check = "--check" in sys.argv; revert = "--revert" in sys.argv
    bad = 0
    for rel in TARGETS:
        p = os.path.join(src, rel)
        b = open(p, "rb").read().decode("utf-8")
        if revert:
            # v1.2: undo by text (NEW -> OLD), never by copying the .bak back: a .bak carried in from an older tree (the hook already
            # present, so apply said ALREADY and wrote no new .bak) would roll back other folded changes in that file. The .bak is removed.
            if NEW in b:
                open(p, "wb").write(b.replace(NEW, OLD).encode("utf-8")); print("REVERTED", rel)
            elif MARK in b:
                print("REVERT MISS", rel, "(hook text edited by hand; left as is)"); bad += 1
            else:
                print("NOT APPLIED", rel)
            if os.path.exists(p + ".baserespawn_v68.bak"):
                os.remove(p + ".baserespawn_v68.bak"); print("REMOVED", rel + ".baserespawn_v68.bak")
            continue
        if MARK in b:
            print("ALREADY", rel + ("  (an old .baserespawn_v68.bak is here from an earlier apply; revert does not use it)" if os.path.exists(p + ".baserespawn_v68.bak") else "")); continue
        n = b.count(OLD)
        print(("OK   " if n == 1 else "MISS ") + rel + " anchor x%d sha %s" % (n, hashlib.sha256(b.encode()).hexdigest()[:16]))
        if n != 1:
            bad += 1; continue
        if not check:
            shutil.copy2(p, p + ".baserespawn_v68.bak")
            open(p, "wb").write(b.replace(OLD, NEW).encode("utf-8"))
    if revert:
        for rel in COPIES:
            q = os.path.join(src, rel)
            if os.path.exists(q): os.remove(q); print("REMOVED", rel)
        return 1 if bad else 0
    if bad:
        print("FAIL: %d anchor(s) missing, nothing written" % bad if check else "FAIL: %d anchor(s) missing" % bad); return 1
    if not check:
        for rel in COPIES:
            d = os.path.join(src, rel); os.makedirs(os.path.dirname(d), exist_ok=True)
            shutil.copy2(os.path.join(TREE, rel), d); print("COPIED", rel)
    print("CHECK PASS" if check else "APPLIED")
    return 0

if __name__ == "__main__":
    sys.exit(main())
