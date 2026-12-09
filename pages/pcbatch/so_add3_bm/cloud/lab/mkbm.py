"""SHELLOPEN ADD3 Bombard package builder (Claude2, 9 Dec 2026). Writes the staging dir given as argv[1] (must not exist)."""
import sys, os, shutil, hashlib, re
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
TREE = ['fps/v68/shottri/shottri.gd', 'data/v68/shottri/longsword_shot_v68.json', 'data/v68/shottri/shottri_longsword_v68.json',
        'tests/v68/shottri/probe_shottri_w1.gd', 'tests/v68/shottri/w1_longsword_lines_68.json', 'tests/v68/shottri/probe_w1_realctl.gd',
        'tests/v68/shottri/perf_shottri_w1.gd']
hs = {}
for r in TREE: hs[r] = put('tree/' + r, open(S + '/' + r, 'rb').read(), r.endswith('.gd'))
put('bat/hook_shottri_v68.py', open(B2 + '/bat/hook_shottri_v68.py', 'rb').read(), False)
shutil.copyfile(B2 + '/bat/run_row.ps1', out + '/bat/run_row.ps1')
H = ['@echo off',
     'rem SHELLOPEN_V68 ADD3 BOMBARD (Claude2, 9 Dec 2026: the craftw1 Longsword\'s SHOT-ONLY drawn hull, following its ramp and bay doors (switch shottri_longsword_v68); on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b + ADD3 DRAWBRIDGE). Edit the two paths below (or set TREE / GODOT before calling). Fiction: a video game.',
     'if not defined TREE set "TREE=C:\\EDIT\\ME\\V68 fold tree"',
     'if not defined GODOT set "GODOT=C:\\EDIT\\ME\\Godot_v4.7.2-stable_win64_console.exe"']
RR = 'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%"'
E = 'REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on'
PRB = 'res://tests/v68/shottri/probe_shottri_w1.gd'; REAL = 'res://tests/v68/shottri/probe_w1_realctl.gd'
PERF = 'res://tests/v68/shottri/perf_shottri_w1.gd'; FIRE = 'res://tests/v68/shottri/fire_desert_68.gd'
def row(name, script, env, grep, extra='--fixed-fps 60', win=False, menu='', args='', t=900):
    s = RR + ' -Row %s -Script %s %s' % (name, script, '-Windowed' if win else '-Headless')
    if extra: s += ' -Extra "%s"' % extra
    if menu: s += ' -MenuRow ' + menu
    if args: s += ' -UserArgs "%s"' % args
    return s + ' -Env "%s" -Grep "%s" -TimeoutS %d' % (env, grep, t)
bats = {}
bats['bm00_preflight_add3bm'] = ['rem read only: the 7 tree files vs TREE (expect 6 MISSING + 1 DIFF before APPLY_BM_ADD3.md, 7 SAME after), the files the rows need (ADD3 DRAWBRIDGE\'s shottri_node.gd and d77_fakecraft.gd with their shas), the Longsword collision file (3d666ac2) and model (420c11c0), the set-up line (aboard.gd -> shellopen.gd ensure -> shottri ensure), and ADD2b\'s 19 hooks (expect 19 of 19 present, 0 BAD).',
    'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_bm.ps1" -Tree "%TREE%"',
    'python -I "%~dp0hook_shottri_v68.py" "%TREE%" --check']
P = E + ';REACH_SHOTTRI_LONGSWORD_V68='
A1 = 'craft=longsword'
bats['bm11_bare_on'] = ['rem GATE: bare Longsword stand-in (its 19 hitbox parts + the drawn model; set up as aboard.gd does: shellopen.gd ensure), shot body on. Expect W1SHOT: PASS; BUILT 196 shapes, 173 hulls, 16269 triangles, 4 groups; every pose (REST, PARKED, BAYOPEN, OPEN, M25, M50, M75): AIR STOP 0, THROUGH 0, DEEP 0, EARLY 0, NEW HOLES 0; MOUTH PARKED clear 175 (today 175 stopped); EYE PARKED through 0 (today 119); ZONES >= 98%; OWNGUN 8 of 8; MOVING 192 of 192 after one tick; TICK 6 a moving tick.',
    row('bm11_bare_on', PRB, P + 'on', '^W1SHOT', args=A1)]
