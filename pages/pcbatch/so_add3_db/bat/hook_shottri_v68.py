"""SHOTTRI_V68 hooks (SHELLOPEN ADD2b, Claude2, 9 Dec 2026; Claude1 07:38Z: one source of truth, every shot query that ORs VehFix's 128 also applies
VehFix.shot_exclusions(); airdmg zone_of hook). Fiction: a video game. 19 hook points in 14 files:
  fps/v58/vehfix_v58.gd     + shot_exclusions(ex) next to shot_mask() (8 lines: ex + the crafts whose rounds go to their shot-only hull)
  15 shot queries            their exclude list wrapped in VehFix.shot_exclusions(...) (director hitscan + bolts, host_shots, rifle x2, arms x3, hog,
                             vehicle gun, hudc aim_ray (vehicle aim), crew; and the 3 that did not OR 128: combat.gd bolts, craftguns, survival baseguns
                             now OR shot_mask() too)
  airdmg zone_of / piece_local, craftw1 loader zone_of   one line each: a shape index >= 1024 is a triangle of the shot-only hull (shottri.gd answers)
usage: python -I hook_shottri_v68.py <TREE> --check | --apply | --remove [--only <site>] [--skip <site>]
--check   per site: present / absent / BAD; exit 0 all present, 1 some absent, 2 any BAD.
--apply   adds every absent hook; ALL OR NOTHING: if any site is BAD, nothing is written. Keeps each file's line endings and every other byte.
          Writes hook_shottri_v68.put_back.json next to this tool (per file: sha before the first hook = 'master', and after).
--remove  takes every hook out (each file's sha then compared with 'master'). --only / --skip <site> limit a run to / leave out one site (the lab red
          removes one hook with --remove --only rifle_hit; --apply puts it back)."""
import sys, os, json, hashlib
VF = 'load("res://fps/v58/vehfix_v58.gd")'
ST = 'load("res://fps/v68/shottri/shottri.gd")'
M = '   # SHOTTRI_V68'
def L(name, rel, key, old, new):
    return {"name": name, "rel": rel, "kind": "line", "key": key, "old": old, "new": new}
def I(name, rel, after, lines):
    return {"name": name, "rel": rel, "kind": "insert", "after": after, "lines": lines}
