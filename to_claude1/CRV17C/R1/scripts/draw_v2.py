"""hillshade + whole-ring R1 routes v2. Fiction: a video game. Usage: python3 -I draw_v2.py <ring.pkl> <draw_ring.pkl> <tree> <out.png>"""
import json, math, pickle, sys
import numpy as np
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
pkl, dpk, tree, outp = sys.argv[1:5]
d = pickle.load(open(pkl, 'rb')); H2 = d['H2']; B = 2600.0; dr = pickle.load(open(dpk, 'rb'))
X0, X1, Z0, Z1 = -2200.0, 2200.0, -2200.0, 2200.0
i0, i1 = int((Z0 + B) / 2), int((Z1 + B) / 2); j0, j1 = int((X0 + B) / 2), int((X1 + B) / 2)
Hs = H2[i0:i1:2, j0:j1:2].astype(float)
gz, gx = np.gradient(Hs, 4.0); az, alt = math.radians(315), math.radians(40)
slope = np.arctan(np.hypot(gx, gz) * 1.5); aspect = np.arctan2(-gx, gz)
hs = np.sin(alt) * np.cos(slope) + np.cos(alt) * np.sin(slope) * np.cos(az - aspect)
fig, ax = plt.subplots(figsize=(14, 14), dpi=110); ext = (X0, X1, Z1, Z0)
ax.imshow(Hs, cmap='terrain', extent=ext, alpha=0.55, vmin=-10, vmax=150); ax.imshow(hs, cmap='gray', extent=ext, alpha=0.5)
pois = json.load(open(tree + '/data/v68/ridgefix/desert_map.json'))['pois']
for k, p in pois.items():
    if X0 < p['x'] < X1 and Z0 < p['z'] < Z1 and p.get('pad_m'):
        ax.add_patch(plt.Circle((p['x'], p['z']), p['pad_m'], fill=False, ec='white', lw=1.4, ls='--')); ax.text(p['x'], p['z'], k.replace('_', ' '), color='white', fontsize=8, ha='center', weight='bold')
ax.add_patch(plt.Circle((0, 0), 2000, fill=False, ec='k', lw=1, ls='-.'))
for bdeg in (225, 315, 30, 80, 140):
    t = math.radians(bdeg); ax.plot([300 * math.cos(t), 2000 * math.cos(t)], [300 * math.sin(t), 2000 * math.sin(t)], color='k', lw=0.7, ls=(0, (2, 4)), alpha=0.5)
for lab, bdeg in (('A  north: open vehicle ground', 270), ('B  NE neck', 345), ('C  SE canyon', 55), ('D  south butte', 110), ('E  W wreck field', 182)):
    t = math.radians(bdeg); ax.text(2100 * math.cos(t), 2100 * math.sin(t), lab, fontsize=10, ha='center', va='center', weight='bold', bbox=dict(fc='white', alpha=0.8, ec='none'))
col = {'short_risky': '#d7191c', 'lane': '#d7191c', 'safer': '#2b83ba', 'foot': '#ff9f1c'}
named = set()
for r in dr['routes']:
    P = r['_P']; v = r['mode'] == 'vehicle'
    if v: ax.plot(P[:, 0], P[:, 1], color=col[r['kind']], lw=7, alpha=0.18, solid_capstyle='round')
    ax.plot(P[:, 0], P[:, 1], color=col[r['kind']], lw=2.2 if v else 1.3, ls='-' if v else (0, (3, 1.5)))
    pk = r['pinch']; ax.plot(pk['x'], pk['z'], marker='D', color=col[r['kind']], ms=7 if v else 5, mec='k')
    for q in pk.get('posts', []): ax.add_patch(plt.Circle((q['x'], q['z']), max(q['footprint_radius_m'], 8), color='#4d004b' if v else '#b35806', alpha=0.85))
    if v and pk['name'] not in named:
        named.add(pk['name']); ax.annotate(pk['name'], (pk['x'], pk['z']), xytext=(12, -12), textcoords='offset points', fontsize=8, weight='bold', color='#4d004b', bbox=dict(fc='#fff7bc', alpha=0.85, ec='none', pad=1))
    if r['kind'] in ('short_risky', 'lane'):
        k = len(P) // 3; ax.text(P[k, 0], P[k, 1], r['id'].split('-')[0], fontsize=10, weight='bold', color='k', bbox=dict(fc='white', alpha=0.7, ec='none', pad=1))
