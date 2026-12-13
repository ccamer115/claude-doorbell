import pickle,json,sys
d=pickle.load(open('/tmp/t1/today/ring.pkl','rb')); m=json.load(open(sys.argv[1]))['moves']
mv={(round(a['from'][0],2),round(a['from'][1],2)):(a['x'],a['z']) for a in m}
hit=0
for p in d['rocks']:
    k=(round(p['x'],2),round(p['z'],2))
    if k in mv: p['x'],p['z']=mv[k]; hit+=1
co=[]; h2=0
for x,z,h in d['coverobj']:
    k=(round(x,2),round(z,2))
    if k in mv: x,z=mv[k]; h2+=1
    co.append((x,z,h))
d['coverobj']=co; print('moved rocks',hit,'cover',h2,'of',len(m))
pickle.dump(d,open(sys.argv[2],'wb'))
