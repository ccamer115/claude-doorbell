"""x_desert_rim (28 Nov 2026): where rocks, props and cover may NOT go on the Rim, and the bridge decks' geometry. Fiction: a video game.

One helper for gen_height.py (pass-pad nudge), bake_nav.py (props, deck cells) and cover_plan.py (cover layers):
  ramps      v2: ramp_path (the curved spur road), 32 m wide + 8 m margin
  crest trail  rim_info trail.pts, 36 m + 8 m margin
  bridge decks abutment to abutment, 24 m + 8 m margin
  abutments  60 m radius round each abutment centre (30 m flat + 30 m feather)
  pads       every POI pad given in `pois` (radius max(pad_m, 60)) and the rich pads (pad_m / 2 + 10 m)
Keepout(rim_info, pois).clear(x, z, extra) -> True when (x, z) is at least `extra` m outside every zone.
v2 (28 Nov 19:27Z review): zones follow the real road surfaces (the curved ramp_path, 32 m + 8 m); every caller makes the edge soft with
soft_extra() (a random 0-40 m extra per prop, so density falls off over 20-40 m) and DROPS a rejected prop (never moves it to the edge).
"""
import math

MARGIN = 8.0          # v2 (coordinator 28 Nov): road + 8 m is the hard zero; past it the soft band (SOFT_MIN..SOFT_MAX) thins props out
SOFT_MIN, SOFT_MAX = 20.0, 40.0   # v2: soft keep-out band width, varied along the edge by soft_w() noise (no straight hard border)


def soft_w(x, z):
    """20-40 m soft band width at (x, z): smooth deterministic noise (wavelengths ~60-190 m), so the thinning edge wanders."""
    n = (math.sin(x / 61.3 + 1.7) * math.sin(z / 47.9 + 0.3) + 0.6 * math.sin((x + 0.6 * z) / 113.0 + 2.1)
         + 0.4 * math.sin((0.8 * x - z) / 187.0 + 0.9)) / 2.0
    return SOFT_MIN + (SOFT_MAX - SOFT_MIN) * min(1.0, max(0.0, 0.5 + 0.5 * n))


def soft_extra(x, z, u):
    """Extra clearance for one soft test: u uniform in [0, 1) -> W * (1 - u). A prop at d m past the hard edge then survives with
    probability (d / W) clipped to 0..1: a linear density falloff over the band, never a pile-up at the edge (rejects are DROPPED)."""
    return soft_w(x, z) * (1.0 - u)
APPROACH_M, APPROACH_CLEAR = 150.0, 12.0   # round 4: bridge approach lanes
DECK_W = 24.0
DECK_THICK = 1.5
RAIL_H, RAIL_W = 1.1, 0.5   # collision rails; v2 places them outside the deck lane
DECK_SEG = 12          # deck boxes per bridge (collision: one box per segment, no trimesh): 1 flat + 10 sloped + 1 flat
FLAT_END = 30.0        # the deck lies flat over each abutment pad's 30 m radius, then slopes straight between the pad edges


def deck_frac(s, L):
    """0..1 share of the climb at s m from end A (flat over both pads). Works on numpy arrays too."""
    import numpy as _np
    return _np.clip((s - FLAT_END) / (L - 2 * FLAT_END), 0.0, 1.0)


def deck_lines(rim_info):
    """[(a_xyz, b_xyz)] per bridge: deck top from abutment centre to abutment centre (heights = the abutment pads)."""
    out = []
    for b in rim_info.get("bridges", []):
        e0, e1 = b["ends"]
        out.append(((e0[0], e0[2], e0[1]), (e1[0], e1[2], e1[1])))
    return out


