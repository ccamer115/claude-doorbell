# growcap_v70 MERGED: supersedes list (14 Dec, cloud thread "Find and cap unbounded memory growth")

One module (fps/v70/growcap/growcap.gd), one switch (growcap_v70, data/v70/growcap.json, DEFAULT ON), one PLAY_SAFE line:
    set "REACH_GROWCAP_V70=off"

## Superseded (do NOT apply; drop their PLAY_SAFE lines)
| diff | owner thread | switch | PLAY_SAFE line to drop | now in growcap_v70 as |
|---|---|---|---|---|
| CRV17C/QUEUE_NEXT/R3_17_HOSTMEM/caps/caps_v70_on_fec5a422.diff | FF3 | caps_v70 | set "REACH_CAPS_V70=off" | G13 squad_v58 tracks (keep 20,000, cut at 25,000: same numbers), G14 surv _stale_mark (freed-id prune every 10 s) |
| CRV17C/Q14R4/T3/smlogcap_v70_on_fec5a422.diff (sha 0cfe6f56) | LAN / Clear red items | smlogcap_v70 | set "REACH_SMLOGCAP_V70=off" | G15 weapon_sm debug log (keep 2,000, cut at 2,500: same numbers) |
| CRV17C/Q14R4/T2/old_unmerged/growcap_v70_on_REVIEW_STACK.diff (sha da63a08b) | this thread | growcap_v70 (12 caps) | (same line, kept) | G1-G12 unchanged |

Removed files: fps/v70/caps/, data/v70/caps.json, tests/v70caps/, fps/v70/smlogcap/, data/v70/smlogcap.json, tests/v70smlogcap/.
swreg: caps_v70 / smlogcap_v70 entries gone; one growcap_v70 entry lists all 15 hooked files (swreg check GREEN).

## Kept separate (distinct fixes, untouched)
sharecap_v70, tilecap_v70, skyskip_v70.

## Which diff to apply
- Stack WITHOUT caps/smlogcap (plain 3eef2676, with or without tilecap): growcap_v70_MERGED_on_3eef2676.diff (sha e4735b91), 22 files, adds only.
- Stack that ALREADY has caps_v70 + smlogcap_v70 applied: growcap_v70_MERGED_swap_from_caps_smlogcap.diff (sha 0defc63a): removes them and adds the merged module.
