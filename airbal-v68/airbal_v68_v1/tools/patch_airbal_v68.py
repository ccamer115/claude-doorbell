#!/usr/bin/env python3
"""AIRBAL (airbal_v68, 10 Dec 2026). Fiction: a video game.
  python -I tools/patch_airbal_v68.py <source_dir> --check    # anchors only, writes nothing (each must match exactly one whole line)
  python -I tools/patch_airbal_v68.py <source_dir>            # copy files/, add the 8 lines (3 files)
  python -I tools/patch_airbal_v68.py <source_dir> --revert   # take the 8 lines out and delete the copied files (byte-identical to before)
Every added line is a pass-through while airbal_v68 is OFF (the data ships it OFF)."""
import shutil, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent.parent
TAG = "# V68 AIRBAL (airbal_v68)"
AIRDMG = "fps/v66/crash/airdmg.gd"
CTRL = "fps/actors/dropship/controller.gd"
ENG = "fps/v66/enginedmg/engines.gd"
# (file, anchor = one whole existing line, the new line, "after" | "before")
EDITS = [
    (AIRDMG, 'const L := preload("res://fps/v66/crash/loader.gd")',
     'const AirbalV68 := preload("res://fps/v68/airbal/airbal.gd")   ' + TAG + ': hull hp, collision share, engine panels (data/v68/airbal.json; OFF = pass-through)', "after"),
    (AIRDMG, '\t\tvar hp0 := float(row(c).get("hp", 800))',
     '\t\thp0 = AirbalV68.hull_hp(aid(c), hp0)   ' + TAG + ': the MAD hull table (OFF or no row: unchanged); the disabled line is a share of this max', "after"),
    (AIRDMG, '\tvar take: float = raw * float(r.get(cls, 1.0))',
     '\ttake *= AirbalV68.bump_x(aid(c), cls)   ' + TAG + ': a "collision" hit takes collision_x of it (OFF, other classes or no row: x 1.0)', "after"),
    (AIRDMG, '\ttake = load("res://fps/v66/enginedmg/engines.gd").on_hit(game, c, take, zone, at_local, src)   # V66 ENGDMG (enginedmg_v66): an engine or cockpit box takes the hit; returns the hull\'s share',
     '\tzone = AirbalV68.panel_zone(c, zone, at_local)   ' + TAG + ': an engine_*/fan_* panel on a craft with engine pools hits the nearest engine on that side ("eng66:<id>"; OFF: unchanged)', "before"),
    (AIRDMG, '\t\tvar engine := zone.begins_with("engine") or zone.begins_with("fan")',
     '\t\tengine = engine and not AirbalV68.panel_spared(c)   ' + TAG + ': no instant disable from an engine panel on a craft with engine pools (OFF or no pools: the V66 rule)', "after"),
    (CTRL, 'const BFFlightV66 := preload("res://fps/v66/bfflight/flight.gd")   # V66 BFFLIGHT (lane 3, J-20261128-92): Battlefield flight controls and the 29 Nov speeds',
     'const AirbalV68 := preload("res://fps/v68/airbal/airbal.gd")   ' + TAG + ': blowup_above_mps in v58_crash_tick (loaded once, not per tick)', "after"),
    (CTRL, '\tvar above := float(V58.value("craft","blowup_above_mps",120.0))',
     '\tabove = AirbalV68.blowup_above(actor_id, above)   ' + TAG + ': 160 for a craft with a row (blow-up and the damage slope; OFF: 120 as before)', "after"),
    (ENG, '\tcg /= maxf(total, 0.0001)',
     '\tload("res://fps/v68/airbal/airbal.gd").engine_hp(String(c.get("actor_id")), engines)   ' + TAG + ': per-engine hp of the MAD craft (OFF or no row: the row\'s / auto hp)', "before"),
]
FILES = sorted(f for f in (HERE / "files").rglob("*") if f.is_file())


def load(src, rel):
    p = src / rel
    raw = p.read_bytes()
    crlf = b"\r\n" in raw
    return p, crlf, raw.decode("utf-8").replace("\r\n", "\n")


def save(p, crlf, s):
    p.write_bytes((s.replace("\n", "\r\n") if crlf else s).encode("utf-8"))


def main():
    if len(sys.argv) < 2:
        print(__doc__); return 2
    src = Path(sys.argv[1]); mode = sys.argv[2] if len(sys.argv) > 2 else ""
    targets = sorted({e[0] for e in EDITS})
    for t in targets:
        if not (src / t).is_file():
            print("AIRBAL PATCH: FAIL missing", t); return 1
    texts = {t: load(src, t) for t in targets}
    if mode == "--revert":
        bad = []
        for t in targets:
            p, crlf, s = texts[t]
            ls = s.split("\n")
            for f, _a, add, _w in EDITS:
                if f != t: continue
                n = ls.count(add)
                if n == 1: ls.remove(add)
                elif n > 1: bad.append("%s: %r found %d times" % (t, add[:40], n))
            save(p, crlf, "\n".join(ls))
        for f in FILES:
            d = src / f.relative_to(HERE / "files")
            if d.is_file():
                d.unlink(); print("removed", f.relative_to(HERE / "files"))
                q = d.parent
                while q != src and q.is_dir() and not any(q.iterdir()):
                    q.rmdir(); q = q.parent
        if bad: print("AIRBAL PATCH: reverted with warnings:", "; ".join(bad)); return 1
        print("AIRBAL PATCH: reverted"); return 0
    present = [add for f, _a, add, _w in EDITS if add in texts[f][2].split("\n")]
    if len(present) == len(EDITS):
        print("AIRBAL PATCH: already applied"); return 0
    if present:
        print("AIRBAL PATCH: FAIL partly applied (%d of %d lines present); --revert first" % (len(present), len(EDITS))); return 1
    bad = []
    for f, anchor, add, where in EDITS:
        n = texts[f][2].split("\n").count(anchor)
        print("  anchor %-36s %-6s %dx  %s" % (f, where, n, anchor.strip()[:70]))
        if n != 1: bad.append("%s %r matches %d times" % (f, anchor.strip()[:50], n))
    for f in FILES:
        if (src / f.relative_to(HERE / "files")).exists():
            bad.append("%s already exists in the tree" % f.relative_to(HERE / "files"))
    if bad:
        print("AIRBAL PATCH: FAIL", "; ".join(bad)); return 1
    if mode == "--check":
        print("AIRBAL PATCH: all %d anchors match exactly once; %d new files are free" % (len(EDITS), len(FILES))); return 0
    for t in targets:
        p, crlf, s = texts[t]
        ls = s.split("\n")
        for f, anchor, add, where in EDITS:
            if f != t: continue
            i = ls.index(anchor)
            ls.insert(i + 1 if where == "after" else i, add)
        save(p, crlf, "\n".join(ls))
    for f in FILES:
        d = src / f.relative_to(HERE / "files"); d.parent.mkdir(parents=True, exist_ok=True); shutil.copy2(f, d); print("copied", f.relative_to(HERE / "files"))
    print("AIRBAL PATCH: applied (%d lines in %d files)" % (len(EDITS), len(targets))); return 0


sys.exit(main())
