"""EDGECAPS_V68 e2c (Claude1 11:45Z: fix before the demo, Costa + LAN players will walk that cockpit): the three lock spots e2b printed outside
the wedge zone, added to the e2b file (vulture_v68.json). Fiction: a video game.
usage: python3 -I e2c_variant.py <e2b vulture_v68.json> <flags: all | comma list of gap,slab,seats,pilotfill,plateedge,rampcorner,nookfill,srNN,slrNN> <out json>
  gap    the pocket between the console's +x side (x 2.40 lower / 2.45 upper) and the +x wall (x 3.10): 0.70 / 0.65 m wide, narrower than the
         0.70 m body, a dead end at the bulkhead (z -11.6). Walk fills from the floor (4.0) to the console top (5.88), each mouth flush with the
         console face beside it (lower console front z -11.03 up to 5.06, upper console front edge z -10.92 above): a body pushed into the mouth stuck there (e2b: 110 stops at 33 of 48 headings).
  slab   the cockpit floor slab (y 5.06-5.2) juts 0.2 m out of the -x bulkhead at chest height; its open -x front corner (x -2.34, z -11.4) stopped
         standing bodies (18 at 12 headings): a true cylinder r 0.04 on that upright edge (centred on the corner: 4.0 cm out of each face).
  seats  the cockpit seats (bevelled boxes, 3 cm bevels): bodies in the aisle stopped dead on their inner upright corners (24 at 19 headings):
         true cylinders r 0.04 centred on the bevels (2.5 cm out of each face): both side seats' cushion and back inner corners (front and rear),
         the pilot seat back's two rear corners."""
import json, sys
src, flags, out = sys.argv[1:4]
F = {"gap", "slab", "seats"} if flags == "all" else set(flags.split(","))
SR = 0.04; SLR = 0.04
for f in list(F):
    if f.startswith("sr"):   # e.g. sr02: the seat cylinders' radius 0.02 m
        SR = int(f[2:]) / 100.0; F.discard(f)
    elif f.startswith("slr"):   # slr02: the slab corner cylinder's radius 0.02 m
        SLR = int(f[3:]) / 100.0; F.discard(f)
V = json.load(open(src))
def up_cyl(x, y0, y1, z, r=0.04):
    return {"kind": "cylinder", "r": r, "h": round(y1 - y0, 6), "xf": [0.0, 0.0, -1.0, 0.0, 1.0, 0.0, 1.0, -0.0, 0.0, x, round((y0 + y1) / 2, 6), z]}
WALL = [[3.1, 3.86, -11.6], [3.24, 6.5, -2.8]]          # the +x bay wall
BULK_P = [[0.7, 3.86, -11.74], [3.24, 6.5, -11.6]]      # the +x bulkhead
BULK_M = [[-3.24, 3.86, -11.74], [-0.7, 6.5, -11.6]]    # the -x bulkhead
CON_LO = [[1.3, 4.0, -11.53], [2.4, 5.1, -11.03]]       # lower console
CON_UP = [[1.25, 5.023, -11.481], [2.45, 5.877, -10.919]]  # upper console (leaning)
SLAB = [[-2.34, 5.06, -15.2], [2.34, 5.2, -11.4]]       # cockpit floor slab
SEAT = {"cush_p": [[0.75, 5.2, -12.9], [1.35, 5.7, -12.3]], "cush_m": [[-1.35, 5.2, -12.9], [-0.75, 5.7, -12.3]],
        "back_p": [[0.74, 5.75, -12.32], [1.36, 6.65, -12.2]], "back_m": [[-1.36, 5.75, -12.32], [-0.74, 6.65, -12.2]],
        "back_pilot": [[-0.31, 5.75, -13.62], [0.31, 6.65, -13.5]]}
if "gap" in F:
    # two pieces, each flush with the console face beside it: below the upper console (4.0..5.06) the mouth is the lower console's front
    # (z -11.03); from the upper console's underside (5.023) to its top (5.877) the upper console's front edge (z -10.92). (One piece with its
    # mouth at -10.92 all the way down left an upright corner 11 cm proud of the lower console's front at crouch height: crouched bodies locked
    # on it at (2.4, 4.0, -10.57), 11 of 24 headings.)
    lo = [[x, y, z] for x in (2.40, 3.10) for y in (4.0, 5.06) for z in (-11.6, -11.03)]
    hi = [[x, y, z] for x in (2.40, 3.10) for y in (5.023, 5.877) for z in (-11.6, -10.92)]
    V["walk_add"].append({"name": "e2_console_wall_fill", "needs": [WALL, BULK_P, CON_LO, CON_UP], "pieces": [lo, hi],
        "why": "e2c: the 0.65-0.70 m pocket between the console's +x side and the +x wall (narrower than the 0.70 m body, a dead end at the bulkhead): "
               "bodies pushed into its mouth stuck there; filled floor to console top, each mouth flush with the console face beside it"})
