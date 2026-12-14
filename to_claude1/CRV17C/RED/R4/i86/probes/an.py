import sys,re
rows=[]
for l in open(sys.argv[1]):
  m=re.match(r'R4D mc \(([^)]*)\) rot \(([^)]*)\) f (\d+) pf (\d+) frac ([\d.]+) seat \(([^)]*)\)',l)
  if not m: continue
  mc=[float(x) for x in m.group(1).split(',')]; rows.append((mc,m.group(2),int(m.group(3)),int(m.group(4)),float(m.group(5)),m.group(6)))
for i in range(2,len(rows)):
  if rows[i][2]-rows[i-1][2]!=1: print('--- new row'); continue
  d=[rows[i][0][k]-2*rows[i-1][0][k]+rows[i-2][0][k] for k in range(3)]
  j=sum(x*x for x in d)**.5*100
  if j>float(sys.argv[2]): print(i,'j%.1fcm'%j,rows[i][0],'rot',rows[i][1],'pf',rows[i][3],'dpf',rows[i][3]-rows[i-1][3],'frac',rows[i][4],'seat',rows[i][5])