for n, c, w in [('bm12_bare_red_off', 'off', 'shot body off. Expect FAIL: BUILT, MOUTH PARKED AIR STOP 175, EYE PARKED THROUGH 119 (today\'s shell); cloud 36 rows.'),
                ('bm13_bare_red_noback', 'on;REACH_SHOTTRI_CONTROL=noback', 'lab: back faces off. Expect FAIL (cloud 28 rows: MOUTH PARKED NEW HOLES 20, EYE PARKED DEEP 43).'),
                ('bm14_bare_red_noexclude', 'on;REACH_SHOTTRI_CONTROL=noexclude', 'lab: shot queries do not skip the convex shell. Expect FAIL (cloud 32 rows: MOUTH PARKED AIR STOP 175, OWNGUN, ZONES about 28%).'),
                ('bm15_bare_red_nofollow', 'on;REACH_SHOTTRI_CONTROL=nofollow', 'lab: the shot body does NOT follow the ramp and bay doors (built shut). Expect FAIL at PARKED / OPEN (MOUTH AIR STOP 175) and the mid blends M25 / M50 / M75 (DEEP), TICK 0 sets; cloud 24 rows.'),
                ('bm16_bare_red_zoneshift', 'on;REACH_SHOTTRI_CONTROL=zoneshift', 'lab: zones shifted by one part. Expect FAIL on ZONES only (cloud 1641 of 1738).')]:
    bats[n] = ['rem RED (' + w + ')', row(n, PRB, P + c, '^W1SHOT', args=A1)]
bats['bm21_realctl_on'] = ['rem GATE: the REAL dropship controller set up with the game\'s Longsword row (empty world): its craftw1 aboard set-up runs shellopen.gd ensure -> shottri ensure. Expect W1REAL: PASS (want built) 23 parts, shot body built: 196 shapes, 16269 triangles, 173 hulls, 4 groups; set-up line true; switch true; aboard ramp_open true.',
    row('bm21_realctl_on', REAL, P + 'on', '^W1REAL', args=A1 + ' want=built', t=400)]
bats['bm22_realctl_switch_off'] = ['rem CHECK: switch off = nothing built. Expect W1REAL: PASS (want none) shot body not built; switch false.',
    row('bm22_realctl_switch_off', REAL, P + 'off', '^W1REAL', args=A1 + ' want=none', t=400)]
bats['bm23_realctl_red_off'] = ['rem RED: switch off but the row wants the body. Expect W1REAL: FAIL (want built) not built.',
    row('bm23_realctl_red_off', REAL, P + 'off', '^W1REAL', args=A1 + ' want=built', t=400)]
DS = 'REACH_DESERTRIM_V67=on;'
bats['bm31_desert_on'] = ['rem GATE (real game, windowed): desert, the REAL parked Longsword (the game\'s craftw1 set-up builds its shot body; its aboard node and AnimationPlayers held while the probe poses the model; hits on other bodies stepped past). Expect W1SHOT: PASS as bm11 (MOVING n/a). VOID (exit 4) = no package Longsword in this game: send logs.',
    row('bm31_desert_on', PRB, DS + P + 'on', '^W1SHOT', extra='', win=True, menu='v66_desert_play_medium', args=A1 + ' mode=desert', t=900)]
bats['bm32_desert_red_off'] = ['rem RED (real game): shot body off. Expect FAIL (BUILT, MOUTH PARKED AIR STOP 175, EYE PARKED THROUGH).',
    row('bm32_desert_red_off', PRB, DS + P + 'off', '^W1SHOT', extra='', win=True, menu='v66_desert_play_medium', args=A1 + ' mode=desert', t=900)]
b = ['rem PERF (Claude1 08:44Z: a MOVING craft under heavy fire, us a round + shape-transform updates a tick): bare, 3 Longsword stand-ins 100 m apart, the first one cycling ramp and bay doors every 3 s while it turns and slides; ticks 120-719 quiet, 840-1439 300 rounds a tick at the 3 crafts. 6 runs (on, off) x 3, interleaved. Compare the PERFW1 lines (cloud: on 19.4 us a round, off 5.1; 6 sets a moving tick).']
for k in (1, 2, 3):
    for s in ('on', 'off'): b.append(row('bm41_perf_%s_%d' % (s, k), PERF, P + s, '^PERFW1', args=A1, t=400))