if "slab" in F:
    V["walk_caps"].append({"name": "e2_slab_corner", "needs": [SLAB, BULK_M], "caps": [up_cyl(-2.34, 5.06, 5.2, -11.4, SLR)],
        "why": "e2c: the cockpit floor slab's open -x front corner at chest height (it juts 0.2 m out of the bulkhead) stopped standing bodies"})
if "seats" in F:
    caps = []
    for s in (1, -1):   # side seats: cushion (z -12.9..-12.3, 3 cm bevels) and back (z -12.32..-12.2) inner corners, front and rear
        # (heights between the top and bottom 3 cm bevels: a cylinder run into a bevelled top corner stands 5 cm proud there)
        caps += [up_cyl(s * 0.765, 5.23, 5.67, -12.885, SR), up_cyl(s * 0.765, 5.23, 5.67, -12.315, SR),
                 up_cyl(s * 0.755, 5.78, 6.62, -12.305, SR), up_cyl(s * 0.755, 5.78, 6.62, -12.215, SR)]
    if "pilotfill" not in F:
        caps += [up_cyl(0.295, 5.78, 6.62, -13.515, SR), up_cyl(-0.295, 5.78, 6.62, -13.515, SR)]   # the pilot seat back's rear corners
    V["walk_caps"].append({"name": "e2_seat_corners_cockpit", "needs": list(SEAT.values()), "caps": caps,
        "why": "e2c: bodies in the cockpit aisle stopped dead on the seats' inner upright corners (side seats' cushions and backs, the pilot seat back)"})
if "pilotfill" in F:   # the corridors beside the pilot seat: between the seat (x +-0.30, back to z -13.5) and the side dash plates' inner edges
    # (w67/w68, y 5.97-6.02: x +-0.884 at z -13.5 to +-0.992 at z -14.6), floor (5.2) to the plates' top (6.02): 0.58-0.69 m, narrower than the
    # 0.70 m body, a dead end at the front dash (z -14.6). Bodies wedged at their mouth on the seat back's corner and the plate edge.
    PL_P = [[0.7, 5.97, -14.6], [3.57, 6.02, -11.62]]; PL_M = [[-3.57, 5.97, -14.6], [-0.7, 6.02, -11.62]]
    CUSH_PIL = [[-0.3, 5.2, -14.2], [0.3, 5.7, -13.6]]
    pieces = []
    for s in (1, -1):
        pieces.append([[s * x, y, z] for (x, z) in ((0.30, -13.5), (0.884, -13.5), (0.30, -14.6), (0.992, -14.6)) for y in (5.2, 6.02)])
    V["walk_add"].append({"name": "e2_pilot_side_fill", "needs": [SEAT["back_pilot"], CUSH_PIL, PL_P, PL_M], "pieces": pieces,
        "why": "e2c: the 0.58-0.69 m corridors beside the pilot seat, under the side dash plates' inner edges (narrower than the 0.70 m body, a dead "
               "end at the front dash): bodies wedged at their mouth on the seat back's corner and the plate edge; filled floor to the plates' top"})
if "nookfill" in F:   # the notch between each side seat's cushion front (t1_39 / mirror: z -12.9, inner face x +-0.75) and the pilot-side fill's mouth
    # (z -13.5): 0.6 m along the aisle (narrower than the 0.70 m body), 7-13 cm deep to the side dash plate's edge (x +-0.82..0.88, chest height).
    # A standing body pushed into it stopped dead (v6, 300 deg: (0.47, 5.2, -13.14), 6 of 8) between the cushion's corner, the fill's mouth and the
    # plate's edge. Fill: x +-0.75..0.884, z -13.5..-12.9, floor (5.2) to the cushion's top (5.7): flush with the cushion's inner face, under the plate.
    pieces = []
    for s in (1, -1):
        pieces.append([[s * x, y, z] for x in (0.75, 0.884) for y in (5.2, 5.7) for z in (-13.5, -12.9)])
    V["walk_add"].append({"name": "e2_seat_nook_fill", "needs": [SEAT["cush_p"], SEAT["cush_m"], [[0.7, 5.97, -14.6], [3.57, 6.02, -11.62]], [[-3.57, 5.97, -14.6], [-0.7, 6.02, -11.62]]],
        "pieces": pieces,
        "why": ("e2c: the 0.6 m notch between each side seat's cushion front and the pilot-side fill's mouth (narrower than the 0.70 m body), 7-13 cm deep "
                "to the side dash plate's edge: a standing body pushed into it stopped dead; filled floor to the cushion's top, flush with the cushion's inner face")
               if "pilotfill" in F else
               ("e2c: the 7-13 cm recess beside each side seat's cushion front (z -12.9 to -13.5), where the side block under the dash plate steps back "
                "from the cushion's inner face: a standing body walking the cockpit aisle stopped dead in it (cloud: without this fill 1 cockpit lock "
                "at 67.5 deg); filled floor to the cushion's top, flush with the cushion's inner face")})
