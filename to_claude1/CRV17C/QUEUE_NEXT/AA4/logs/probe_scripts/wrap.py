# AA4 scratch: wrap GDScript funcs with alloc-count probes. usage: wrap.py file func [func...]
import re, sys
p = sys.argv[1]; s = open(p).read()
for fn in sys.argv[2:]:
    m = re.search(r'^(static )?func ' + re.escape(fn) + r'\((.*?)\)( -> ([\w\[\]]+))?:[^\n]*\n', s, re.M)
    assert m, fn
    static, args, ret = m.group(1) or "", m.group(2), m.group(4)
    names = [a.split(":")[0].split("=")[0].strip() for a in args.split(",") if a.strip()]
    hdr = re.sub(r':[ \t]*#[^\n]*\n$', ':\n', m.group(0))
    new_hdr = hdr.replace("func " + fn + "(", "func " + fn + "_aa4(", 1)
    call = fn + "_aa4(" + ", ".join(names) + ")"
    key = p.split("/")[-1].replace(".gd", "") + "." + fn
    body = '\tvar _mc = preload("res://tests/_aa4/mc.gd"); var _m0: int = _mc.n()\n'
    if ret and ret != "void":
        body += "\tvar _r = " + call + "\n\t_mc.add(\"" + key + "\", _mc.n() - _m0)\n\treturn _r\n"
    else:
        body += "\t" + call + "\n\t_mc.add(\"" + key + "\", _mc.n() - _m0)\n"
    wrapper = hdr + body + "\n\n"
    s = s[:m.start()] + wrapper + new_hdr + s[m.end():]
open(p, "w").write(s)
print("wrapped", p, sys.argv[2:])