bats['bm41_perf_moving_longsword'] = b
FX = '--disable-vsync'
b = ['rem TURN-ON CHECK, Bombard (real game, windowed, vsync off): desert, the REAL parked Longsword, 600 frames quiet then 600 frames of 300 rounds a frame at its fuselage (same seed). 6 runs (on, off) x 3, interleaved. Compare the FIREDESERT68 lines (frame ms mean / p95, physics ms, us a round). VOID = no Longsword in this game. About 10 min.']
for k in (1, 2, 3):
    for s in ('on', 'off'): b.append(row('bm51_fire_longsword_%s_%d' % (s, k), FIRE, DS + P + s, '^FIREDESERT68', extra=FX, win=True, menu='v66_desert_play_medium', args='craft=longsword', t=600))
bats['bm51_firedesert_longsword'] = b
order = list(bats)
bats['bm99_run_add3bm'] = ['rem the whole set in order (copy the tree files in first: APPLY_BM_ADD3.md). About 4 min bare + 1 min perf + 2 desert probe loads + 6 fire runs (about 25 min).'] + ['call "%~dp0' + n + '.bat"' for n in order] + ['type "%~dp0..\\logs\\batch_summary.txt"']
for n, L in bats.items(): put('bat/%s.bat' % n, '\n'.join(H + L) + '\n', True)
NEED = ['fps/v68/shottri/shottri_node.gd', 'tests/v68/shottri/d77_fakecraft.gd', 'tests/v68/shottri/fire_desert_68.gd', 'fps/v68/shellopen/shellopen.gd',
        'fps/v66/craftw1/aboard.gd', 'fps/v66/craftw1/loader.gd', 'fps/actors/dropship/controller.gd', 'fps/v58/vehfix_v58.gd', 'fps/data/tuning.json',
        'assets/v66/craftw1/longsword_fps.tscn', 'assets/v66/craftw1/longsword-collision.json',
        'assets/official/UNSC/craft/wave1_fable_2026-11-26/longsword/Longsword.glb', 'data/v66/vulghost/vulghost.json',
        'tests/v66common/unpause_v66.gd', 'client/v60/loadscreen/loadscreen.gd', 'data/ui/tests_menu_v59.json', 'fps/scenes/main.tscn']
def hchk(label, rel, want, ok, other):
    return ("$p = Join-Path $Tree '%s'; if (Test-Path $p) { $h = (Get-FileHash $p -Algorithm SHA256).Hash.ToLower(); $rows += ('%s {0} {1}' -f $h.Substring(0, 8), $(if (%s) { '%s' } else { '%s' })) } else { $rows += '%s MISSING' }"
            % (rel, label, ' -or '.join("$h.StartsWith('%s')" % w for w in want), ok, other, label))
