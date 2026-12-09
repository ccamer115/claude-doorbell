"""SHELLOPEN ADD3 Lich package builder (Claude2, 9 Dec 2026). Writes the staging dir given as argv[1] (must not exist)."""
import sys, os, shutil, hashlib, re, glob
A = '/home/user/w/shell/add3'; S = A + '/src'; B2 = '/mnt/project-files/SHELLOPEN_V68_ADD2b'
DB = '/mnt/project-files/SHELLOPEN_V68_ADD3_DRAWBRIDGE/tree'; BM = '/mnt/project-files/SHELLOPEN_V68_ADD3_BOMBARD/tree'
out = sys.argv[1]; assert not os.path.exists(out), out
def sha(p): return hashlib.sha256(open(p, 'rb').read()).hexdigest()
def put(rel, data, crlf):
    p = os.path.join(out, rel); os.makedirs(os.path.dirname(p), exist_ok=True)
    if isinstance(data, str): data = data.encode('utf-8')
    data = data.replace(b'\r\n', b'\n')
    if crlf: data = data.replace(b'\n', b'\r\n')
    open(p, 'wb').write(data)
    return sha(p)[:8]
TREE = ['fps/v68/shottri/shottri.gd', 'data/v68/shottri/lich_shot_v68.json', 'data/v68/shottri/shottri_lich_v68.json',
        'tests/v68/shottri/probe_shottri_w1.gd', 'tests/v68/shottri/w1_lich_lines_68.json', 'tests/v68/shottri/probe_w1_realctl.gd',
        'tests/v68/shottri/perf_shottri_w1.gd', 'data/v68/shottri/longsword_shot_v68.json', 'data/v68/shottri/pelican77_shot_v68.json',
        'tests/v68/shottri/probe_shottri_d77.gd', 'tests/v68/shottri/perf_shottri_d77.gd']
hs = {}; was = {}
for r in TREE:
    hs[r] = put('tree/' + r, open(S + '/' + r, 'rb').read(), r.endswith('.gd'))
    w = BM + '/' + r if os.path.exists(BM + '/' + r) else DB + '/' + r
    was[r] = sha(w)[:8] if os.path.exists(w) else '-'
put('bat/hook_shottri_v68.py', open(B2 + '/bat/hook_shottri_v68.py', 'rb').read(), False)
shutil.copyfile(B2 + '/bat/run_row.ps1', out + '/bat/run_row.ps1')
H = ['@echo off',
     'rem SHELLOPEN_V68 ADD3 LICH (Claude2, 9 Dec 2026: the craftw1 Lich\'s SHOT-ONLY drawn hull, following its engines, boarding bridge and lift (switch shottri_lich_v68); + the Drawbridge and Bombard hulls rebuilt (closed bits up to 4 m as hulls, welded) and the corrected Drawbridge probe; on top of SHELLOPEN_V68 + ADD1 + ADD2 + ADD2b + ADD3 DRAWBRIDGE + ADD3 BOMBARD). Edit the two paths below (or set TREE / GODOT before calling). Fiction: a video game.',
     'if not defined TREE set "TREE=C:\\EDIT\\ME\\V68 fold tree"',
     'if not defined GODOT set "GODOT=C:\\EDIT\\ME\\Godot_v4.7.2-stable_win64_console.exe"']
RR = 'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%"'
E = 'REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on'
PRB = 'res://tests/v68/shottri/probe_shottri_w1.gd'; REAL = 'res://tests/v68/shottri/probe_w1_realctl.gd'
PERF = 'res://tests/v68/shottri/perf_shottri_w1.gd'; FIRE = 'res://tests/v68/shottri/fire_desert_68.gd'
PD = 'res://tests/v68/shottri/probe_shottri_d77.gd'; PFD = 'res://tests/v68/shottri/perf_shottri_d77.gd'
def row(name, script, env, grep, extra='--fixed-fps 60', win=False, menu='', args='', t=900):
    s = RR + ' -Row %s -Script %s %s' % (name, script, '-Windowed' if win else '-Headless')
    if extra: s += ' -Extra "%s"' % extra
    if menu: s += ' -MenuRow ' + menu
    if args: s += ' -UserArgs "%s"' % args
    return s + ' -Env "%s" -Grep "%s" -TimeoutS %d' % (env, grep, t)