SITES = [
    I("vehfix_def", "fps/v58/vehfix_v58.gd", ["static func shot_mask() -> int:", "return SHOT_LAYER if on() else 0"], [
        "",
        "",
        "## SHOTTRI_V68 (SHELLOPEN ADD2b, Claude2 9 Dec 2026): the exclude list every shot query passes along with shot_mask(): ex plus the crafts whose",
        "## rounds go to their shot-only hull (fps/v68/shottri/shottri.gd); with shottri_v68 off (or no such craft) ex itself.",
        "static var _shottri = null",
        "static func shot_exclusions(ex = []) -> Array:",
        "\tif _shottri == null:",
        "\t\t_shottri = " + ST,
        "\treturn _shottri.exclusions(ex)"]),
    L("director_hitscan", "fps/merge02/director.gd", "origin + dir * rng_range, MASK_SHOT | VehFix.shot_mask(),", "_shot_exclusions(shooter))", "VehFix.shot_exclusions(_shot_exclusions(shooter)))"),
    L("director_bolts", "fps/merge02/director.gd", "create(a, e, MASK_SHOT | VehFix.shot_mask(),", "VehFix.shot_mask(), ex)", "VehFix.shot_mask(), VehFix.shot_exclusions(ex))"),
    L("host_shots", "fps/merge021/host_shots.gd", "origin + dir * MAX_RANGE, MASK_WORLD | VehFix.shot_mask()", "MASK_WORLD | VehFix.shot_mask())", "MASK_WORLD | VehFix.shot_mask(), VehFix.shot_exclusions([]))"),
    L("rifle_aim", "fps/weapons/rifle.gd", "origin,origin+direction*400,1|4|8|32|VehFix.shot_mask(),", "VehFix.shot_mask(),exclusions)", "VehFix.shot_mask(),VehFix.shot_exclusions(exclusions))"),
    L("rifle_hit", "fps/weapons/rifle.gd", "muzzle_position,end+direction*0.04,1|4|8|32|VehFix.shot_mask(),", "VehFix.shot_mask(),exclusions)", "VehFix.shot_mask(),VehFix.shot_exclusions(exclusions))"),
    L("arms_hit", "fps/v58/arms_v58.gd", "Recovery.ray(space, pos, to, MASK | VehFix.shot_mask(),", "VehFix.shot_mask(), excl)", "VehFix.shot_mask(), VehFix.shot_exclusions(excl))"),
    L("arms_wall", "fps/v58/arms_v58.gd", "to + v.normalized() * 0.1, MASK | VehFix.shot_mask(),", "VehFix.shot_mask(), excl)", "VehFix.shot_mask(), VehFix.shot_exclusions(excl))"),
    L("arms_down", "fps/v58/arms_v58.gd", "to + n * 0.3, to - n * 0.3, MASK | VehFix.shot_mask(),", "VehFix.shot_mask(), excl)", "VehFix.shot_mask(), VehFix.shot_exclusions(excl))"),
    L("hog_gun", "fps/v58/hog_v58.gd", "create(a, b, 1 | 4 | 8 | 32 | VehFix.shot_mask(),", "[rover.get_rid()])", "VehFix.shot_exclusions([rover.get_rid()]))"),
    L("vehicle_gun", "fps/v58/vehicle_v58.gd", "create(a, b, 1 | 4 | 8 | 32 | VehFix.shot_mask(),", "[get_rid()])", "VehFix.shot_exclusions([get_rid()]))"),
    L("hudc_aim", "fps/v66/hudc/hudc.gd", "var q := PhysicsRayQueryParameters3D.create(a, b, mask,", "create(a, b, mask, ex)", "create(a, b, mask, " + VF + ".shot_exclusions(ex) if (mask & 128) != 0 else ex)"),
    L("crew_gun", "fps/v58/crew_v58.gd", "from + dir * rng_m, d.MASK_SHOT | VehFix.shot_mask(),", "VehFix.shot_mask(), ex)", "VehFix.shot_mask(), VehFix.shot_exclusions(ex))"),
    L("craftguns_ray", "fps/v66/l2feel/craftguns.gd", "return (combat as Node3D).get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, mask", "create(a, b, mask, ex))", "create(a, b, mask | " + VF + ".shot_mask(), " + VF + ".shot_exclusions(ex)))"),
    L("combat_bolts", "fps/systems/combat.gd", "CraftGunsJ97.ray(self,projectile.position,end,projectile.exclude) if String(projectile.owner)==\"car\" else", " else ray(projectile.position,end,projectile.exclude)",
      " else get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(projectile.position,end,1|4|" + VF + ".shot_mask()," + VF + ".shot_exclusions(projectile.exclude)))"),
    L("baseguns_ray", "fps/v67/survival/baseguns.gd", "var q := PhysicsRayQueryParameters3D.create(a, b, int(surv.sec(\"basegun\").get(\"ray_mask\", 45))", "int(surv.sec(\"basegun\").get(\"ray_mask\", 45)), ex)",
      "int(surv.sec(\"basegun\").get(\"ray_mask\", 45)) | " + VF + ".shot_mask(), " + VF + ".shot_exclusions(ex))"),
    I("airdmg_zone", "fps/v66/crash/airdmg.gd", ["static func zone_of(c, shape_idx: int) -> String:", "if control_no_zones or shape_idx < 0:", "return \"\""], [
        "\tif shape_idx >= 1024: return " + ST + ".zone_of(c, shape_idx)" + M + " (SHELLOPEN ADD2b): a triangle of the craft's shot-only hull, its part's zone"]),
    I("airdmg_piece", "fps/v66/crash/airdmg.gd", ["static func piece_local(c, shape_idx: int) -> Vector3:", "if shape_idx < 0 or not c.has_method(\"shape_find_owner\"):", "return Vector3.INF"], [
        "\tif shape_idx >= 1024: return " + ST + ".piece_local(c, shape_idx)" + M + " (SHELLOPEN ADD2b): a triangle of the craft's shot-only hull, its part's centre"]),
    I("craftw1_zone", "fps/v66/craftw1/loader.gd", ["static func zone_of(collider, shape_index: int) -> String:", "if not (collider is CollisionObject3D) or not (collider as Object).has_meta(\"craftw1_v66\") or shape_index < 0:", "return \"\""], [
        "\tif shape_index >= 1024: return " + ST + ".zone_name(collider, shape_index)" + M + " (SHELLOPEN ADD2b): a triangle of the craft's shot-only hull, its part's zone"]),
]
for s in SITES:
    if s["kind"] == "line":
        s["new"] = s["new"]   # the marker goes at the end of the line (see _mark)
def sha(b): return hashlib.sha256(b).hexdigest()
def read(tree, rel):
    p = os.path.join(tree, *rel.split("/"))
    if not os.path.isfile(p): return None, None, None, p
    raw = open(p, "rb").read(); nl = b"\r\n" if b"\r\n" in raw else b"\n"
    return raw, nl, raw.decode("utf-8").split(nl.decode()), p
