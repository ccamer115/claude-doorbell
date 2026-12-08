"""EDGECAPS_V68 ANVIL_c: which walkway decks get a walking route through the corner walk-ups. Fiction (a video game).
Walkway ends that meet (end points within 0.7 m: (+-8.75, -0.9) in each piece's frame, on its landing) chain walkways together; a chain is
reached when one of its ends meets a firing-step end that has a corner walk-up ("only" lists in the caps json).
   python3 -I anvil_reach.py <box dump json> <c caps json>"""
import sys, json
import numpy as np
D = json.load(open(sys.argv[1]))["shapes"]; C = json.load(open(sys.argv[2]))
art = json.load(open("/home/user/w/gb_game/data/v66/desert/anvil_collision_art.json"))["pieces"]
def xf(a):
    m = np.eye(4); m[:3, :3] = np.array(a[:9]).reshape(3, 3).T; m[:3, 3] = a[9:12]; return m
full = lambda s: xf(s["body_xf"]) @ xf(s["shape_xf"])
def places(glb):
    ref = [b for b in art[glb] if b["n"] == "BOX_CORE_WALK_DECK"][0]
    L = np.eye(4); L[:3, :3] = np.array(ref["x"]).reshape(3, 3).T; L[:3, 3] = ref["c"]
    return [full(s) @ np.linalg.inv(L) for s in D if s["node"].endswith(glb + "#BOX_CORE_WALK_DECK")]
F, W = places("unsc_firing_step_R4.glb"), places("unsc_walkway_R4.glb")
end = lambda P, sx: (P @ np.array([sx * 8.75, 0.72, -0.9, 1.0]))[:3]
ramps = {}
for c in C["caps"]:
    if "corner" in c:
        for i in c["only"]: ramps[(i, c["corner"]["end"])] = end(F[i], c["corner"]["end"])
anchored = set(); links = {i: set() for i in range(len(W))}
for i, P in enumerate(W):
    for sx in (1, -1):
        e = end(P, sx)
        if any(np.linalg.norm(e - r) < 0.7 for r in ramps.values()): anchored.add(i)
        for j, Q in enumerate(W):
            if j != i and any(np.linalg.norm(e - end(Q, t)) < 0.7 for t in (1, -1)): links[i].add(j)
reach = set(anchored); todo = list(anchored)
while todo:
    i = todo.pop()
    for j in links[i]:
        if j not in reach: reach.add(j); todo.append(j)
used = sum(1 for k, r in ramps.items() if any(np.linalg.norm(r - end(P, t)) < 0.7 for P in W for t in (1, -1)))
print("walkways %d, firing steps %d, corner walk-ups %d (%d meet a walkway end); walkways at a corner walk-up %d; reached through W-W chains %d of %d; not reached %s"
      % (len(W), len(F), len(ramps), used, len(anchored), len(reach), len(W), sorted(set(range(len(W))) - reach)))
