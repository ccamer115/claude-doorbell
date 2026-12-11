#!/usr/bin/env python3
"""V68 VEHSMOKE patcher: 9 hooks (vehdmg_v58.gd 4, crash/mgr.gd 4, effects.gd 1) + v7: the 4 crash/mgr.gd calls pass the craft / wreck entry + copies files/. Fiction: a video game.
usage: patch_vehsmoke_v68.py <source_root> [--check]   (idempotent; refuses if an anchor is missing or not unique; keeps CRLF/LF)
Every hook falls through to the old stamp when vehsmoke_v68 is off."""
import sys, os, shutil, hashlib
root = sys.argv[1]; check = '--check' in sys.argv
TAG = 'V68 VEHSMOKE'
VS = 'load("res://fps/v68/vehsmoke/vehsmoke.gd")'
HOOKS = {
 'fps/v58/vehdmg_v58.gd': [
  ('\tvar burning: bool = frac <= float(fx_cfg("fire_below", 0.25)) and (not is_wreck or float(s.wreck_age) < float(fx_cfg("wreck_fire_s", 30.0)))\n',
   '\tvar burning: bool = frac <= ' + VS + '.fire_below(float(fx_cfg("fire_below", 0.25))) and (not is_wreck or float(s.wreck_age) < float(fx_cfg("wreck_fire_s", 30.0)))   # V68 VEHSMOKE (vehsmoke_v68): fire under 20% (off: 0.25)\n'),
  ('\t\t\tgame.fx.stamp("pd_muzzle", eng + jit, 1.3, 0.4, Color(1.0, 0.55 + 0.2 * sin(float(k)), 0.15, 0.9), Vector3(0.0, 3.2, 0.0), 0.5, float(k))\n',
   '\t\t\tif not ' + VS + '.fire(game, int(v.get_instance_id()), eng, half, 2 if is_wreck else 1, float(s.fire_t), (v as RigidBody3D).linear_velocity if v is RigidBody3D else Vector3.ZERO):   # V68 VEHSMOKE (vehsmoke_v68): a small drawn fire (off: the V58 stamp)\n'
   '\t\t\t\tgame.fx.stamp("pd_muzzle", eng + jit, 1.3, 0.4, Color(1.0, 0.55 + 0.2 * sin(float(k)), 0.15, 0.9), Vector3(0.0, 3.2, 0.0), 0.5, float(k))\n'),
  ('\tvar eng: Vector3 = base + Vector3.UP * (half * 0.25) + nose * (half * 0.35)\n',
   '\tvar eng: Vector3 = base + Vector3.UP * (half * 0.25) + nose * (half * 0.35)\n'
   '\teng = ' + VS + '.place(v, half, base, eng, is_wreck)   # V68 VEHSMOKE (vehsmoke_v68): smoke and fire come off the rear deck (off / wreck: eng as it was)\n'),
  ('\t\tgame.fx.stamp("smoke", eng, size, 2.6, Color(dark, dark, dark + 0.02, 0.5), Vector3(nose.x * 0.5, 2.4, nose.z * 0.5), 2.2, float(int(s.smoke_n)))\n',
   '\t\tif not ' + VS + '.ground(game, v, (2 if burning else 3) if is_wreck else (1 if burning else 0), every, half, base):   # V68 VEHSMOKE (vehsmoke_v68): drawn puffs off the rear deck (off: the V58 stamp)\n'
   '\t\t\tgame.fx.stamp("smoke", eng, size, 2.6, Color(dark, dark, dark + 0.02, 0.5), Vector3(nose.x * 0.5, 2.4, nose.z * 0.5), 2.2, float(int(s.smoke_n)))\n'),
 ],
 'fps/v66/crash/mgr.gd': [
  ('\t\t\tgame.fx.stamp("pd_muzzle", at, 1.0 + 0.08 * half, 0.4, Color(1.0, 0.55, 0.15, 0.9), Vector3(0, 2.6, 0), 0.5, float(int(t.n)))\n',
   '\t\t\tif not ' + VS + '.fire(game, k, at, half, 2, float(t.f), (c as RigidBody3D).linear_velocity if c is RigidBody3D else Vector3.ZERO):   # V68 VEHSMOKE (vehsmoke_v68)\n'
   '\t\t\t\tgame.fx.stamp("pd_muzzle", at, 1.0 + 0.08 * half, 0.4, Color(1.0, 0.55, 0.15, 0.9), Vector3(0, 2.6, 0), 0.5, float(int(t.n)))\n'),
  ('\t\t\tgame.fx.stamp("pd_muzzle", at + jit, 1.4, 0.4, Color(1.0, 0.55, 0.15, 0.9), Vector3(0, 3.0, 0), 0.5, float(k))\n',
   '\t\t\tif not ' + VS + '.fire(game, hash(at), at + jit, half, 2, float(e.fire_t)):   # V68 VEHSMOKE (vehsmoke_v68)\n'
   '\t\t\t\tgame.fx.stamp("pd_muzzle", at + jit, 1.4, 0.4, Color(1.0, 0.55, 0.15, 0.9), Vector3(0, 3.0, 0), 0.5, float(k))\n'),
  ('\t\t\tgame.fx.stamp("smoke", at, 0.5 * half, 3.0, Color(0.5, 0.48, 0.46, 0.4), Vector3(0, 2.0, 0), 2.4, float(int(t.n)))\n',
   '\t\t\tif not ' + VS + '.puff(game, k, at, half, 1, float(t.s), (c as RigidBody3D).linear_velocity if c is RigidBody3D else Vector3.ZERO):   # V68 VEHSMOKE (vehsmoke_v68)\n'
   '\t\t\t\tgame.fx.stamp("smoke", at, 0.5 * half, 3.0, Color(0.5, 0.48, 0.46, 0.4), Vector3(0, 2.0, 0), 2.4, float(int(t.n)))\n'),
  ('\t\tgame.fx.stamp("smoke", at + Vector3.UP * 1.0, 0.6 * half, 3.2, Color(0.52, 0.5, 0.48, 0.38), Vector3(0, 2.2, 0), 2.6, float(int(e.n)))\n',
   '\t\tif not ' + VS + '.puff(game, hash(at), at + Vector3.UP * 1.0, half, 2 if burning else 3, float(e.smoke_t)):   # V68 VEHSMOKE (vehsmoke_v68)\n'
   '\t\t\tgame.fx.stamp("smoke", at + Vector3.UP * 1.0, 0.6 * half, 3.2, Color(0.52, 0.5, 0.48, 0.38), Vector3(0, 2.2, 0), 2.6, float(int(e.n)))\n'),
 ],
 'fps/systems/effects.gd': [
  ('\t\tWfxImpact.prewarm(self)   # V64 WFX: the puff and decal shaders compile as the world appears, not at the first big impact\n',
   '\t\tWfxImpact.prewarm(self)   # V64 WFX: the puff and decal shaders compile as the world appears, not at the first big impact\n'
   '\t' + VS + '.prewarm(game)   # V68 VEHSMOKE (vehsmoke_v68): its batch, noise and shader exist before the first damaged vehicle (off: nothing built)\n'),
 ],
}
# v7 (sub-switch vehsmoke_more_v68): the crash manager's four calls also pass the craft (c) or the wreck entry (e), so smoke and fire can sit at the engine sockets.
# Applied on top of the v5.1 hooks (a tree already patched with v5.1 gets only these). With the sub-switch off the extra argument is not read.
TAG2 = 'VEHSMOKE MORE'
Z = '(c as RigidBody3D).linear_velocity if c is RigidBody3D else Vector3.ZERO'
M = '   # V68 VEHSMOKE (vehsmoke_v68)\n'
M2 = '   # V68 VEHSMOKE (vehsmoke_v68) + VEHSMOKE MORE (vehsmoke_more_v68: at the engine sockets; off: not read)\n'
MORE = {
 'fps/v66/crash/mgr.gd': [
  ('.fire(game, k, at, half, 2, float(t.f), ' + Z + '):' + M, '.fire(game, k, at, half, 2, float(t.f), ' + Z + ', c):' + M2),
  ('.fire(game, hash(at), at + jit, half, 2, float(e.fire_t)):' + M, '.fire(game, hash(at), at + jit, half, 2, float(e.fire_t), Vector3.ZERO, e):' + M2),
  ('.puff(game, k, at, half, 1, float(t.s), ' + Z + '):' + M, '.puff(game, k, at, half, 1, float(t.s), ' + Z + ', c):' + M2),
  ('.puff(game, hash(at), at + Vector3.UP * 1.0, half, 2 if burning else 3, float(e.smoke_t)):' + M, '.puff(game, hash(at), at + Vector3.UP * 1.0, half, 2 if burning else 3, float(e.smoke_t), Vector3.ZERO, e):' + M2),
 ],
}
out = {}
for rel, pairs in HOOKS.items():
    T = os.path.join(root, rel)
    raw = open(T, encoding='utf-8', newline='').read()
    crlf = '\r\n' in raw
    src = raw.replace('\r\n', '\n')
    print(rel, 'sha256 before', hashlib.sha256(raw.encode()).hexdigest()[:16], '(CRLF)' if crlf else '(LF)')
    todo = []
    if TAG in src:
        print('  v5.1 hooks already in', rel)
    else:
        todo += pairs
    if rel in MORE:
        if TAG2 in src:
            print('  v7 hooks already in', rel)
        else:
            todo += MORE[rel]
    if not todo:
        continue
    for a, ins in todo:
        n = src.count(a)
        if n != 1:
            print('ANCHOR FAIL (%d) in %s: %r' % (n, rel, a.strip()[:80])); sys.exit(2)
        src = src.replace(a, ins)
    out[T] = (src.replace('\n', '\r\n') if crlf else src)
if check:
    print('CHECK OK: all anchors unique (or already patched)'); sys.exit(0)
for T, s in out.items():
    open(T, 'w', encoding='utf-8', newline='').write(s)
    print('patched', os.path.relpath(T, root), 'sha256 after', hashlib.sha256(s.encode()).hexdigest()[:16])
here = os.path.dirname(os.path.abspath(__file__))
files = os.path.join(here, '..', 'files')
for dp, dn, fn in os.walk(files):
    for f in fn:
        s = os.path.join(dp, f); rel = os.path.relpath(s, files); d = os.path.join(root, rel)
        os.makedirs(os.path.dirname(d), exist_ok=True); shutil.copy2(s, d); print('copied', rel)
print('PATCHED')
