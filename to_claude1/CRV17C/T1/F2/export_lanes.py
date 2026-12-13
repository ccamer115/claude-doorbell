import pickle, json, sys
B = 2600.0; out = json.load(open(sys.argv[2])) if len(sys.argv) > 3 else {'lanes': []}
for pk in sys.argv[1].split(','):
    d = pickle.load(open(pk, 'rb'))
    for c in d['lanes']['wraith']['corridors']:
        p = c['path']; out['lanes'].append({'bearings_deg': c['bearings_deg'], 'src': pk, 'pts': [[round(-B + 4 * int(j), 1), round(-B + 4 * int(i), 1)] for i, j in p[::2]]})
out['_comment'] = 'Wraith-class least-cost tank paths around Anvil (P2 ring.py on Rim v4 height), world x/z metres; union of the lanes on today\'s props and on each ringstrip iteration (lanes move when rocks move). Input of tools/desert/ringstrip.py.'
json.dump(out, open(sys.argv[-1], 'w')); print(len(out['lanes']))
