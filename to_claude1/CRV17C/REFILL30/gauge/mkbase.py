import json,copy
V='/mnt/project-files/CRV17C/STEP3_R1/v3/v33/'
rf=json.load(open('/root/w/s1/data/v68/ridgefix/props.json'))
mv=json.load(open(V+'moves_r1v33_nospokes.json'))['moves']; f4=json.load(open(V+'f4v2_r1v33.json'))['props']
P=copy.deepcopy(rf['props'])
for m in mv: P[m['i']].update(x=m['x'],y=m['y'],z=m['z'])
json.dump({'_comment':'today ridgefix props + F2 v33 moves (cloud test file)','props':P},open('/tmp/r30/v33/f2_v33.json','w'))
json.dump({'_comment':'F4 v33 props_add','props':f4},open('/tmp/r30/v33/f4_v33.json','w'))
json.dump({'_comment':'F2 v33 + F4 v33 (cloud test file)','props':P+f4},open('/tmp/r30/v33/base_f2f4_v33.json','w'))
print(len(mv),len(f4),len(P+f4))
