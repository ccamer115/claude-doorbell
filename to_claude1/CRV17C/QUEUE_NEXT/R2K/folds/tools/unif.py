# unif.py <file> <exact if-line text (stripped)> [comment]: drop an `if X:` line and dedent its block by one tab (no else allowed)
import sys
p,cond=sys.argv[1],sys.argv[2]; com=sys.argv[3] if len(sys.argv)>3 else ''
L=open(p).read().split('\n')
idx=[i for i,l in enumerate(L) if l.strip()==cond or (cond.startswith('if ') and l.strip().startswith(cond+' ') and l.strip()[len(cond):].lstrip().startswith('#'))]
if len(sys.argv)>4 and sys.argv[4]=='--first': idx=idx[:1]
assert len(idx)==1,(p,cond,idx)
i=idx[0]; ind=len(L[i])-len(L[i].lstrip('\t'))
j=i+1; out=[]
while j<len(L) and (L[j].strip()=='' or len(L[j])-len(L[j].lstrip('\t'))>ind):
    out.append(L[j][1:] if L[j].startswith('\t') else L[j]); j+=1
assert not (j<len(L) and L[j].strip().startswith(('else','elif'))),'has else'
# trailing blank lines stay
if not com and '#' in L[i]: com=L[i].split('#',1)[1].strip()
head=['\t'*ind+'# '+com] if com else []
L=L[:i]+head+out+L[j:]
open(p,'w').write('\n'.join(L))
print('unif',p,i+1,'lines',len(out))