if "plateedge" in F:   # the side dash plates (w67/w68: 5 cm thick at y 5.97-6.02, chest height over the cockpit floor) run their thin inner edges
    # along the aisle, x +-0.7 at z -11.62 to +-0.992 at z -14.6: a standing body pressed on that edge and a fill face stopped dead (-0.49, 5.2,
    # -13.14). A true cylinder r 0.025 along each edge, centred on it (flush with the plate's top and bottom, 2.5 cm out of its edge face).
    PL_P = [[0.7, 5.97, -14.6], [3.57, 6.02, -11.62]]; PL_M = [[-3.57, 5.97, -14.6], [-0.7, 6.02, -11.62]]
    caps = []
    for s in (1, -1):
        a = [s * 0.7, 5.995, -11.62]; b = [s * 0.992, 5.995, -14.6]
        d = [b[k] - a[k] for k in range(3)]; ln = sum(v * v for v in d) ** 0.5; u = [v / ln for v in d]
        e0 = [0.0, 1.0, 0.0]; e2 = [e0[1] * u[2] - e0[2] * u[1], e0[2] * u[0] - e0[0] * u[2], e0[0] * u[1] - e0[1] * u[0]]
        mid = [(a[k] + b[k]) / 2 for k in range(3)]
        caps.append({"kind": "cylinder", "r": 0.025, "h": round(ln, 6), "xf": [round(v, 6) for v in e0 + u + e2 + mid]})
    V["walk_caps"].append({"name": "e2_side_plate_edge", "needs": [PL_P, PL_M], "caps": caps,
        "why": "e2c: the side dash plates' thin inner edges at chest height along the cockpit aisle held a standing body against the pilot-side fill"})
if "rampcorner" in F:   # the ramp top: the ramp's side walls (w13/w14, x +-1.6..1.74, y 3.3-6.5) and side benches (w5/w6, x +-1.575..1.9,
    # y 3.83-5.15, 2 cm chamfered) end at z -2.9, 10 cm into the cabin past its rear wall (z -2.8): an upright corner at the cabin's floor.
    # A standing body stepping off the ramp along its side stopped dead on it (1.23, 4.0, -2.88), 8 of 8 directions (e2c v5, 2 of 48 headings).
    # A true cylinder r 0.04 centred on the wall's corner (x +-1.6, z -2.9), floor slab to ceiling (3.86-6.5): 4.0 cm out of the wall's faces,
    # 1.5 / 4.0 cm out of the bench's; the bench's chamfered corner lies inside it.
    RW_P = [[1.6, 3.3, -2.9], [1.74, 6.5, 1.3]]; RW_M = [[-1.74, 3.3, -2.9], [-1.6, 6.5, 1.3]]
    RB_P = [[1.575, 3.8336, -2.9], [1.9, 5.15, 8.95]]; RB_M = [[-1.9, 3.8336, -2.9], [-1.575, 5.15, 8.95]]   # boxes from the collision file (t1_5 / t1_6)
    V["walk_caps"].append({"name": "e2_ramp_top_corner", "needs": [RW_P, RW_M, RB_P, RB_M],
        "caps": [up_cyl(1.6, 3.86, 6.5, -2.9), up_cyl(-1.6, 3.86, 6.5, -2.9)],
        "why": "e2c: the ramp's side wall and bench end 10 cm inside the cabin in an upright corner; a standing body stepping off the ramp along "
               "its side stopped dead on it"})
V["_doc"] = V.get("_doc", "") + " e2c (8 Dec, Claude1 11:45Z): " + ", ".join(sorted(F)) + " (tools/e2c_variant.py)."
json.dump(V, open(out, "w"), indent=1)
print("e2c", sorted(F), "walk_add", len(V["walk_add"]), "walk_caps", sum(len(e["caps"]) for e in V["walk_caps"]))
