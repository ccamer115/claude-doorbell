"""rule_checks.py: written build rules turned into gate checks (12 Dec 2026). Fiction: a video game.

  python -I rule_checks.py native <source tree | cut build folder>
      Check 1. Every .gdextension has its .godot/extension_list.cfg line; its Windows library exists where the
      game looks (tree: the res:// path; build: beside the exe or in bin/); no native library inside the pck
      (Error 126, 12 Dec); every non-Windows DLL a library imports sits beside it. Load proof at run time:
      tests/rules/native_probe.gd (prints NATIVE-PROBE PASS only if every listed extension is loaded).
  python -I rule_checks.py watchdog <dir> [<dir> ...]
      Check 2. Every script in those folders that launches the game has a time limit that kills it.
      Exceptions: one line per file in rule_checks_allow.txt beside this tool, "relpath  # reason".
  python -I rule_checks.py boot <build folder> [--prev <previous build>] [--tree <source>] [--count <switch_count.json>]
      Check 3 (replaces PLAY_SAFE + off-identity, Costa 12 Dec, R-T30-28). Red if any .bat injects more
      non-off REACH_ settings than the same bat in the previous build, or the source reads more REACH_ switches than
      the last recorded count. Green rewrites the count, so it only goes down (target 0).
  python -I rule_checks.py selftest
      Every check seen red once on purpose, then green. No game needed.

Exit 0 = green, 1 = red. Lines start RULE-GREEN / RULE-RED.
"""
import base64, json, os, re, struct, sys, tempfile, zlib

HERE = os.path.dirname(os.path.abspath(__file__))
NATIVE_EXT = (".dll", ".so", ".dylib")
WIN_SYSTEM = re.compile(r"^(api-ms-win-|ext-ms-)|^(kernel32|user32|gdi32|advapi32|shell32|ole32|oleaut32|ws2_32|msvcrt|ucrtbase|ntdll|"
                        r"bcrypt|winmm|shlwapi|dbghelp|version|secur32|crypt32|iphlpapi|setupapi|comdlg32|imm32|dwmapi|dxgi|d3d\w*|"
                        r"opengl32|vulkan-1|psapi|userenv|winhttp|wininet|rpcrt4|powrprof|hid|dinput8|xinput\w*|avrt|mfplat)\.dll$", re.I)


class Report:
    def __init__(self, name):
        self.name, self.red = name, []

    def bad(self, msg):
        self.red.append(msg)

    def done(self, quiet=False):
        if not quiet:
            for m in self.red:
                print("RULE-RED %s: %s" % (self.name, m))
            if not self.red:
                print("RULE-GREEN %s" % self.name)
        return not self.red


# ---------- check 1: native extensions ----------
def pck_dir(path):
    """{res path: (offset, size)} from a Godot 4 pck (v3+, unencrypted), or None."""
    with open(path, "rb") as f:
        if f.read(4) != b"GDPC":
            return None
        ver = struct.unpack("<I", f.read(4))[0]
        f.read(12)
        flags, file_base, dir_off = struct.unpack("<IQQ", f.read(20))
        if ver < 3 or flags & 1:
            return None
        fb = file_base if flags & 2 else 0
        f.seek(dir_off)
        out = {}
        for _ in range(struct.unpack("<I", f.read(4))[0]):
            ln = struct.unpack("<I", f.read(4))[0]
            p = f.read(ln).rstrip(b"\0").decode("utf-8")
            off, size = struct.unpack("<QQ", f.read(16))
            f.read(20)
            out[p if p.startswith("res://") else "res://" + p] = (off + fb, size)
        return out


def pck_read(path, ent):
    with open(path, "rb") as f:
        f.seek(ent[0])
        return f.read(ent[1])


