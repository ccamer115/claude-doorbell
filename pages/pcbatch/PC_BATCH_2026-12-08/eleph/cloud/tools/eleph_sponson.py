"""EDGECAPS_V68 Elephant: variants for the lock behind the -x ramp side (body at (-6.26, 0, -12.36): front on WallEdge48 (the -x hull wall's
rear inner edge), head beside the hull side piece #4's low rear underside, x -6.606, y 1.66). Model glTF frame. Fiction: a video game.
usage: python3 -I eleph_sponson.py <vehicles_v68.json> <flags: sponson | nowall | both> <out json>"""
import json, sys, math
src, flags, out = sys.argv[1:4]
F = set(flags.split(","))
V = json.load(open(src))
E = V["vehicles"]["elephant"]
SP = [[-8.628, 1.659, -12.956], [-6.603, 7.868, -3.331]]   # piece #4 (the -x side's rear upper hull piece) box
def cyl(p0, p1, r=0.04):
    d = [p1[k] - p0[k] for k in range(3)]; L = math.sqrt(sum(v * v for v in d)); y = [v / L for v in d]
    # x axis: any unit vector perpendicular to y
    t = [1.0, 0.0, 0.0] if abs(y[0]) < 0.9 else [0.0, 0.0, 1.0]
    x = [y[1] * t[2] - y[2] * t[1], y[2] * t[0] - y[0] * t[2], y[0] * t[1] - y[1] * t[0]]; n = math.sqrt(sum(v * v for v in x)); x = [v / n for v in x]
    z = [x[1] * y[2] - x[2] * y[1], x[2] * y[0] - x[0] * y[2], x[0] * y[1] - x[1] * y[0]]
    c = [(p0[k] + p1[k]) / 2 for k in range(3)]
    return {"kind": "cylinder", "r": r, "h": round(L, 6), "xf": [round(v, 6) for v in x + y + z + c]}
if "nowall" in F:
    E[:] = [e for e in E if e["name"] != "WallEdge48"]
if "sponson" in F:
    j = 0.0045   # joint overlap
    a = [-6.606, 1.68, -12.956]; b = [-6.606, 1.659, -12.406]; c = [-6.6115, 1.749, -11.97]
    E.append({"name": "SideEdge4", "needs": [SP], "caps": [cyl(a, [b[0], b[1], b[2] + j]), cyl([b[0], b[1], b[2] - j], c)],
              "why": "the -x hull side piece's low rear underside (1.66-1.75 m, head height) behind the -x hull wall's rear end: its sharp inner lower edge, "
                     "z -12.96..-11.97, true cylinders r 0.04 centred on it"})
if "sponson3" in F:   # the +x mirror: piece box from the collision glb (model frame), its inner lower edge z -13.012 -> -12.47 (flat) -> rising forward
    SP3 = [[6.636, 1.668, -13.012], [8.66, 7.843, -3.367]]
    j = 0.0045
    a3 = [6.641, 1.675, -13.012]; b3 = [6.636, 1.668, -12.47]; c3 = [6.6432, 1.770, -11.97]
    E.append({"name": "SideEdge3", "needs": [SP3], "caps": [cyl(a3, [b3[0], b3[1], b3[2] + j]), cyl([b3[0], b3[1], b3[2] - j], c3)],
              "why": "the +x hull side piece's low rear underside (1.67-1.76 m, head height) behind the +x hull wall's rear end: its sharp inner lower edge, "
                     "z -13.01..-11.97, true cylinders r 0.04 centred on it"})
json.dump(V, open(out, "w"), indent=1)
print("caps", sum(len(e["caps"]) for e in E), [e["name"] for e in E][-3:])