mk = {'low shelf piece': ('v', '#a6611a'), 'pedestal rock': ('o', '#8c510a'), 'tor': ('^', '#7b3294'), 'hull piece': ('s', '#404040')}
for p in dr['proposed']:
    m, c = mk[p['type']]; ax.plot(p['x'], p['z'], marker=m, color=c, ms=5, mec='yellow', mew=0.8)
for c in dr['calls2']:
    if c['kind'].startswith('tor'): ax.plot(c['x'], c['z'], marker='*', color='m', ms=13, mec='k'); ax.text(c['x'] + 35, c['z'], c['name'].replace('Tor ', ''), fontsize=7, color='m', weight='bold')
for g in dr['gates']: ax.add_patch(plt.Circle((g['x'], g['z']), 18, color='m', alpha=0.6))
for hl in dr.get('heavy_lines', []):
    Q = hl['_P']; ax.plot(Q[:, 0], Q[:, 1], color='k', lw=4, ls=(0, (6, 3)), alpha=0.75)
for hg in dr.get('heavy', []):
    for q in hg['posts']: ax.add_patch(plt.Circle((q['x'], q['z']), 14, color='#000000', alpha=0.85))
    ax.annotate(hg['name'] + ' (75-80 m)', (hg['x'], hg['z']), xytext=(12, 12), textcoords='offset points', fontsize=8, weight='bold', color='k', bbox=dict(fc='#fdae61', alpha=0.9, ec='none', pad=1))
th = np.radians(np.linspace(-5, 95, 60)); ax.fill(np.r_[0, 525 * np.cos(th), 0], np.r_[0, 525 * np.sin(th), 0], color='#d01c8b', alpha=0.10); ax.text(380, 300, 'Titan Beetle\nkeep-out', fontsize=7, color='#d01c8b')
for m in dr['masses']: ax.plot(m['x'], m['z'], marker='h', color='#1a9641', ms=13, mec='k'); ax.text(m['x'] + 30, m['z'] + 30, 'mass ' + m['pair'], fontsize=7, color='#1a9641', weight='bold')
h = [Line2D([], [], color=col['short_risky'], lw=2.2, label='vehicle: short risky lane (links: the one lane)'), Line2D([], [], color=col['safer'], lw=2.2, label='vehicle: safer lane (own Anvil arrival >= 300 m away)'),
     Line2D([], [], color=col['foot'], lw=1.3, ls=(0, (3, 1.5)), label='foot cut (20-60 m off the lane)'), Line2D([], [], marker='D', ls='', color='gray', mec='k', label='pinch (yellow label = name); dark dots = its 2 staggered posts'),
     Line2D([], [], marker='*', ls='', color='m', mec='k', ms=12, label='tor (F5; T1+T3 = B gate posts, T5 moved)'), Line2D([], [], marker='h', ls='', color='#1a9641', mec='k', ms=11, label='designed mass splitting a pair'), Line2D([], [], color='k', lw=4, ls=(0, (6, 3)), label='heavy lane = Beetle line (scarab grid); black dots = 78 m heavy gate posts'),
     Line2D([], [], marker='o', ls='', color='#8c510a', mec='yellow', label='PROPOSED pedestal rock'), Line2D([], [], marker='^', ls='', color='#7b3294', mec='yellow', label='PROPOSED tor'),
     Line2D([], [], marker='s', ls='', color='#404040', mec='yellow', label='PROPOSED hull piece'), Line2D([], [], marker='v', ls='', color='#a6611a', mec='yellow', label='PROPOSED low shelf piece (pocket A)'), Line2D([], [], ls='--', color='white', label='pad edge (radius pad_m)')]
ax.legend(handles=h, loc='lower right', fontsize=8, framealpha=0.88)
ax.set_xlim(X0, X1); ax.set_ylim(Z1, Z0)
ax.set_title('R1 whole 2 km ring, pockets A-E: DRAFT routes on today\'s ground (Rim v4 + ridgefix props), v3.2 (heavy gates on the Beetle line, merged trunks, Butte Gate, staggered pinch posts)\nnorth up (-z), Anvil at 0,0, metres. Claude2 cloud draft, nothing built. Fiction: a video game.', fontsize=11)
ax.set_xlabel('x (m, east)'); ax.set_ylabel('z (m, south)'); plt.tight_layout(); plt.savefig(outp)