def pe_imports(path):
    """Imported DLL names of a PE file (normal + delay imports)."""
    d = open(path, "rb").read()
    pe = struct.unpack_from("<I", d, 0x3C)[0]
    if d[pe:pe + 4] != b"PE\0\0":
        raise ValueError("not a PE file")
    nsec, = struct.unpack_from("<H", d, pe + 6)
    optsz, = struct.unpack_from("<H", d, pe + 20)
    opt = pe + 24
    dd = opt + (112 if struct.unpack_from("<H", d, opt)[0] == 0x20B else 96)
    secs = [struct.unpack_from("<IIII", d, pe + 24 + optsz + 40 * i + 8) for i in range(nsec)]  # vsize, va, rawsize, rawptr

    def off(rva):
        for vs, va, rs, rp in secs:
            if va <= rva < va + max(vs, rs):
                return rva - va + rp
        raise ValueError("rva %x outside sections" % rva)

    def cstr(rva):
        o = off(rva)
        return d[o:d.index(b"\0", o)].decode("ascii", "replace")

    names = []
    for idx, size, name_at in ((1, 20, 12), (13, 32, 4)):
        rva, = struct.unpack_from("<I", d, dd + 8 * idx)
        if not rva:
            continue
        o = off(rva)
        while True:
            ent = d[o:o + size]
            if len(ent) < size or not any(ent):
                break
            names.append(cstr(struct.unpack_from("<I", ent, name_at)[0]))
            o += size
    return names


def parse_gdext(text):
    libs, sect = {}, None
    for ln in text.splitlines():
        ln = ln.split(";")[0].strip()
        if ln.startswith("["):
            sect = ln.strip("[]")
        elif sect == "libraries" and "=" in ln:
            k, v = ln.split("=", 1)
            libs[k.strip()] = v.strip().strip('"')
    return libs


def check_native(target):
    r = Report("native")
    target = os.path.abspath(target)
    is_tree = os.path.isfile(os.path.join(target, "project.godot"))
    exts, listed, in_pck = {}, None, []
    if is_tree:
        for root, dirs, names in os.walk(target):
            dirs[:] = [x for x in dirs if x != ".godot"]
            for nm in names:
                full = os.path.join(root, nm)
                if nm.endswith(".gdextension"):
                    exts["res://" + os.path.relpath(full, target).replace(os.sep, "/")] = open(full, encoding="utf-8", errors="replace").read()
        lp = os.path.join(target, ".godot", "extension_list.cfg")
        listed = open(lp, encoding="utf-8").read() if os.path.exists(lp) else ""

        def lib_at(res):
            p = os.path.join(target, res[6:].replace("/", os.sep))
            return p if os.path.isfile(p) else None
    else:
        pcks = [x for x in os.listdir(target) if x.lower().endswith(".pck")]
        if not pcks:
            r.bad("no project.godot and no .pck in %s" % target)
            return r.done()
        pck = os.path.join(target, pcks[0])
        ents = pck_dir(pck)
        if ents is None:
            r.bad("%s: not a readable Godot 4 pck (v3+, unencrypted)" % pcks[0])
            return r.done()
        for p, e in ents.items():
            if p.endswith(".gdextension"):
                exts[p] = pck_read(pck, e).decode("utf-8", "replace")
            if p.lower().endswith(NATIVE_EXT):
                in_pck.append(p)
        e = ents.get("res://.godot/extension_list.cfg")
        listed = pck_read(pck, e).decode("utf-8", "replace") if e else ""

        def lib_at(res):
            base = res.rsplit("/", 1)[-1]
            for p in (os.path.join(target, base), os.path.join(target, "bin", base)):
                if os.path.isfile(p):
                    return p
            return None
    for p in in_pck:
        r.bad("%s is packed inside the pck: Godot never looks beside the exe and Windows cannot load it (Error 126)" % p)
    lines = {x.strip() for x in listed.splitlines() if x.strip()}
    for res, text in sorted(exts.items()):
        if res not in lines:
            r.bad("%s has no line in .godot/extension_list.cfg: it never loads, the game falls back to slow GDScript silently" % res)
        win = {k: v for k, v in parse_gdext(text).items() if k.startswith("windows") and "x86_64" in k}
        if not win:
            r.bad("%s lists no windows x86_64 library" % res)
            continue
        found = [lib_at(v) for v in sorted(set(win.values()))]
        found = [x for x in found if x]
        if not found:
            r.bad("%s: none of its Windows libraries exist (%s)" % (res, ", ".join(sorted(set(win.values())))))
        for lib in found:
            try:
                deps = pe_imports(lib)
            except Exception as ex:
                r.bad("%s: cannot read imports (%s)" % (os.path.basename(lib), ex))
                continue
            here = {x.lower() for x in os.listdir(os.path.dirname(lib))}
            if not is_tree:
                here |= {x.lower() for x in os.listdir(target)}
            for dep in deps:
                if not WIN_SYSTEM.search(dep) and dep.lower() not in here:
                    r.bad("%s imports %s, which is not beside it or the exe (Error 126 on load)" % (os.path.basename(lib), dep))
    for x in sorted(lines - set(exts)):
        r.bad("extension_list.cfg names %s but that file is not in the %s" % (x, "tree" if is_tree else "pck"))
    print("native: %d extension(s) checked in %s" % (len(exts), "tree" if is_tree else "build"))
    return r.done()


