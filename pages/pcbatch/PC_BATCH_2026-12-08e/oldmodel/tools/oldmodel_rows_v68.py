## OLDMODEL V68 rows (Claude2 L0, 8 Dec 2026; Claude1 PC chain 1, 17:57Z). Fiction: a video game.
## Adds the PUTBACK rows for six V68 switches (plus hdgfix_v68 where data/v68/hdgfix.json exists) to <tree>/tests/operational/test_old_model.gd, each line tagged "# OLDMODEL_V68 ADD".
##   python -I oldmodel_rows_v68.py <tree> --check    what is there, what would be added, whether every reader and method exists (writes nothing)
##   python -I oldmodel_rows_v68.py <tree> --apply    copies the file to ..\putback\<UTC>\ first, then inserts the missing rows before PUTBACK's closing "]"
##   python -I oldmodel_rows_v68.py <tree> --remove   deletes the tagged lines again (byte-identical to the file before --apply)
## A row whose keys all have a row already is left out (PRESENT). A row with only some of its keys present, a missing reader or method, or a
## PUTBACK block that is not found exactly once = REFUSED (exit 1, nothing written). Line ends are kept. fortturret_v68 is the turret thread's.
import datetime, os, re, shutil, sys

TAG = "# OLDMODEL_V68 ADD"
REL = os.path.join("tests", "operational", "test_old_model.gd")
ROWS = [
    (["trbeye_v68"], "res://fps/v66/ffx02/loader.gd", "force_v66", "reset",
     "TRBEYE V68 (data/v66/ffx02/ffx02.json; Claude1 8 Dec 11:01Z, Costa 11:32Z): off = the E2 eye at 6.20 m (dy 0.30)"),
    (["edgecaps_v68"], "res://fps/v68/putback/putback_v68.gd", "force_v67_edgecaps", "reset_edgecaps",
     "EDGECAPS V68 (data/v68/edgecaps/edgecaps.json): off = no caps added (#95, Anvil, E2, Elephant)"),
    (["unstickdepth_v68"], "res://fps/v68/putback/putback_v68.gd", "force_v67_unstickdepth", "reset_unstickdepth",
     "UNSTICKDEPTH V68 (data/v61/veh.json): off = V61's unstick (no 5 mm touch skip)"),
    (["jetstall_nodouble_v68"], "res://fps/v66/bfflight/jetstall.gd", "force_v66", "reset",
     "V68 JETSTALL NODOUBLE (data/v66/bfflight.json; Claude2 7 Dec, OFF): off = the old re-read (the stall sink folded into airspeed)"),
    (["banshee_nohandover_v68", "jets_nohandover_v68"], "res://fps/v68/nohandover/nohandover.gd", "force_v66", "reset",
     "V68 NOHANDOVER (data/v68/nohandover.json; Claude2 7 Dec, OFF): off = the takeoff hands the jet to FLIGHT by itself"),
    (["hdgfix_v68"], "res://fps/v68/putback/putback_v68.gd", "force_v67_hdgfix", "reset_hdgfix",
     "V68 HDGFIX (data/v68/hdgfix.json; Claude1 7 Dec 23:23Z): off = the V67 HUD heading (anticlockwise)"),
]
OPTIONAL = {"hdgfix_v68": "data/v68/hdgfix.json"}   # added only where this data file exists (HDGFIX_V68 folded); else SKIP
EXTRA = {"res://fps/v66/bfflight/jetstall.gd": ("res://fps/v66/bfflight/loader.gd", "force")}   # jetstall's force_v66 calls L.force()


def res_path(tree, res):
    return os.path.join(tree, *res[len("res://"):].split("/"))


def has_func(tree, res, name):
    p = res_path(tree, res)
    if not os.path.isfile(p):
        return False
    return re.search(r"^static func " + re.escape(name) + r"\(", open(p, encoding="utf-8", errors="replace").read(), re.M) is not None


