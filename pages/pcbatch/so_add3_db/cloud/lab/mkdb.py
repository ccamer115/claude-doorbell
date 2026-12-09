"""SHELLOPEN ADD3 Drawbridge package builder (Claude2, 9 Dec 2026). Writes the staging dir given as argv[1] (must not exist)."""
import sys, os, shutil, hashlib
A = '/home/user/w/shell/add3'; S = A + '/src'; B2 = '/mnt/project-files/SHELLOPEN_V68_ADD2b'
out = sys.argv[1]; assert not os.path.exists(out), out
def sha(p): return hashlib.sha256(open(p, 'rb').read()).hexdigest()
def put(rel, data, crlf):
    p = os.path.join(out, rel); os.makedirs(os.path.dirname(p), exist_ok=True)
    if isinstance(data, str): data = data.encode('utf-8')
    data = data.replace(b'\r\n', b'\n')
    if crlf: data = data.replace(b'\n', b'\r\n')
    open(p, 'wb').write(data)
    return sha(p)[:8]
TREE = ['data/v68/shottri/pelican77_shot_v68.json', 'data/v68/shottri/shottri_pelican_v68.json', 'data/v68/shottri/vulture_e2_shot_v68.json',
        'fps/v68/shottri/shottri.gd', 'fps/v68/shottri/shottri_node.gd', 'tests/v68/shellopen/probe_shellopen_68.gd',
        'tests/v68/shottri/d77_fakecraft.gd', 'tests/v68/shottri/d77_lines_68.json', 'tests/v68/shottri/fire_desert_68.gd',
        'tests/v68/shottri/perf_shottri_d77.gd', 'tests/v68/shottri/probe_d77_realctl.gd', 'tests/v68/shottri/probe_shottri_d77.gd']
hs = {}
for r in TREE: hs[r] = put('tree/' + r, open(S + '/' + r, 'rb').read(), r.endswith('.gd'))
# bat: tools + runner
put('bat/hook_shottri_add3.py', open(S + '/tools/hook_shottri_add3.py', 'rb').read(), False)
put('bat/hook_shottri_v68.py', open(B2 + '/bat/hook_shottri_v68.py', 'rb').read(), False)
shutil.copyfile(B2 + '/bat/run_row.ps1', out + '/bat/run_row.ps1')
H = ['@echo off',
     'rem SHELLOPEN_V68 ADD3 DRAWBRIDGE (Claude2, 9 Dec 2026: the D77 Pelican\'s SHOT-ONLY drawn hull, following its ramp, gear and wings (switch shottri_pelican_v68), + the E2 tail-deck split (ZONETAIL); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b with ADD2b\'s 19 hooks in). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.',
     'if not defined TREE set "TREE=C:\\EDIT\\ME\\V68 fold tree"',
     'if not defined GODOT set "GODOT=C:\\EDIT\\ME\\Godot_v4.7.2-stable_win64_console.exe"']
RR = 'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%"'
E = 'REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on'
PRB = 'res://tests/v68/shottri/probe_shottri_d77.gd'; REAL = 'res://tests/v68/shottri/probe_d77_realctl.gd'
PERF = 'res://tests/v68/shottri/perf_shottri_d77.gd'; FIRE = 'res://tests/v68/shottri/fire_desert_68.gd'; SO = 'res://tests/v68/shellopen/probe_shellopen_68.gd'
HK = 'python -I "%~dp0hook_shottri_add3.py" "%TREE%"'
def row(name, script, env, grep, extra='--fixed-fps 60', win=False, menu='', args='', t=900):
    s = RR + ' -Row %s -Script %s %s' % (name, script, '-Windowed' if win else '-Headless')
    if extra: s += ' -Extra "%s"' % extra
    if menu: s += ' -MenuRow ' + menu
    if args: s += ' -UserArgs "%s"' % args
    return s + ' -Env "%s" -Grep "%s" -TimeoutS %d' % (env, grep, t)
