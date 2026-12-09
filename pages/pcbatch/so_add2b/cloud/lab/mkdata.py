"""ADD2b data: ADD2's vulture_e2_open_v68.json + the "shottri" set (shellopen.gd uses it with shottri_v68 on), and the shot mesh. Fiction: a video game."""
import json, sys, subprocess
src = '/home/user/w/shell/add2/stage/vulture_e2_open_v68.json'
d = json.loads(open(src).read())
d['shottri'] = {'_doc': 'ADD2b (shottri_v68 on, no lab control): shots go to the shot-only body (fps/v68/shottri/shottri.gd) and skip this shell, so the shell serves walking, driving and cameras: part 7 back to SHELLOPEN\'s 29 ramp-down pieces, the side pods 22/23 whole (no always pieces), parts 7/8 whole with the ramp up (no notches), no ramp plate shapes. 88 shapes ramp down, the 31 parts ramp up.',
                'replace_swap': d['lab']['oldp7']['replace_swap'], 'always_off': [22, 23], 'up_off': [7, 8], 'add_off': True}
d['lab']['add1'] = {'_doc': 'lab only (the perf row): ADD1\'s shell = ADD1\'s pods (ramp down only), part 7 as ADD1, no ramp-up notches.',
                    'always_off': d['lab']['add1pods']['always_off'], 'replace_add': d['lab']['add1pods']['replace_add'], 'replace_swap': d['lab']['oldp7']['replace_swap'], 'up_off': [7, 8]}
out = sys.argv[1]
json.dump(d, open(out + '/data/v68/shellopen/vulture_e2_open_v68.json', 'w'), separators=(',', ':'))
subprocess.run(['python3', '-I', '/home/user/w/shell/add2b/mkmesh.py', out + '/data/v68/shottri/vulture_e2_shot_v68.json'], check=True)
