#!/usr/bin/env python3
"""CRV17C Q1 gauge (Claude2, 13 Dec 2026): checks a P2-format metrics pair (ring.py -> part1, ring2.py -> part2) against the Q1 targets.
Cloud only, no game run: re-run P2's scripts on a candidate props.json, then
    python -I q1_check.py <part1.json> <part2.json> [--only=F2,RW]
Prints one line per target (PASS/FAIL, value vs target) and Q1 RESULT per fix F1-F6. Exit 0 only if every target passes.
Red control: today's /mnt/project-files/CRV17C/P2/P2_metrics_part1.json + part2 must FAIL every fix.
"""
import json, sys


def get(d, path):
    for k in path.split("|"):
        d = d[int(k)] if isinstance(d, list) else d[k]
    return d


def top_mesh_share(p1):
    m = p1["rocks"]["meshes"]
    return max(n for _, n in m) / float(sum(n for _, n in m))


def mesh_count_over(p1, share):
    m = p1["rocks"]["meshes"]
    tot = float(sum(n for _, n in m))
    return sum(1 for _, n in m if n / tot >= share)


def corridors(p1):
    return len(p1["lanes"]["wraith"]["corridors"])


def long_safe_quadrants(p1):
    # quadrants (by first bearing) that own at least one tank path >= 1.3 x its straight line
    q = set()
    for c in p1["lanes"]["wraith"]["corridors"]:
        if c["len_m"] >= 1.3 * c["straight_m"]:
            q.add(int(((c["bearings_deg"][0] + 45) % 360) // 90))
    return len(q)


def min_corridor_p10(p1):
    return min(c["width_p10_m"] for c in p1["lanes"]["wraith"]["corridors"])


def sector_spread(p2):
    # largest difference, across the 8 sectors, of the share of the ring-wide top mesh
    mix = p2["sector_rock_mix"]
    names = set()
    for s in mix.values():
        names |= set(s)
    best = 0.0
    for n in names:
        v = [float(s.get(n, 0.0)) for s in mix.values()]
        best = max(best, max(v) - min(v))
    return best


# (fix, label, function(p1, p2) -> value, op, target)
T = [
    ("F1", "tank-passable share of the 1,000 m arc", lambda a, b: get(b, "arcs|1000|wraith_with_props|passable_share"), "<=", 0.60),
    ("F1", "tank-passable share of the 1,400 m arc", lambda a, b: get(b, "arcs|1400|wraith_with_props|passable_share"), "<=", 0.70),
    ("F1", "vehicle gaps >= 28 m on the 1,000 m arc (gates)", lambda a, b: get(b, "arcs|1000|wraith_with_props|gaps_ge28m"), "between", (6, 12)),
    ("F1", "distinct least-cost tank paths from 16 bearings", lambda a, b: corridors(a), "<=", 8),
    ("F1", "quadrants with a long-safe tank path (>= 1.3 x straight)", lambda a, b: long_safe_quadrants(a), ">=", 3),
    ("F1", "narrowest tank path p10 width (vehicle narrows rule)", lambda a, b: min_corridor_p10(a), ">=", 28.0),
    ("F2", "rocks within 10 m of a foot route vs land share", lambda a, b: get(a, "rocks|footline_affinity_10m|ratio"), "<=", 0.5),
    ("F2", "rocks within 25 m of a tank path vs land share", lambda a, b: get(a, "rocks|lane_affinity_25m|ratio"), "<=", 0.4),
    ("F3", "top rock mesh share", lambda a, b: top_mesh_share(a), "<=", 0.25),
    ("F3", "distinct rock sizes", lambda a, b: get(a, "rocks|dims_unique"), ">=", 200),
    ("F3", "rocks in the 1.6-2.2 m stand class", lambda a, b: get(a, "rocks|height_classes|1.6-2.2 stand"), ">=", 400),
    ("F3", "sector identity: max spread of one mesh's share across sectors", lambda a, b: sector_spread(b), ">=", 0.15),
    ("F4", "cover hops > 54 m (6 s sprint) on foot routes", lambda a, b: get(b, "foot_routes_v2|hop_gaps_20m_corridor|share_over_54m"), "<=", 0.10),
    ("F4", "worst cover hop on a foot route (m)", lambda a, b: get(b, "foot_routes_v2|hop_gaps_20m_corridor|max_m"), "<=", 120.0),
    ("F4", "p90 cover hop (m)", lambda a, b: get(b, "foot_routes_v2|hop_gaps_20m_corridor|p90_m"), "<=", 60.0),
    ("F5", "landmark nearest-neighbour spacing, median (m)", lambda a, b: get(b, "landmarks|nn_spacing_median_m"), "<=", 300.0),
    ("F5", "landmarks visible within 1.5 km, p10 of spots", lambda a, b: get(b, "landmarks|visible_within_1500m_from_spot|p10"), ">=", 3),
    ("F6", "sightline rays past 400 m", lambda a, b: get(b, "sightlines|clear_to_first_hidden|share_over_400"), "<=", 0.12),
    ("F6", "sightline median (m), keep in 120-250", lambda a, b: get(b, "sightlines|clear_to_first_hidden|median"), "between", (120.0, 250.0)),
    ("F6", "open share (64 m blocks < 3 objects), keep 60-75 %", lambda a, b: get(a, "clutter|open_share(<3 cover objects)"), "between", (0.60, 0.75)),
    # RW = ring-wide targets (Claude1 terrain ruling 3, 13 Dec 19:03Z; MAPSTUDY3_SUMMARY section 4 A1 and section 5); layers from P2 ring.py part1.
    ("RW", "second level within 30 m, share of fight ground", lambda a, b: get(a, "layers|second_level_share"), "between", (0.20, 0.30)),
    ("RW", "pocket sectors with second level >= 0.40 (need >= 2)", lambda a, b: sum(1 for v in get(a, "layers|by_sector").values() if float(v) >= 0.40), ">=", 2),
    ("RW", "sector A (open vehicle sector) second level", lambda a, b: float([v for k, v in get(a, "layers|by_sector").items() if k.startswith("A")][0]), "<=", 0.15),
    ("RW", "tank-passable share of the 1,000 m circle", lambda a, b: get(b, "arcs|1000|wraith_with_props|passable_share"), "<=", 0.60),
    ("RW", "distinct least-cost tank paths from 16 bearings", lambda a, b: corridors(a), "<=", 8),
    ("RW", "sightline rays past 400 m", lambda a, b: get(b, "sightlines|clear_to_first_hidden|share_over_400"), "<=", 0.12),
]


def ok(v, op, t):
    if op == "<=":
        return v <= t
    if op == ">=":
        return v >= t
    return t[0] <= v <= t[1]


def main():
    args = [x for x in sys.argv[1:] if not x.startswith("--only=")]
    only = [x[7:] for x in sys.argv[1:] if x.startswith("--only=")]
    a = json.load(open(args[0]))
    b = json.load(open(args[1]))
    fixes = {}
    for fx, label, fn, op, t in T:
        if only and fx not in only[0].split(","):
            continue
        try:
            v = fn(a, b)
            good = ok(v, op, t)
        except (KeyError, IndexError, TypeError, ZeroDivisionError) as e:
            v, good = "missing (%s)" % e, False
        fixes.setdefault(fx, []).append(good)
        tt = "%s-%s" % t if op == "between" else "%s %s" % (op, t)
        print("Q1 %s %-4s %-62s %s  (target %s)" % (fx, "PASS" if good else "FAIL", label, ("%.3f" % v) if isinstance(v, float) else v, tt))
    allok = True
    for fx in sorted(fixes):
        r = all(fixes[fx])
        allok = allok and r
        print("Q1 RESULT %s %s (%d/%d)" % (fx, "PASS" if r else "FAIL", sum(fixes[fx]), len(fixes[fx])))
    print("Q1 RESULT ALL", "PASS" if allok else "FAIL")
    sys.exit(0 if allok else 1)


if __name__ == "__main__":
    main()