bats = {}
bats['db00_preflight_add3db'] = ['rem read only: the 12 tree files vs TREE (expect 8 MISSING + 4 DIFF before APPLY_DB_ADD3.md, 12 SAME after), the files the rows need, the D77 collision file (2524f92a) and model (7fdb73af or 0f3f20c0: the same geometry), ADD2b\'s 19 hooks (expect 19 of 19 present, 0 BAD) and the ADD3 controller hook (before db01: absent, 0 BAD). Any BAD = stop, send logs.',
    'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_db.ps1" -Tree "%TREE%"',
    'python -I "%~dp0hook_shottri_v68.py" "%TREE%" --check', HK + ' --check']
bats['db01_hook_apply_add3db'] = ['rem adds the ONE ADD3 hook line in fps/actors/dropship/controller.gd setup() (after vehsweep\'s clip node attach): shottri.gd attach(self). Nothing written if BAD. Safe to run twice. Keeps line endings. Writes hook_shottri_add3.put_back.json next to the tool (the sha before the hook). Undo: ' + 'hook_shottri_add3.py "%TREE%" --remove', HK + ' --apply', HK + ' --check']
P = 'REACH_SHOTTRI_PELICAN_V68='
bats['db11_bare_on'] = ['rem GATE: bare D77 stand-in (the 40-part hitbox + the drawn model), shot body on. Expect D77SHOT: PASS; BUILT 205 shapes, 97 hulls, 19729 triangles, 44 groups; every pose (REST, FLIGHT, PARKED, M25, M50, M75): AIR STOP 0, THROUGH 0, DEEP 0, EARLY 0, NEW HOLES 0; MOUTH PARKED 1377/1377 clear lines get in (today stops 1377); ZONES >= 98% (cloud 614/620); OWNGUN 8/8; MOVING ok; TICK 0 sets still, about 76 a moving tick.',
    row('db11_bare_on', PRB, P + 'on', '^D77SHOT')]
for n, c, w in [('db12_bare_red_off', P + 'off', 'shot body off. Expect FAIL: BUILT, MOUTH PARKED AIR STOP 1377, every pose THROUGH (today\'s shell).'),
                ('db13_bare_red_noback', P + 'on;REACH_SHOTTRI_CONTROL=noback', 'lab: back faces off. Expect FAIL (cloud 21 rows; EYE PARKED deep 120; M25-M75 NEW HOLES about 100).'),
                ('db14_bare_red_noexclude', P + 'on;REACH_SHOTTRI_CONTROL=noexclude', 'lab: shot queries do not skip the convex shell. Expect FAIL (MOUTH PARKED AIR STOP 1377, OWNGUN 0 of 8, ZONES about 60%).'),
                ('db15_bare_red_nofollow', P + 'on;REACH_SHOTTRI_CONTROL=nofollow', 'lab: the shot body does NOT follow the ramp, gear and wings (built at the rest pose). Expect FAIL at the mid blends (cloud M25 THROUGH 221 DEEP 136 EARLY 81; M50 98 / 46 / 97; M75 82 / 34 / 69), MOUTH PARKED AIR STOP 1377, TICK 0 sets.'),
                ('db16_bare_red_zoneshift', P + 'on;REACH_SHOTTRI_CONTROL=zoneshift', 'lab: zones shifted by one part. Expect FAIL on ZONES only (cloud 244 of 620).')]:
    bats[n] = ['rem RED (' + w + ')', row(n, PRB, c, '^D77SHOT')]
bats['db21_realctl_on'] = ['rem GATE: the REAL dropship controller set up with the D77 row (empty world): its setup() runs the db01 hook line. Expect D77REAL: PASS (want built) 44 parts, shot body built: 205 shapes, 19729 triangles, 97 hulls, 44 groups; hook line true; switch true.',
    row('db21_realctl_on', REAL, P + 'on', '^D77REAL', args='want=built', t=400)]
bats['db22_realctl_switch_off'] = ['rem CHECK: switch off = nothing built. Expect D77REAL: PASS (want none) shot body not built; switch false.',
    row('db22_realctl_switch_off', REAL, P + 'off', '^D77REAL', args='want=none', t=400)]
bats['db23_red_hook_out'] = ['rem PUT-BACK + RED: takes the controller hook out (expect "MATCHES master": controller.gd back to its sha before db01), runs db21 (expect FAIL: hook line false, not built), puts it back.',
    HK + ' --remove', row('db23_red_hook_out', REAL, P + 'on', '^D77REAL', args='want=built', t=400), HK + ' --apply', HK + ' --check']
