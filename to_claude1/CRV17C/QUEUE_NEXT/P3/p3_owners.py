import json, re, os, sys, subprocess
root = sys.argv[1]
d = json.load(open(os.path.join(root, 'data/v70/swreg.json')))
ks = [(s, k) for s in ('switches', 'controls') for k, e in d[s].items() if 'default owner' in e.get('owner', '')][:250]
C2 = re.compile(r'Claude ?2|C2-\d|cloud thread|Claude2|\bL0\b|laptop thread')
C1 = re.compile(r'Claude ?1|Claude1|\bPM-\d|PC thread')
JOB = re.compile(r'\bJ-\d{2,3}\b|\bJ-2026\d{4}-\d+')
OLD = re.compile(r'\bS-2026-1[01]-\d\d|\(lane[/ ]|\blead\b|\bboss\b|D-V\d\d')
def text_for(s, k, e):
    out = []
    for f in e.get('files', []):
        p = os.path.join(root, f)
        try:
            j = json.load(open(p))
            out.append(str(j.get('_comment', ''))[:600])
        except Exception:
            pass
    g = e.get('gauge', '')
    if g:
        p = os.path.join(root, g.split()[0])
        if os.path.isfile(p):
            out.append(''.join(open(p, errors='replace').readlines()[:12]))
    env = 'REACH_' + k.upper()
    r = subprocess.run(['grep', '-rhF', '-m', '3', '--include=*.gd', '-e', env, '-e', '"%s"' % k, 'fps', 'client', 'sim'], cwd=root, capture_output=True, text=True)
    out.append(r.stdout[:2000])
    return '\n'.join(out)
HB=open('/tmp/p3/c2_handbacks.txt',errors='replace').read()
print('section\tkey\tborn\tproposed_owner\tbasis\tevidence\tin_claude2_handbacks')
for s, k in ks:
    e = d[s][k]
    t = text_for(s, k, e)
    m2, m1, mj, mo = C2.search(t), C1.search(t), JOB.search(t), OLD.search(t)
    if m2 and not m1:
        own, basis, ev = 'Claude2', 'MENTION: only Claude2 named in its comments', m2.group(0)
    elif m1 and not m2:
        own, basis, ev = 'Claude1', 'MENTION: only Claude1 named in its comments (author or requester; guess)', m1.group(0)
    elif m1 and m2:
        own, basis, ev = 'Claude1 + Claude2', 'MENTION: both named (guess)', m1.group(0) + ' / ' + m2.group(0)
    elif mj:
        own, basis, ev = 'Claude2', 'GUESS: job id (J- jobs were mailbox jobs to Claude2)', mj.group(0)
    elif mo:
        own, basis, ev = 'Claude1', 'GUESS: pre-mailbox lane/session tag (account 1 lanes)', mo.group(0)
    elif int(e.get('born') or 0) and int(e.get('born') or 0) <= 64:
        own, basis, ev = 'Claude1', 'GUESS: born v%s, before Claude2 joined (~v65, 28 Nov)' % e.get('born'), '-'
    else:
        own, basis, ev = 'Claude1 (PM)', 'UNKNOWN: no name in code/data/gauge; kept default', '-'
    hb = HB.count(k)
    if hb >= 2 and own != 'Claude2' and basis.startswith(('UNKNOWN', 'GUESS: born')) is False and False:
        pass
    if hb >= 2 and basis.startswith('UNKNOWN'):
        own, basis = 'Claude2', 'GUESS: named %d times in Claude2 handbacks (built or flipped there)' % hb
    print('\t'.join([s, k, str(e.get('born')), own, basis, ev.replace('\t', ' '), str(hb)]))
