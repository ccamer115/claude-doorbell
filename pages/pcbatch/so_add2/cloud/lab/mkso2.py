"""Build /home/user/w/shell/add2/pkg = SHELLOPEN_V68_ADD2 (the E2 shell's remaining open air; Claude1 04:12Z/05:04Z/07:17Z 9 Dec). Fiction: a video game."""
import os, shutil, hashlib, glob, re, time
A = '/home/user/w/shell/add2'; S0 = '/home/user/w/shell/pkg'; LAB = '/home/user/w/shell/lab/tree'; P = A + '/pkg'
if os.path.exists(P): shutil.rmtree(P)
def sha(p): return hashlib.sha256(open(p, 'rb').read()).hexdigest()
def crlf(t): return t.replace('\r\n', '\n').replace('\n', '\r\n').encode('ascii')
TREE = ('fps/v68/shellopen/shellopen.gd', 'data/v68/shellopen/vulture_e2_open_v68.json', 'tests/v68/shellopen/probe_shellopen_68.gd', 'tests/v68/shellopen/so_regions_68.json')
EXP = {'fps/v68/shellopen/shellopen.gd': '59201677', 'data/v68/shellopen/vulture_e2_open_v68.json': 'de6749b3', 'tests/v68/shellopen/probe_shellopen_68.gd': '5b3ffe28', 'tests/v68/shellopen/so_regions_68.json': 'e1209d84'}
for rel in TREE:   # the tested lab copies, byte for byte
    os.makedirs(os.path.dirname(P + '/tree/' + rel), exist_ok=True); shutil.copyfile(LAB + '/' + rel, P + '/tree/' + rel)
    assert sha(P + '/tree/' + rel).startswith(EXP[rel]), rel
assert sha(A + '/stage/vulture_e2_open_v68.json') == sha(LAB + '/' + TREE[1]) and sha(A + '/stage/so_regions_68.json') == sha(LAB + '/' + TREE[3])
assert sha(A + '/src/' + TREE[2]) == sha(LAB + '/' + TREE[2])
assert hashlib.sha256(crlf(open(A + '/src/' + TREE[0], 'rb').read().decode('ascii'))).hexdigest() == sha(LAB + '/' + TREE[0])
for f in ('fps/v66/craftw1/aboard.gd',):
    assert sha(LAB + '/' + f).startswith('62602d52'), 'lab aboard.gd is not the hooked copy'
os.makedirs(P + '/bat'); os.makedirs(P + '/cloud/lab/tools'); os.makedirs(P + '/cloud/logs')
shutil.copyfile(A + '/src/tools/hook_shellopen_v68.py', P + '/bat/hook_shellopen_v68.py')
shutil.copyfile(S0 + '/bat/run_row.ps1', P + '/bat/run_row.ps1')
pf = open(S0 + '/bat/preflight_so.ps1', 'rb').read().decode('ascii').replace('\r\n', '\n')
o1 = "## SHELLOPEN_V68 preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.\n## 1) each file in ..\\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_SHELLOPEN.md)"
n1 = "## SHELLOPEN_V68 ADD2 preflight (Claude2, 9 Dec 2026). Read only. Fiction: a video game.\n## 1) each file in ..\\tree against the same game path in TREE: SAME / DIFF / MISSING (copy MISSING and DIFF in, see APPLY_SO_ADD2.md)"
o2 = "'fps/weapons/rifle.gd', 'fps/v58/vehfix_v58.gd', 'tests/v66common/unpause_v66.gd', 'fps/v68/blastcover/blastcover.gd')"
n2 = "'fps/weapons/rifle.gd', 'fps/v58/vehfix_v58.gd', 'tests/v66common/unpause_v66.gd', 'fps/v68/blastcover/blastcover.gd',\n  'data/v68/shellopen/shellopen_v68.json', 'tests/v68/shellopen/so_truth_68.json', 'tests/v68/shellopen/so_plate_68.json', 'fps/v66/vulghost/vulengines.gd')"
assert o1 in pf and o2 in pf; pf = pf.replace(o1, n1).replace(o2, n2)
open(P + '/bat/preflight_so.ps1', 'wb').write(crlf(pf))
H = ("@echo off\nrem SHELLOPEN_V68 ADD2 (Claude2, 9 Dec 2026: the E2 shell's remaining open air: the side pods cut in both ramp states, parts 7/8 notched under the "
     "shut ramp, part 7 re-cut at the hinge and the cockpit stair; behind shellopen_v68, one new hook line; SHELLOPEN_V68 and ADD1 applied first). "
     "Edit the two paths below (or set TREE / GODOT before calling). One Godot at a time.\n"
     "if not defined TREE set \"TREE=C:\\EDIT\\ME\\V68 fold tree\"\nif not defined GODOT set \"GODOT=C:\\EDIT\\ME\\Godot_v4.7.2-stable_win64_console.exe\"\n")
