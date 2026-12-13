# CRV17C I2: PLAY_SAFE completeness gate. Fiction: a video game.
Cloud, Godot 4.7.2 headless, 13 Dec. Nothing pushed. Tooling plus a bat; no game code changed.

## Result
- **The sync PLAY_SAFE.bat** (to_claude2/sunday_lan/bats) **has none of the 50 V70-era off lines: RED, 50/51 failing.** With that bat, every CRV17/17B/17C switch runs ON in "safe" mode.
- **Fixed bat** `PLAY_SAFE_fixed.bat` (diff `PLAY_SAFE_add_v70_off.diff`, 50 `set "REACH_..=off"` lines after the last set line, CRLF kept): **GREEN, 51/51.** Each line, run alone in its own Godot process, reads OFF (50), and with no env every switch reads ON (51). Table: `table_fixed.md`.
- The other bats (PLAY, SURVIVAL_HOST, SURVIVAL_JOIN, MENU) set no V70 switch off: no stray lines.
- **One exemption, Claude1's call:** `brainsafe_v70` (A6) exists so that PLAY_SAFE's own `REACH_BRAINTHREADS_V66=off` (line 256) really stops the brain pool. An `=off` line for it in PLAY_SAFE would start the pool again, so the gate requires it to stay ON there. Change with `--exempt`.

## Gate `playsafe_gate.py` (run on the PC against its own bats before the cut)
`python -I playsafe_gate.py <tree> PLAY_SAFE.bat --base 8d973774 --godot <godot> --other PLAY.bat --other SURVIVAL_HOST.bat --other SURVIVAL_JOIN.bat [--fix OUT.bat] [--table OUT.md]`
- **Switches:** every flag in data/v70/*.json, plus *_v70 flags the stack added to other data json files (cutsync_v70 in data/v67/dropin.json, edgecapsbuilt_v70 in data/v68/edgecaps/edgecaps.json). Total 51, incl. crv17.json's `crv*` names (env REACH_CRV11_SAFECFG etc., no _V70 suffix).
- **Reader found automatically:** the bool func with the env literal, or the composed `"REACH_" + name.to_upper()` reader of that json. A switch with no reader is RED.
- **Static checks:** MISSING (no line), wrong value, STRAY off in other bats, EXEMPT turned off.
- **Runtime checks:** one headless Godot run per switch with only that bat line, and one with no env (about 1 min for 51).
- **Reds seen failing:** the sync bat (50 missing); a typo value `=of` on tacsort ("PLAY_SAFE sets of; the line leaves it ON"); brainsafe turned off ("EXEMPT but PLAY_SAFE turns it off"). Logs in `logs/`.

## Stack findings while building the tree (8d973774 + CRV17 + CRV17B + CRV17C, apply order in this README's last section)
1. **G1 (safebrains_v70) duplicates A6 (brainsafe_v70):** the same fix to `brains.gd` _rec. They conflict (git -3 leaves conflict markers), so **land one**. This tree has A6 only.
2. **F10 (perid_v70) conflicts with F9 (foldforce_v70)** on `data/v70/crv17b_c2.json` (both add a flag). Fix: apply F10 with `--exclude=data/v70/crv17b_c2.json` and add `"perid_v70": true` by hand (done here).
3. Everything else applied clean in this order: CRV17 00, 12 (1+2+12), 3, 5, 6, 8, 9, 10, 11, 13, 14, 15, 16, 17; CRV17B 00, 9, 7, 1, 2, 3, 4, 5, 6, 11, 12, 13, 14, 14b, 15, 17; CRV17C A1, A2, A3, A4, A6, B2, B3, B5, B6, C2 p1+p2, E1 (on ALL), E2 (+doc), E3, E4, E5, E6, E7 (+doc), E8, E9, F1 (+doc), F2, F3, F4, F5, F7, F8, F9, then F10 as above.

## Owed / not done
- The PC's own PLAY_SAFE.bat may differ from the sync copy. Run the gate on it; `--fix` writes the missing lines.
- Not added to precut.py (I4 owns precut changes this round). It is one call if wanted.
