"""Build /home/user/w/shell/add1/pkg = SHELLOPEN_V68_ADD1 (side pods 22/23 + the lowered ramp plate's shot collider). Fiction: a video game."""
import os, shutil, hashlib
A = '/home/user/w/shell/add1'; S0 = '/home/user/w/shell/pkg'; P = A + '/pkg'
if os.path.exists(P): shutil.rmtree(P)
def sha(p): return hashlib.sha256(open(p, 'rb').read()).hexdigest()
for rel in ('fps/v68/shellopen/shellopen.gd', 'data/v68/shellopen/vulture_e2_open_v68.json', 'tests/v68/shellopen/probe_shellopen_68.gd', 'tests/v68/shellopen/so_plate_68.json'):
    os.makedirs(os.path.dirname(P + '/tree/' + rel), exist_ok=True); shutil.copyfile(A + '/stage/' + rel, P + '/tree/' + rel)
    assert sha(P + '/tree/' + rel) == sha('/home/user/w/shell/lab/tree/' + rel), rel + ' differs from the tested lab copy'
os.makedirs(P + '/bat'); os.makedirs(P + '/cloud/lab'); os.makedirs(P + '/cloud/logs')
for f in ('run_row.ps1', 'preflight_so.ps1', 'hook_shellopen_v68.py'): shutil.copyfile(S0 + '/bat/' + f, P + '/bat/' + f)
OLDH = 'rem SHELLOPEN_V68 (Claude2, 9 Dec 2026: the Trebuchet E2\'s shell cut to the drawn ramp opening while the ramp is down; switch shellopen_v68, 1 hook line).'
NEWH = 'rem SHELLOPEN_V68 ADD1 (Claude2, 9 Dec 2026: the side pods 22/23 cut to the drawn pods and the lowered ramp plate\'s shot collider, behind shellopen_v68; SHELLOPEN_V68 applied first).'
def bat(src, row, note, extra_env=''):
    t = open(S0 + '/bat/' + src, 'rb').read().decode('ascii').replace('\r\n', '\n')
    assert OLDH in t; t = t.replace(OLDH, NEWH)
    lines = t.split('\n'); i = [k for k, l in enumerate(lines) if l.startswith('rem ') and k > 1 and 'GATE' in l or (l.startswith('rem ') and k > 3)][0]
    lines[i] = 'rem ' + note
    t = '\n'.join(lines).replace('-Row ' + src[:-4], '-Row ' + row)
    if extra_env: t = t.replace('REACH_SHELLOPEN_V68=on"', 'REACH_SHELLOPEN_V68=on;' + extra_env + '"')
    assert ('-Row ' + row) in t
    open(P + '/bat/' + row + '.bat', 'wb').write(t.replace('\n', '\r\n').encode('ascii'))