ENV = "REACH_CRAFTW1_V66=on;REACH_CRAFTW1_ROSTER_V66=on;REACH_CRAFTW1_WALK_V66=on;REACH_EDGECAPS_V68=on;REACH_SHELLOPEN_V68="
PS = 'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_row.ps1" -Tree "%TREE%" -Godot "%GODOT%" -Row '
PROBE = ' -Script res://tests/v68/shellopen/probe_shellopen_68.gd'
HK = 'python -I "%~dp0hook_shellopen_v68.py" "%TREE%" '
def wbat(name, body): open(P + '/bat/' + name + '.bat', 'wb').write(crlf(H + body))
def bare(row, note, sw='on', ctl='', ua=''):
    e = ENV + sw + ((';REACH_SHELLOPEN_CONTROL=' + ctl) if ctl else '')
    return 'rem ' + note + '\n' + PS + row + PROBE + ' -Headless -Extra "--fixed-fps 60"' + ((' -UserArgs "' + ua + '"') if ua else '') + ' -Env "' + e + '" -Grep "^SHELLOPEN68" -TimeoutS 600\n'
wbat('so00b_preflight_add2', 'rem read only: ADD2\'s 4 tree files vs TREE (expect 3 DIFF + 1 MISSING before APPLY_SO_ADD2.md, 4 SAME after), the files the rows need, the E2 collision file (69eb44ca), and the hook lines (before so01b: partial = SHELLOPEN_V68\'s ramp line present, the set-up line absent)\n'
     'powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preflight_so.ps1" -Tree "%TREE%"\n' + HK + '--check\n')
wbat('so01b_hook_apply_add2', 'rem adds the set-up line under aboard.gd\'s vulengines ensure(c) line (keeps SHELLOPEN_V68\'s ramp line). Checks first; BAD = no change. Safe to run twice. Keeps line endings. Writes hook_shellopen_v68.put_back.json (sha before/after; master from ..\\..\\bat\\). Undo: so80 shows it; hook_shellopen_v68.py "%TREE%" --remove\n'
     + HK + '--apply\n' + HK + '--check\n')