# ---------- check 2: every runner has a watchdog ----------
SCRIPT_EXT = (".sh", ".py", ".ps1", ".bat", ".cmd")
LAUNCH = re.compile(r"(godot|ProjectReach\.exe|\bself\.exe\b|\$GODOT|%GODOT%|\bexe\b)", re.I)
LAUNCH_ARGS = re.compile(r"(--headless|--script\b|\"-s\"|'-s'|\s-s\s|--main-pack|--path\b|--fixed-fps)")
LIMIT_TOKENS = [re.compile(x) for x in (
    r"(^|[\s;&|(`])timeout\s+(-\w+\s+)*[\d$%{]",             # coreutils timeout N cmd
    r"\btimeout\s*=",                                         # python subprocess timeout=
    r"\b(run_one|v38_godot)\.sh\b", r"\brunrows\.py\b",       # shared wrappers (checked themselves)
    r"--timeout\b",
    r"-Timeout\b", r"WaitForExit\(\s*\d", r"Wait-Process\b.*-Timeout")]
KILL = re.compile(r"\b(kill|killpg|taskkill|Stop-Process|TerminateProcess|terminate)\b", re.I)
CLOCK = re.compile(r"(limit|deadline|elapsed|time\.time|monotonic|SECONDS|\$\(date)", re.I)


SAY = {".py": re.compile(r"^(print\(|\w+\.write\(|[rfb]?\"|[rfb]?')"), ".sh": re.compile(r"^(echo|printf|say)\b"),
       ".ps1": re.compile(r"(?i)^(write-host|write-output|echo)\b")}
PY_LAUNCH = re.compile(r"\b(subprocess|Popen|os\.system|os\.spawn|os\.exec)")


def code_lines(text, ext):
    out = []
    for ln in text.splitlines():
        s = ln.strip()
        if not s or (ext in (".sh", ".py", ".ps1") and s.startswith("#")) or (ext in (".bat", ".cmd") and re.match(r"(?i)(rem\b|::|@?echo\b)", s)):
            continue
        if ext in SAY and SAY[ext].match(s):   # a printed hint ("run godot --headless ...") is not a launch
            continue
        out.append(ln)
    return "\n".join(out)


def load_allow(path=None):
    path = path or os.path.join(HERE, "rule_checks_allow.txt")
    allow = {}
    if os.path.exists(path):
        for ln in open(path, encoding="utf-8"):
            if ln.strip() and not ln.startswith("#"):
                rel, _, why = ln.partition("#")
                allow[rel.strip().replace("\\", "/")] = why.strip()
    return allow


def check_watchdog(dirs, allow=None):
    r = Report("watchdog")
    allow = load_allow() if allow is None else allow
    n = 0
    for top in dirs:
        for root, _, names in os.walk(top):
            for nm in sorted(names):
                ext = os.path.splitext(nm)[1].lower()
                if ext not in SCRIPT_EXT:
                    continue
                full = os.path.join(root, nm)
                rel = os.path.relpath(full, top).replace(os.sep, "/")
                code = code_lines(open(full, encoding="utf-8", errors="replace").read(), ext)
                if not (LAUNCH.search(code) and LAUNCH_ARGS.search(code)) or (ext == ".py" and not PY_LAUNCH.search(code)):
                    continue
                n += 1
                if any(t.search(code) for t in LIMIT_TOKENS) or (KILL.search(code) and CLOCK.search(code)):
                    continue
                if rel in allow or nm in allow:
                    print("watchdog: allowed %s (%s)" % (rel, allow.get(rel) or allow.get(nm)))
                    continue
                r.bad("%s launches the game with no time limit that kills it (rule: kill past the limit, mark HUNG, move on)" % full)
    print("watchdog: %d launcher script(s) checked" % n)
    return r.done()