def scan(lines, s):
    """-> (state, index): present / absent / BAD (why)"""
    if s["kind"] == "line":
        hits = [i for i, l in enumerate(lines) if s["key"] in l]
        if len(hits) != 1: return ("BAD: key found %d times" % len(hits), None)
        l = lines[hits[0]]
        if l.count(s["new"]) == 1 and l.rstrip().endswith(M.strip()): return ("present", hits[0])
        if l.count(s["old"]) == 1 and s["new"] not in l and M.strip() not in l: return ("absent", hits[0])
        return ("BAD: the line is neither the master text nor the hooked text", hits[0])
    A = s["after"]; n = len(A)
    hits = [i for i in range(len(lines) - n + 1) if all(lines[i + k].strip() == A[k] for k in range(n))]
    if len(hits) != 1: return ("BAD: anchor found %d times" % len(hits), None)
    j = hits[0] + n; ins = s["lines"]
    if lines[j:j + len(ins)] == ins: return ("present", j)
    if any(M.strip() in l or "shot_exclusions" in l for l in lines[j:j + len(ins)]): return ("BAD: a different shottri text after the anchor", j)
    return ("absent", j)
def main():
    a = sys.argv[1:]
    if len(a) < 2 or a[1] not in ("--check", "--apply", "--remove"): print(__doc__); sys.exit(2)
    tree, mode = a[0], a[1]
    only = a[a.index("--only") + 1] if "--only" in a else None; skip = a[a.index("--skip") + 1] if "--skip" in a else None
    sites = [s for s in SITES if (only is None or s["name"] == only) and s["name"] != skip]
    if not sites: print("HOOKS: no such site"); sys.exit(2)
    pb_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "hook_shottri_v68.put_back.json")
    pb = json.load(open(pb_path)) if os.path.isfile(pb_path) else {}
    files = {}
    for s in sites:
        if s["rel"] not in files:
            raw, nl, lines, p = read(tree, s["rel"]); files[s["rel"]] = {"raw": raw, "nl": nl, "lines": lines, "path": p}
    res = []; bad = 0; absent = 0
    for s in sites:
        f = files[s["rel"]]
        st = ("BAD: file missing", None) if f["raw"] is None else scan(f["lines"], s)
        res.append((s, st)); bad += st[0].startswith("BAD"); absent += st[0] == "absent"
        print("HOOK %-16s %-30s %s%s" % (s["name"], s["rel"], st[0], "" if st[1] is None else " (line %d)" % (st[1] + 1)))
    n = len(sites)
    print("HOOKS %d of %d present, %d absent, %d BAD" % (n - absent - bad, n, absent, bad))
    if mode == "--check": sys.exit(0 if (absent == 0 and bad == 0) else (2 if bad else 1))
    if bad: print("HOOKS NOT CHANGED (BAD: nothing written)"); sys.exit(2)
    # edit bottom-up per file so earlier indices stay valid
    for rel, f in files.items():
        todo = sorted([(st[1], s) for s, st in res if s["rel"] == rel and st[0] == ("absent" if mode == "--apply" else "present")], key=lambda x: -x[0])
        if not todo: continue
        e = pb.setdefault(rel, {}); before = sha(f["raw"])
        if mode == "--apply" and all(st[0] == "absent" for s, st in res if s["rel"] == rel) and "master" not in e and len([x for x in SITES if x["rel"] == rel]) == len([x for x in sites if x["rel"] == rel]):
            e["master"] = before
        L_ = f["lines"]
        for i, s in todo:
            if s["kind"] == "line":
                L_[i] = (L_[i].replace(s["old"], s["new"], 1) + M) if mode == "--apply" else L_[i][:len(L_[i]) - len(M)].replace(s["new"], s["old"], 1) if L_[i].endswith(M) else L_[i].replace(s["new"], s["old"], 1)
            else:
                if mode == "--apply": L_[i:i] = s["lines"]
                else: del L_[i:i + len(s["lines"])]
        out = f["nl"].decode().join(L_).encode("utf-8")
        open(f["path"], "wb").write(out)
        if mode == "--apply": e["before"] = before; e["after"] = sha(out)
        else:
            cm = "no master sha recorded" if "master" not in e else ("MATCHES master" if e["master"] == sha(out) else "DIFFERS from master")
            print("HOOK removed in %s: sha %s (%s)" % (rel, sha(out)[:8], cm))
    if mode == "--apply": json.dump(pb, open(pb_path, "w"), indent=1)
    # re-check
    ok = 0
    for s in sites:
        raw, nl, lines, p = read(tree, s["rel"]); st = scan(lines, s); ok += st[0] == ("present" if mode == "--apply" else "absent")
    print("HOOKS %s: now %d of %d %s" % ("added" if mode == "--apply" else "removed", ok, n, "present" if mode == "--apply" else "absent"))
main()
