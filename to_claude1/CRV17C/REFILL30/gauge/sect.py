import json,sys,math,collections
R=json.load(open(sys.argv[1]+'/rays.json'))
def sec(x,z):
    g=math.degrees(math.atan2(z,x))%360
    return 'A' if 225<=g<315 else 'B' if (g>=315 or g<30) else 'C' if g<80 else 'D' if g<140 else 'E'
N=collections.Counter(); L=collections.Counter()
for r in R:
    s=sec(r[2],r[3]); N[s]+=1; L[s]+=r[5]>400
tot=len(R); lt=sum(L.values()); ex=lt-0.12*tot
print('long %d of %d = %.3f; excess over 0.12 = %.0f rays'%(lt,tot,lt/tot,ex))
for s in sorted(N): print(s,'spots-rays',N[s],'long',L[s],'share %.3f'%(L[s]/N[s]))
na=[s for s in N if s!='A']; print('without A: %.3f'%(sum(L[s] for s in na)/sum(N[s] for s in na)))