def deck_segments(rim_info):
    """Greybox data per bridge: DECK_SEG boxes along the deck plus two rails, each {x, y, z (box centre), yaw, pitch, len, w, h}.
    Godot: rotation = (0, yaw, pitch) in its YXZ order, so the box's local +x runs along the deck (yaw: local x = (cos, 0, -sin))."""
    bridges = []
    for i, (a, b) in enumerate(deck_lines(rim_info)):
        dx, dy, dz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
        Lh = math.hypot(dx, dz)
        yaw = math.atan2(-dz, dx); pitch = math.atan2(dy, Lh)
        L3 = math.sqrt(Lh * Lh + dy * dy)
        nx, nz = -dz / Lh, dx / Lh            # lateral (horizontal) unit
        segs = []
        mid = DECK_SEG - 2
        cuts = [0.0, FLAT_END] + [FLAT_END + (Lh - 2 * FLAT_END) * (k + 1) / mid for k in range(mid)]   # s at each box end (m, horizontal)
        cuts[-1] = Lh - FLAT_END
        cuts.append(Lh)
        ys = [a[1] + dy * float(deck_frac(s_, Lh)) for s_ in cuts]
        pieces = list(zip(cuts[:-1], cuts[1:], ys[:-1], ys[1:]))
        for s0, s1, y0, y1 in pieces:
            sm_ = (s0 + s1) / 2; ym = (y0 + y1) / 2
            p_ = math.atan2(y1 - y0, s1 - s0); l3 = math.hypot(s1 - s0, y1 - y0)
            cx, cz = a[0] + dx * sm_ / Lh, a[2] + dz * sm_ / Lh
            # box centre sits DECK_THICK / 2 below the deck top (the tilt is a few degrees: vertical is close enough); 5 cm overlap
            segs.append({"part": "deck", "x": round(cx, 3), "y": round(ym - DECK_THICK / 2, 3), "z": round(cz, 3), "yaw": round(yaw, 5),
                         "pitch": round(p_, 5), "len": round(l3 + 0.05, 3), "w": DECK_W, "h": DECK_THICK})
        for side in (-1, 1):
            off = side * (DECK_W / 2 + RAIL_W / 2)   # v2: rails stand OUTSIDE the 24 m lane (inner face at 12.0 m, as Claude2's J38 parapet collision)
            for s0, s1, y0, y1 in (pieces[0], (pieces[1][0], pieces[-2][1], pieces[1][2], pieces[-2][3]), pieces[-1]):
                sm_ = (s0 + s1) / 2; ym = (y0 + y1) / 2
                p_ = math.atan2(y1 - y0, s1 - s0); l3 = math.hypot(s1 - s0, y1 - y0)
                segs.append({"part": "rail", "x": round(a[0] + dx * sm_ / Lh + nx * off, 3), "y": round(ym + RAIL_H / 2, 3), "z": round(a[2] + dz * sm_ / Lh + nz * off, 3),
                             "yaw": round(yaw, 5), "pitch": round(p_, 5), "len": round(l3, 3), "w": RAIL_W, "h": RAIL_H})
        pitch = math.atan2(dy, Lh - 2 * FLAT_END)
        tag = f"B{i + 1}"
        model = {"dir": "res://assets/candidates/claude2/j38_bridges/", "lods": [f"unsc_gash_bridge_{tag}_LOD{k}.glb" for k in range(3)],
                 "lod_end_m": [450.0, 1600.0, 6000.0], "origin": [round((a[0] + b[0]) / 2, 3), round((a[1] + b[1]) / 2, 3), round((a[2] + b[2]) / 2, 3)],
                 "yaw": round(yaw, 6), "fitted_ends": [[a[0], a[2], a[1]], [b[0], b[2], b[1]]],
                 "status": "CANDIDATE (Claude2 J-20261128-38): visual only; collision stays the boxes below"}
        bridges.append({"name": f"Gash bridge {i + 1}", "site": [rim_info["bridges"][i]["x"], rim_info["bridges"][i]["z"]], "model": model,
                        "a": [round(v, 3) for v in a], "b": [round(v, 3) for v in b], "len_m": round(L3, 1), "deck_w": DECK_W,
                        "grade_deg": round(math.degrees(pitch), 2), "status": "GREYBOX FILL (Rule 5): UNSC boxy placeholder, no art", "parts": segs})
    return bridges


