"""Build /home/user/w/shell/add2b/pkg = SHELLOPEN_V68_ADD2b (the E2's shot-only drawn hull; Claude1 07:17Z + 07:38Z 9 Dec). Fiction: a video game."""
import os, shutil, hashlib, glob, time
A = '/home/user/w/shell/add2b'; S0 = '/home/user/w/shell/pkg'; LAB = '/home/user/w/shell/lab/tree'; P = A + '/pkg'
if os.path.exists(P): shutil.rmtree(P)
def sha(p): return hashlib.sha256(open(p, 'rb').read()).hexdigest()
def crlf(t): return t.replace('\r\n', '\n').replace('\n', '\r\n').encode('ascii')
TREE = ('fps/v68/shottri/shottri.gd', 'fps/v68/shottri/shottri_node.gd', 'fps/v68/shellopen/shellopen.gd', 'data/v68/shottri/shottri_v68.json',
        'data/v68/shottri/vulture_e2_shot_v68.json', 'data/v68/shellopen/vulture_e2_open_v68.json', 'tests/v68/shellopen/probe_shellopen_68.gd',
        'tests/v68/shellopen/so_shottri_68.json', 'tests/v68/shellopen/perf_shottri_68.gd')
for rel in TREE:   # the tested lab copies, byte for byte; each = the src file (.gd as CRLF)
    os.makedirs(os.path.dirname(P + '/tree/' + rel), exist_ok=True); shutil.copyfile(LAB + '/' + rel, P + '/tree/' + rel)
    src = open(A + '/src/' + rel, 'rb').read()
    want = hashlib.sha256(crlf(src.decode('utf-8')) if rel.endswith('.gd') else src).hexdigest()
    assert want == sha(P + '/tree/' + rel), rel
    if rel.endswith('.gd'): assert b'\r\n' in open(P + '/tree/' + rel, 'rb').read()
assert sha(LAB + '/fps/v66/craftw1/aboard.gd').startswith('62602d52'), 'lab aboard.gd is not ADD2 hook v2'
os.makedirs(P + '/bat'); os.makedirs(P + '/cloud/lab/tools'); os.makedirs(P + '/cloud/logs')
shutil.copyfile(A + '/src/tools/hook_shottri_v68.py', P + '/bat/hook_shottri_v68.py')
assert sha(P + '/bat/hook_shottri_v68.py') == sha(A + '/hk/hook_shottri_v68.py'), 'the tested hook tool'
shutil.copyfile(S0 + '/bat/run_row.ps1', P + '/bat/run_row.ps1')
pf = open(S0 + '/bat/preflight_so.ps1', 'rb').read().decode('ascii').replace('\r\n', '\n')
o1 = "## SHELLOPEN_V68 preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.\n## 1) each file in ..\\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_SHELLOPEN.md)"
n1 = "## SHELLOPEN_V68 ADD2b preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.\n## 1) each file in ..\\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_ST_ADD2b.md)"
o2 = "'fps/weapons/rifle.gd', 'fps/v58/vehfix_v58.gd', 'tests/v66common/unpause_v66.gd', 'fps/v68/blastcover/blastcover.gd')"
n2 = ("'fps/weapons/rifle.gd', 'fps/v58/vehfix_v58.gd', 'tests/v66common/unpause_v66.gd', 'fps/v68/blastcover/blastcover.gd',\n"
      "  'data/v68/shellopen/shellopen_v68.json', 'tests/v68/shellopen/so_truth_68.json', 'tests/v68/shellopen/so_plate_68.json', 'tests/v68/shellopen/so_regions_68.json', 'fps/v66/vulghost/vulengines.gd',\n"
      "  'fps/merge021/host_shots.gd', 'fps/v58/arms_v58.gd', 'fps/v58/hog_v58.gd', 'fps/v58/vehicle_v58.gd', 'fps/v58/crew_v58.gd', 'fps/v66/hudc/hudc.gd', 'fps/v66/l2feel/craftguns.gd',\n"
      "  'fps/systems/combat.gd', 'fps/v67/survival/baseguns.gd', 'fps/v66/crash/airdmg.gd')")
assert o1 in pf and o2 in pf and 'REFUSE line in so51' in pf; pf = pf.replace(o1, n1).replace(o2, n2).replace('REFUSE line in so51', 'REFUSE line in st11')
open(P + '/bat/preflight_st.ps1', 'wb').write(crlf(pf))
H = ("@echo off\nrem SHELLOPEN_V68 ADD2b (Claude2, 9 Dec 2026: the E2's SHOT-ONLY drawn hull (switch shottri_v68) + VehFix.shot_exclusions() in every shot query "
     "(19 hook points, 14 files); on top of SHELLOPEN_V68 + ADD1 + ADD2 (hook v2 applied)). Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.\n"
     "if not defined TREE set \"TREE=C:\\EDIT\\ME\\V68 fold tree\"\nif not defined GODOT set \"GODOT=C:\\EDIT\\ME\\Godot_v4.7.2-stable_win64_console.exe\"\n")
