#!/usr/bin/env python3
"""V68 CREWFIX patcher: insert-only / one-line hooks in 7 files + copies files/. Fiction: a video game.
usage: patch_crewfix_v68.py <source_root> [--check]   (idempotent per file; refuses if an anchor is missing or not unique; LF or CRLF)"""
import sys, os, shutil, hashlib
root = sys.argv[1]; check = '--check' in sys.argv
TAG = 'V68 CREWFIX'
KC = 'load("res://fps/v68/crewfix/killcredit.gd")'
TG = 'load("res://fps/v68/crewfix/tankgunner.gd")'
RF = 'load("res://fps/v68/crewfix/riderfire.gd")'
HOOKS = {
 'fps/v64/feel/feel_bus.gd': [
  ('\tif shooter_id != -1000 or not gun.begins_with("player_") or seat_shot or bool(load("res://fps/v59/feela/hitfeed.gd").seat_shot):',
   'replace',
   '\tif not ' + KC + '.player_gun(shooter_id, gun) or seat_shot or bool(load("res://fps/v59/feela/hitfeed.gd").seat_shot):   # V68 CREWFIX (killcredit_v68): + the player\'s tank shells, blasts, rams, craft guns, grenades (off: shooter -1000 and "player_*" as before)')],
 'fps/v59/feela/hitfeed.gd': [
  ('\tif shooter_id != -1000 or not gun.begins_with("player_") or seat_shot:',
   'replace',
   '\tif not ' + KC + '.player_gun(shooter_id, gun) or seat_shot:   # V68 CREWFIX (killcredit_v68; off: shooter -1000 and "player_*" as before)')],
 'fps/merge02/brain.gd': [
  ('func _can_see(e) -> bool:\n',
   'after',
   '\tvar rf_v68: int = RiderFireV68.can_see(self, e)   # V68 CREWFIX (riderfire_v68): a rider sees past his own hull (-1 = not a rider or off: unchanged)\n\tif rf_v68 >= 0:\n\t\treturn rf_v68 == 1\n'),
  ('const Cfg := preload("res://fps/merge02/cfg.gd")\n',
   'after',
   'const RiderFireV68 := preload("res://fps/v68/crewfix/riderfire.gd")   # V68 CREWFIX (riderfire_v68)\n'),
  ('\tcan = LadderV63.fire_ok(self, now, can, tgt)',
   'before',
   '\tif state == "CREW" and RiderFireV68.fire_ok(self):   # V68 CREWFIX (riderfire_v68): a Marine on a rifle seat (tread pad, bench) may fire; state CREW was in no fire list, so only a close threat (closethreat_v63) let him\n\t\tcan = true\n')],
 'fps/merge02/director.gd': [
  ('\t\tex.append(game.player.get_rid())\n\treturn ex\n',
   'replace',
   '\t\tex.append(game.player.get_rid())\n\t' + RF + '.shot_exclusions(shooter, ex)   # V68 CREWFIX (riderfire_v68): a rider\'s round leaves the vehicle he rides (off: nothing added)\n\treturn ex\n')],
 'fps/v65/vehicles/loader.gd': [
  ('\t\tif load("res://fps/v66/bfflight/seats.gd").build_seat(String(p.id), s):',
   'prefix_line',
   '\t\tif load("res://fps/v66/bfflight/seats.gd").build_seat(String(p.id), s) or ' + TG + '.build_seat(String(p.id), s):   # V68 CREWFIX (tankgunner_v68): + the Bull\'s pending gunner seat')],
 'fps/v58/vehicle_v58.gd': [
  ('\t\tif bool(cmd.get("fire", false)) and fire_cd <= 0.0 and _round_ready() and not vg66_held() and not gunlook_j97:\n',
   'replace',
   '\t\tif ' + TG + '.main_ok(self) and bool(cmd.get("fire", false)) and fire_cd <= 0.0 and _round_ready() and not vg66_held() and not gunlook_j97:   # V68 CREWFIX (tankgunner_v68): the gunner seat does not fire the main gun\n'),
  ('\t\tif sec_turret != null and bool(cmd.get("aim", false)) and sec_cd <= 0.0:',
   'prefix_line',
   '\t\tif sec_turret != null and ' + TG + '.sec_wants(self, cmd) and sec_cd <= 0.0:   # V68 CREWFIX (tankgunner_v68): the MG is the gunner seat\'s (off: RMB as before)'),
  ('func _slew_sec(dt: float) -> void:\n',
   'after',
   '\tif ' + TG + '.owns_sec(self):   # V68 CREWFIX (tankgunner_v68): an AI gunner works the MG turret\n\t\treturn\n')],
 'fps/v58/crew_v58.gd': [
  ('func _gun(c: Dictionary, dt: float) -> void:\n\tc.fire_cd = maxf(0.0, float(c.fire_cd) - dt)\n\tif control_no_gun:\n\t\treturn\n',
   'append',
   '\t' + TG + '.ai_gun(self, c, dt)   # V68 CREWFIX (tankgunner_v68): a Marine in the gunner seat works the MG (off: returns at once)\n')],
}
bad = 0; out = {}
for rel, pairs in HOOKS.items():
    T = os.path.join(root, rel)
    raw = open(T, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw; src = raw.replace('\r\n', '\n')
    if TAG in src:
        print('already patched:', rel); continue
    for a, mode, ins in pairs:
        n = src.count(a)
        if n != 1:
            print('ANCHOR FAIL (%d) in %s: %r' % (n, rel, a[:80])); bad += 1; continue
        if mode == 'before':
            src = src.replace(a, ins + a)
        elif mode == 'after' or mode == 'append':
            src = src.replace(a, a + ins)
        elif mode == 'replace':
            src = src.replace(a, ins)
        elif mode == 'prefix_line':   # replace the whole line that starts with the anchor
            i = src.index(a); j = src.index('\n', i)
            src = src[:i] + ins + src[j:]
    out[rel] = (T, crlf, src, hashlib.sha256(raw.encode()).hexdigest()[:12])
if bad:
    print('REFUSED: %d anchor(s) failed; nothing written' % bad); sys.exit(2)
if check:
    print('CHECK OK: %d file(s) to patch' % len(out)); sys.exit(0)
for rel, (T, crlf, src, sha0) in out.items():
    open(T, 'w', encoding='utf-8', newline='').write(src.replace('\n', '\r\n') if crlf else src)
    print('patched %s (sha before %s, after %s)' % (rel, sha0, hashlib.sha256(src.encode()).hexdigest()[:12]))
here = os.path.dirname(os.path.abspath(__file__))
files = os.path.join(here, '..', 'files')
for dp, dn, fn in os.walk(files):
    for f in fn:
        s = os.path.join(dp, f); rel = os.path.relpath(s, files); d = os.path.join(root, rel)
        os.makedirs(os.path.dirname(d), exist_ok=True); shutil.copy2(s, d); print('copied', rel)
print('PATCHED')
