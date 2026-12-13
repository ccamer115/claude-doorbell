import json, sys
pj = json.load(open(sys.argv[1])); m = json.load(open(sys.argv[2]))
for mv in m['moves']:
    p = pj['props'][mv['i']]; assert abs(p['x'] - mv['from'][0]) < 0.01 and abs(p['z'] - mv['from'][1]) < 0.01
    p['x'], p['y'], p['z'] = mv['x'], mv['y'], mv['z']
json.dump(pj, open(sys.argv[3], 'w'))
