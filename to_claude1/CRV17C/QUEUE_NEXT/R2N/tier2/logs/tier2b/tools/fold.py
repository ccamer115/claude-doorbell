#!/usr/bin/env python3
# usage: fold.py FILE LINE MODE [MATCH]
#  MODE ret    : `if COND:` whose body ends with a return; body dedented (bare trailing `return` dropped), rest of the enclosing block deleted
#  MODE if     : `if COND:` (no else); body dedented, nothing else changes
#  MODE ifelse : `if COND:` ... `else:` ...; if-body dedented, else-body deleted
#  MODE drop   : `if COND:` whose body is dead (COND always false); the if and its body deleted
import sys
path, ln, mode = sys.argv[1], int(sys.argv[2]), sys.argv[3]
match = sys.argv[4] if len(sys.argv) > 4 else None
L = open(path, encoding="utf-8").read().split("\n")
i = ln - 1
line = L[i]
if match and match not in line:
    sys.exit("MATCH FAIL %s:%d %r" % (path, ln, line))
def ind(s):
    return len(s) - len(s.lstrip("\t"))
def blank(s):
    return s.strip() == ""
base = ind(line)
assert line.lstrip().startswith("if "), line
c = line.find("#")
comment = line[c:] if c >= 0 else ""
# body
j = i + 1
while j < len(L) and (blank(L[j]) or ind(L[j]) > base):
    j += 1
# trim trailing blanks from body
k = j
while k > i + 1 and blank(L[k - 1]):
    k -= 1
body = L[i + 1:k]
tail_blank = L[k:j]
ded = [s[1:] if s.startswith("\t") else s for s in body]
cm = ["\t" * base + comment] if comment else []
if mode == "drop":
    new = []
    rest_start = j
    L[i:rest_start] = new
elif mode == "if":
    L[i:k] = cm + ded
elif mode == "ifelse":
    assert j < len(L) and ind(L[j]) == base and L[j].strip().startswith("else:"), L[j]
    e = j + 1
    while e < len(L) and (blank(L[e]) or ind(L[e]) > base):
        e += 1
    ee = e
    while ee > j + 1 and blank(L[ee - 1]):
        ee -= 1
    L[i:ee] = cm + ded
elif mode == "ret":
    last = ded[-1].strip()
    assert last.startswith("return"), ded[-1]
    if last == "return":
        ded = ded[:-1]
    # delete rest of enclosing block
    e = j
    assert base == 1, "ret mode only at function top level"
    while e < len(L) and (blank(L[e]) or ind(L[e]) >= base):
        e += 1
    ee = e
    while ee > j and blank(L[ee - 1]):
        ee -= 1
    removed = L[j:ee]
    L[i:ee] = cm + ded
    sys.stderr.write("removed %d legacy lines after the block\n" % len(removed))
else:
    sys.exit("bad mode")
open(path, "w", encoding="utf-8").write("\n".join(L))
print("OK", path, ln, mode)
