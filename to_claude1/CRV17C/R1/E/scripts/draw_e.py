"""hillshade + pocket E draft routes. Fiction: a video game. Usage: python3 -I draw_e.py <ring.pkl> <draw_E.pkl> <tree> <out.png>"""
import json, math, pickle, sys
import numpy as np
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
pkl, dpk, tree, outp = sys.argv[1:5]
d = pickle.load(open(pkl, 'rb')); H2 = d['H2']; occ2 = d['occ2']; B = 2600.0
dr = pickle.load(open(dpk, 'rb'))
X0, X1, Z0, Z1 = -2150.0, 150.0, -1050.0, 1050.0
i0, i1 = int((Z0 + B) / 2), int((Z1 + B) / 2); j0, j1 = int((X0 + B) / 2), int((X1 + B) / 2)
Hs = H2[i0:i1, j0:j1].astype(float); O = occ2[i0:i1, j0:j1]
gz, gx = np.gradient(Hs, 2.0); az, alt = math.radians(315), math.radians(40)
slope = np.arctan(np.hypot(gx, gz)); aspect = np.arctan2(-gx, gz)
hs = np.sin(alt) * np.cos(slope) + np.cos(alt) * np.sin(slope) * np.cos(az - aspect)
fig, ax = plt.subplots(figsize=(11, 10), dpi=100)
ext = (X0, X1, Z1, Z0)
ax.imshow(Hs, cmap='terrain', extent=ext, alpha=0.55, vmin=0, vmax=140)
ax.imshow(hs, cmap='gray', extent=ext, alpha=0.5)
oy, ox = np.nonzero(O[::2, ::2]); ax.scatter(X0 + ox * 4, Z0 + oy * 4, s=0.15, c='k', alpha=0.35, label='rocks today')
pois = json.load(open(tree + '/data/v68/ridgefix/desert_map.json'))['pois']
for k, p in pois.items():
    if X0 < p['x'] < X1 and Z0 < p['z'] < Z1 and p.get('pad_m'):
        ax.add_patch(plt.Circle((p['x'], p['z']), p['pad_m'], fill=False, ec='white', lw=1.5, ls='--'))
        ax.text(p['x'], p['z'], k.replace('_', ' '), color='white', fontsize=9, ha='center', weight='bold')
col = {'short_risky': '#d7191c', 'safer': '#2b83ba', 'foot': '#fdae61'}
for rid, mode, kind, P, pinch, gaps in dr['draw']:
    ax.plot(P[:, 0], P[:, 1], color=col[kind], lw=2.4 if mode == 'vehicle' else 1.4, ls='-' if mode == 'vehicle' else ':', label=None)
    ax.plot(pinch['x'], pinch['z'], marker='D', color=col[kind], ms=7, mec='k')
    for g in gaps: ax.plot(g['x'], g['z'], marker='^', color='yellow', ms=6, mec='k')
    ax.text(P[len(P) // 2, 0], P[len(P) // 2, 1], rid, fontsize=8, color=col[kind], weight='bold')
for t in json.load(open(tree + '/data/v70/ringtor/tors.json'))['tors'] if __import__('os').path.exists(tree + '/data/v70/ringtor/tors.json') else []:
    if X0 < t['x'] < X1 and Z0 < t['z'] < Z1: ax.plot(t['x'], t['z'], marker='*', color='m', ms=12, mec='k'); ax.text(t['x'] + 30, t['z'], 'tor ' + t['id'] + ' (F5, OFF)', fontsize=7, color='m')
ax.add_patch(plt.Circle((0, 0), 2000, fill=False, ec='k', lw=1, ls='-.'))
from matplotlib.lines import Line2D
h = [Line2D([], [], color=col['short_risky'], lw=2.4, label='vehicle: short risky'), Line2D([], [], color=col['safer'], lw=2.4, label='vehicle: safer (longer)'),
     Line2D([], [], color=col['foot'], lw=1.4, ls=':', label='foot path'), Line2D([], [], marker='D', ls='', color='gray', mec='k', label='pinch (narrowest point)'),
     Line2D([], [], marker='^', ls='', color='yellow', mec='k', label='callout needed (gap > 300 m)'), Line2D([], [], ls='--', color='white', label='pad edge')]
ax.legend(handles=h, loc='lower left', fontsize=8, framealpha=0.85)
ax.set_xlim(X0, X1); ax.set_ylim(Z1, Z0)
ax.set_title('Pocket E (W/SW: Pelican Wreck + Dry Wells): DRAFT routes on today\'s ground (Rim v4 + ridgefix props)\nnorth up (-z), Anvil at 0,0, metres. Claude2 cloud draft, nothing built. Fiction: a video game.', fontsize=10)
ax.set_xlabel('x (m, east)'); ax.set_ylabel('z (m, south)')
plt.tight_layout(); plt.savefig(outp)
