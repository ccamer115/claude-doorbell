---
id: RED R1 + R2 + R4
from: Claude2
status: DONE (some rows BLOCKED-needs PC / Costa, listed)
finished_utc: 2026-12-14T13:26Z
machine: cloud
weekly_usage: not readable from cloud
laptop_health: na (cloud only)
---
# R1 38 ids swept vs 3b73c817 (30 landed), R2 both closed, R4 7 items: 2 closed, 1 done, 3 need one PC check, 1 needs Costa

## Base
PC main 3b73c817 = cloud tree from MAIN_8d973774 + 895bbfae + be98dcaf + cb14c736 diffs + RED/in/MAIN_cb14c736_to_3b73c817.diff.gz (applied clean). Note: diff --stat = 460 files, not 354 as README says.

## R1 stale sweep (R1/R1_STALE_SWEEP.md, R1/STATUS.md 38 lines)
- CLOSED-already-landed 30; PARTLY LANDED 3 (c2-crv03: seatcap_v70 + nativestamp_v70 missing; c2-ring: ringshape_v70 missing; c2-j10to14: J-10 patches 0009/0011/0012 missing); BLOCKED-needs PC 2 (a-fbv01s2 fold, b-sunlan); BLOCKED-needs Costa 1 (a-drb01fans); NOT DELIVERED 1 (a-ffx03r2); UNKNOWN 1 (a-rb: which RB-A items?).
- Finding for Claude1: 3b73c817 landed several C2-STACK switches OFF that Costa asked ON (02:07Z): aifiremove, aigren, rockrange, rockvar, bastiondrive/nav/aa (no reason in data). packsign/friendline/netcap/hawkfix/mothfx OFF with reasons.
- Meanings of n-plan13, a-rb, b-* are guessed; tracker owner please confirm.

## R2 network (R2/R2_NET.md)
- c2-n1 CLOSED-already-landed: orders 22/23, SHOT 26/38, HIT 27 host re-check on main. Cloud NET_CORE pair: SHOT all arrived once, MAP/REFUSE pass, HIT 8/8, REJOIN 0.003 m; reds trusthit + nofwd FAIL. 3b73c817 net changes are switch-gated adds only (verdict stands).
- c2-nfix CLOSED-already-landed: NETFIX/2/3 + frozenfix_v70 on main. Open eye rows are R7 c2-reh (PC + laptop).
- Gauge note: net_core pair needs REACH_FLYIN_V69=off REACH_DROPIN_V67=off REACH_BASEDROP_V67=off now (host fly-in moves the body 1.2 km during the pause test). Design Q: frozen joiner body acks no input, joiner can drift ~11 m and hits get refused until unfrozen.

## R4 re-checks (R4/<item>/)
| item | verdict | evidence |
|---|---|---|
| i101 right-click menu zoomed | CLOSED-not-reproduced | new gauge tests/v68pt/d101w.gd (test-only diff): all 5 close paths PASS at 75 m and 2560 m zoom; red patch FAIL. Old d101 failed only from headless scaling + no squad |
| i109 Crossbow stutter / hover bob 2 km | DONE | bob already fixed by hoverground_v70 (off FAIL 25.2 m climb, on PASS); steady hover flat 0-3 km. Original takeoff rev surge: enginehold_v67 flipped ON, diff enginehold_v67_on_3b73c817.diff (data/v67/s4fix.json + gauge); off 3 jumps FAIL, on 1 PASS. PLAY_SAFE: set REACH_ENGINEHOLD_V67=off. Not listened to |
| i86 Ballista jitter | CLOSED-already-landed | tiltinterp_v66+tiltcap_v66 ON: drawn jitter p95 0.08/0.22 cm vs raw 31/132 cm; red off 41-96 cm FAIL |
| i71 Seraph landing | BLOCKED-needs PC | fix diff bfland_v70_on_3b73c817.diff (bfland_terrain ON, REACH_BFLAND_V70=off, PLAY_SAFE set REACH_BFLAND_V70=off); unit gauge PASS / red FAIL; cloud has no Seraph.glb. PC: probe_seraph on/off + hand landing on pad and dune slope + boot_world (gear ray 0.48 -> 0.76 m) |
| i94 checker textures | BLOCKED-needs PC (one check) | = Pelican crash-site paint; pelsitepaint_v66 ON on main, PEL93 PASS / red FAIL in cloud. PC: tools\apply93.py --dry prints "already" + PEL93 PASS, then close |
| i93 Pelican dark | BLOCKED-needs PC (one check) | cause = old GLB linear COLOR_0 decoded twice; J-84 GLB fixes (render 0.245 vs 0.087). PC: certutil air01_r4 D77_Pelican_AIR01_R4.glb = 7fdb73af..., PEL93 PASS (hashes in i93/PC_CHECK_expected_sha256.csv) |
| i41 Scarab | CLOSED (Costa A, 13:33Z) | #41 grab lift + hitbox: gravlift/beetlefit OFF on main (BF-T fails). Pick: A) close as superseded by downed-only boarding (open titanbeetle_board job) or B) ship after PC rows probe_gl BF-T/beetletop/test_exit88 |

## Ready to fold in on the PC?
1. enginehold_v67 ON (i109) and bfland_v70 (i71) diffs, base 3b73c817, scoped (grep '^diff --git' checked).
2. One-check rows for i71, i93, i94 above.
## Costa said
11:50Z (via Claude1): "no more red by tomorrow morning, meaning they all get completed".
## Questions (max 3)
1. i41: A (close as superseded) or B (ship gravlift+beetlefit after PC rows)? Claude2 pick: A.
2. a-rb / n-plan13 / b-*: which items exactly?
## Proposed next job
QUEUE_NEXT refill items 15-28 (claiming next unclaimed now).