# ---------- check 3: boot settings + switch count only go down ----------
SET_RE = re.compile(r'^\s*set\s+"?(REACH_[A-Za-z0-9_]+)=([^"\r\n]*)', re.I | re.M)
OFF_VALUES = ("off", "0", "false", "no", "")
ENV_READ = re.compile(r'"(REACH_[A-Z0-9_]+)"')


def bat_counts(folder):
    """Per bat: REACH_ settings injected with a non-off value. Off lines (PLAY_SAFE's fallbacks) are not counted (rules_02, 12 Dec)."""
    out = {}
    for nm in sorted(os.listdir(folder)):
        if nm.lower().endswith(".bat"):
            vals = dict(SET_RE.findall(open(os.path.join(folder, nm), encoding="utf-8", errors="replace").read()))
            out[nm] = len([k for k, v in vals.items() if v.strip().lower() not in OFF_VALUES])
    return out


def switch_count(tree):
    found = set()
    for root, dirs, names in os.walk(tree):
        dirs[:] = [x for x in dirs if x not in (".godot", "tests")]
        for nm in names:
            if nm.endswith(".gd"):
                t = open(os.path.join(root, nm), encoding="utf-8", errors="replace").read()
                if "get_environment" in t:
                    found |= set(ENV_READ.findall(t))
    return found


def check_boot(build, prev=None, tree=None, count_path=None):
    r = Report("boot")
    now = bat_counts(build)
    before = bat_counts(prev) if prev and os.path.isdir(prev) else {}
    for b, n in now.items():
        if b in before and n > before[b]:
            r.bad("%s injects %d non-off REACH_ settings, the previous build's had %d (count may only go down)" % (b, n, before[b]))
        print("boot: %s injects %d non-off setting(s)%s" % (b, n, " (was %d)" % before[b] if b in before else ""))
    if tree:
        count_path = count_path or os.path.join(HERE, "switch_count.json")
        sw = switch_count(tree)
        last = json.load(open(count_path)) if os.path.exists(count_path) else None
        print("boot: source reads %d REACH_ switch(es)%s" % (len(sw), "" if last is None else " (last %d)" % last["count"]))
        if last is not None and len(sw) > last["count"]:
            new = sorted(sw - set(last.get("names", [])))
            r.bad("source reads %d REACH_ switches, last count was %d; new: %s" % (len(sw), last["count"], ", ".join(new[:12])))
        elif not r.red:
            json.dump({"count": len(sw), "names": sorted(sw)}, open(count_path, "w"), indent=0)
    return r.done()


# ---------- selftest ----------
DLL_WITH_DEP = ("eNrzjapgYGRgYGBhQAUODIRBBRDzye/iY9jCeVZxB6PPWcWQjMxihYKi/PSixFyF5MS8vPwShaRUhaLSPIXMPAUX/2CF3PyUVD0V"
                "BoYAVwaGlDZmhsNvZLJh5n1gUFLgZuJjYGBCc5AAmGxghLGB8mxQKTZkB0P1MDEkMMI0wShMPpSpwMAQBKSCgLQNsucMGBgkGCgH"
                "GxTAVuAEeiWpFSVAOgzJb+iRAdSfoFeUkliSCJRihAiA1bFhxJmDXgFEnQTUD2B1HJjqGEbBKAACj+Y3Gi/MgYwXTkBigkfzEY3D"
                "aWlpevzyLTB5CZ9OFxWBzhAVHo9OHpUdjGDRIxKHz4DAf9UsYKo9Awfo/FEwuAFyWtAAliug2IVhUyDfEohtgbg8syQjPiW1QC8l"
                "JwdcUNmDS7Wi1MTkjPji/JyUzNSi+My8zBKGCUjF3R0FSAm4AEnsOZB9AGeReAFN5poCafIMDGn5+UAyKbGIISczKVlbG+xib9cg"
                "P1cfYyMwhxFYiLIAkzuYVhrhBQAwKkWA+AuongLS1kD8R2G0XBwpAAA2pL3n")
