"""TILTSAFE v68 patcher (fiction: a video game). python -I patch_tiltsafe_v68.py <source_dir> [--check|--revert]
Copies files/ into the tree and adds 8 anchored hooks (engines.gd upset disable + hover soft landing, deadstick.gd tilt column, mgr.gd hurt, flip.gd craft flip + right). --revert restores every file byte for byte."""
import sys, os, shutil
HERE = os.path.dirname(os.path.abspath(__file__)); PKG = os.path.join(HERE, "..", "files")
TAG = "# V68 TILTSAFE"
EDITS = [
 ("fps/v66/enginedmg/engines.gd",
  "\tif absf(want_r) > lim or absf(want_p) > lim:\n\t\t_go_down(game, c, s, \"rolled over\"",
  "\tif (absf(want_r) > lim or absf(want_p) > lim) and load(\"res://fps/v68/tiltsafe/tiltsafe.gd\").upset_disables(c, \"pitch %.0f roll %.0f\" % [rad_to_deg(want_p), rad_to_deg(want_r)]):   # V68 TILTSAFE (tiltsafe_v68): ON = tilt alone never disables (Costa 10 Dec: speed, not tilt)\n\t\t_go_down(game, c, s, \"rolled over\""),
 ("fps/v66/crash/deadstick.gd",
  "\t\tvar frac := clampf((x - float(col[2])) / maxf(0.0001, float(col[3]) - float(col[2])), 0.0, 1.0)\n\t\tif lv > level",
  "\t\tlv = load(\"res://fps/v68/tiltsafe/tiltsafe.gd\").cap(String(col[0]), lv)   # V68 TILTSAFE (tiltsafe_v68): ON = the tilt column makes it hard at most, never fatal\n\t\tvar frac := clampf((x - float(col[2])) / maxf(0.0001, float(col[3]) - float(col[2])), 0.0, 1.0)\n\t\tif lv > level"),
 ("fps/v66/enginedmg/engines.gd",
  "\tif sink <= float(_hv(c, \"soft_land_mps\", 3.0)) and tilt <= float(_hv(c, \"soft_land_deg\", 10.0)):",
  "\tif (sink <= float(_hv(c, \"soft_land_mps\", 3.0)) and tilt <= float(_hv(c, \"soft_land_deg\", 10.0))) or load(\"res://fps/v68/tiltsafe/tiltsafe.gd\").soft_any_tilt(sink, float(_hv(c, \"soft_land_mps\", 3.0))):   # V68 TILTSAFE v1.2: ON = slow is a landing whatever the tilt"),
 ("fps/v66/crash/mgr.gd",
  "\tvar open_x: float = float(_cfg(\"touchdown\", \"open_seat_hurt_x\", 1.2))",
  "\thurt = load(\"res://fps/v68/tiltsafe/tiltsafe.gd\").hurt(j, hurt)   # V68 TILTSAFE v1.2: ON = an impact under no_hurt_mps hurts nobody\n\tvar open_x: float = float(_cfg(\"touchdown\", \"open_seat_hurt_x\", 1.2))"),
 ("fps/v59/feelb1/flip.gd",
  "\treturn family_of(host) == \"ground\"\n",
  "\treturn family_of(host) == \"ground\" or load(\"res://fps/v68/tiltsafe/tiltsafe.gd\").craft_flip(host)   # V68 TILTSAFE v1.2: ON = a craft at rest on its side or roof flips like a ground vehicle\n"),
 ("fps/v59/feelb1/flip.gd",
  "\thost.reset_pending = true          # the rover",
  "\tif load(\"res://fps/v68/tiltsafe/tiltsafe.gd\").right_craft(host, pose):   # V68 TILTSAFE v1.2: a craft is set straight here (it has no pending_pose)\n\t\t_rest.erase(k)\n\t\tstats.righted = int(stats.righted) + 1\n\t\treturn true\n\thost.reset_pending = true          # the rover"),
 ("fps/v59/feelb1/flip.gd",
  "\treturn [{\"id\": \"flip\", \"prio\": 15, \"kind\": \"tap\"",
  "\tif load(\"res://fps/v68/tiltsafe/tiltsafe.gd\").is_craft(h):   # V68 TILTSAFE v1.3: a craft is a HOLD on E (Costa: halo hold E to flip)\n\t\treturn load(\"res://fps/v68/tiltsafe/tiltsafe.gd\").hold_entry(h, String(L.value(\"flip_prompt\", \"E · Flip \")))\n\treturn [{\"id\": \"flip\", \"prio\": 15, \"kind\": \"tap\""),
 ("fps/v59/feelb1/flip.gd",
  "\t_register(game)\n\tvar seen",
  "\t_register(game)\n\tload(\"res://fps/v68/tiltsafe/tiltsafe.gd\").hold_tick(game, dt)   # V68 TILTSAFE v1.3: the hold-E flip for craft\n\tvar seen"),
]
def main():
    src = sys.argv[1]; mode = sys.argv[2] if len(sys.argv) > 2 else ""
    for rel, old, new in EDITS:
        p = os.path.join(src, rel); t = open(p, encoding="utf-8", newline="").read()
        if "\r\n" in t:   # CRLF files (flip.gd) keep their line ends
            old, new = old.replace("\n", "\r\n"), new.replace("\n", "\r\n")
        if mode == "--revert":
            if new in t:
                assert t.count(new) == 1, rel; open(p, "w", encoding="utf-8", newline="").write(t.replace(new, old)); print("reverted", rel)
            continue
        if new in t: print("already applied", rel); continue
        n = t.count(old)
        if n != 1: print("TILTSAFE PATCH: anchor count %d in %s" % (n, rel)); sys.exit(1)
        if mode != "--check": open(p, "w", encoding="utf-8", newline="").write(t.replace(old, new)); print("patched", rel)
    if mode == "--check": print("TILTSAFE PATCH: all %d anchors match once" % len(EDITS)); return
    if mode == "--revert": return
    for root, _, fs in os.walk(PKG):
        for f in fs:
            a = os.path.join(root, f); rel = os.path.relpath(a, PKG); d = os.path.join(src, rel)
            os.makedirs(os.path.dirname(d), exist_ok=True); shutil.copy2(a, d); print("copied", rel)
    print("TILTSAFE PATCH: applied")
main()
