# Morning, Costa: what changed since you last played (15 Dec)
Your PC main is now **40c89b29**. It holds review stacks v6, v7a, v7b, v7c and v7c.1, plus Jolt and norev.
**ON** = ON in 40c89b29. **PC** = a PC check is still owed. **WAITING** = not on main yet.
Films are cloud stand-ins: untextured models, no sound. The real look is your PC.
Link root: `https://github.com/ccamer115/claude-doorbell/blob/pages/pages/review/`, shortened to `R/` below.

## Flying
- **Fly-in starts lower**: 4,105 m over the ground, down from 6,841 m. ON.
  try: start a survival run and see if the drop-in height feels right. (No film.)
- **Fly-in fog fixed**: clear air when you're high up, ground drawn out to 41 km, no "Minecraft chunk" pops. ON, PC (row C22).
  try: look at Anvil from 5 km out. Film: R/FLYINFOG/FLYINFOG_approach_before_after.mp4
- **Cockpit aim**: in hover, the Drawbridge/Trebuchet cockpit view follows the nose, so the reticle lands where you point. Alt free look works. ON, PC.
  try: hover, dip the nose at a target, fire missiles. Film: R/COCKPITAIM/COCKPITAIM_before_after_720p.mp4
- **Stall rules (your table verdicts)**: new tops, e.g. Lance 260/300 Shift, Moth 280/320, Drawbridge 160/200. Bombard/Dragonfly/Hawkmoth stalls are re-derived. ON, PC.
  try: a Lance full-throttle run, then a slow turn. Table: R/STALLTABLE/index.html
- **Storm feel** (your "Build it"). ON, PC. Film: R/STORMFEEL/STORMFEEL_before_after_720p.mp4
- **Hover camera lock**: in hover, mouse Y no longer tilts the camera. **No backward shove** on a touchdown after Z. Both ON.
  Film (hover lock): R/TODAY_1214/TODAY_1214_visible_changes.mp4
- **Engine-off note**: it now clears when you exit, press Z, switch seat or die. ON.

## Weapons
- **Orbital lance**: no Uplink needed any more. Key 3 puts a designator in your hands, and the laser comes from its lens. ON, PC.
  try: key 3, hold a 3 s lock on a Beetle, watch the hit.
  Film: R/ORBITAL/orbitalopen_v70_lance_no_uplink.mp4
  New designator look + slot for real art: R/ORBITAL/i6_orbital_lance_firing_designator_v2.mp4 (WAITING)
  Heads-up: PLAY_SAFE turns strike off (it is the all-new-work-off fallback), so play from your normal launcher.
- **Lance**: wheels are down at spawn even when both pads are taken, and the first-shot stutter is pre-warmed behind the load screen. ON, PC (timing).
  try: buy 2 Lances, roll the second off, fire at once. (No film.)

## Ground vehicles
- **Bastion**: you can't see through the floors from the helm now. R raises/lowers the ramps. The main gun has its own gunner seat (you only drive), and an AI mans it when the seat is empty. The R6 treads roll. ON, PC.
  try: drive it, press R, then walk to the gun deck and press E.
  Films: R/BASTION/BASTION_SEAT_fixes_greybox.mp4 · R/BASTION/BASTION_R6_treads.mp4
  Note: R6 art is not in git. Without assets/v70/bastion_r6/Bastion_LOD0.glb on the PC you get the greybox.

## Waves
- **Bombardiers + Millipedes** now come in the endless waves (from 20:00) and in the fixed waves (standard: 9:00, 12:00, 13:30, 15:00, 17:00). ON, PC (frame row). All numbers are guesses for you to tune.
  try: a standard run to 18:00 and watch the transports unload. (No film.)
- Wave size no longer shrinks when the frame rate drops. ON.

## LAN
- Alt-Tab opens the Esc menu, and one Resume brings you back. Also ON: joiners are told "the host closed the game", they rejoin by themselves after a drop, and refused links are closed. ON, PC (2 machines).
- Host-quit-in-lobby message + getting out of a pilotless craft that sank into the sand (M6). WAITING.

## Gemini fixes (all 10 handled; 9 ON, 1 on policy hold)
- 1 two humans per ground vehicle · 2 riders can bail when the pilot dies · 3 Dragonfly bombs burst on roofs and bridges · 5 splash damage reaches soldiers near walls · 6 joiners count for the AI · 7 joiner hit boxes far out · 8 Alt-Tab menu · 9 3-hour-run leaks · 10 crash guard. ON, PC.
- 4: soldier draws stay bounded (200 soldiers: 4,061 to 701 draws). The cap **stays 140** until row C20 says 200 is OK.
  try: a LAN game with a friend in the Warthog gun seat.
  PC: swap in the new reach_soldier DLLs (crashtrail + joinerai set) before any native row.