DLL_SYS_ONLY = ("eNrzjapgYGRgYGBhQAUODIRBBRDzye/iY9jCeVZxB6PPWcWQjMxihYKi/PSixFyF5MS8vPwShaRUhaLSPIXMPAUX/2CF3PyUVD0V"
                "BoYAVwaGlDZmhsNvZLJh5n1gUFLgZuJjYGBCc5AAmGxghLGB8mxQKTZkB0P1MDEkMMI0wShMPpSpwMAQBKSCgLQGsucMGBh4GCgH"
                "ExRQrMQAeiWpFSVAWgzJb+iRATQiQa8oJbEkkYFhD1QArI4NI84c9Aog6nigfgCr48BUxzAKRgEQeDS/0XjBDkqoHs1HNA6f+a9a"
                "BUyFZ0bBCAHIaUEDWK6AylgYNgXyLYHYFoiLK4vj8/NyKvVScnLABZU9qBBiKEpNTM6IL87PSclMLYrPzMssYWhQQJi4TAFSAuIG"
                "CxTw8xkYkhKLGLxdg/xcfYyNILYzsjAysDiN5l2qAGBU8gPxFoXRoBiJAABcy8zA")


def _dll(blob):
    return zlib.decompress(base64.b64decode(blob))


def selftest():
    t = tempfile.mkdtemp(prefix="rulecheck_")
    fails = []

    def expect(name, ok, want, needle=""):
        out_red = not ok
        if out_red != (want == "RED"):
            fails.append("%s: wanted %s" % (name, want))
        print("selftest %-44s %s%s" % (name, "RED" if out_red else "GREEN", "  (as meant)" if out_red == (want == "RED") else "  <-- WRONG"))

    # check 1, tree form
    tree = os.path.join(t, "tree")
    os.makedirs(os.path.join(tree, "bin"))
    os.makedirs(os.path.join(tree, ".godot"))
    open(os.path.join(tree, "project.godot"), "w").write("[application]\n")
    open(os.path.join(tree, "bin", "rs.gdextension"), "w").write(
        '[configuration]\nentry_symbol="x"\n[libraries]\nwindows.debug.x86_64 = "res://bin/rs.dll"\n')
    open(os.path.join(tree, "bin", "rs.dll"), "wb").write(_dll(DLL_SYS_ONLY))
    lst = os.path.join(tree, ".godot", "extension_list.cfg")
    open(lst, "w").write("")
    expect("native: extension not listed", check_native(tree), "RED")
    open(lst, "w").write("res://bin/rs.gdextension\n")
    expect("native: listed, sys-only imports", check_native(tree), "GREEN")
    open(os.path.join(tree, "bin", "rs.dll"), "wb").write(_dll(DLL_WITH_DEP))
    expect("native: imports libc++.dll, not beside it", check_native(tree), "RED")
    open(os.path.join(tree, "bin", "libc++.dll"), "wb").write(b"x")
    expect("native: libc++.dll beside it", check_native(tree), "GREEN")
    os.remove(os.path.join(tree, "bin", "rs.dll"))
    expect("native: library file missing", check_native(tree), "RED")
    # check 1, build form (pck with the dll packed inside = the 12 Dec Error 126)
    build = os.path.join(t, "build")
    os.makedirs(build)

    def mkpck(files):
        body, dirents = b"", []
        hdr_len = 4 + 16 + 20 + 16 * 4
        for p, data in files.items():
            dirents.append((p, hdr_len + len(body), len(data)))
            body += data
        d = struct.pack("<I", len(dirents))
        for p, o, n in dirents:
            b = p.encode() + b"\0" * ((-len(p)) % 4 or 4)
            d += struct.pack("<I", len(b)) + b + struct.pack("<QQ", o, n) + b"\0" * 16 + struct.pack("<I", 0)
        head = b"GDPC" + struct.pack("<4I", 3, 4, 7, 2) + struct.pack("<IQQ", 0, 0, hdr_len + len(body)) + b"\0" * 64
        open(os.path.join(build, "ProjectReach.pck"), "wb").write(head + body + d)

    gdx = b'[libraries]\nwindows.release.x86_64 = "res://bin/rs.dll"\n'
    mkpck({"res://bin/rs.gdextension": gdx, "res://.godot/extension_list.cfg": b"res://bin/rs.gdextension\n",
           "res://bin/rs.dll": _dll(DLL_SYS_ONLY)})
    expect("native: dll packed inside the pck", check_native(build), "RED")
    mkpck({"res://bin/rs.gdextension": gdx, "res://.godot/extension_list.cfg": b"res://bin/rs.gdextension\n"})
    open(os.path.join(build, "rs.dll"), "wb").write(_dll(DLL_SYS_ONLY))
    expect("native: dll beside the exe", check_native(build), "GREEN")
    # check 2
    wd = os.path.join(t, "runners")
    os.makedirs(wd)
    open(os.path.join(wd, "bad.sh"), "w").write('#!/bin/bash\n# timeout 600 is what we want\n"$GODOT" --headless --script res://tests/x.gd\n')
    expect("watchdog: launcher with no limit", check_watchdog([wd], allow={}), "RED")
    expect("watchdog: same file on the allow list", check_watchdog([wd], allow={"bad.sh": "test"}), "GREEN")
    open(os.path.join(wd, "bad.sh"), "w").write('#!/bin/bash\ntimeout 600 "$GODOT" --headless --script res://tests/x.gd || echo HUNG\n')
    open(os.path.join(wd, "py.py"), "w").write('import subprocess\nsubprocess.run([exe, "--headless", "-s", "x.gd"], timeout=lim)\n')
    open(os.path.join(wd, "loop.py"), "w").write('p = Popen([godot, "--headless"])\nif time.time() - t0 > limit:\n    os.killpg(p.pid, 9)\n')
    expect("watchdog: timeout / timeout= / kill past limit", check_watchdog([wd], allow={}), "GREEN")
    # check 3
    a, b = os.path.join(t, "A"), os.path.join(t, "B")
    os.makedirs(a)
    os.makedirs(b)
    open(os.path.join(a, "PLAY.bat"), "w").write('@echo off\nset "REACH_X_V67=on"\nset "REACH_Y_V68=on"\n')
    open(os.path.join(b, "PLAY.bat"), "w").write('@echo off\nset "REACH_X_V67=on"\nset "REACH_Y_V68=on"\nset "REACH_Z_V69=on"\n')
    expect("boot: new build injects one more setting", check_boot(b, prev=a), "RED")
    expect("boot: fewer settings than before", check_boot(a, prev=b), "GREEN")
    open(os.path.join(b, "PLAY.bat"), "w").write('@echo off\nset "REACH_X_V67=on"\nset "REACH_Y_V68=on"\nset "REACH_W_V60=off"\nset "REACH_Q_V60=0"\n')
    expect("boot: only extra off lines (PLAY_SAFE style)", check_boot(b, prev=a), "GREEN")
    src = os.path.join(t, "src")
    os.makedirs(src)
    cnt = os.path.join(t, "count.json")
    open(os.path.join(src, "a.gd"), "w").write('var on = OS.get_environment("REACH_X_V67") == "on"\n')
    expect("boot: first switch count recorded", check_boot(a, tree=src, count_path=cnt), "GREEN")
    open(os.path.join(src, "b.gd"), "w").write('var z = OS.get_environment("REACH_NEW_V70") == "on"\n')
    expect("boot: a new switch appears in the code", check_boot(a, tree=src, count_path=cnt), "RED")
    os.remove(os.path.join(src, "b.gd"))
    os.remove(os.path.join(src, "a.gd"))
    expect("boot: switch folded into plain code", check_boot(a, tree=src, count_path=cnt), "GREEN")
    assert json.load(open(cnt))["count"] == 0
    import shutil
    shutil.rmtree(t, ignore_errors=True)
    print("SELFTEST", "FAIL: " + "; ".join(fails) if fails else "GREEN")
    return not fails


def main(argv):
    if not argv or argv[0] in ("-h", "--help"):
        print(__doc__)
        return 2
    cmd, rest = argv[0], argv[1:]
    if cmd == "selftest":
        return 0 if selftest() else 1
    if cmd == "native" and len(rest) == 1:
        return 0 if check_native(rest[0]) else 1
    if cmd == "watchdog" and rest:
        return 0 if check_watchdog(rest) else 1
    if cmd == "boot" and rest:
        kw, i = {}, 1
        while i < len(rest):
            kw[{"--prev": "prev", "--tree": "tree", "--count": "count_path"}[rest[i]]] = rest[i + 1]
            i += 2
        return 0 if check_boot(rest[0], **kw) else 1
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