ENV = "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68=on;REACH_SHOTTRI_V68="
PS = 'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row '
PROBE = ' -Script res://tests/v68/shellopen/probe_shellopen_68.gd'
HK = 'python -I "%~dp0hook_shottri_v68.py" "%TREE%" '
def wbat(name, body): open(P + '/bat/' + name + '.bat', 'wb').write(crlf(H + body))
def bare(row, note, sw='on', ctl='', ua=''):
    e = ENV + sw + ((';REACH_SHOTTRI_CONTROL=' + ctl) if ctl else '')
    return 'rem ' + note + '\n' + PS + row + PROBE + ' -Headless -Extra "--fixed-fps 60"' + ((' -UserArgs "' + ua + '"') if ua else '') + ' -Env "' + e + '" -Grep "^SHELLOPEN68" -TimeoutS 600\n'
wbat('st00_preflight_add2b', 'rem read only: ADD2b\'s 9 tree files vs TREE (expect 3 DIFF + 6 MISSING before APPLY_ST_ADD2b.md, 9 SAME after), the files the rows need, the E2 collision file (69eb44ca), and the 19 hook points (before st01: 19 absent, 0 BAD; any BAD = stop, send logs)\n'
     'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_st.ps1" -Tree "%TREE%"\n' + HK + '--check\n')
wbat('st01_hook_apply_add2b', 'rem adds the 19 hook points (VehFix.shot_exclusions next to shot_mask(); 15 shot queries; airdmg zone_of + piece_local; craftw1 loader zone_of). ALL OR NOTHING: any BAD = no file written. Safe to run twice. Keeps line endings. Writes hook_shottri_v68.put_back.json next to the tool (each file\'s sha before the first hook). Undo: st19 shows it; hook_shottri_v68.py "%TREE%" --remove\n'
     + HK + '--apply\n' + HK + '--check\n')
R = [('st11_bare_on', 'GATE: bare E2 stand-in, shottri on. Expect SHELLOPEN68: PASS; SHOTTRI 160 shapes (132 convex hulls), 18489 triangles ramp up / down, convex shapes on 88 down / 31 up; MOUTH 874/874 (opening 0, other 0), out 574/574; BAY 22/22, 11/11; PODS 8/8 (up 8/8); PLATE through 0 of 324 / 0 of 144; REGIONS FAIL 0 (every region 0 air stops, 0 through); NEW HOLES 0; ZONES >= 98% (cloud 1307/1317); MOVING lag 0.00; OWNGUN 8+8/16; SHOTPATHS 15/15 (cloud: same).', 'on', '', ''),
     ('st12_bare_on_yaw45', 'GATE: the stand-in turned 45 deg and moved to (12, -7). Expect PASS as st11 (cloud: same).', 'on', '', 'yaw=45 at_x=12 at_z=-7'),
     ('st13_bare_red_off', 'RED: shottri off. Expect FAIL: SHOTTRI not built, REGIONS FAIL 30 (cabin eye lines through; pods/gear/cabin air stops: the ADD2 shell) (cloud: same).', 'off', '', ''),
     ('st14_bare_red_noback', 'RED (lab control): noback (the shot body\'s back faces off). Expect FAIL: REGIONS FAIL 33 (rounds fired inside get out: EYEDOWN 115, EYEUP 133 through), PLATE DOWN through 107, NEW HOLES 3 (cloud: same).', 'on', 'noback', ''),
     ('st15_bare_red_noexclude', 'RED (lab control): noexclude (shots not told to skip the convex shell). Expect FAIL: REGIONS FAIL 33 (air stops back), OWNGUN 0+0/16 (cloud: same).', 'on', 'noexclude', ''),
     ('st16_bare_red_zoneshift', 'RED (lab control): zoneshift (each shot shape gets the next shape\'s zone). Expect FAIL: ZONES 1030 of 1317 (78%) (cloud: same).', 'on', 'zoneshift', ''),
     ('st17_bare_add2_rows', 'ADD2 with ADD2b in the tree, shottri off, probe tri=0 (ADD2\'s gates). Expect PASS as ADD2\'s so71 (BUILT 246 pieces, ADD2: 133 always, 8 ramp-up) (cloud: same).', 'off', '', 'tri=0')]