bats['db24_realctl_on_clips'] = ['rem INFO: as db21 with vehsweep\'s clip node on this craft (vehsweep_clips_v66 + vehsweep_pelican_v66). Expect PASS, clip node present; shape transforms set: reported (cloud 0: nothing moved after set-up).',
    row('db24_realctl_on_clips', REAL, P + 'on;REACH_VEHSWEEP_CLIPS_V66=on;REACH_VEHSWEEP_PELICAN_V66=on', '^D77REAL', args='want=built', t=400)]
DS = 'REACH_DESERTRIM_V67=on;' + E + ';'
bats['db31_desert_on'] = ['rem GATE (real game, windowed): desert, the REAL Drawbridge (the game\'s set-up builds its shot body through the db01 hook; vehsweep\'s clip node held while the probe poses the model; hits on other bodies stepped past). Expect D77SHOT: PASS as db11 (MOVING n/a). VOID (exit 4) = no D77 in this game: send the log. Not run in the cloud (VOID there).',
    row('db31_desert_on', PRB, DS + P + 'on', '^D77SHOT', extra='', win=True, menu='v66_desert_play_medium', args='mode=desert', t=900)]
bats['db32_desert_red_off'] = ['rem RED (real game): shot body off. Expect FAIL (BUILT, MOUTH PARKED AIR STOP).',
    row('db32_desert_red_off', PRB, DS + P + 'off', '^D77SHOT', extra='', win=True, menu='v66_desert_play_medium', args='mode=desert', t=900)]
b = ['rem PERF (Claude1 08:44Z: a MOVING Drawbridge under heavy fire, us a round + shape-transform updates a tick): bare, 3 D77 stand-ins, the first one cycling mode, gear and ramp every 3 s while it turns and slides; ticks 120-719 quiet, 840-1439 300 rounds a tick at the 3 crafts. 6 runs (on, off) x 3, interleaved. Compare the PERFD77 lines (cloud medians in NOTES_DB_ADD3.md 4: on 29.9 us a round, 76 shape sets a moving tick, follow loop about 80 us; off 6.3 us). About 6 min.']
for k in (1, 2, 3):
    for s in ('on', 'off'): b.append(row('db41_perf_%s_%d' % (s, k), PERF, P + s, '^PERFD77', t=400))
bats['db41_perf_moving_d77'] = b
FX = '--disable-vsync'
b = ['rem TURN-ON CHECK, Drawbridge (real game, windowed, vsync off): desert, the REAL parked Drawbridge, 600 frames quiet then 600 frames of 300 rounds a frame at it (same seed). 6 runs (on, off) x 3, interleaved. Compare the FIREDESERT68 lines (frame ms mean / p95, physics ms, us a round). VOID = no D77 in this game. About 10 min.']
for k in (1, 2, 3):
    for s in ('on', 'off'): b.append(row('db51_fire_d77_%s_%d' % (s, k), FIRE, DS + P + s, '^FIREDESERT68', extra=FX, win=True, menu='v66_desert_play_medium', args='craft=pelican', t=600))
bats['db51_firedesert_d77'] = b
b = ['if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"',
     'rem TURN-ON CHECK, E2 (Claude1 08:34Z: shottri_v68 ON in data after the PC rows pass and the desert frame is within noise of ADD1; 08:36Z row approved): the REAL parked Vulture (E2 bound), same scripted fire as db51. 9 runs (ADD2b on = shellopen + shottri, ADD1 = shellopen control add1 + shottri off, today = both off) x 3, interleaved. Compare the FIREDESERT68 lines. Cloud twin (headless, indicative) in NOTES_DB_ADD3.md 5. About 15 min.']
