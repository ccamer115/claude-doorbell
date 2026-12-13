# CRV17B item 11: wreck soot copies shared, not made per wreck (Claude2 cloud, 13 Dec 2026). Fiction: a video game.

**Verdict: done. The 2nd and later wreck of a type makes 0 new soot materials instead of 244 (Cicada count). Measured on a 244-material stand-in model: _soot 14-17 ms -> 0.6 ms (cloud CPU). The look is unchanged and fades stay per wreck. Switch `sootshare_v70` (needs 00_c2_switches): data default ON. The off switch and red control is `REACH_SOOTSHARE_V70=off`.**

## Diagnosis (source read)
`fps/v66/crash/mgr.gd _soot()` keeps its `cache` inside the call. Every wreck therefore duplicates every BaseMaterial3D of its model again (the glb's materials are the same objects for every copy), which is the 244 copies a Cicada wreck that death_01 measured (~19 ms wreck build).
Nothing edits a soot copy afterwards. The only later material change is the fade, and `_fade_prep()` makes its own alpha copy per wreck first. So sharing is safe.

## Fix (`11_sootshare_v70.diff`, -p1, after 00_c2_switches)
- `_soot()`: on = one static cache for the run, keyed by (source material id, k), because crashed and burnt darken differently. It is capped at 4,096 entries (cleared when full), so per-craft hull-damage override materials can't grow it without end. Off = the old per-call cache: same key, same code path.
- Sensor `soot_made` (copies made this run).

## Gauge `tests/v70sootshare/g_sootshare.gd` (headless, ~2 s)
Stand-in model with the Cicada's count (61 meshes x 4 surfaces = 244 materials, a shared mesh set like a glb), wrecked 3 times (k 0.55, 0.55, 0.35) through the real `_soot`:
| | MADE (copies per wreck) | COLOUR (732 surfaces) | FADE (wreck 1 fade leaks into wreck 2) | ms per call | verdict |
|---|---|---|---|---|---|
| on | [244, 0, 244] | 0 off | 0 | [16.6, 0.6, 14.2] | **PASS** |
| RED off | [244, 244, 244] | 0 off | 0 | [15.5, 13.9, 13.7] | **FAIL** [MADE] as wanted |
Parse 0 errors (mgr.gd).

## Limits
- Stand-in model (no Cicada art in the cloud). The ms are cloud CPU and the copy count is exact. The first wreck of each type and k still pays once. To move that to load, the warm spare could pre-soot (not done: it would add load time).
- Not run: the real wreck probe (probe_ship_death) and goldens. damage_table/hit_table don't read materials. boot_world counts nodes, not materials.