bats = {}
bats['li00_preflight_add3li'] = ['rem read only: the 11 tree files vs TREE (expect 3 MISSING + 8 DIFF before APPLY_LI_ADD3.md, 11 SAME after), the files the rows need (ADD3 DRAWBRIDGE\'s and ADD3 BOMBARD\'s), the Lich collision file (762952a1) and model (2a380668), the set-up line (aboard.gd -> shellopen.gd ensure -> shottri ensure), and ADD2b\'s 19 hooks (expect 19 of 19 present, 0 BAD).',
    'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_li.ps1" -Tree "%TREE%"',
    'python -I "%~dp0hook_shottri_v68.py" "%TREE%" --check']
P = E + ';REACH_SHOTTRI_LICH_V68='
A1 = 'craft=lich'
bats['li11_bare_on'] = ['rem GATE: bare Lich stand-in (its 36 hitbox parts + the drawn model; set up as aboard.gd does: shellopen.gd ensure), shot body on. Expect W1SHOT: PASS; BUILT 132 shapes, 102 hulls, 16897 triangles, 5 groups; FRAMES 0.00000; every pose (REST, FLIGHT, PARKED, BRIDGEOUT, M25, M50, M75): AIR STOP 0, THROUGH 0, DEEP 0, EARLY 0, NEW HOLES 0, CRACK 0; MOUTH clear 135 at every pose (today 135 stopped); EYE through 0 (today 69); BAY through 0 (today 33); LIFT clear 13 (bridge in) / solid (bridge out); ZONES >= 98%; OWNGUN 8 of 8; MOVING 214 of 214 after one tick; TICK 13 a moving tick.',
    row('li11_bare_on', PRB, P + 'on', '^W1SHOT', args=A1)]
for n, c, w in [('li12_bare_red_off', 'off', 'shot body off. Expect FAIL: BUILT, MOUTH AIR STOP 135 at every pose, EYE THROUGH 69, BAY THROUGH 33 (today\'s 36-part shell); cloud 34 rows.'),
                ('li13_bare_red_noback', 'on;REACH_SHOTTRI_CONTROL=noback', 'lab: back faces off. Expect FAIL (cloud 22 rows: OUT, BAY, EYE, POSE).'),
                ('li14_bare_red_noexclude', 'on;REACH_SHOTTRI_CONTROL=noexclude', 'lab: shot queries do not skip the convex shell. Expect FAIL (cloud 30 rows: MOUTH AIR STOP 135, OWNGUN, ZONES).'),
                ('li15_bare_red_nofollow', 'on;REACH_SHOTTRI_CONTROL=nofollow', 'lab: the shot body does NOT follow the engines, bridge and lift (built at REST). Expect FAIL at FLIGHT / PARKED / BRIDGEOUT and the mid blends M25 / M50 / M75 (OUT, LIFT, POSE); cloud 15 rows.'),
                ('li16_bare_red_zoneshift', 'on;REACH_SHOTTRI_CONTROL=zoneshift', 'lab: zones shifted by one part. Expect FAIL on ZONES only.'),
                ('li17_bare_red_dropbridge', 'on;REACH_SHOTPROBE_RED=dropgroup:BOARD_DOOR', 'probe: the boarding bridge\'s shapes switched off after the build = a real hole the CRACK rule must not hide. Expect FAIL (cloud 12 rows: POSE at every pose, OUT at PARKED / BRIDGEOUT / M25-M75).')]:
    bats[n] = ['rem RED (' + w + ')', row(n, PRB, P + c, '^W1SHOT', args=A1)]
bats['li21_realctl_on'] = ['rem GATE: the REAL dropship controller set up with the game\'s Lich row (empty world): its craftw1 aboard set-up runs shellopen.gd ensure -> shottri ensure. Expect W1REAL: PASS (want built) 40 parts, shot body built: 132 shapes, 16897 triangles, 102 hulls, 5 groups; set-up line true; switch true.',
    row('li21_realctl_on', REAL, P + 'on', '^W1REAL', args=A1 + ' want=built', t=400)]
bats['li22_realctl_switch_off'] = ['rem CHECK: switch off = nothing built. Expect W1REAL: PASS (want none) shot body not built; switch false.',
    row('li22_realctl_switch_off', REAL, P + 'off', '^W1REAL', args=A1 + ' want=none', t=400)]