for k in (1, 2, 3):
    for s, c in (('on', 'REACH_SHELLOPEN_V68=on;REACH_SHOTTRI_V68=on'), ('add1', 'REACH_SHELLOPEN_V68=on;REACH_SHELLOPEN_CONTROL=add1;REACH_SHOTTRI_V68=off'), ('off', 'REACH_SHELLOPEN_V68=off;REACH_SHOTTRI_V68=off')):
        b.append(row('db52_fire_e2_%s_%d' % (s, k), FIRE, DS + '%E2BIND%;' + c, '^FIREDESERT68', extra=FX, win=True, menu='v66_desert_play_medium', args='craft=vulture', t=600))
bats['db52_firedesert_e2'] = b
EO = E + ';REACH_SHELLOPEN_V68=on;REACH_SHOTTRI_V68=on'
bats['db61_e2_on'] = ['rem GATE: ADD2b\'s st11 with the ADD3 E2 data (tail-deck split) and probe. Expect SHELLOPEN68: PASS as ADD2b st11 but SHOTTRI 160 shapes, 18946 triangles; + ZONETAIL ok, fixed rounds read hull 4 of 4, deck hits reading engine_l / engine_r 0.',
    row('db61_e2_on', SO, EO, '^SHELLOPEN68', t=600)]
bats['db62_e2_yaw45'] = ['rem GATE: as db61 with the craft turned 45 deg and moved to (12, -7). Expect PASS, ZONETAIL ok 4 of 4.',
    row('db62_e2_yaw45', SO, EO, '^SHELLOPEN68', args='yaw=45 at_x=12 at_z=-7', t=600)]
bats['db63_e2_red_tailold'] = ['rem RED (lab): ADD2b\'s E2 tail shapes. Expect FAIL on ZONETAIL only: fixed rounds read hull 0 of 4, deck hits reading engine_l / engine_r 17.',
    row('db63_e2_red_tailold', SO, EO + ';REACH_SHOTTRI_CONTROL=tailold', '^SHELLOPEN68', t=600)]
order = list(bats)
bats['db99_run_add3db'] = ['rem the whole set in order (copy the tree files in first: APPLY_DB_ADD3.md). About 6 min bare + 6 min perf + 4 desert probe loads + 15 fire runs (about 45 min).'] + ['call "%~dp0' + n + '.bat"' for n in order] + ['type "%~dp0..\\logs\\batch_summary.txt"']
for n, L in bats.items(): put('bat/%s.bat' % n, '\n'.join(H + L) + '\n', True)
# preflight
NEED = ['fps/actors/dropship/controller.gd', 'fps/v66/crash/pelican77.gd', 'data/v66/crash/pelican77.json', 'fps/v66/vehsweep/clips.gd', 'fps/v66/vehsweep/loader.gd',
        'assets/v66/crash/pelican77_fps.tscn', 'assets/v66/crash/pelican77-collision.json', 'assets/official/UNSC/craft/pelican_d77/air01_r4/D77_Pelican_AIR01_R4.glb',
        'fps/v58/vehfix_v58.gd', 'fps/v68/shellopen/shellopen.gd', 'data/v68/shottri/shottri_v68.json', 'data/v68/shellopen/vulture_e2_open_v68.json',
        'tests/v68/shellopen/so_shottri_68.json', 'tests/v68/shellopen/so_truth_68.json', 'tests/v68/shellopen/so_plate_68.json', 'tests/v68/shellopen/so_regions_68.json',
        'tests/v68/edgecaps/e2_bare_game.gd', 'tests/v68/edgecaps/e2_fakecraft.gd', 'assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json',
        'tests/v66common/unpause_v66.gd', 'client/v60/loadscreen/loadscreen.gd', 'data/ui/tests_menu_v59.json', 'fps/scenes/main.tscn']