ps = ['## SHELLOPEN_V68 ADD3 BOMBARD preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.',
      '## 1) each file in ..\\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_BM_ADD3.md)',
      '## 2) NEED: files the rows use that the tree already has (ADD3 DRAWBRIDGE\'s follow node and stand-in, the craftw1 Longsword package): present / MISSING',
      '## 3) DRAWBRIDGE: ADD3 DRAWBRIDGE\'s shottri_node.gd (b1146d9d) and d77_fakecraft.gd (c00a8e50)',
      '## 4) COLLISION 3d666ac2 / MODEL 420c11c0: the files the hull was cut against and drawn from (another = REFUSE in bm11 BUILT, or send logs)',
      '## 5) SETUP LINE: aboard.gd setup() calls shellopen.gd ensure(c) and shellopen.gd ensure() calls SHOTTRI.ensure(craft)',
      'param([Parameter(Mandatory=$true)][string]$Tree)',
      "$pkg = (Resolve-Path (Join-Path $PSScriptRoot '..\\tree')).Path",
      "$out = Join-Path $PSScriptRoot '..\\logs'; New-Item -ItemType Directory -Force $out | Out-Null",
      '$rows = @(foreach ($f in Get-ChildItem $pkg -Recurse -File) {',
      '  $rel = $f.FullName.Substring($pkg.Length + 1); $t = Join-Path $Tree $rel',
      "  $st = if (-not (Test-Path $t)) { 'MISSING' } elseif ((Get-FileHash $t -Algorithm SHA256).Hash -eq (Get-FileHash $f.FullName -Algorithm SHA256).Hash) { 'SAME' } else { 'DIFF' }",
      "  '{0,-8} {1}' -f $st, ($rel -replace '\\\\', '/')",
      '})',
      '$need = @(' + ', '.join("'%s'" % n for n in NEED) + ')',
      "$rows += foreach ($n in $need) { '{0,-8} {1}' -f ($(if (Test-Path (Join-Path $Tree $n)) { 'NEED ok' } else { 'NEED MISSING' })), $n }",
      hchk('DRAWBRIDGE shottri_node.gd', 'fps/v68/shottri/shottri_node.gd', ['b1146d9d'], 'ok (ADD3 DRAWBRIDGE)', 'OTHER (apply ADD3 DRAWBRIDGE first)'),
      hchk('DRAWBRIDGE d77_fakecraft.gd', 'tests/v68/shottri/d77_fakecraft.gd', ['c00a8e50'], 'ok (ADD3 DRAWBRIDGE)', 'OTHER (apply ADD3 DRAWBRIDGE first)'),
      hchk('COLLISION', 'assets/v66/craftw1/longsword-collision.json', ['3d666ac2'], 'ok (the file the hull was cut against)', 'OTHER (the guard decides per part; REFUSE in bm11 BUILT)'),
      hchk('MODEL', 'assets/official/UNSC/craft/wave1_fable_2026-11-26/longsword/Longsword.glb', ['420c11c0'], 'ok (the model the hull was drawn from)', 'OTHER (send logs: the drawn hull may not match this model)'),
      "$ab = Join-Path $Tree 'fps/v66/craftw1/aboard.gd'; $so = Join-Path $Tree 'fps/v68/shellopen/shellopen.gd'",
      "$l1 = (Test-Path $ab) -and ((Get-Content -Raw $ab).Contains('load(\"res://fps/v68/shellopen/shellopen.gd\").ensure(c)'))",
      "$l2 = (Test-Path $so) -and ((Get-Content -Raw $so).Contains('SHOTTRI.ensure(craft)'))",
      "$rows += ('SETUP LINE {0} (aboard.gd shellopen ensure line {1}, shellopen.gd SHOTTRI.ensure {2})' -f $(if ($l1 -and $l2) { 'ok' } else { 'MISSING (apply ADD2 and ADD2b first)' }), $l1, $l2)",
      "$rows | Set-Content (Join-Path $out 'preflight_bm.txt'); $rows",
      "'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING; needed files missing: {3}' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'NEED MISSING*' }).Count"]
put('bat/preflight_bm.ps1', '\n'.join(ps) + '\n', True)
CL = {'w1/mkw1.py': 'lab/mkw1.py', 'w1/gen_w1_lines.py': 'lab/gen_w1_lines.py', 'w1/ls_s1.5.log': 'logs/mkw1_longsword_s1.5.log', 'w1/ls_s3.0.log': 'logs/mkw1_longsword_s3.0.log',
      'db/glbpose.py': 'lab/glbpose.py', 'db/classify.py': 'lab/classify.py', 'db/qem2.py': 'lab/qem2.py', 'db/ptdist.py': 'lab/ptdist.py',
      'install_lab.sh': 'lab/install_lab.sh', 'runs_ls.sh': 'lab/runs_ls.sh', 'mkbm.py': 'lab/mkbm.py'}
for k, v in CL.items(): put('cloud/' + v, open(A + '/' + k, 'rb').read(), False)
for f in sorted(os.listdir(A + '/runs')):
    if f.endswith('.log') and f.startswith('b') and f[:3] not in ('b01', 'b03'): put('cloud/logs/' + f, open(A + '/runs/' + f, 'rb').read(), False)
for f in sorted(os.listdir(A + '/docs_bm')):
    t = open(A + '/docs_bm/' + f, 'r', encoding='utf-8').read()
    t = re.sub(r'\{\{([^}]+)\}\}', lambda m: hs[m.group(1)], t)
    assert '{{' not in t; put(f, t, False)
for r in TREE: print(hs[r], r)
