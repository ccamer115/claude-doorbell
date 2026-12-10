#!/usr/bin/env python3
"""V68 BLASTWALL patch: hooks every blast's damage loop to fps/v68/blastwall (no splash through walls, the player's shield first).
Usage: python patch_blastwall_v68.py <source tree root> [--check]
Idempotent (marker 'V68 BLASTWALL'). Refuses if any anchor is missing or ambiguous (nothing is written then). Prints sha256 before/after.
Fiction: a video game."""
import hashlib, sys, pathlib

MARK = "V68 BLASTWALL"
BW = 'preload("res://fps/v68/blastwall/blastwall.gd")'
C = "   # V68 BLASTWALL (blastwall_v68): "
FILES = {
 # Dragonfly bomb, host
 "fps/v67/survival/surv.gd": [
  ('\t\t\tif dd <= R:\n\t\t\t\ts.take_damage(D * (1.0 - dd / R), "torso", at, int(src.get("id", -3100)), "dragonfly_bomb")\n',
   f'\t\t\tvar bwf: float = {BW}.frac(game, at, s.chest_pos()) if dd <= R else 0.0{C}no splash through a wall (off: 1.0)\n'
   '\t\t\tif dd <= R and bwf > 0.0:\n\t\t\t\ts.take_damage(D * (1.0 - dd / R) * bwf, "torso", at, int(src.get("id", -3100)), "dragonfly_bomb")\n'),
  ('\t\tif dp <= R:\n\t\t\tgame.vitals.damage(D * (1.0 - dp / R), "Dragonfly bomb")\n',
   f'\t\tif dp <= R:\n\t\t\t{BW}.player(game, D * (1.0 - dp / R) * {BW}.frac(game, at, (pl as Node3D).global_position + Vector3(0, 1, 0)), "Dragonfly bomb", at){C}wall check + shield first (off: vitals.damage as before)\n'),
 ],
 # Dragonfly bomb, joiner's own player
 "fps/v68/survnet/survnet.gd": [
  ('\t\t\tvar d := D * (1.0 - dp / R)\n\t\t\tgame.vitals.damage(d, "Dragonfly bomb")\n',
   f'\t\t\tvar d := D * (1.0 - dp / R) * {BW}.frac(game, at, (pl as Node3D).global_position + Vector3(0, 1, 0)){C}no splash through a wall (off: x1.0)\n'
   f'\t\t\t{BW}.player(game, d, "Dragonfly bomb", at){C}shield first (off: vitals.damage)\n'),
 ],
 # AI crew shell / plasma mortar
 "fps/v58/crew_v58.gd": [
  ('\t\tif dd < r:\n\t\t\ts2.take_damage(dmg * (1.0 - dd / r), "torso", at, shooter.id, String(gdef.get("gun", "vehicle")), sid)\n',
   f'\t\tvar bwf: float = {BW}.frac(_game(), at, s2.chest_pos()) if dd < r else 0.0{C}no splash through a wall (off: 1.0)\n'
   '\t\tif dd < r and bwf > 0.0:\n\t\t\ts2.take_damage(dmg * (1.0 - dd / r) * bwf, "torso", at, shooter.id, String(gdef.get("gun", "vehicle")), sid)\n'),
  ('\t\t\tg.vitals.damage(dmg * (1.0 - pd / r), "Plasma mortar" if plasma else "Shell")\n',
   f'\t\t\t{BW}.player(g, dmg * (1.0 - pd / r) * {BW}.frac(g, at, g.player.global_position + Vector3.UP), "Plasma mortar" if plasma else "Shell", at, plasma){C}wall check + shield first\n'),
 ],
 # Amalgam plasma grenade
 "fps/v58/foefire_v58.gd": [
  ('\t\tif not d.los(pos + Vector3.UP * 0.3, s.chest_pos()):\n\t\t\tamount *= 0.25\n',
   f'\t\tamount *= {BW}.old_frac(d, pos, s.chest_pos(), d.los(pos + Vector3.UP * 0.3, s.chest_pos())){C}behind a wall: blocked_frac (off: x0.25 as before)\n'),
  ('\t\t\t\tgame.vitals.damage(base * lerpf(1.0, edge, dp / radius), "Plasma grenade")\n',
   f'\t\t\t\t{BW}.player(game, base * lerpf(1.0, edge, dp / radius) * {BW}.frac(d, pos, pf), "Plasma grenade", pos, true){C}wall check + shield first\n'),
 ],
 # the player's own grenades
 "fps/v58/arms_v58.gd": [
  ('\t\t\tif not game.soldiers.los(pos + Vector3.UP * 0.3, chest, []):\n\t\t\t\tamount *= 0.25\n',
   f'\t\t\tamount *= {BW}.old_frac(game, pos, chest, game.soldiers.los(pos + Vector3.UP * 0.3, chest, [])){C}behind a wall: blocked_frac (off: x0.25 as before)\n'),
  ('.get("self_damage_frac", 0.35))\n\t\tif game.vitals != null:\n\t\t\tgame.vitals.damage(self_hit, "Own " + String(d["name"]).to_lower() + " grenade")\n',
   f'.get("self_damage_frac", 0.35)) * {BW}.frac(game, pos, _feet() + Vector3(0, 1.1, 0)){C}own grenade: wall check too (off: x1.0)\n'
   f'\t\tif game.vitals != null:\n\t\t\t{BW}.player(game, self_hit, "Own " + String(d["name"]).to_lower() + " grenade", pos){C}shield first\n'),
 ],
 # vehicle / craft explosion (craft crashes come through here too)
 "fps/v58/vehdmg_v58.gd": [
  ('\t\t\tvar fall: float = 1.0 - d / R\n\t\t\tif sd.alive:\n\t\t\t\tsd.take_damage(D * fall, "torso", at, shooter_id, "vehicle_blast")\n',
   f'\t\t\tvar fall: float = (1.0 - d / R) * {BW}.frac(game, at, cp, [v]){C}a wall between: blocked_frac, no throw (off: x1.0)\n'
   '\t\t\tif fall <= 0.0:\n\t\t\t\tcontinue\n'
   '\t\t\tif sd.alive:\n\t\t\t\tsd.take_damage(D * fall, "torso", at, shooter_id, "vehicle_blast")\n'),
  ('\t\tif dp <= R:\n\t\t\tvar fallp: float = 1.0 - dp / R\n',
   f'\t\tvar bwp: float = {BW}.frac(game, at, pc, [v]) if dp <= R else 0.0{C}a wall between: blocked_frac, no throw (off: 1.0)\n'
   '\t\tif dp <= R and bwp > 0.0:\n\t\t\tvar fallp: float = (1.0 - dp / R) * bwp\n'),
  ('\t\t\tgame.vitals.damage(D * fallp, "Vehicle explosion")\n',
   f'\t\t\t{BW}.player(game, D * fallp, "Vehicle explosion", at){C}shield first\n'),
 ],
 # survival base heavy gun
 "fps/v67/survival/baseguns.gd": [
  ('\t\t\tif dd <= R:\n\t\t\t\ts.take_damage(D * (1.0 - 0.6 * dd / R), "torso", at, -1000, "base_heavy_gun")\n',
   f'\t\t\tvar bwf: float = {BW}.frac(game, at, s.chest_pos()) if dd <= R else 0.0{C}no splash through a wall (off: 1.0)\n'
   '\t\t\tif dd <= R and bwf > 0.0:\n\t\t\t\ts.take_damage(D * (1.0 - 0.6 * dd / R) * bwf, "torso", at, -1000, "base_heavy_gun")\n'),
 ],
 # tank shell burst (sphere query): soldiers behind a wall are skipped, the struck one always takes it
 "fps/v58/vehicle_v58.gd": [
  ('\t\telif col.has_meta("m02_soldier") and game != null and game.soldiers != null:\n',
   f'\t\telif col.has_meta("m02_soldier") and game != null and game.soldiers != null and {BW}.col_ok(self, col, at, collider != null and collider.has_meta("m02_soldier") and collider.get_meta("m02_soldier") == col.get_meta("m02_soldier")):{C}no splash through a wall (off: true)\n'),
 ],
 "fps/v58/hog_v58.gd": [
  ('\t\telif col.has_meta("m02_soldier") and game.soldiers != null:\n\t\t\tfor k in (int(weapon.get("soldier_hits", 3)) if near else 1):\n',
   f'\t\telif col.has_meta("m02_soldier") and game.soldiers != null and {BW}.col_ok(self, col, at, col == direct or (direct != null and is_instance_valid(direct) and direct.has_meta("m02_soldier") and direct.get_meta("m02_soldier") == col.get_meta("m02_soldier"))):{C}no splash through a wall (off: true)\n'
   '\t\t\tfor k in (int(weapon.get("soldier_hits", 3)) if near else 1):\n'),
 ],
 "fps/v66/vulghost/vulguns.gd": [
  ('\t\telif c.has_meta("m02_soldier") and game.get("soldiers") != null:\n\t\t\tfor k in (3 if near else 1):\n\t\t\t\tgame.soldiers.player_hit(c, at)\n',
   f'\t\telif c.has_meta("m02_soldier") and game.get("soldiers") != null and {BW}.col_ok(craft, c, at, c == col or (col != null and is_instance_valid(col) and col.has_meta("m02_soldier") and col.get_meta("m02_soldier") == c.get_meta("m02_soldier"))):{C}no splash through a wall (off: true)\n'
   '\t\t\tfor k in (3 if near else 1):\n\t\t\t\tgame.soldiers.player_hit(c, at)\n'),
 ],
}


def main():
    root = pathlib.Path(sys.argv[1]); check = "--check" in sys.argv
    out = {}
    for rel, edits in FILES.items():
        p = root / rel
        src = p.read_bytes().decode("utf-8")
        print(f"{rel} before sha256 {hashlib.sha256(src.encode()).hexdigest()[:16]}")
        if MARK in src:
            print("  already patched: nothing to do"); continue
        crlf = "\r\n" in src
        s = src.replace("\r\n", "\n")
        for old, new in edits:
            n = s.count(old)
            if n != 1:
                print(f"  ANCHOR {'MISSING' if n == 0 else 'AMBIGUOUS'}: {old.splitlines()[0].strip()[:110]}"); return 2
            s = s.replace(old, new)
        if crlf:
            s = s.replace("\n", "\r\n")
        out[p] = s
        print(f"  {'would write' if check else 'after'} sha256 {hashlib.sha256(s.encode()).hexdigest()[:16]}")
    if not check:
        for p, s in out.items():
            p.write_bytes(s.encode("utf-8"))
    print("OK" + (" (check only)" if check else ""))
    return 0


sys.exit(main())
