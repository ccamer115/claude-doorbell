"""Build /home/user/w/blast/add1/pkg = BLASTCOVER_V68_ADD1. Fiction: a video game."""
import os, shutil, hashlib
A = '/home/user/w/blast/add1'; P = A + '/pkg'; B0 = '/mnt/project-files/BLASTCOVER_V68'; S0 = '/mnt/project-files/SHELLOPEN_V68'
assert not os.path.exists(P), 'remove pkg first'
def sha(p): return hashlib.sha256(open(p, 'rb').read()).hexdigest()
def w(rel, text, crlf):
    p = os.path.join(P, rel); os.makedirs(os.path.dirname(p), exist_ok=True)
    t = text.replace('\r\n', '\n')
    if crlf: t = t.replace('\n', '\r\n')
    open(p, 'wb').write(t.encode('utf-8'))
# tree: the 2 changed files, CRLF (the lab copies are LF; same text)
for rel, src in (('fps/v68/blastcover/blastcover.gd', A + '/src/fps/v68/blastcover/blastcover.gd'), ('tests/v68/blastcover/probe_blastcover_68.gd', A + '/tree/tests/v68/blastcover/probe_blastcover_68.gd')):
    t = open(src, encoding='utf-8').read()
    assert t == open(A + '/tree/' + rel, encoding='utf-8').read(), rel + ' differs from the tested lab copy'
    w('tree/' + rel, t, True)
# bat helpers
rr = open(B0 + '/bat/run_row.ps1', encoding='utf-8').read().replace('\r\n', '\n')
old = '## blastcover copy (Claude2 BLASTCOVER_V68, 9 Dec 2026): the ADD6 runner unchanged; logs land in BLASTCOVER_V68\\logs.'
assert old in rr
w('bat/run_row.ps1', rr.replace(old, '## blastcover ADD1 copy (Claude2 BLASTCOVER_V68_ADD1, 9 Dec 2026): the ADD6 runner unchanged; logs land in BLASTCOVER_V68_ADD1\\logs.'), True)
for f in ('hook_blastcover_v68.py',):
    shutil.copyfile(B0 + '/bat/' + f, P + '/bat/' + f)