def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__ or "usage: oldmodel_rows_v68.py <tree> --check|--apply|--remove"); return 2
    tree, mode = sys.argv[1], sys.argv[2]
    path = os.path.join(tree, REL)
    if not os.path.isfile(os.path.join(tree, "project.godot")) or not os.path.isfile(path):
        print("OLDMODEL_V68: REFUSED: no project.godot or no %s in %s" % (REL, tree)); return 2
    raw = open(path, "rb").read()
    nl = b"\r\n" if b"\r\n" in raw else b"\n"
    lines = raw.split(nl)
    if mode == "--remove":
        keep = [l for l in lines if TAG.encode() not in l]
        n = len(lines) - len(keep)
        if n:
            open(path + ".tmp", "wb").write(nl.join(keep)); os.replace(path + ".tmp", path)
        print("OLDMODEL_V68 REMOVE: %d tagged lines removed" % n); return 0
    starts = [i for i, l in enumerate(lines) if l.rstrip(b"\r").strip() == b"const PUTBACK := ["]
    if len(starts) != 1:
        print("OLDMODEL_V68: REFUSED: 'const PUTBACK := [' found %d times" % len(starts)); return 1
    end = next((i for i in range(starts[0] + 1, len(lines)) if lines[i].rstrip(b"\r") == b"]"), None)
    if end is None:
        print("OLDMODEL_V68: REFUSED: PUTBACK's closing ']' not found"); return 1
    block = nl.join(lines[starts[0]:end]).decode("utf-8", "replace")
    have = set()
    for m in re.finditer(r'"keys"\s*:\s*\[([^\]]*)\]', block):
        have.update(re.findall(r'"([a-z0-9_]+)"', m.group(1)))
    add, refused = [], []
    for keys, reader, back, reset, why in ROWS:
        opt = OPTIONAL.get(keys[0])
        if opt and not os.path.isfile(os.path.join(tree, *opt.split("/"))):
            print("SKIP     %s (no %s in this tree: not folded here)" % (", ".join(keys), opt)); continue
        got = [k for k in keys if k in have]
        if len(got) == len(keys):
            print("PRESENT  %s (a row exists)" % ", ".join(keys)); continue
        if got:
            refused.append("%s: only %s has a row" % (keys, got)); print("REFUSED  %s: only %s has a row" % (", ".join(keys), got)); continue
        ok = has_func(tree, reader, back) and has_func(tree, reader, reset)
        extra = EXTRA.get(reader)
        if ok and extra:
            ok = has_func(tree, extra[0], extra[1])
        if not ok:
            refused.append("%s: reader %s needs %s/%s%s" % (keys, reader, back, reset, (" and %s %s()" % extra) if extra else ""))
            print("MISSING  %s: reader %s or its %s/%s%s not in the tree" % (", ".join(keys), reader, back, reset, (" (and %s %s())" % extra) if extra else ""))
            continue
        print("ADD      %s -> %s %s/%s" % (", ".join(keys), reader, back, reset))
        add.append('\t{"keys": [%s], "reader": "%s", "back": "%s", "reset": "%s"},   %s: %s' % (", ".join('"%s"' % k for k in keys), reader, back, reset, TAG, why))
    if refused:
        print("OLDMODEL_V68 %s: REFUSED (%d): %s; nothing written" % (mode[2:].upper(), len(refused), "; ".join(refused))); return 1
    if mode == "--check":
        print("OLDMODEL_V68 CHECK: %d to add, %d present, 0 refused" % (len(add), len(ROWS) - len(add))); return 0
    if not add:
        print("OLDMODEL_V68 APPLY: nothing to add (all %d rows present)" % len(ROWS)); return 0
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    pb = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "putback", stamp)
    os.makedirs(os.path.join(pb, "tests", "operational"), exist_ok=True)
    shutil.copy2(path, os.path.join(pb, REL))
    new = lines[:end] + [a.encode("utf-8") for a in add] + lines[end:]
    open(path + ".tmp", "wb").write(nl.join(new)); os.replace(path + ".tmp", path)
    print("OLDMODEL_V68 APPLY: %d rows added (%d present); original saved under putback\\%s" % (len(add), len(ROWS) - len(add), stamp)); return 0


if __name__ == "__main__":
    sys.exit(main())