bat('so51_bare_on.bat', 'so61_bare_on', 'GATE: as so51 with ADD1. Expect PASS: BUILT 109 pieces for 9 parts off, MOUTH rifle/plasma 874/874 (other 0), PODS 8/8, PLATE DOWN through 0 of 324 (plate shapes 293, zone as part 4 on 293), PLATE UP through 0 of 144, NEW HOLES 0, RAMP UP = SHUT 135 of 135 (cloud: same).')
bat('so52_bare_red_off.bat', 'so62_bare_red_off', 'RED: switch off. Expect FAIL: PODS 0/8, PLATE DOWN through 288 of 324, MOUTH 781/874 (cloud: same).')
bat('so53_bare_on_yaw45.bat', 'so63_bare_on_yaw45', 'GATE: yaw 45, moved to (12, -7). Expect PASS as so61 (cloud: same).')
bat('so51_bare_on.bat', 'so64_bare_red_nopods', 'RED (lab control): REACH_SHELLOPEN_CONTROL=nopods (parts 22/23 not cut). Expect FAIL: PODS 0/8, MOUTH 870/874 (opening 4) (cloud: same).', 'REACH_SHELLOPEN_CONTROL=nopods')
bat('so51_bare_on.bat', 'so65_bare_red_noplate', 'RED (lab control): REACH_SHELLOPEN_CONTROL=noplate (no plate shapes). Expect FAIL: PLATE DOWN through 292 of 324 (cloud: same).', 'REACH_SHELLOPEN_CONTROL=noplate')
bat('so55_desert_on.bat', 'so66_desert_on', 'GATE (real game): as so55 with ADD1: the game\'s hook opens the shell when the parked E2\'s ramp goes down; expect PASS with PODS 8/8 and PLATE DOWN through 0 (lines the terrain blocks count as neither). Not run in the cloud (no ramp clip there).')
bat('so56_desert_red_off.bat', 'so67_desert_red_off', 'RED (real game): switch off. Expect FAIL (PODS 0/8, PLATE DOWN through > 0).')
bat('34s_e2e_desert_on_shellopen.bat', '34t_e2e_desert_on_shellopen_add1', 'E2 WALK with ADD1 (34s again): expect the same E2EDGE68 verdict as 34s/34e (cloud bare A/B: PASS both; ramp up identical line for line; ramp down one cockpit JAMB34C walk 1 -> 2 of 8 dead, no lock).')
t = open(S0 + '/bat/so00_preflight.bat', 'rb').read().decode('ascii').replace('\r\n', '\n').replace(OLDH, NEWH)
t = t.replace('rem read only: the package\'s tree files vs TREE (expect 6 MISSING/DIFF before APPLY, 6 SAME after)', 'rem read only: ADD1\'s 4 tree files vs TREE (expect 3 DIFF + 1 MISSING before APPLY_SO_ADD1.md, 4 SAME after)')
t = t.replace('and the hook line (absent before so01)', 'and the hook line (present: SHELLOPEN_V68\'s so01 added it; ADD1 changes no hook)')
assert 'ADD1\'s 4 tree files' in t and 'ADD1 changes no hook' in t
open(P + '/bat/so00a_preflight_add1.bat', 'wb').write(t.replace('\n', '\r\n').encode('ascii'))
run = NEWH.replace('rem ', 'rem ', 1) + '\n'
r = '@echo off\n' + NEWH + ' Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.\n'
r += 'if not defined TREE set "TREE=C:\\EDIT\\ME\\V68 fold tree"\nif not defined GODOT set "GODOT=C:\\EDIT\\ME\\Godot_v4.7.2-stable_win64_console.exe"\n'
r += 'rem the preflight (4 SAME, hook present), the bare rows so61-so65, the desert rows so66 / so67, the E2 walk 34t. DRYRUN=1 prints only.\n'
for b in ('so00a_preflight_add1', 'so61_bare_on', 'so62_bare_red_off', 'so63_bare_on_yaw45', 'so64_bare_red_nopods', 'so65_bare_red_noplate', 'so66_desert_on', 'so67_desert_red_off', '34t_e2e_desert_on_shellopen_add1'):
    r += 'call "%~dp0' + b + '.bat"\n'
r += 'type "%~dp0..\\logs\\batch_summary.txt"\n'
open(P + '/bat/so99a_run_add1.bat', 'wb').write(r.replace('\n', '\r\n').encode('ascii'))
for f in ('make_add1.py', 'plate.py', 'gen_plate.py', 'patch_probe_so1.py', 'runs.sh', 'mkso1.py'): shutil.copyfile(A + '/' + f, P + '/cloud/lab/' + f)
for f in ('air.py', 'trycut.py', 'halfcut.py', 'corner.py', 'corner2.py', 'final_cuts.py', 'remair.py'): shutil.copyfile('/home/user/w/shell/pods/' + f, P + '/cloud/lab/pods_' + f)
for f in sorted(os.listdir(A + '/runs')): shutil.copyfile(A + '/runs/' + f, P + '/cloud/logs/' + f)
for f in os.listdir(A + '/docs'): shutil.copyfile(A + '/docs/' + f, P + '/' + f)
print('pkg ok', {r: sha(P + '/tree/' + r)[:8] for r in ('fps/v68/shellopen/shellopen.gd', 'data/v68/shellopen/vulture_e2_open_v68.json', 'tests/v68/shellopen/probe_shellopen_68.gd', 'tests/v68/shellopen/so_plate_68.json')})