shutil.copyfile(S0 + '/bat/hook_shellopen_v68.py', P + '/bat/hook_shellopen_v68.py')
w('bat/preflight_bc1.ps1', r'''## BLASTCOVER_V68 ADD1 preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.
## 1) ADD1's 2 tree files vs TREE: SAME / DIFF / MISSING (DIFF before APPLY_BC_ADD1.md step 1, SAME after)
## 2) NEED: files the rows use that earlier packages put in the tree (BLASTCOVER_V68's lab files, SHELLOPEN_V68 + ADD1, the E2 stand-in, ADD7's E2 probe)
## 3) SHA: the shellopen files ADD1 was measured with (SHELLOPEN_V68_ADD1): ok / OTHER
param([Parameter(Mandatory=$true)][string]$Tree)
$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\tree')).Path
$out = Join-Path $PSScriptRoot '..\logs'; New-Item -ItemType Directory -Force $out | Out-Null
$rows = foreach ($f in Get-ChildItem $pkg -Recurse -File) {
  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel
  $st = if (-not (Test-Path $t)) { 'MISSING' } elseif ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { 'SAME' } else { 'DIFF' }
  '{0,-8} {1}' -f $st, ($rel -replace '\\', '/')
}
$need = @('data/v68/blastcover/blastcover_v68.json', 'tests/v68/blastcover/bc_game.gd', 'tests/v68/blastcover/bc_dir.gd',
  'fps/v68/shellopen/shellopen.gd', 'data/v68/shellopen/shellopen_v68.json', 'data/v68/shellopen/vulture_e2_open_v68.json',
  'tests/v68/edgecaps/e2_bare_game.gd', 'tests/v68/edgecaps/e2_fakecraft.gd', 'tests/v68/edgecaps/ptick.gd', 'tests/v68/edgecaps/probe_e2_68.gd',
  'assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json', 'fps/v66/craftw1/loader.gd', 'fps/v66/craftw1/aboard.gd', 'fps/systems/vitals.gd',
  'fps/v67/survival/surv.gd', 'fps/v58/crew_v58.gd', 'fps/v58/foefire_v58.gd', 'fps/v58/vehdmg_v58.gd', 'tests/v66common/unpause_v66.gd')
$rows += foreach ($n in $need) { '{0,-8} {1}' -f ($(if (Test-Path (Join-Path $Tree $n)) { 'NEED ok' } else { 'NEED MISSING' })), $n }
$want = @{ 'fps/v68/shellopen/shellopen.gd' = '42b44d48'; 'data/v68/shellopen/vulture_e2_open_v68.json' = '7b4489aa' }
foreach ($k in $want.Keys) { $p = Join-Path $Tree $k; if (Test-Path $p) { $h = (Get-FileHash $p -Algorithm SHA256).Hash.ToLower().Substring(0, 8)
  $rows += ('SHA {0} {1} {2}' -f $h, $k, $(if ($h -eq $want[$k]) { 'ok (SHELLOPEN_V68_ADD1, as measured)' } else { 'OTHER (apply SHELLOPEN_V68_ADD1 first)' })) } }
$rows | Set-Content (Join-Path $out 'preflight.txt'); $rows
'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING; needed files missing: {3}; shellopen sha other: {4}' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'NEED MISSING*' }).Count, @($rows | ? { $_ -like 'SHA*OTHER*' }).Count
''', True)
HDR = '''@echo off
rem BLASTCOVER_V68 ADD1 (Claude2, 9 Dec 2026: walk-only pieces are never blast cover; the E2's shell counts only in shellopen_v68's drawn form, so these rows need SHELLOPEN_V68 + ADD1 applied and set REACH_SHELLOPEN_V68=on). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.
if not defined TREE set "TREE=C:\\EDIT\\ME\\V68 fold tree"
if not defined GODOT set "GODOT=C:\\EDIT\\ME\\Godot_v4.7.2-stable_win64_console.exe"
'''
RUN = 'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" '
PR = '-Script res://tests/v68/blastcover/probe_blastcover_68.gd '
G = '-Grep "^BLASTCOVER68" '
E2 = 'REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on'
DES = 'REACH_DESERTRIM_V67=on;REACH_SURVIVAL_V67=on;' + E2 + ';%E2BIND%'
BIND = 'if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"\n'
def bare(row, note, env, extra=''):
    return HDR + 'rem ' + note + '\n' + RUN + '-Row ' + row + ' ' + PR + '-Headless ' + extra + '-Env "' + E2 + ';' + env + '" ' + G + '-TimeoutS 600\n'
def desert(row, note, env):
    return HDR + 'rem ' + note + '\n' + BIND + RUN + '-Row ' + row + ' ' + PR + '-Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "' + DES + ';' + env + '" -Grep "^BLASTCOVER" -TimeoutS 900\n'