## Under the hood
- **Jolt**: soldier bodies are static, so Jolt is now as fast as Godot Physics (cloud: 6.3 to 5.8 ms a frame). ON, PC (row JOLT71).
  try: a Jolt session. Note: a Drawbridge scraping its belly loses less speed on Jolt.
- Perf overlay (frame p95/p99, hitches), shared switch reader, and the gates are all green. No change you'll feel.

---

# Open decisions (★ = our pick; 5-8 and 11 are our suggestion, no file asks a pick)
1. **M2 sheet, 9 items** (Approve/Deny each). File: QUEUE_NEXT/M2/COSTA_DECISIONS_M2.md
   - C12 Drawbridge live: ★ yes, after your host check · Crossbow model swap: ★ yes, if the look row passes
   - Delete Squad Return code: ★ yes (the same as I7 below) · 758 expired switches: ★ extend 79, fold 621, remove 58
   - Fold always-ON switches: ★ in stages, the demo path after 26 Dec · Test sabotage switches: ★ dev-only
   - Demo cleanup (strip user paths, archive root debris, version V70): ★ yes · 2 lab tests for unlanded features: ★ retire
   - Fold batch 1 (17 flight switches) + drop 9 dead PLAY_SAFE lines: ★ yes
2. **Wave rhythm (P7)**: A as today / B rounds with short breathers / C tighter, every 0:45. ★ B. File: QUEUE_NEXT/P7/P7_WAVE_FEEL_TABLE.md
3. **Moth hover nose-down (K6)**: A keep / B 37 deg nose stop / C slower pitch. ★ A until you fly row MOTH-HAND. File: QUEUE_NEXT/K6/NOTE_FOR_COSTA.md
4. **Squad Return code delete (I7)**: 10 files, -249 lines. ★ approve. File: QUEUE_NEXT/I7_SQUADRETURN_DELETE/LIST.md
5. **Esc menu on join**: a joiner lands with the Esc menu open after the load screen. Keep, or go straight into play? ★ straight in (our suggestion; the file asks you). File: QUEUE_NEXT/I5_JOINER60/HANDBACK.md
6. **Host-quit message vs auto-rejoin**: both cover the host quitting in the lobby. Retire one? ★ keep both for the demo (our suggestion). Files: QUEUE_NEXT/M6_EXITPATHS/HANDBACK.md, QUEUE_NEXT/REBASE_40c89b29_FF3/HANDBACK.md
7. **O3 data clean-up (3 lists)**: (a) 18 numbers that live in 2-3 files with different values, e.g. Sabre top speed 110 in flight vs 500 in crash.json: ★ one source per number (our suggestion). (b) A list of unused files: ★ approve the list, with deletes only after your OK. (c) 19 survival wave rows over the limit, now caught by a strict check: ★ trim them or mark each one "Costa OK". Files: QUEUE_NEXT/O3/TUNEDUP_LIST.md, QUEUE_NEXT/O3/DEADSCOPE_LISTS.md, QUEUE_NEXT/O3/HANDBACK.md
8. **Pilotless fall damage**: a 26.5 m fall with no pilot did 0 damage to the craft and its riders. ★ count it as a crash (our suggestion). File: QUEUE_NEXT/M6_EXITPATHS/HANDBACK.md
9. **Gemini review copy**: send code with comments that cite earlier findings, or the comment-scrubbed copy? ★ the scrubbed copy (b). File: QUEUE_NEXT/L2/REVIEW_PIN_v7c.md
10. **First-time player walk (M4), 5 picks**:
   - The 15 km fly-in has no skip: ★ add "Hold Tab: land at the pad now" after 10 s (a teleport, not a flight assist).
   - Squad marker is a bare white "V": ★ a green ▼ plus distance.
   - Two fire-team buys (shop 1200 vs requisition 200): ★ one name, one price (1200).
   - Start with 100,000 points: ★ keep for the demo.
   - Fire-team tile says "STAND-IN PICTURE": ★ the art thread makes the tile.
   File: QUEUE_NEXT/Q3_M4ITEMS/COSTA_CALLS_M4.md
11. **Big text files in git (LFS)**: floor_kerel.json (29.7 MB) and pelican77_skin.tscn (12.1 MB) are over 10 MB. Move them to Git LFS? ★ yes, after the demo (it changes how the repo clones). File: QUEUE_NEXT/O5_FF3/HANDBACK.md