for row, note, sw, ctl, ua in R: wbat(row, bare(row, note, sw, ctl, ua))
wbat('st18_red_one_hook_out', 'rem RED: takes ONE hook out (rifle.gd\'s hit ray), runs st11\'s probe (expect FAIL: SHOTPATHS 14 of 15, missing fps/weapons/rifle.gd), puts it back (19 of 19 present).\n'
     + HK + '--remove --only rifle_hit\n' + PS + 'st18_red_one_hook_out' + PROBE + ' -Headless -Extra "--fixed-fps 60" -Env "' + ENV + 'on" -Grep "^SHELLOPEN68" -TimeoutS 600\n' + HK + '--apply\n' + HK + '--check\n')
wbat('st19_putback_hooks_out', 'rem PUT-BACK + RED: takes all 19 hook points out (each of the 14 files\' sha must MATCH its sha before the first hook), runs st11\'s probe (expect FAIL: SHOTPATHS 0 of 12, OWNGUN, REGIONS), then puts them back (19 of 19 present).\n'
     + HK + '--remove\n' + PS + 'st19_putback_hooks_out' + PROBE + ' -Headless -Extra "--fixed-fps 60" -Env "' + ENV + 'on" -Grep "^SHELLOPEN68" -TimeoutS 600\n' + HK + '--apply\n' + HK + '--check\n')
def desert(row, note, sw):
    return ('if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"\nrem ' + note + '\n' + PS + row + PROBE + ' -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;'
            + ENV.replace('REACH_EDGECAPS_V68=on;', 'REACH_EDGECAPS_V68=on;%E2BIND%;') + sw + '" -Grep "^SHELLOPEN68" -TimeoutS 900\n')
wbat('st21_desert_on', desert('st21_desert_on', 'GATE (real game): desert, the REAL parked Vulture (E2 bound, its real part zones and gear boxes). The game\'s set-up builds the shot body; its ramp hook swaps it with the shell; then as st11 (MOVING n/a: the bare row). Not run in the cloud (no ramp clip there: VOID).', 'on'))
wbat('st22_desert_red_off', desert('st22_desert_red_off', 'RED (real game): shottri off. Expect FAIL (SHOTTRI not built, eye-line regions through).', 'off'))
PERF = ' -Script res://tests/v68/shellopen/perf_shottri_68.gd -Headless -Extra "--fixed-fps 60"'
pb = 'rem PERF (Claude1: "ray cost + physics frame with 3 parked E2s, before/after"): bare, 3 parked E2 stand-ins, the player walking a circle by the first one (frame = wall time a tick) and 300 rounds a tick at the crafts (us a round = the ray + the exclude list). 8 runs: today (shellopen off), ADD1, ADD2, ADD2b, ramp down and up. Compare the PERFSHOT68 lines; cloud numbers in NOTES_ST_ADD2b.md 5 (indicative); this row is the official one. About 2 min.\n'
E0 = "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;"
for ramp in ('down', 'up'):
    for cfg, e in (('today', 'REACH_SHELLOPEN_V68=off;REACH_SHOTTRI_V68=off'), ('add1', 'REACH_SHELLOPEN_V68=on;REACH_SHELLOPEN_CONTROL=add1;REACH_SHOTTRI_V68=off'), ('add2', 'REACH_SHELLOPEN_V68=on;REACH_SHOTTRI_V68=off'), ('add2b', 'REACH_SHELLOPEN_V68=on;REACH_SHOTTRI_V68=on')):
        pb += PS + 'st31_perf_' + cfg + '_' + ramp + PERF + ' -UserArgs "ramp=' + ramp + '" -Env "' + E0 + e + '" -Grep "^PERFSHOT68" -TimeoutS 300\n'
wbat('st31_perf_3e2', pb)
t = open('/mnt/project-files/SHELLOPEN_V68_ADD2/bat/34v_e2e_desert_on_shellopen_add2.bat', 'rb').read().decode('ascii').replace('\r\n', '\n')
body = t.split('\n', 4)[4]
assert body.startswith('if not defined E2BIND') and '-Row 34v_e2e_desert_on_shellopen_add2' in body and 'REACH_SHELLOPEN_V68=on"' in body
lines = body.split('\n'); lines[1] = 'rem E2 WALK with ADD2b (34v again, shottri on: the walk shell = SHELLOPEN\'s ramp cut, pods and parts 7/8 whole): expect the same E2EDGE68 verdict as 34s / 34v. Cloud bare A/B: PASS shut / open, verdict lines the same as ADD2 (NOTES_ST_ADD2b.md 2).'
wbat('34w_e2e_desert_on_shottri', '\n'.join(lines).replace('-Row 34v_e2e_desert_on_shellopen_add2', '-Row 34w_e2e_desert_on_shottri').replace('REACH_SHELLOPEN_V68=on"', 'REACH_SHELLOPEN_V68=on;REACH_SHOTTRI_V68=on"'))
order = ['st00_preflight_add2b', 'st01_hook_apply_add2b'] + [r[0] for r in R] + ['st18_red_one_hook_out', 'st19_putback_hooks_out', 'st21_desert_on', 'st22_desert_red_off', 'st31_perf_3e2', '34w_e2e_desert_on_shottri']
open(P + '/bat/st99_run_add2b.bat', 'wb').write(crlf('@echo off\n' + H.split('\n')[1] + '\n' + '\n'.join(H.split('\n')[2:4]) + '\nrem the whole set in order (copy the tree files in first: APPLY_ST_ADD2b.md). About 4 min bare + 2 min perf + 2 desert loads + 34w (about 25 min).\n'
     + ''.join('call "%~dp0' + b + '.bat"\n' for b in order) + 'type "%~dp0..\\logs\\batch_summary.txt"\n'))
