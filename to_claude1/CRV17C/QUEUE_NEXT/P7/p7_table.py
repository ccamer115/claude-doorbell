import json, sys
root = sys.argv[1]
V = json.load(open(root + '/data/v67/survival_waves.json'))['values']
WV = json.load(open(root + '/data/v70/wavevar.json'))['values']
WM = json.load(open(root + '/data/v70/wavemix.json')).get('values', {})
def sec(t): m, s = t.split(':'); return int(m) * 60 + int(s)
mill_load = 6  # wavemix Millipede load (2 Highborn + 4 Grubs) per the wavevar doc
def rows(diff):
    waves = V['waves'] if diff == 'standard' else V['difficulty']['hard']['waves']
    out = {}
    for w in waves:
        t = sec(w['at'])
        r = out.setdefault(t, {'inf': 0, 'elite': 0, 'ships': 0, 'beetles': 0, 'bombers': 0, 'tanks': 0, 'mill': 0, 'note': ''})
        n = sum(w.get('load', {}).values()) * w.get('ships', 0)
        r['inf'] += n; r['elite'] += w.get('load', {}).get('cov_elite', 0) * w.get('ships', 0); r['ships'] += w.get('ships', 0)
        r['beetles'] += w.get('beetles', 0); r['bombers'] += w.get('bombers', 0)
        if 'warn' in w: r['note'] = 'warning: ' + w['warn']
    for x in WV[diff]:
        t = sec(x['at'])
        r = out.setdefault(t, {'inf': 0, 'elite': 0, 'ships': 0, 'beetles': 0, 'bombers': 0, 'tanks': 0, 'mill': 0, 'note': ''})
        r['tanks'] += x.get('tanks', 0); r['mill'] += x.get('transports', 0)
    return dict(sorted(out.items()))
def mmss(t): return '%d:%02d' % (t // 60, t % 60)
for diff in ('standard', 'hard'):
    R = rows(diff)
    print('\n### %s: every wave as the data has it today (troops = ships x load; a Millipede adds %d troops)' % (diff, mill_load))
    print('| at | gap since last | Cicadas | troops (Highborn) | Millipedes | troops total | Beetles | Dragonflies | Bombardiers | note |')
    print('|--:|--:|--:|--:|--:|--:|--:|--:|--:|:--|')
    last = None; tot = 0; per_min = {}
    for t, r in R.items():
        tt = r['inf'] + r['mill'] * mill_load
        tot += tt
        per_min.setdefault(t // 60, [0, 0])
        per_min[t // 60][0] += tt; per_min[t // 60][1] += r['beetles'] + r['bombers'] + r['tanks'] + r['mill']
        print('| %s | %s | %d | %d (%d) | %d | %d | %d | %d | %d | %s |' % (mmss(t), mmss(t - last) if last is not None else '-', r['ships'], r['inf'], r['elite'], r['mill'], tt, r['beetles'], r['bombers'], r['tanks'], r['note']))
        last = t
    gaps = [b - a for a, b in zip(list(R)[:-1], list(R)[1:])]
    print('\n%s totals 0:00-18:00: %d troops, %d Beetles, %d Dragonflies, %d Bombardiers, %d Millipedes; wave gaps min %s max %s mean %s' % (
        diff, tot, sum(r['beetles'] for r in R.values()), sum(r['bombers'] for r in R.values()), sum(r['tanks'] for r in R.values()), sum(r['mill'] for r in R.values()),
        mmss(min(gaps)), mmss(max(gaps)), mmss(int(sum(gaps) / len(gaps)))))
    print('per minute (troops / vehicles+flyers arriving): ' + ', '.join('%d:%s/%s' % (m, v[0], v[1]) for m, v in sorted(per_min.items())))
