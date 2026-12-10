#!/usr/bin/env python3
"""V68 AMALAIR (amalair_v68) hook installer. Fiction: a video game.

Usage (from the package folder, pointing at a build's source folder):
  python -I tools/patch_amalair_v68.py <source_dir>            # check every anchor, then apply (idempotent)
  python -I tools/patch_amalair_v68.py <source_dir> --check    # check only, write nothing
  python -I tools/patch_amalair_v68.py <source_dir> --revert   # put back the .amalair_v68.bak copies

Copies files/ (the new module, its data file, its gauge) into <source_dir> and adds hooks in 4 files:
  fps/merge02/director.gd (4), fps/merge02/brain.gd (9 edits), fps/merge02/squad.gd (1), fps/v59/squadmind/mind.gd (1), fps/v66/aggro/aggro.gd (1).
v2 (10 Dec): + the advancing-squad hop in brain._open_fight and squad enemy_centre skip craft beliefs (HOLD fix).
Every hook is a no-op while amalair_v68 is OFF (the data default).
Anchors were read from Experiments/x_v68fold2_2026-12-07/source (7 Dec 2026). Each must match exactly once or nothing is written.
"""
import shutil
import sys
from pathlib import Path

MARK = "V68 AMALAIR"
HERE = Path(__file__).resolve().parent.parent

EDITS = {
    "fps/merge02/director.gd": [
        ('const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")',
         'const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")',
         '\nconst AmalAirD := preload("res://fps/v68/amalair/amalair.gd")   # V68 AMALAIR (amalair_v68): the Amalgam shoot at aircraft (off: every call returns its input)',
         "after_line"),
        ("\t\t\treturn game.player.velocity\n",
         None,
         '\t\t\tvar av68 = load("res://fps/v68/amalair/amalair.gd").player_air_vel(game)   # V68 AMALAIR (amalair_v68): the craft\'s velocity while he flies (null off)\n'
         '\t\t\tif av68 != null:\n\t\t\t\treturn av68\n',
         "before"),
        ('\tout.append_array(load("res://fps/v67/net/boot.gd").net_enemies(team))',
         None,
         '\n\tout.append_array(AmalAirD.enemies(self, team))   # V68 AMALAIR (amalair_v68): NPC-flown MAD craft are Amalgam targets ([] off)',
         "after_line"),
        ("func target_by_id(tid: int):\n",
         None,
         "\tif tid >= AmalAirD.AIR_BASE:   # V68 AMALAIR (amalair_v68): an NPC MAD craft's proxy (none are made while off)\n\t\treturn AmalAirD.proxy(tid)\n",
         "after"),
    ],
    "fps/merge02/brain.gd": [
        ("const AggroV66 := preload(\"res://fps/v66/aggro/aggro.gd\")",
         None,
         '\nconst AmalAirV68 := preload("res://fps/v68/amalair/amalair.gd")   # V68 AMALAIR (amalair_v68): sky sight, 3D lead, air range, no chase (off: unchanged)',
         "after_line"),
        ("func _can_see(e) -> bool:\n",
         None,
         "\tvar aa_v68: int = AmalAirV68.can_see(self, e)   # V68 AMALAIR (amalair_v68): a craft: no view cone, out to the air range (-1 = off / not a craft)\n"
         "\tif aa_v68 >= 0:\n\t\treturn aa_v68 == 1\n",
         "after"),
        ("\ts.aim_target = aim\n",
         None,
         "\taim = AmalAirV68.aim(self, aim, bp, vel, age, tgt)   # V68 AMALAIR (amalair_v68): a craft: 3D lead at 0.5x (off / not a craft: unchanged)\n",
         "before"),
        ("\ts.aim_speed_dps = float(ai.aim.track_dps)\n",
         None,
         "\ts.aim_speed_dps = AmalAirV68.track_dps(self, tgt, s.aim_speed_dps)   # V68 AMALAIR (amalair_v68): a smooth swing onto a craft\n",
         "after"),
        ("\tif dist > gun.range_m():\n",
         "\tif dist > AmalAirV68.range_of(self, tgt, gun.range_m()):   # V68 AMALAIR (amalair_v68): the air range for a craft (else gun.range_m())\n",
         None,
         "replace"),
        ("\t\tif bool(b.los):\n\t\t\tscore += float(tcfg.visible_bonus)\n",
         None,
         "\t\tscore += AmalAirV68.pick_bonus(self, eid, b)   # V68 AMALAIR (amalair_v68): a craft inside air range counts as nearer (0 off)\n",
         "after"),
        ('\telif _has_target(now):\n\t\t_move_to(d.nav.nearest_free(target_belief_pos()), "run", "regain", false)\n',
         '\telif _has_target(now) and not AmalAirV68.holds(self):   # V68 AMALAIR (amalair_v68): never run after a craft\n\t\t_move_to(d.nav.nearest_free(target_belief_pos()), "run", "regain", false)\n',
         None,
         "replace"),
        ("\t# out of range: close the distance in legs\n\tif _has_target(now):\n",
         "\t# out of range: close the distance in legs\n\tif _has_target(now) and not AmalAirV68.holds(self):   # V68 AMALAIR (amalair_v68): never run after a craft\n",
         None,
         "replace"),
        # v2: the advancing squad's own hop toward the target (the 27.5 m walk the PC gauge saw on 9 Dec)
        ('\tif _has_target(now) and squad != null and squad.team == "cov" and squad.state == "ADVANCE" and not moving:\n\t\tvar dist0: float = target_belief_pos().distance_to(s.global_position)\n',
         '\tif _has_target(now) and squad != null and squad.team == "cov" and squad.state == "ADVANCE" and not moving and not AmalAirV68.holds(self):   # V68 AMALAIR v2 (amalair_v68): no hop toward a craft\n\t\tvar dist0: float = target_belief_pos().distance_to(s.global_position)\n',
         None,
         "replace"),
    ],
    "fps/v59/squadmind/mind.gd": [
        # v2: the V59 squad mind's knowledge (q.known) places the squad (fight, hold shift, press); a craft in it walked the squad after it.
        # Each soldier sees a craft himself (sky sight, no cone), so leaving craft out of the squad's shared knowledge loses no shots.
        ("\t\t\tvar e = d.target_by_id(eid)\n\t\t\tif e == null or not d.is_target_alive(e):\n\t\t\t\tcontinue\n\t\t\tvar vis: bool = bool(bb.los) and now - float(bb.t_seen) < 1.0\n",
         "\t\t\tvar e = d.target_by_id(eid)\n\t\t\tif e == null or not d.is_target_alive(e):\n\t\t\t\tcontinue\n\t\t\tif load(\"res://fps/v68/amalair/amalair.gd\").skip_centre(d, eid):\n\t\t\t\tcontinue   # V68 AMALAIR v2 (amalair_v68): a craft is shot at by who sees it, never a place for the squad (false off)\n\t\t\tvar vis: bool = bool(bb.los) and now - float(bb.t_seen) < 1.0\n",
         None,
         "replace"),
    ],
    "fps/merge02/squad.gd": [
        # v2: a craft is not where the squad walks to (enemy_centre feeds the leapfrog goal when the squad has none)
        ("\t\t\tvar b: Dictionary = s.brain.beliefs[eid]\n\t\t\tif d.clock - float(b.t_seen) < 5.0:\n\t\t\t\tec += b.pos\n",
         None,
         "\t\t\tif load(\"res://fps/v68/amalair/amalair.gd\").skip_centre(d, eid):\n\t\t\t\tcontinue   # V68 AMALAIR v2 (amalair_v68): a craft overhead is shot at, never walked to (false off)\n",
         "before"),
    ],
    "fps/v66/aggro/aggro.gd": [
        ('\treturn on() and flag("aggro_air_v66")\n',
         '\treturn (on() and flag("aggro_air_v66")) or load("res://fps/v68/amalair/amalair.gd").on()   # V68 AMALAIR (amalair_v68): one path for "the player in a craft is a target"\n',
         None,
         "replace"),
    ],
}


