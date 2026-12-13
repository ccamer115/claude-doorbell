# AA1 ruling 20:17Z gauge row: Beetle-size walkers (scarab grid, AA1 nav_walk) reach Anvil on >= 5 of 16 bearings from >= 3 sides,
# 0 stuck, and the north entry (compass 315-45) stays open. Sides = compass quadrants N 315-45, E 45-135, S 135-225, W 225-315.
# usage: python3 -I beetle_row.py <walk.json>     exit 0 PASS / 1 FAIL. Fiction: a video game.
import json, sys
W=[w for w in json.load(open(sys.argv[1]))['walkers'] if w['mover']=='beetle_walker']
ok=[w for w in W if w['result']=='ok']; stuck=[w for w in W if w['result']=='stuck']
def side(b): return 'N' if (b>=315 or b<45) else 'E' if b<135 else 'S' if b<225 else 'W'
sides=sorted(set(side(w['bearing']) for w in ok)); north=[w for w in ok if side(w['bearing'])=='N']
good=len(ok)>=5 and len(sides)>=3 and not stuck and len(north)>=1
print('BEETLEROW reach %d/16 from sides %s (%d), stuck %d, north entry open on %d bearings -> %s' % (len(ok),''.join(sides),len(sides),len(stuck),len(north),'PASS' if good else 'FAIL'))
print('BEETLEROW per bearing: '+' '.join('%g:%s' % (w['bearing'], ('%.2fx' % w['ratio']) if w['result']=='ok' else w['result'].split(':')[0]) for w in W))
sys.exit(0 if good else 1)
