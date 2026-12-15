# LANCESTUTTER: lancewarm_v70 (Costa 02:09Z 15 Dec "There was a big stutter when firing the lance") — part 1 (first-shot spike). Part 2 (gear at spawn) is the wavemix thread's.
Done 02:35Z 15 Dec, cloud, base 11273cdc + REVIEW_STACK v6 (13e1cad4). Switch default ON; PLAY_SAFE line in PLAY_SAFE_add_LANCEWARM.txt.

## Cause (measured, cloud headless, Lance bought in the desert, 5 bursts x 20 Guns.tick calls each timed)
- Switch off: first Lance gun tick 6.56 ms; every later burst's first tick 0.17-0.30 ms (medians 0.13-0.18 ms).
- The extra ~5-6 ms is the first Rounds.of(): it builds GunRoundsV66 (3 ShaderMaterials, 3 MultiMeshes, a lamp) on the first shot, plus the craftgunsnd slot WAV load (~0.6 ms here with a stand-in wav; the wavemix probe saw 2.0 ms with the real one). Matches LANCE_FIX/stutter_handover/FINDINGS.md (7.56 ms round 1).
- Not measurable in the cloud: the GPU shader/pipeline compile on first draw (PC row below).

## Fix
- fps/v70/lancewarm/lancewarm.gd warm(game), called from desert_game_node right after the firstshot serve line (behind the load screen):
  holds the craft gun sounds now (2 sounds, ~2 ms), and builds the rounds renderer with call_deferred (the desert is set up inside the root _ready, where the viewport refuses add_child; the deferred call lands at the end of that frame, still behind the load screen: 3.5-3.8 ms).
- The renderer sits hidden and idle until a shot (all MultiMeshes invisible, lamp energy 0).

## Gauge tests/v70lancewarm/g_lancewarm.gd
- ON PASS: LW-PRE ok (renderer on the viewport + shot sound held before the first shot); LW-FIRST first tick 0.40 ms vs later 0.27 ms (+1.0 ms margin); LW-ROUNDS 20/20/20/20/20.
- Red REACH_LANCEWARM_V70=off: FAIL bad=2 (LW-PRE false/false; LW-FIRST 6.56 vs 0.30 ms). Logs in logs/.

## Gates (bat = v6 PLAY_SAFE + the 2 lines after line 556)
swreg GREEN, hdr written (commit), playsafe only the known hitfill_v70 red (lancewarm OK), dupkeys GREEN, warnscan GREEN (0 new).

## Goldens
- boot_world moves by exactly the renderer: +1 Node3D, +3 MultiMeshInstance3D, +1 OmniLight3D (nodes_total +5). Intended; re-record on the PC. Dumps logs/bw_lw_on.json / bw_lw_off.json.
- Others not touched (the warm runs only on desert load and does no game logic).

## Files
- LANCEWARM_lancewarm_v70_on_11273cdc_v6.diff (full, with swreg) and LANCEWARM_lancewarm_v70_code_only_no_swreg.diff + swreg_entry_lancewarm_v70.json (merge by key).
- Code-only diff checked: applies clean on ac1dcb0a (NEXT10) + G9 + NB5 + NB8 + vrowsonce fix.

## PC rows owed
1. Frame row: first Lance shot frame ms vs the next 20 shots, ON vs REACH_LANCEWARM_V70=off (this includes the GPU shader compile the cloud can't see). If ON still spikes, the remaining part is the GPU pipeline compile on first draw: the next step would be to draw the three round materials once behind the load screen.
2. Desert load time ON vs off (expect about +6 ms).
3. boot_world golden re-record (+5 nodes).