def _segd(px, pz, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    L2 = dx * dx + dz * dz
    t = 0.0 if L2 == 0 else max(0.0, min(1.0, ((px - a[0]) * dx + (pz - a[1]) * dz) / L2))
    return math.hypot(px - a[0] - t * dx, pz - a[1] - t * dz)


class Keepout:
    def __init__(self, rim_info, pois=None):
        self.lines = []      # (a, b, half_width)
        self.discs = []      # (x, z, r)
        for p in rim_info["plateaus"]:
            rp = [q[:2] for q in p["ramp_path"]] if p.get("ramp_path") else [p["ramp_edge"], p["ramp_foot"]]   # v2: the curved spur road
            for a, b in zip(rp[:-1], rp[1:]):
                self.lines.append((a, b, p["ramp_w"] / 2.0 + MARGIN))
        for bt in rim_info.get("buttes", []):   # v4: the rebuilt buttes' 32 m ledge roads
            rp = [q[:2] for q in bt["road_path"]]
            for a, b in zip(rp[:-1], rp[1:]):
                self.lines.append((a, b, bt["road_w"] / 2.0 + MARGIN))
        for rd in (rim_info.get("ridgefix_v68") or {}).get("roads", []):   # RIDGEFIX_V68 (10 Dec): the Spire-side ledge roads
            rp = [q[:2] for q in rd["road_path"]]
            for a, b in zip(rp[:-1], rp[1:]):
                self.lines.append((a, b, rd["half_m"] + MARGIN))
        _rf = rim_info.get("ridgefix_v68") or {}
        for _rw in (_rf.get("runways") or ([_rf["runway"]] if _rf.get("runway") else [])):   # RIDGEFIX_V68: fighter strips and 20 m each side
            self.lines.append((tuple(_rw["a"]), tuple(_rw["b"]), _rw["width_m"] / 2.0 + 20.0))
        for sp in rim_info.get("spires", []):   # v4: nothing in or at the neck tunnels (the bore plus 20 m past each portal)
            hl = sp["tunnel_len"] / 2.0 + 20.0
            a = (sp["x"] - sp["dir"][0] * hl, sp["z"] - sp["dir"][1] * hl); b = (sp["x"] + sp["dir"][0] * hl, sp["z"] + sp["dir"][1] * hl)
            self.lines.append((a, b, sp["footprint"][1] / 2.0 + MARGIN))
        tr = rim_info["trail"]["pts"]
        for a, b in zip(tr[:-1], tr[1:]):
            self.lines.append((a, b, rim_info["trail"]["width"] / 2.0 + MARGIN))
        for a, b in deck_lines(rim_info):
            self.lines.append(((a[0], a[2]), (b[0], b[2]), DECK_W / 2.0 + MARGIN))
            # round 4: the approach lanes, 150 m straight out from each deck end, keep 12 m clear beyond the deck's width (a cover boulder
            # 5-6 m from the bridge-2 test start, 130 m past the west pad, failed DESNAV-REACH's judge)
            L = math.hypot(b[0] - a[0], b[2] - a[2]); ux, uz = (b[0] - a[0]) / L, (b[2] - a[2]) / L
            self.lines.append(((a[0] - ux * APPROACH_M, a[2] - uz * APPROACH_M), (a[0], a[2]), DECK_W / 2.0 + APPROACH_CLEAR))
            self.lines.append(((b[0], b[2]), (b[0] + ux * APPROACH_M, b[2] + uz * APPROACH_M), DECK_W / 2.0 + APPROACH_CLEAR))
        for b in rim_info.get("bridges", []):
            for e in b["ends"]:
                self.discs.append((e[0], e[1], 60.0))
        for rp in rim_info.get("rich_pads", []):
            self.discs.append((rp["final"][0], rp["final"][1], 60.0 + MARGIN))
        for q in (pois or {}).values():
            if float(q.get("pad_m") or 0) > 0:
                self.discs.append((q["x"], q["z"], max(float(q["pad_m"]), 60.0)))
        xs = [v for a, b, w in self.lines for v in (a[0] - w, b[0] - w, a[0] + w, b[0] + w)] + [d[0] - d[2] for d in self.discs] + [d[0] + d[2] for d in self.discs]
        zs = [v for a, b, w in self.lines for v in (a[1] - w, b[1] - w, a[1] + w, b[1] + w)] + [d[1] - d[2] for d in self.discs] + [d[1] + d[2] for d in self.discs]
        self.box = (min(xs), max(xs), min(zs), max(zs))

    def clear(self, x, z, extra=0.0):
        bx0, bx1, bz0, bz1 = self.box
        if x < bx0 - extra or x > bx1 + extra or z < bz0 - extra or z > bz1 + extra:
            return True
        for cx, cz, r in self.discs:
            if math.hypot(x - cx, z - cz) < r + extra:
                return False
        for a, b, w in self.lines:
            if _segd(x, z, a, b) < w + extra:
                return False
        return True

    def why(self, x, z, extra=0.0):
        for cx, cz, r in self.discs:
            if math.hypot(x - cx, z - cz) < r + extra:
                return "disc"
        for a, b, w in self.lines:
            if _segd(x, z, a, b) < w + extra:
                return "line"
        return ""
