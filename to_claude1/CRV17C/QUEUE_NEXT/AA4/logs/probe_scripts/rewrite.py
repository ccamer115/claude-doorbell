import re,sys
pat=re.compile(r'(?<![A-Za-z_])load\("(res://[^"]+)"\)')
for fn in sys.argv[1:]:
    src=open(fn).read().split('\n')
    out=[]
    for i,l in enumerate(src):
        s=l.lstrip()
        if s.startswith('#') or s.startswith('const ') or 'static var' in l:
            out.append(l); continue
        out.append(pat.sub(lambda m:'preload("res://tests/_aa4/ldc.gd").ld("%s", "%s:%d")'%(m.group(1),fn,i+1),l))
    open(fn,'w').write('\n'.join(out))