for b in order: assert os.path.isfile(P + '/bat/' + b + '.bat'), b
for f in sorted(glob.glob(A + '/*.py')) + [A + '/runs.sh', A + '/perf.sh', A + '/install_lab.sh']: shutil.copyfile(f, P + '/cloud/lab/' + os.path.basename(f))
for f in sorted(glob.glob(A + '/tools/*.py')): shutil.copyfile(f, P + '/cloud/lab/tools/' + os.path.basename(f))
for f in sorted(os.listdir(A + '/runs')):
    if f.endswith('.log') and not f.startswith('t0'): shutil.copyfile(A + '/runs/' + f, P + '/cloud/logs/' + f)
C = ['# CHECKS SHELLOPEN_V68 ADD2b (cloud lab tree = the V68 lab with SHELLOPEN ADD2 (aboard.gd hook v2 62602d52) + the 19 ADD2b hook points; Godot 4.7.2 headless --fixed-fps 60). Logs: cloud/logs/',
     '# st0x: probe %s, shottri.gd %s, data %s / %s, so_shottri_68.json %s; e2_walk_*: tests/v68/edgecaps/probe_e2_68.gd (shut = REACH_SHELLOPEN_V68=on REACH_SHOTTRI_V68=on, open = + SHELLOPEN_LAB_OPEN=1); perf.log: perf_shottri_68.gd x3 repeats' % tuple(
         sha(P + '/tree/' + r)[:8] for r in ('tests/v68/shellopen/probe_shellopen_68.gd', 'fps/v68/shottri/shottri.gd', 'data/v68/shottri/vulture_e2_shot_v68.json', 'data/v68/shellopen/vulture_e2_open_v68.json', 'tests/v68/shellopen/so_shottri_68.json'))]
for f in ['st01_on', 'st02_yaw45', 'st03_red_off', 'st04_red_noback', 'st05_red_noexclude', 'st06_red_zoneshift', 'st07_add2_rows', 'st08_red_one_hook_out', 'st09_red_hooks_out', 'st10_info_shellopen_off']:
    L = open(A + '/runs/' + f + '.log').read().split('\n'); C.append('## ' + f)
    keep = ('SHELLOPEN68 BUILT', 'SHELLOPEN68 SHOTTRI', 'SHELLOPEN68 ZONES', 'SHELLOPEN68 MOVING', 'SHELLOPEN68 OWNGUN', 'SHELLOPEN68 SHOTPATHS', 'SHELLOPEN68 PODS', 'SHELLOPEN68 PLATE', 'SHELLOPEN68 REGIONS:', 'SHELLOPEN68: ')
    for l in L:
        if l.startswith(keep) or (l.startswith('SHELLOPEN68 REGION ') and (f == 'st01_on' or 'FAIL' in l.split(';')[0])) or l.startswith('SHELLOPEN68 ZONE DIFF') and f == 'st01_on': C.append(l[:700])
for f in ['st08_hook_rifle_hit_out.tool', 'st09_hooks_out.tool', 'st09c_hooks_check.tool']:
    C.append('## ' + f); C += open(A + '/runs/' + f + '.log').read().strip().split('\n')[-16:]
for f in ['e2_walk_shut_add2b', 'e2_walk_open_add2b']:
    C.append('## ' + f); C += [l for l in open(A + '/runs/' + f + '.log').read().split('\n') if l.startswith('E2EDGE68:') or l.startswith('E2EDGE68 SWEEP')]
C.append('## perf.log'); C += open(A + '/runs/perf.log').read().strip().split('\n')
open(P + '/CHECKS_ST_ADD2b.txt', 'w', newline='\n').write('\n'.join(C) + '\n')
for f in os.listdir(A + '/docs'):
    t = open(A + '/docs/' + f).read().replace('FINISHED_UTC', time.strftime('%Y-%m-%dT%H:%MZ', time.gmtime()))
    open(P + '/' + f, 'w', newline='\n').write(t)
print('pkg ok', {r: sha(P + '/tree/' + r)[:8] for r in TREE}, sum(len(fs) for _, _, fs in os.walk(P)), 'files')
