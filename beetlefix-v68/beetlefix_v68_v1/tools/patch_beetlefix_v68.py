#!/usr/bin/env python3
"""V68 BEETLEFIX patch: hooks fps/v67/beetleguns/beetleguns.gd (AFTER beetleslow_v68 v1) and fps/v67/survival/beetle_drive.gd to fps/v68/beetlefix.
Usage: python patch_beetlefix_v68.py <source tree root> [--check]
Idempotent (marker 'V68 BEETLEFIX'). Refuses if an anchor is missing. Prints sha256 before/after."""
import hashlib, sys, pathlib

MARK = "V68 BEETLEFIX"
FILES = {
 "fps/v67/beetleguns/beetleguns.gd": ("aba9eaf9930151ad", [
  ("const Slow := preload(\"res://fps/v68/beetleslow/beetleslow.gd\")",
   "const Fix := preload(\"res://fps/v68/beetlefix/beetlefix.gd\")   # V68 BEETLEFIX (beetlefix_v68): no damage through walls, shields first, slower top gun, slow sweeping beam (off: nothing)\n"
   "const Slow := preload(\"res://fps/v68/beetleslow/beetleslow.gd\")"),
  ("\tif Slow.on():   # V68 BEETLESLOW: bolt speed, beam front + sweep, damage scaled (data/v68/beetleslow.json)\n\t\treturn Slow.scaled(key, row)\n\treturn row\n",
   "\tif Slow.on():   # V68 BEETLESLOW: bolt speed, beam front + sweep, damage scaled (data/v68/beetleslow.json)\n\t\trow = Slow.scaled(key, row)\n"
   "\tif Fix.on():   # V68 BEETLEFIX: scaled again on top (data/v68/beetlefix.json)\n\t\treturn Fix.scaled(key, row)\n\treturn row\n"),
  ("\t\t\tg.vitals.damage(d_pl, \"Titan Beetle\")\n",
   "\t\t\tg.vitals.damage(Fix.shield(g, v, d_pl), \"Titan Beetle\")   # V68 BEETLEFIX: the shield takes it first\n"),
  ("\t\t\t\tif dd <= R:\n",
   "\t\t\t\tif dd <= R and Fix.clear(v, at, (so as Node3D).global_position + Vector3(0, 1.1, 0)):   # V68 BEETLEFIX: no splash through a wall\n"),
  ("\t\t\tif dp <= R:\n\t\t\t\tg.vitals.damage(d_pl * (1.0 - dp / R), \"Titan Beetle\")\n",
   "\t\t\tif dp <= R and Fix.clear(v, at, (pl as Node3D).global_position + Vector3(0, 1, 0)):   # V68 BEETLEFIX: no splash through a wall\n"
   "\t\t\t\tg.vitals.damage(Fix.shield(g, v, d_pl * (1.0 - dp / R)), \"Titan Beetle\")   # V68 BEETLEFIX: the shield takes it first\n"),
  ("\tvar rng := float(f.get(\"range\", 600.0))\n\ts.front = minf(",
   "\tdir = Fix.beam_dir(s, dir, (s.barrel as Node3D).global_basis.z.normalized(), dt)   # V68 BEETLEFIX: the beam's line sweeps at beam_sweep_rps (off: as bent above)\n"
   "\tvar rng := float(f.get(\"range\", 600.0))\n\ts.front = minf("),
 ]),
 "fps/v67/survival/beetle_drive.gd": (None, [
  ("\treturn {\"move\": Vector2(mx, my), \"fire\": dist <= float(cfg.get(\"fire_r_m\", 450.0))}\n",
   "\treturn {\"move\": Vector2(mx, my), \"fire\": dist <= float(cfg.get(\"fire_r_m\", 450.0)) and load(\"res://fps/v68/beetlefix/beetlefix.gd\").sees(v, aim, _on_player)}   # V68 BEETLEFIX: no firing at the player through a wall (off: true)\n"),
 ]),
}

def main():
    root = pathlib.Path(sys.argv[1]); check = "--check" in sys.argv; rc = 0
    out = {}
    for rel, (pre, edits) in FILES.items():
        p = root / rel
        src = p.read_bytes().decode("utf-8")
        sha0 = hashlib.sha256(src.encode()).hexdigest()
        print(f"{rel} before sha256 {sha0[:16]}" + (f" (expected {pre}, beetleslow v1 applied)" if pre else ""))
        if MARK in src:
            print("  already patched: nothing to do"); continue
        crlf = "\r\n" in src
        s = src.replace("\r\n", "\n")
        for old, new in edits:
            if s.count(old) != 1:
                print("  ANCHOR MISSING/AMBIGUOUS:", old.splitlines()[0][:100]); return 2
            s = s.replace(old, new)
        if crlf:
            s = s.replace("\n", "\r\n")
        out[p] = s
        print(f"  {'would write' if check else 'after'} sha256 {hashlib.sha256(s.encode()).hexdigest()[:16]}")
    if not check:
        for p, s in out.items():
            p.write_bytes(s.encode("utf-8"))
    return rc

sys.exit(main())