def plan(src: Path):
    out = {}
    errs = []
    for rel, edits in EDITS.items():
        p = src / rel
        if not p.exists():
            errs.append(f"missing {rel}")
            continue
        text = p.read_text(encoding="utf-8")
        if MARK in text:
            errs.append(f"{rel}: already has {MARK} hooks (applied before?)")
            continue
        for anchor, repl, ins, how in edits:
            n = text.count(anchor)
            if n != 1:
                errs.append(f"{rel}: anchor found {n} times (want 1): {anchor[:70]!r}")
                continue
            if how == "replace":
                text = text.replace(anchor, repl)
            elif how == "before":
                text = text.replace(anchor, ins + anchor)
            elif how == "after":
                text = text.replace(anchor, anchor + ins)
            elif how == "after_line":
                i = text.index(anchor)
                j = text.index("\n", i)
                text = text[:j] + ins + text[j:]
        out[rel] = text
    return out, errs


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    src = Path(sys.argv[1]).resolve()
    mode = sys.argv[2] if len(sys.argv) > 2 else ""
    if mode == "--revert":
        for rel in EDITS:
            b = src / (rel + ".amalair_v68.bak")
            if b.exists():
                shutil.copy2(b, src / rel)
                print("reverted", rel)
        for f in (HERE / "files").rglob("*"):
            if f.is_file():
                t = src / f.relative_to(HERE / "files")
                if t.exists():
                    t.unlink()
                    print("removed", t.relative_to(src))
        return 0
    out, errs = plan(src)
    for e in errs:
        print("ANCHOR FAIL:", e)
    if errs:
        print("AMALAIR PATCH: nothing written")
        return 1
    print("AMALAIR PATCH: all %d anchors match once" % sum(len(v) for v in EDITS.values()))
    if mode == "--check":
        return 0
    for rel, text in out.items():
        p = src / rel
        shutil.copy2(p, src / (rel + ".amalair_v68.bak"))
        p.write_text(text, encoding="utf-8", newline="")
        print("hooked", rel)
    for f in (HERE / "files").rglob("*"):
        if f.is_file():
            t = src / f.relative_to(HERE / "files")
            t.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, t)
            print("copied", t.relative_to(src))
    return 0


if __name__ == "__main__":
    sys.exit(main())
