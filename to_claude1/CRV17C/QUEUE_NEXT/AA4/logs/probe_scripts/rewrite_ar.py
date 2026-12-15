import re,sys
p=re.compile(r'(?<=[ (])in \[([^\[\]]*)\]')
for fn in sys.argv[1:]:
    src=open(fn).read().split('\n'); ch=False
    for i,l in enumerate(src):
        s=l.lstrip()
        if s.startswith('#') or s.startswith('const ') or s.startswith('for ') : continue
        n=p.sub(lambda m:'in preload("res://tests/_aa4/arc.gd").a("%s:%d", [%s])'%(fn,i+1,m.group(1)),l)
        if n!=l: src[i]=n; ch=True
    if ch: open(fn,'w').write('\n'.join(src)); print(fn)