R = [('so71_bare_on', 'GATE: bare E2 stand-in, switch on. Expect SHELLOPEN68: PASS, HOOK present, BUILT 246 pieces for 7 parts off; ADD2: 133 always pieces for 2 parts, 8 ramp-up pieces for 2 parts; at set-up true; MOUTH 874/874 (shut 827), PODS 8/8 (up 8/8), PLATE DOWN through 0 of 324, PLATE UP through 0 of 144, REGIONS FAIL 0, NEW HOLES 0, RAMP UP = SHUT 135 of 135 (cloud: same; about 15 s).', 'on', '', ''),
     ('so72_bare_red_off', 'RED: switch off. Expect FAIL: BUILT none, PODS 0/8, PLATE DOWN through 288 of 324, REGIONS FAIL 22, MOUTH 781/874 (cloud: same).', 'off', '', ''),
     ('so73_bare_on_yaw45', 'GATE: the stand-in turned 45 deg and moved to (12, -7). Expect PASS as so71 (cloud: same).', 'on', '', 'yaw=45 at_x=12 at_z=-7'),
     ('so74_bare_red_nopods', 'RED (lab control): REACH_SHELLOPEN_CONTROL=nopods (parts 22/23 whole). Expect FAIL: 0 always pieces, PODS 0/8 (up 0/8), MOUTH 870/874, REGIONS FAIL 16 (cloud: same).', 'on', 'nopods', ''),
     ('so75_bare_red_add1pods', 'RED (lab control): add1pods (ADD1\'s 12-piece pods, ramp down only). Expect FAIL: PODS 8/8 (up 0/8), REGIONS FAIL 14 (cloud: same).', 'on', 'add1pods', ''),
     ('so76_bare_red_noup', 'RED (lab control): noup (parts 7/8 not notched under the shut ramp). Expect FAIL: REGIONS FAIL 2 (UP 139 of 153, UPPLATE 144 of 144) (cloud: same).', 'on', 'noup', ''),
     ('so77_bare_red_oldhinge', 'RED (lab control): oldhinge (ADD1\'s hinge pieces). Expect FAIL: REGIONS FAIL 2 (HINGE 100 of 100, HINGEPLATE 20) (cloud: same).', 'on', 'oldhinge', ''),
     ('so78_bare_red_oldp7', 'RED (lab control): oldp7 (part 7 as ADD1, 29 pieces). Expect FAIL: REGIONS FAIL 4 (HINGE 100, CABIN 189, CABING 130, HINGEPLATE 20) (cloud: same).', 'on', 'oldp7', ''),
     ('so79_bare_red_nosetup', 'RED (lab control): nosetup (nothing built at set-up; built at the first ramp change as ADD1). Expect FAIL: at set-up false (cloud: same).', 'on', 'nosetup', ''),
     ('so65b_bare_red_noplate', 'RED (lab control): noplate (no ramp plate shapes). Expect FAIL: PLATE DOWN through 292 of 324, REGIONS FAIL 1 (HINGEPLATE NEW THROUGH) (cloud: same).', 'on', 'noplate', '')]
for row, note, sw, ctl, ua in R: wbat(row, bare(row, note, sw, ctl, ua))
wbat('so80_putback_hooks_out', 'rem PUT-BACK + RED: takes both hook lines out (aboard.gd\'s sha must MATCH the file before any shellopen line), runs so71\'s probe (expect FAIL: HOOK absent, at set-up false), then puts both lines back (present).\n'
     + HK + '--remove\n' + PS + 'so80_putback_hooks_out' + PROBE + ' -Headless -Extra "--fixed-fps 60" -Env "' + ENV + 'on" -Grep "^SHELLOPEN68" -TimeoutS 600\n' + HK + '--apply\n' + HK + '--check\n')
def desert(row, note, sw):
    return ('if not defined E2BIND set "E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on"\nrem ' + note + '\n' + PS + row + PROBE + ' -Windowed -MenuRow v66_desert_play_medium -UserArgs "mode=desert" -Env "REACH_DESERTRIM_V67=on;'
            + ENV.replace('REACH_EDGECAPS_V68=on;', 'REACH_EDGECAPS_V68=on;%E2BIND%;') + sw + '" -Grep "^SHELLOPEN68" -TimeoutS 900\n')
wbat('so81_desert_on', desert('so81_desert_on', 'GATE (real game): desert, the REAL parked Vulture (E2 bound). The game\'s set-up must build the pods (at set-up true) and its ramp hook open the shell; then as so71 (region lines pass the terrain and count the shell only). Not run in the cloud (no ramp clip there: VOID).', 'on'))
wbat('so82_desert_red_off', desert('so82_desert_red_off', 'RED (real game): switch off. Expect FAIL (BUILT none, PODS 0/8, PLATE DOWN through > 0).', 'off'))
t = open(S0 + '/bat/34s_e2e_desert_on_shellopen.bat', 'rb').read().decode('ascii').replace('\r\n', '\n')
body = t.split('\n', 4)[4]   # keep E2BIND + rem + the row line
assert body.startswith('if not defined E2BIND') and '-Row 34s_e2e_desert_on_shellopen' in body
lines = body.split('\n'); lines[1] = 'rem E2 WALK with ADD2 (34s again; the pods are now cut from set-up in both ramp states): expect the same E2EDGE68 verdict as 34s / 34t / 34e. Cloud bare A/B: PASS off / shut / open (NOTES 5).'
wbat('34v_e2e_desert_on_shellopen_add2', '\n'.join(lines).replace('-Row 34s_e2e_desert_on_shellopen', '-Row 34v_e2e_desert_on_shellopen_add2'))
order = ['so00b_preflight_add2', 'so01b_hook_apply_add2'] + [r[0] for r in R] + ['so80_putback_hooks_out', 'so81_desert_on', 'so82_desert_red_off', '34v_e2e_desert_on_shellopen_add2']
open(P + '/bat/so99b_run_add2.bat', 'wb').write(crlf('@echo off\n' + H.split('\n')[1] + '\n' + '\n'.join(H.split('\n')[2:4]) + '\nrem the whole set in order (copy the tree files in first: APPLY_SO_ADD2.md). About 4 min bare + 3 desert loads (34v about 25 min).\n'
     + ''.join('call "%~dp0' + b + '.bat"\n' for b in order) + 'type "%~dp0..\\logs\\batch_summary.txt"\n'))
