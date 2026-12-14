# U1 host Marines lost on the stack: FIXED with spawnslide_v70 (Claude2 cloud, FF3 thread, 19:24Z 14 Dec)

**Cause (measured):** the player's squad (fps/v58/squad_v58.gd _maybe_spawn) is made on the first tick the player is ON_FOOT. After a crash-landed fly-in, that tick comes while the crashed craft is still SKIDDING (crash/mgr.gd sliding), so the four Marines are made inside its hull box. The skid's _crush (mgr.gd:204) then kills all four at once: 10,000 "crushed", shooter -1 (crush_trace.txt). The player himself is spared as aboard. Their bodies are freed later, so the track rows stop at 212 (53 per Marine, ~13 s).

**Why only the stack:**
- In the soak nobody flies the host's fly-in Pelican, so it sinks and touches the sand at 177.7 m/s, ~2 km short of the pad (2445,-49,-2450).
- On the stack, scrapecrash_v70 refuses that as a wheel landing (land_ok: over 1.5x flying speed), so it is a crash skid. That is by design (Costa G19 n68).
- On bare fec5a422, the old rollland "landed" it and flew on (player at y 46 at the same moment).
- So the soak case is a harness artifact, but the bug is real: any player who crash-lands the fly-in on the PC loses all four Marines the moment he climbs out mid-slide.

**Bisect (6-min stack runs, host + 2 joiners; bisect_*.txt):**
- scrapecrash off: no skid.
- Still skids with hovercamlock off; with bfinvert + bfland_terrain + bframpfit off; with crashbake + gearlow + enginehold off.
- caps on/off: same (not the cap; T2's growcap needs no change). aigren off: same.

**Fix:** spawnslide_v70, default ON. PLAY_SAFE: `set REACH_SPAWNSLIDE_V70=off`.
- Diff spawnslide_v70_on_REVIEW_STACK.diff (sha256 979520bc...). squad_v58.gd is identical on fec5a422 and the stack, so the diff applies to both.
- New files: fps/v70/spawnslide/spawnslide.gd, data/v70/spawnslide.json, tests/v70spawnslide/g_spawnslide.gd. One hook line in squad_v58.gd _maybe_spawn.
- The squad waits, a tick at a time, while the player stands within a still-skidding craft's box (+6 m, the squad ring), and is made beside him once it settles.
- **Nothing is made immune:** gauge row W5 shows the real _crush still kills a soldier standing in the skid box.

**Gauge** tests/v70spawnslide/g_spawnslide.gd:
- ON: W1-W5 PASS, exit 0 (gauge_on.txt).
- Red `-- off`: W1 FAIL (made inside the skid), exit 1 (gauge_red.txt).

**In game** (u1_soak.sh = REVIEW_STACK soak script, host + 2 joiners, endless survival; probe ps_soak.gd PS_SQDBG=1, diff ps_soak_sqdbg_on_REVIEW_STACK.diff, test only). The squad is made at ~t 200 s.
| row | ON (stack + spawnslide) | OFF (REACH_SPAWNSLIDE_V70=off, red) |
|---|---|---|
| U1-0 just made (t ~221) | 4/4 alive, mode follow | 0/4 alive (crushed at t ~201) |
| U1-5 (+5 min, t 581) | 4/4 alive, follow, 4,084 track elements | 0/4, bodies freed, tracks frozen at 212 |
| U1-15 (+16 min, t 1160) | 4/4 alive, follow, 12,556 track elements | (red ended at +6 min) |
Logs: u1_on_host.txt, u1_off_host.txt.

**Owed on the PC:** fly-in crash-land (fly into the sand fast), climb out, and the Marines should appear after the hull stops and be alive.
