"""Q17 dead-code scan (report only). Fiction: a video game. Usage: python3 -I scan.py <tree> <outdir>"""
import os, re, sys, json, collections
T, OUT = sys.argv[1], sys.argv[2]
TEXT_EXT = {".gd", ".tscn", ".tres", ".json", ".godot", ".cfg", ".gdextension", ".gdshader", ".gdshaderinc", ".sh", ".bat", ".ps1", ".py", ".md", ".txt", ".import"}
files = {}
for dp, dn, fn in os.walk(T):
    dn[:] = [d for d in dn if d not in (".git", ".godot")]
    for f in fn:
        ext = os.path.splitext(f)[1]
        if ext in TEXT_EXT:
            p = os.path.join(dp, f)
            rel = "res://" + os.path.relpath(p, T).replace(os.sep, "/")
            try:
                files[rel] = open(p, encoding="utf-8", errors="replace").read()
            except Exception:
                pass
gd = sorted(k for k in files if k.endswith(".gd"))
RES = re.compile(r'res://[A-Za-z0-9_./\-]+')
# class_name map
cls = {}
for g in gd:
    m = re.search(r'^class_name\s+([A-Za-z_][A-Za-z0-9_]*)', files[g], re.M)
    if m:
        cls[m.group(1)] = g
cls_re = re.compile(r'\b(' + '|'.join(map(re.escape, cls)) + r')\b') if cls else None
def refs(f):
    txt = files[f]
    out = set()
    for r in RES.findall(txt):
        r = r.rstrip(".")
        if r in files:
            out.add(r)
    if f.endswith(".gd") and cls_re:
        for m in cls_re.findall(txt):
            if cls[m] != f:
                out.add(cls[m])
    return out
graph = {f: refs(f) for f in files}
def is_aux(f):
    return f.startswith("res://tests/") or f.startswith("res://tools/") or "/test" in f.split("res://")[1].split("/")[0]
roots_game = {"res://project.godot"}
roots_aux = {f for f in files if is_aux(f) and not f.endswith(".md")}
def reach(roots, skip_aux):
    seen, st = set(), list(roots)
    while st:
        f = st.pop()
        if f in seen:
            continue
        seen.add(f)
        for r in graph.get(f, ()):
            if skip_aux and is_aux(r):
                continue
            if r not in seen:
                st.append(r)
    return seen
game = reach(roots_game, True)
aux = reach(roots_aux, False)
# md files do not count as references (docs), but note them
md_ref = collections.defaultdict(list)
for f, t in files.items():
    if f.endswith(".md"):
        for r in RES.findall(t):
            md_ref[r.rstrip(".")].append(f)
rows = []
for g in gd:
    if is_aux(g):
        continue
    base = os.path.splitext(os.path.basename(g))[0]
    if g in game:
        cat = "GAME"
    elif g in aux:
        cat = "TEST_TOOL_ONLY"
    elif re.search(r'^extends\s+(SceneTree|MainLoop)\b', files[g], re.M):
        cat = "CLI_SCRIPT"   # run by --script from a launcher / by hand: not loaded by the game, not dead by definition
    elif "/astra/" in g or "/reference/" in g or "/candidates/" in g:
        cat = "UNREFERENCED_ART_DROP"   # code shipped inside an art/reference drop (Astra packages, candidates): never wired into the game
    else:
        cat = "UNREFERENCED"
    dyn = ""
    if cat != "GAME":
        # a dynamic path (built from strings) may still load it: does its folder or file stem appear in any game-reachable file's string?
        d = os.path.dirname(g)
        hits = [f for f in game if f != g and f.endswith(".gd") and (('"' + base + '.gd') in files[f] or (d + "/") in files[f] or (d + '"') in files[f])]
        dyn = "maybe dynamic: " + ", ".join(sorted(hits)[:3]) if hits else ""
    lines = files[g].count("\n") + 1
    rows.append((cat, g, lines, dyn, ", ".join(md_ref.get(g, [])[:2])))
# function scan over GAME files
VIRT = set("_ready _process _physics_process _input _unhandled_input _unhandled_key_input _shortcut_input _init _notification _draw _enter_tree _exit_tree _gui_input _initialize _finalize _get _set _get_property_list _to_string _integrate_forces _get_configuration_warnings _validate_property _property_can_revert _property_get_revert _can_drop_data _drop_data _get_drag_data _has_point _make_custom_tooltip _get_minimum_size _structured_text_parser _run _static_init _iter_init _iter_next _iter_get _input_event _mouse_enter _mouse_exit".split())
alltext = "\n".join(files.values())
tok = collections.Counter(re.findall(r'[A-Za-z_][A-Za-z0-9_]*', alltext))
funcs = []
for g in gd:
    if g not in game or is_aux(g):
        continue
    for m in re.finditer(r'^(?:static\s+)?func\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(', files[g], re.M):
        n = m.group(1)
        if n in VIRT:
            continue
        if tok[n] <= 1:
            funcs.append((g, n, files[g][:m.start()].count("\n") + 1))
os.makedirs(OUT, exist_ok=True)
cnt = collections.Counter(r[0] for r in rows)
with open(os.path.join(OUT, "files.tsv"), "w") as f:
    f.write("category\tfile\tlines\tdynamic_hint\tdocs_mention\n")
    for r in sorted(rows):
        f.write("\t".join(map(str, r)) + "\n")
with open(os.path.join(OUT, "functions.tsv"), "w") as f:
    f.write("file\tline\tfunction (name appears nowhere else in the tree)\n")
    for g, n, ln in sorted(funcs):
        f.write("%s\t%d\t%s\n" % (g, ln, n))
summ = {"gd_files_total": len(gd), "gd_non_test_tool": len(rows), "by_category": dict(cnt),
        "unreferenced_lines": sum(r[2] for r in rows if r[0] == "UNREFERENCED"), "art_drop_lines": sum(r[2] for r in rows if r[0] == "UNREFERENCED_ART_DROP"),
        "unreferenced_no_dynamic_hint": sum(1 for r in rows if r[0] == "UNREFERENCED" and not r[3]),
        "test_tool_only_lines": sum(r[2] for r in rows if r[0] == "TEST_TOOL_ONLY"),
        "dead_function_candidates": len(funcs), "class_names": len(cls)}
json.dump(summ, open(os.path.join(OUT, "summary.json"), "w"), indent=1)
print(json.dumps(summ, indent=1))