for b in order: assert os.path.isfile(P + '/bat/' + b + '.bat'), b
for f in sorted(glob.glob(A + '/*.py')) + [A + '/runs.sh']: shutil.copyfile(f, P + '/cloud/lab/' + os.path.basename(f))
for f in sorted(glob.glob(A + '/tools/*')): shutil.copyfile(f, P + '/cloud/lab/tools/' + os.path.basename(f))
for f in sorted(os.listdir(A + '/runs')): shutil.copyfile(A + '/runs/' + f, P + '/cloud/logs/' + f)
# CHECKS from the logs
C = ['# CHECKS SHELLOPEN_V68 ADD2 (cloud lab tree = the V68 lab with SHELLOPEN\'s hook v2 (aboard.gd 62602d52); Godot 4.7.2 headless --fixed-fps 60). Logs: cloud/logs/',
     '# so7x/so65b/so80: probe 5b3ffe28 with data de6749b3, so_regions_68.json e1209d84 and shellopen.gd 59201677; e2_walk_*: tests/v68/edgecaps/probe_e2_68.gd',
     '# (off = no env, shut = REACH_SHELLOPEN_V68=on, open = + SHELLOPEN_LAB_OPEN=1). hook_v2_pc_layout.log = the hook tool in the PC folder layout.']
for f in ['so71_on', 'so73_yaw45', 'so72_red_off', 'so74_red_nopods', 'so75_red_add1pods', 'so76_red_noup', 'so77_red_oldhinge', 'so78_red_oldp7', 'so79_red_nosetup', 'so65b_red_noplate', 'so80_red_hooks_out']:
    L = open(A + '/runs/' + f + '.log').read().split('\n'); C.append('## ' + f)
    keep = ('SHELLOPEN68 BUILT', 'SHELLOPEN68 PODS', 'SHELLOPEN68 PLATE', 'SHELLOPEN68 UP vs', 'SHELLOPEN68 REGIONS:', 'SHELLOPEN68: ')
    for l in L:
        if l.startswith(keep) or (l.startswith('SHELLOPEN68 REGION ') and (f == 'so71_on' or 'FAIL' in l.split(';')[0])): C.append(l[:600])
for f in ['e2_walk_off_add2', 'e2_walk_shut_add2', 'e2_walk_open_add2']:
    C.append('## ' + f); C += [l for l in open(A + '/runs/' + f + '.log').read().split('\n') if l.startswith('E2EDGE68:')]
C.append('## hook_v2_pc_layout'); C += open(A + '/runs/hook_v2_pc_layout.log').read().strip().split('\n')
open(P + '/CHECKS_SO_ADD2.txt', 'w', newline='\n').write('\n'.join(C) + '\n')
for f in os.listdir(A + '/docs'):
    t = open(A + '/docs/' + f).read().replace('FINISHED_UTC', time.strftime('%Y-%m-%dT%H:%MZ', time.gmtime()))
    open(P + '/' + f, 'w', newline='\n').write(t)
print('pkg ok', {r: sha(P + '/tree/' + r)[:8] for r in TREE}, sum(len(fs) for _, _, fs in os.walk(P)), 'files')