bats['li23_realctl_red_off'] = ['rem RED: switch off but the row wants the body. Expect W1REAL: FAIL (want built) not built.',
    row('li23_realctl_red_off', REAL, P + 'off', '^W1REAL', args=A1 + ' want=built', t=400)]
DS = 'REACH_DESERTRIM_V67=on;'
bats['li31_desert_on'] = ['rem GATE (real game, windowed): desert, the REAL parked Lich on its stand (the game\'s craftw1 set-up builds its shot body; its aboard node and AnimationPlayers held while the probe poses the model; hits on other bodies stepped past). Expect W1SHOT: PASS as li11 (MOVING n/a). VOID (exit 4) = no package Lich in this game: send logs.',
    row('li31_desert_on', PRB, DS + P + 'on', '^W1SHOT', extra='', win=True, menu='v66_desert_play_medium', args=A1 + ' mode=desert', t=900)]
bats['li32_desert_red_off'] = ['rem RED (real game): shot body off. Expect FAIL (BUILT, MOUTH AIR STOP 135, EYE THROUGH).',
    row('li32_desert_red_off', PRB, DS + P + 'off', '^W1SHOT', extra='', win=True, menu='v66_desert_play_medium', args=A1 + ' mode=desert', t=900)]
b = ['rem PERF (a MOVING craft under heavy fire, us a round + shape-transform updates a tick): bare, 3 Lich stand-ins, the first one cycling its engines, bridge and lift every 3 s while it turns and slides; ticks 120-719 quiet, 840-1439 300 rounds a tick at the 3 crafts. 6 runs (on, off) x 3, interleaved. Compare the PERFW1 lines (cloud: on 27.5 us a round, off 10.2, median of 3; 13 sets a moving tick).']
for k in (1, 2, 3):
    for s in ('on', 'off'): b.append(row('li41_perf_%s_%d' % (s, k), PERF, P + s, '^PERFW1', args=A1, t=400))
bats['li41_perf_moving_lich'] = b
FX = '--disable-vsync'
b = ['rem TURN-ON CHECK, Lich (real game, windowed, vsync off): desert, the REAL parked Lich, 600 frames quiet then 600 frames of 300 rounds a frame at it (fire_desert_68.gd aims at +-8 m across, 1-9 m up, +-14 m along: the Lich\'s lower middle only). 6 runs (on, off) x 3, interleaved. Compare the FIREDESERT68 lines. VOID = no Lich in this game. About 10 min.']
for k in (1, 2, 3):
    for s in ('on', 'off'): b.append(row('li51_fire_lich_%s_%d' % (s, k), FIRE, DS + P + s, '^FIREDESERT68', extra=FX, win=True, menu='v66_desert_play_medium', args='craft=lich', t=600))
bats['li51_firedesert_lich'] = b
PDE = 'REACH_SHOTTRI_PELICAN_V68='
bats['li61_d77_recheck_on'] = ['rem GATE (Drawbridge recheck: the rebuilt hull + the corrected probe, its clip players hold only their own clip). Expect D77SHOT: PASS; BUILT 213 shapes, 105 hulls, 19298 triangles, 44 groups; every pose AIR STOP 0, THROUGH 0, DEEP 0, EARLY 0, NEW HOLES 0, CRACK 0 (the old hull: OUT M25 DEEP 1 at the launcher journal); MOUTH PARKED 1377 of 1377; ZONES 614 of 620; TICK about 101 a moving tick (wings and engines now move).',
    row('li61_d77_recheck_on', PD, PDE + 'on', '^D77SHOT')]
bats['li62_d77_recheck_red_droppod'] = ['rem RED (probe): the left pod\'s shapes switched off after the build. Expect D77SHOT: FAIL (cloud 12 rows).',
    row('li62_d77_recheck_red_droppod', PD, PDE + 'on;REACH_SHOTPROBE_RED=dropgroup:PIVOT_POD_L', '^D77SHOT')]
bats['li63_d77_recheck_red_off'] = ['rem RED: shot body off. Expect D77SHOT: FAIL (cloud 23 rows).',
    row('li63_d77_recheck_red_off', PD, PDE + 'off', '^D77SHOT')]