bats = {
'bc60_preflight_add1': HDR + '''rem read only: ADD1's 2 tree files vs TREE (2 DIFF before APPLY_BC_ADD1.md step 1, 2 SAME after), the files the rows need, the shellopen files' sha (SHELLOPEN_V68_ADD1), the 4 blastcover hook lines (present) and the shellopen hook line (present). ADD1 changes no hook.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_bc1.ps1" -Tree "%TREE%"
python -I "%~dp0hook_blastcover_v68.py" "%TREE%" --check
python -I "%~dp0hook_shellopen_v68.py" "%TREE%" --check
''',
'bc61_bare_on': bare('bc61_bare_on', 'GATE: bare E2 stand-in, shellopen on, blastcover on. Expect PASS: CLOSED HULL blocked 8/8, OPENINGS + NEAR MISS hurt as before 8/8, WALK-ONLY HULL 0; REPLAY34E (report): both BLOCKED by ShellOpenV68_7_0 / ShellOpenV68_7_27 (cloud: same).', 'REACH_SHELLOPEN_V68=on;REACH_BLASTCOVER_V68=on'),
'bc62_bare_red_walkfloor': bare('bc62_bare_red_walkfloor', 'RED: REACH_BLASTCOVER_CONTROL=walkfloor (the pre-ADD1 rule: the walk floor counts). Expect FAIL: CLOSED 0/8, 7/8, WALK-ONLY HULL 320; REPLAY34E both BLOCKED by WalkFloorV66, as PC 34e_bc (cloud: same).', 'REACH_SHELLOPEN_V68=on;REACH_BLASTCOVER_V68=on;REACH_BLASTCOVER_CONTROL=walkfloor'),
'bc63_bare_red_off': bare('bc63_bare_red_off', 'RED: blastcover off. Expect FAIL: CLOSED 0/8, 8/8 (cloud: same).', 'REACH_SHELLOPEN_V68=on;REACH_BLASTCOVER_V68=off'),
'bc64_bare_red_shellhull': bare('bc64_bare_red_shellhull', 'RED: shellopen off and the coarse shell counted (REACH_BLASTCOVER_CONTROL=shellhull). Expect FAIL: openings 5/8 (inline_near, inline_far, doorway_inside blocked) (cloud: same).', 'REACH_SHELLOPEN_V68=off;REACH_BLASTCOVER_V68=on;REACH_BLASTCOVER_CONTROL=shellhull'),
'bc65_bare_shellopen_off': bare('bc65_bare_shellopen_off', 'DEPENDENCY: shellopen off, blastcover on. Expect FAIL: CLOSED 0/8 (no walk-in shell counts without shellopen), REPLAY34E both hurt (cloud: same). This is why blastcover_v68 goes ON only with shellopen_v68 ON.', 'REACH_SHELLOPEN_V68=off;REACH_BLASTCOVER_V68=on'),
'bc66_bare_on_yaw45': bare('bc66_bare_on_yaw45', 'GATE: as bc61 with the stand-in turned 45 deg and moved to (40, 3, -20). Expect PASS 8/8, 8/8, WALK-ONLY 0 (cloud: same).', 'REACH_SHELLOPEN_V68=on;REACH_BLASTCOVER_V68=on', '-UserArgs "yaw=45" '),
'bc67_desert_on': desert('bc67_desert_on', 'GATE (real game): desert, the REAL parked E2 (bound), real vitals, survival, crew and director; shellopen on (the aboard.gd hook cuts the shell when the ramp goes down), blastcover on, one BLASTCOVER line per question. Expect PASS 8/8, 8/8, WALK-ONLY 0; SHELL line "state built, shell cut open true"; REPLAY34E lines name a ShellOpenV68 piece (or hurt), never WalkFloorV66, and print where the craft is now (34d: (120.0, 45.71, -55.0) yaw 270). VOID if no E2 with a walk floor. Not run in the cloud (no desert).', 'REACH_SHELLOPEN_V68=on;REACH_BLASTCOVER_V68=on;REACH_BLASTCOVER_LOG=1'),
'bc68_desert_red_walkfloor': desert('bc68_desert_red_walkfloor', 'RED (real game): as bc67 with REACH_BLASTCOVER_CONTROL=walkfloor. Expect FAIL, WALK-ONLY HULL > 0, REPLAY34E lines name WalkFloorV66. Not run in the cloud.', 'REACH_SHELLOPEN_V68=on;REACH_BLASTCOVER_V68=on;REACH_BLASTCOVER_LOG=1;REACH_BLASTCOVER_CONTROL=walkfloor'),
'34fc_e2f_desert_on_blastcover_shellopen': HDR + '''rem LIVE RE-MEASURE (needs EDGECAPS_V68_FULL_ADD7's probe in the tree): ADD7's 34fb (the E2 walk in the live desert fight, blastcover on, one BLASTCOVER line per question) with REACH_SHELLOPEN_V68=on and ADD1. Expect E2EDGE68 as 34f/34fb; no BLASTCOVER line names WalkFloorV66 (bombs under the deck read a ShellOpenV68 piece, or hits). Up to 40 min. REACH_BLASTCOVER_CONTROL must be unset.
''' + BIND + RUN + '-Row 34fc_e2f_desert_on_blastcover_shellopen -Script res://tests/v68/edgecaps/probe_e2_68.gd -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;REACH_UNSTICK_V61=on;REACH_UNSTICKDEPTH_V68=on;' + E2.replace(';REACH_EDGECAPS_V68=on', '') + ';%E2BIND%;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68=on;REACH_BLASTCOVER_V68=on;REACH_BLASTCOVER_LOG=1" -Grep "^E2EDGE68|^E2HOLD:|^E2HOLD LOCKS|^E2HOLD DEATH|^BLASTCOVER" -TimeoutS 2400\n',
}
r = HDR + 'rem the whole ADD1 set in order (copy the 2 tree files in first: APPLY_BC_ADD1.md). About 5 min bare + 2 desert loads + 34fc (up to 40 min; SKIP_34FC=1 leaves it out). DRYRUN=1 prints only.\n'
for b in ('bc60_preflight_add1', 'bc61_bare_on', 'bc62_bare_red_walkfloor', 'bc63_bare_red_off', 'bc64_bare_red_shellhull', 'bc65_bare_shellopen_off', 'bc66_bare_on_yaw45', 'bc67_desert_on', 'bc68_desert_red_walkfloor'):
    r += 'call "%~dp0' + b + '.bat"\n'