ps = ['## SHELLOPEN_V68 ADD3 DRAWBRIDGE preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.',
      '## 1) each file in ..\\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_DB_ADD3.md)',
      '## 2) NEED: files the rows use that the tree already has (the D77 row, controller, model, ADD2b\'s files, the E2 bare stand-in): present / MISSING',
      '## 3) COLLISION: the D77 collision file (the hull was cut against 2524f92a; another file = the guard refuses per part, REFUSE in BUILT)',
      '## 4) MODEL: the D77 glb (the drawn hull came from 7fdb73af; Astra\'s 0f3f20c0 has the same 97,239 triangles at the same positions; other = send logs)',
      'param([Parameter(Mandatory=$true)][string]$Tree)',
      "$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\\tree')).Path",
      "$out = Join-Path $PSScriptRoot '..\\logs'; New-Item -ItemType Directory -Force $out | Out-Null",
      '$rows = foreach ($f in Get-ChildItem $pkg -Recurse -File) {',
      '  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel',
      "  $st = if (-not (Test-Path $t)) { 'MISSING' } elseif ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { 'SAME' } else { 'DIFF' }",
      "  '{0,-8} {1}' -f $st, ($rel -replace '\\\\', '/')",
      '}',
      '$need = @(' + ', '.join("'%s'" % n for n in NEED) + ')',
      "$rows += foreach ($n in $need) { '{0,-8} {1}' -f ($(if (Test-Path (Join-Path $Tree $n)) { 'NEED ok' } else { 'NEED MISSING' })), $n }",
      "$col = Join-Path $Tree 'assets/v66/crash/pelican77-collision.json'",
      "if (Test-Path $col) { $h = (Get-FileHash $col -Algorithm SHA256).Hash.ToLower(); $rows += ('COLLISION {0} {1}' -f $h.Substring(0, 8), $(if ($h.StartsWith('2524f92a')) { 'ok (the file the hull was cut against)' } else { 'OTHER (the guard decides per part; REFUSE in db11 BUILT)' })) }",
      "$glb = Join-Path $Tree 'assets/official/UNSC/craft/pelican_d77/air01_r4/D77_Pelican_AIR01_R4.glb'",
      "if (Test-Path $glb) { $h = (Get-FileHash $glb -Algorithm SHA256).Hash.ToLower(); $rows += ('MODEL {0} {1}' -f $h.Substring(0, 8), $(if ($h.StartsWith('7fdb73af') -or $h.StartsWith('0f3f20c0')) { 'ok (the model the hull was drawn from, or the same geometry)' } else { 'OTHER (send logs: the drawn hull may not match this model)' })) }",
      "$rows | Set-Content (Join-Path $out 'preflight_db.txt'); $rows",
      "'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING; needed files missing: {3}' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'NEED MISSING*' }).Count"]
put('bat/preflight_db.ps1', '\n'.join(ps) + '\n', True)
# cloud: builders + logs
CL = {'d77/mkd77.py': 'lab/mkd77.py', 'd77/gen_lines.py': 'lab/gen_lines.py', 'd77/zones_eval.py': 'lab/zones_eval.py', 'd77/mkd77.log': 'logs/mkd77.log',
      'db/glbpose.py': 'lab/glbpose.py', 'db/classify.py': 'lab/classify.py', 'db/qem2.py': 'lab/qem2.py', 'db/ptdist.py': 'lab/ptdist.py', 'db/relief_h.py': 'lab/relief_h.py',
      'e2tail/tailsplit.py': 'lab/tailsplit.py', 'e2tail/today.py': 'lab/today.py', 'e2tail/raycheck.py': 'lab/raycheck.py', 'tools/patch_probe_e2tail.py': 'lab/patch_probe_e2tail.py',
      'install_lab.sh': 'lab/install_lab.sh', 'runs_d77.sh': 'lab/runs_d77.sh', 'runs_fire.sh': 'lab/runs_fire.sh', 'mkdb.py': 'lab/mkdb.py', 'src/tools/hook_shottri_add3.py': 'lab/hook_shottri_add3.py'}
for k, v in CL.items(): put('cloud/' + v, open(A + '/' + k, 'rb').read(), False)
for f in sorted(os.listdir(A + '/runs')):
    if f.endswith('.log') and f[:3] not in ('d01', 'd02', 'e01', 'e02'): put('cloud/logs/' + f, open(A + '/runs/' + f, 'rb').read(), False)
for f in ('t06.log', 't15.log', 'perf_t06_on2.log', 'perf_t15_on.log'): put('cloud/logs/lite_' + f, open(A + '/lite/' + f, 'rb').read(), False)
for f in sorted(os.listdir(A + '/docs_db')): put(f, open(A + '/docs_db/' + f, 'rb').read(), False)
for r in TREE: print(hs[r], r)