PL = E + ';REACH_SHOTTRI_LONGSWORD_V68='
bats['li64_ls_recheck_on'] = ['rem GATE (Bombard recheck: the rebuilt hull). Expect W1SHOT: PASS; BUILT 233 shapes, 210 hulls, 14735 triangles, 4 groups; every pose 0 / 0 / 0 / 0, NEW HOLES 0, CRACK 0; MOUTH PARKED clear 175; EYE PARKED through 0 (today 119); ZONES 1712 of 1738; TICK 6 a moving tick.',
    row('li64_ls_recheck_on', PRB, PL + 'on', '^W1SHOT', args='craft=longsword')]
bats['li65_ls_recheck_red_dropramp'] = ['rem RED (probe): the ramp\'s shapes switched off after the build. Expect W1SHOT: FAIL (cloud 22 rows).',
    row('li65_ls_recheck_red_dropramp', PRB, PL + 'on;REACH_SHOTPROBE_RED=dropgroup:RAMP', '^W1SHOT', args='craft=longsword')]
b = ['rem PERF rechecks with the rebuilt hulls: Drawbridge (moving wings now) and Longsword, on / off x 3 each. Cloud medians: D77 on 30.2 us a round, off 5.9 (101 sets a moving tick); Longsword on 19.1, off 5.1 (6 sets).']
for k in (1, 2, 3):
    for s in ('on', 'off'): b.append(row('li66_perf_d77_%s_%d' % (s, k), PFD, PDE + s, '^PERFD77', t=400))
for k in (1, 2, 3):
    for s in ('on', 'off'): b.append(row('li66_perf_ls_%s_%d' % (s, k), PERF, PL + s, '^PERFW1', args='craft=longsword', t=400))
bats['li66_perf_recheck_d77_ls'] = b
order = list(bats)
bats['li99_run_add3li'] = ['rem the whole set in order (copy the tree files in first: APPLY_LI_ADD3.md). About 6 min bare + 4 min perf + 2 desert probe loads + 6 fire runs (about 30 min). Then re-run ADD3 DRAWBRIDGE db31/db51 and ADD3 BOMBARD bm31/bm51 (their desert rows now use the rebuilt hulls).'] + ['call "%~dp0' + n + '.bat"' for n in order] + ['type "%~dp0..\\logs\\batch_summary.txt"']
for n, L in bats.items(): put('bat/%s.bat' % n, '\n'.join(H + L) + '\n', True)
NEED = ['fps/v68/shottri/shottri_node.gd', 'tests/v68/shottri/d77_fakecraft.gd', 'tests/v68/shottri/fire_desert_68.gd', 'tests/v68/shottri/d77_lines_68.json',
        'tests/v68/shottri/w1_longsword_lines_68.json', 'data/v68/shottri/shottri_longsword_v68.json', 'data/v68/shottri/shottri_pelican_v68.json',
        'fps/v68/shellopen/shellopen.gd', 'fps/v66/craftw1/aboard.gd', 'fps/v66/craftw1/loader.gd', 'fps/actors/dropship/controller.gd', 'fps/v58/vehfix_v58.gd',
        'fps/data/tuning.json', 'assets/v66/craftw1/lich_fps.tscn', 'assets/v66/craftw1/lich-collision.json',
        'assets/official/Covenant/craft/wave1_fable_2026-11-26/lich/Lich.glb', 'tests/v66common/unpause_v66.gd', 'client/v60/loadscreen/loadscreen.gd',
        'data/ui/tests_menu_v59.json', 'fps/scenes/main.tscn']
def hchk(label, rel, want, ok, other):
    return ("$p = Join-Path $Tree '%s'; if (Test-Path $p) { $h = (Get-FileHash $p -Algorithm SHA256).Hash.ToLower(); $rows += ('%s {0} {1}' -f $h.Substring(0, 8), $(if (%s) { '%s' } else { '%s' })) } else { $rows += '%s MISSING' }"
            % (rel, label, ' -or '.join("$h.StartsWith('%s')" % w for w in want), ok, other, label))