r += 'if not "%SKIP_34FC%"=="1" call "%~dp034fc_e2f_desert_on_blastcover_shellopen.bat"\n'
r += 'type "%~dp0..\\logs\\batch_summary.txt"\n'
bats['bc69_run_add1'] = r
for k, v in bats.items(): w('bat/' + k + '.bat', v, True)
# compare: 34fb's env with 34fc's (only REACH_SHELLOPEN_V68=on added)
fb = open('/mnt/project-files/EDGECAPS_V68_FULL_ADD7/bat/34fb_e2f_desert_on_blastcover.bat', encoding='utf-8').read()
import re
e_fb = re.search(r'-Env "([^"]+)"', fb).group(1).split(';'); e_fc = re.search(r'-Env "([^"]+)"', bats['34fc_e2f_desert_on_blastcover_shellopen']).group(1).split(';')
assert sorted(e_fc) == sorted(e_fb + ['REACH_SHELLOPEN_V68=on']), (e_fb, e_fc)
assert re.search(r'-Grep "([^"]+)"', fb).group(1) == re.search(r'-Grep "([^"]+)"', bats['34fc_e2f_desert_on_blastcover_shellopen']).group(1)
# cloud
for d in ('cloud/logs', 'cloud/lab'): os.makedirs(P + '/' + d, exist_ok=True)
for f in sorted(os.listdir(A + '/logs')):
    if f.startswith('c7'): shutil.copyfile(A + '/logs/' + f, P + '/cloud/logs/' + f)
for f in ('patch_probe_c.py', 'probe_b_lf.gd'): shutil.copyfile(A + '/tools/' + f, P + '/cloud/lab/' + f)
shutil.copyfile(A + '/tree/tests/v68/blastcover/dbg_rays.gd', P + '/cloud/lab/dbg_rays.gd')
shutil.copyfile(A + '/runs.sh', P + '/cloud/lab/runs.sh'); shutil.copyfile(A + '/mkadd1.py', P + '/cloud/lab/mkadd1.py')
for f in os.listdir(A + '/docs'): shutil.copyfile(A + '/docs/' + f, P + '/' + f)
print('pkg ok', {r: sha(P + '/tree/' + r)[:8] for r in ('fps/v68/blastcover/blastcover.gd', 'tests/v68/blastcover/probe_blastcover_68.gd')})
