#!/usr/bin/env python3
# usage: rmfunc.py FILE NAME [NAME...]: delete top-level `func NAME(` / `static func NAME(` with its body, its directly preceding ## doc lines, and one following blank run
import sys, re
p = sys.argv[1]
L = open(p, encoding="utf-8").read().split("\n")
for name in sys.argv[2:]:
    idx = [i for i, l in enumerate(L) if re.match(r"^(static )?func %s\(" % re.escape(name), l)]
    assert len(idx) == 1, (name, idx)
    i = idx[0]
    s = i
    while s > 0 and L[s - 1].startswith("##"):
        s -= 1
    j = i + 1
    while j < len(L) and (L[j].strip() == "" or L[j].startswith("\t") or (not re.match(r"^(static func|func|var|const|static var|##|#|class|signal|enum|@)", L[j]) and not L[j].startswith(("\t", " ")) and L[j].strip() != "" and False)):
        j += 1
    # also swallow column-0 continuation lines of multi-line strings? refuse instead
    k = j
    while k > i + 1 and L[k - 1].strip() == "":
        k -= 1
    # keep one blank-run separation: remove trailing blanks after body too
    e = k
    while e < len(L) and L[e].strip() == "":
        e += 1
    body = L[i:k]
    assert not any(l and not l.startswith("\t") for l in body[1:]), ("column-0 line inside", name)
    del L[s:e]
    print("removed", name, k - s, "lines")
open(p, "w", encoding="utf-8").write("\n".join(L))