ps = ['## SHELLOPEN_V68 ADD3 LICH preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.',
      '## 1) each file in ..\\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_LI_ADD3.md)',
      '## 2) NEED: files the rows use that the tree already has (ADD3 DRAWBRIDGE\'s and ADD3 BOMBARD\'s, the craftw1 Lich package): present / MISSING',
      '## 3) DRAWBRIDGE: shottri_node.gd (b1146d9d) and d77_fakecraft.gd (c00a8e50)',
      '## 4) COLLISION 762952a1 / MODEL 2a380668: the files the Lich hull was cut against and drawn from',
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
      hchk('COLLISION', 'assets/v66/craftw1/lich-collision.json', ['762952a1'], 'ok (the file the hull was cut against)', 'OTHER (the guard decides per part; REFUSE in li11 BUILT)'),
      hchk('MODEL', 'assets/official/Covenant/craft/wave1_fable_2026-11-26/lich/Lich.glb', ['2a380668'], 'ok (the model the hull was drawn from)', 'OTHER (send logs: the drawn hull may not match this model)'),
      "$ab = Join-Path $Tree 'fps/v66/craftw1/aboard.gd'; $so = Join-Path $Tree 'fps/v68/shellopen/shellopen.gd'",
      "$l1 = (Test-Path $ab) -and ((Get-Content -Raw $ab).Contains('load(\"res://fps/v68/shellopen/shellopen.gd\").ensure(c)'))",
      "$l2 = (Test-Path $so) -and ((Get-Content -Raw $so).Contains('SHOTTRI.ensure(craft)'))",
      "$rows += ('SETUP LINE {0} (aboard.gd shellopen ensure line {1}, shellopen.gd SHOTTRI.ensure {2})' -f $(if ($l1 -and $l2) { 'ok' } else { 'MISSING (apply ADD2 and ADD2b first)' }), $l1, $l2)",
      "$rows | Set-Content (Join-Path $out 'preflight_li.txt'); $rows",
      "'PREFLIGHT: {0} SAME, {1} DIFF, {2} MISSING; needed files missing: {3}' -f @($rows | ? { $_ -like 'SAME*' }).Count, @($rows | ? { $_ -like 'DIFF*' }).Count, @($rows | ? { $_ -like 'MISSING*' }).Count, @($rows | ? { $_ -like 'NEED MISSING*' }).Count"]
put('bat/preflight_li.ps1', '\n'.join(ps) + '\n', True)
CL = {'w1/mkw1.py': 'lab/mkw1.py', 'w1/gen_w1_lines.py': 'lab/gen_w1_lines.py', 'w1/lich_pts.py': 'lab/lich_pts.py', 'd77/mkd77.py': 'lab/mkd77.py',
      'db/weld.py': 'lab/weld.py', 'db/glbpose.py': 'lab/glbpose.py', 'db/classify.py': 'lab/classify.py', 'db/qem2.py': 'lab/qem2.py', 'db/ptdist.py': 'lab/ptdist.py',
      'w1/lich_h4w.log': 'logs/mkw1_lich_h4w.log', 'w1/ls_h4w.log': 'logs/mkw1_longsword_h4w.log', 'd77/d77_h4w.log': 'logs/mkd77_h4w.log',
      'install_lab.sh': 'lab/install_lab.sh', 'mkli.py': 'lab/mkli.py'}
for k, v in CL.items(): put('cloud/' + v, open(A + '/' + k, 'rb').read(), False)
for f in sorted(os.listdir(A + '/runs')):
    if f.endswith('.log') and f.startswith('c') and f[:3] >= 'c30': put('cloud/logs/' + f, open(A + '/runs/' + f, 'rb').read(), False)
# CHECKS: the gate / summary lines of every cloud row
ck = []
for f in sorted(glob.glob(A + '/runs/c*.log')):
    if os.path.basename(f)[:3] < 'c30': continue
    ck.append('== ' + os.path.basename(f))
    for ln in open(f, encoding='utf-8', errors='replace'):
        if re.match(r'^(W1SHOT|D77SHOT|W1REAL|PERFW1|PERFD77|SHELLOPEN68: )', ln): ck.append(ln.rstrip('\n'))
put('CHECKS_LI_ADD3.txt', '\n'.join(ck) + '\n', False)
for f in sorted(os.listdir(A + '/docs_li')):
    t = open(A + '/docs_li/' + f, 'r', encoding='utf-8').read()
    t = re.sub(r'\{\{([^}]+)\}\}', lambda m: hs[m.group(1)], t)
    t = re.sub(r'\[\[([^\]]+)\]\]', lambda m: was[m.group(1)], t)
    assert '{{' not in t and '[[' not in t; put(f, t, False)
for r in TREE: print(was[r], '->', hs[r], r)
