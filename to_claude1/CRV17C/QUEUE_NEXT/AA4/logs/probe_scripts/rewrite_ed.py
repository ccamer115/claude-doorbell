import re,sys
p1=re.compile(r'(\.get\([^()]*(?:\([^()]*\))?[^()]*, )\{\}(\)\.(?:get|has)\()')
p2=re.compile(r'(\.get\([^()]*, )\{\}(\) as Dictionary\)\.(?:get|has)\()')
files=set()
for fn in sys.argv[1:]:
    src=open(fn).read().split('\n'); ch=False
    for i,l in enumerate(src):
        if l.lstrip().startswith('#') or l.lstrip().startswith('const '): continue
        rep=lambda m:m.group(1)+'preload("res://tests/_aa4/edc.gd").e("%s:%d")'%(fn,i+1)+m.group(2)
        n=p2.sub(rep,p1.sub(rep,l))
        if n!=l: src[i]=n; ch=True
    if ch: open(fn,'w').write('\n'.join(src)); files.add(fn)
print("\n".join(sorted(files)))
