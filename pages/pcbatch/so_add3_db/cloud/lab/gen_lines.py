"""SHELLOPEN ADD3 Drawbridge probe lines (craft frame, metres; front -Z, ramp aft +Z). Claude2 9 Dec 2026. Fiction: a video game.
mouth: from a grid behind the craft into the troop bay; bay: between bay points; eye: from bay points outward (40 directions, 20 m);
out: 3000 seeded random lines through the craft's box (60 m long); own: 8 lines from on board outward (own guns). Truth classes are decided in Godot
from the full drawn model at each pose (the probe), not here."""
import json, sys, numpy as np
rng = np.random.default_rng(68)
r = lambda a: np.round(np.asarray(a, float), 3).tolist()
bay = [[x, y, z] for x in (-1.0, 0.0, 1.0) for y in (2.2, 3.2) for z in (-2.0, -4.5, -7.0)]
mouth = [[[x, y, 10.0], b] for x in np.arange(-2.0, 2.01, 0.5) for y in np.arange(0.3, 4.31, 0.5) for b in bay]
bayl = [[bay[i], bay[j]] for i in range(len(bay)) for j in range(i + 1, len(bay))]
k = np.arange(40) + 0.5; phi = np.arccos(1 - 2 * k / 40); th = np.pi * (1 + 5 ** 0.5) * k
D = np.c_[np.cos(th) * np.sin(phi), np.cos(phi), np.sin(th) * np.sin(phi)]
eye = [[b, (np.array(b) + 20 * d).tolist()] for b in bay[::3] for d in D]
lo = np.array([-12.65, 0.0, -14.95]); hi = np.array([12.65, 10.72, 16.67])
P = lo + rng.random((3000, 3)) * (hi - lo); U = rng.normal(size=(3000, 3)); U /= np.linalg.norm(U, axis=1, keepdims=True)
out = [[(p - 30 * u).tolist(), (p + 30 * u).tolist()] for p, u in zip(P, U)]
own = [[[0.0, 2.6, -4.0], [0.0, 2.6, -40.0]], [[0.0, 2.6, -4.0], [30.0, 2.6, -4.0]], [[0.0, 2.6, -4.0], [-30.0, 2.6, -4.0]], [[0.0, 2.6, -4.0], [0.0, 30.0, -4.0]],
       [[0.0, 2.6, -4.0], [0.0, -10.0, -4.0]], [[0.0, 2.6, -4.0], [0.0, 2.6, 30.0]], [[0.0, 3.0, -12.5], [0.0, -5.0, -30.0]], [[0.0, 3.0, -12.5], [20.0, 0.0, -30.0]]]
d = {'_doc': __doc__, 'bay_points': r(bay), 'mouth': r(mouth), 'bay': r(bayl), 'eye': r(eye), 'out': r(out), 'own': r(own)}
json.dump(d, open(sys.argv[1], 'w'), separators=(',', ':'))
print({k: len(v) for k, v in d.items() if isinstance(v, list)})
