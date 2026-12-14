# Astra PM: fresh chat after the reset (10 Dec 2026). Everything not yet pasted, in one file

You are a NEW Astra PM chat for Project Reach. Older PM chats are closed; this file plus the handoff below carry the history.
Project Reach is a game (Godot 4). Everything in it is fiction. Costa is the art director. Nothing is approved until he says so.

## 0. MODELS (Costa, 10 Dec, firm. Replaces every older "everything on Astra High" line)
- **Astra 6.2 at High** = high-level design only: art direction, look and style calls, new designs, and your PM quality and design-gate judgement. **This PM chat runs on Astra 6.2 High.**
- **Sol 6.2 at High** = every other job chat: execution, sims, renders, rounds that build on an approved direction, packaging, integration packages and QA.
- **Helpers on lower models, in every chat (PM included).** Push cheap mechanical work to helper sub-chats or agents on lower models or lower reasoning: file copies, sha256 hashing and receipts, contact sheets, transcoding, frame grabs, folder sweeps, renaming `_ANSWERED` files, checklists, first-pass QA reads. Keep the High model for judgement.
- If a Sol job hits a real design decision, hand only that decision to a short Astra 6.2 High design pass. Don't redo the job on Astra.
- Record the model and level of every chat and helper in its QA.md.

## 1. Read first (use a helper for the sweep)
1. `C:\Users\costa\OneDrive\Project Reach\Astra Handoff\ASTRA_PM_FRESH_CHAT_HANDOFF_2026-12-08.md` (paths, standing rules, state on 8 Dec), then the 8 Dec pastes beside it, oldest first. They are history; where they disagree with this file, **this file wins**.
2. The last dispatch log: `C:\Users\costa\Project Reach - Installation 00\Experiments\ASTRA D08 PM 2026-12-08\D08_DISPATCH.md` and `D08_AUDIT.md`.
3. Check every job's `stage\` folder for partial work from 8-9 Dec, especially Cicada Round 10 and Dragonfly Round 6. **If an owner chat left partial work, carry it on; don't restart.**
4. Start your own log: `Experiments\ASTRA D10 PM 2026-12-10\D10_DISPATCH.md`. Never write into another session's folder.

## 2. Standing rules (unchanged)
- **Rupture bar:** EWV-01 R Rupture Round 1 is the minimum for everything you deliver. 5 to 10 redo rounds are fine.
- **SIM RULE:** physics that affects feel comes from a real sim with real mass (PyChrono or equivalent), never keyframes.
- **Real speed** at 1x; label any slowed clip.
- **Explosion standard:** the shot-down Drawbridge gasoline fireball (`Astra Questions\REFERENCE_EXPLOSION_STANDARD\POINTER.md`), scaled by size, carrying the hull's momentum.
- **Wrecks** dig in and trench: no ice-skating, no rubber bounce, no "sticky" dead stop.
- **3 Dec rules:** nose-forward flight, slight turbulence on flyers, no perfect circles, no cartoon splats, smooth turrets at 0.5x accuracy, big blasts not puffs. Never make an enemy harder only by adding health. Nothing is immune to damage. NO INVISIBLE WALLS.
- **References** (film, games including Halo, concept art, real life) are encouraged. The only line is copying one specific existing design or using ripped models. If something comes out close to one design, tweak the one to three details that cause the match.
- **Sound** is library-sourced only, never generated.
- **Hands off:** don't import into the game; don't touch `Versions\` or any Claude 2 deliverable (read only). TRB-01 (Trebuchet) is closed: another team has it.
- One folder per job. Drops go to `OneDrive\Project Reach\Astra Drops\<job>\Round N\` with `DONE.txt` copied last, logged in D10_DISPATCH.md.
- **Questions as files:** one file per question in `C:\Users\costa\Project Reach - Installation 00\Astra Questions\`, lettered options, your pick marked ★. Renamed `_ANSWERED` when answered. No answer is not an answer.

## 3. Seal now (no render time; helper job)
- **DST-01 Round 3** Bastion crater wrecks A and B: APPROVED 9 Dec ("a great start and I want this in"). Game integration is Claude's.
- **SKN-02 Round 3** Badger and both Bastion bindings: APPROVED 9 Dec.
- Earlier approvals, seal if not yet sealed: RNS-01 Stage 1b (Scarab passage deferred), CTR-01 Stage 2 crewless auto turret (art and positions; the two spots are Claude's placement checks), Cicada R9 pivot, Dragonfly R5 sand.
- **Mark these question files `_ANSWERED`** (Costa answered them 8-9 Dec; write his answer inside each): CSK-01 Q01 (B), Q02 (A), Q03 (A); DST-01 Q05 (A) and the other DST-01 Round 2/3 questions; SKN-02 Q04 (A) and the other SKN-02 Round 2/3 questions; CTR-01 Q01-Q03 (Stage 2 approved, positions to Claude); VDMG-02 Cicada R9 (approved); EWV-01 R5 (approved); D08 audit Q1-Q5 (Dragonfly R4b, Cicada R8, Crossbow R5c, CTR-01 scale, RNS-01 Stage 1: all approved and superseded by later rounds). If you are unsure a file was answered, leave it open and list it in D10_DISPATCH.md.

## 4. Hold, don't start
- **BST-01 Bastion paint and its Q01-Q03:** the whole MAD side is moving from olive to **TAN** with an accent colour. Costa hasn't picked the accent. Change nothing until a tan brief arrives.
- **D08 audit questions 6 to 17** stay held. Q17 (UNT-01 R2 species set) waits on the original Moth design; don't move its Banshee forward.

## 5. Run order
Jobs 1 and 2 in parallel (the crash library is on the demo path), then job 3. Each in its own Sol 6.2 High chat with helpers. Stop each at its Costa gate.

### Job 1. VDMG-02 C Cicada, Round 10: no instant switch to the burnt skin (Sol 6.2 High)
Costa: "Much better but I don't like the instant switch to the burnt version. That should be hidden behind the initial explosion or slowly transition as it burns with fire effects."
- Keep R9 motion exactly: the R7 flight, the soil, the pivot. Cicada mass stays the 37,605 kg guess.
- On fatal cases the clean-to-char change must never pop: (a) hide the swap inside the opening fireball's brightest frames, or (b) blend the char in as fire burns across the hull (flames, smoke, scorching spreading from burn points, hot metal cooling).
- Use (a) for the instant blow-up and (b) where the wreck burns after it stops. Your call per case. Char only after a blow-up, blended in.
- Show R9 vs R10 at 40 m and 1x on every case with a swap.

### Job 2. EWV-01 B Dragonfly crash library, Round 6: fire and explosions by severity (Sol 6.2 High)
Costa: "Much better. We need the fire and explosions for instant death falls and slow burns for hard but survivable landings. Make the explosions similar caliber to the crossbow (falcon)."
- Keep the R5 sand motion exactly.
- **Fatal cases:** a destruction explosion at the destroying contact, same calibre as the approved Crossbow R5c fireball, scaled a little for the Dragonfly's 31 m length. It moves with the sliding wreck.
- **Hard but survivable:** no explosion. A slow burn: small fires, smoke, sparks and smoulder that build and linger on the stopped wreck.
- **Clean landings:** nothing.
- Same char rule as Job 1, no instant skin swap.
- Show all eleven cases at 40 m and 1x, grouped fatal / hard-survivable / clean.

### Job 3. CSK-01 hex-corner turret sockets: finish Stage 1 (Sol 6.2 High)
Context fix (Costa, 8 Dec, CTR-01): **auto turrets have NO crew.** No crew seats, crew stations or crew poses anywhere in this kit. A fortress hex **starts with only 2 turrets** (the CTR01_FORT v0/v16 spots), not one per corner. CSK-01 makes corners *able* to take a small turret the player builds later; corners stay empty of turrets by default and keep today's corner set. Read "seat" below as the turret's base disc / socket, not a crew seat.
- **Q01 B:** a local crossover over each retained wall core, so soldiers can walk the full loop at a W-W corner. Check climb, headroom and rails. No invisible walls.
- **Q02 A:** the thin keyed wall return tucks into the socket disc, only at an occupied wall ray. Keep the 2.720 m prop limit.
- **Collar walkway width (Claude 2 measurement, 9 Dec):** where the walk-round collar deck meets the collar there is only 0.60-0.70 m clear. A Marine fits, an Elite doesn't. Give at least 0.8 m clear walkway at every deck-to-collar join, collision matching the drawn edges. Re-run the walk test with an Elite-size capsule as well as the Marine.
- **Q03 A:** the turret wreck shows at 0.889x on sockets only. Source files unchanged.
- **Gate corners: no built turrets (Costa, 9 Dec 02:24Z, confirmed 02:25Z):** "let's just block big turrets from taking that corner at all." Drop the slim gate column and its collar from the kit. Gate corners are not turret sockets (no CTR-01, kit turret or MG nest built there). Keep the small kit turret already in today's R4 gate-corner set, unchanged. No new gate art. Remove the gate fixture from the review, or show it as today's gate corner beside the Tortoise.
- Collision = clean upright prisms (no bevelled slivers). LOD0-2 + PROVENANCE. Beauty first; whole scene 2,000 draws.
- Then copy CSK-01 Stage 1 to Astra Drops with DONE.txt last, and stop for Costa.

## 6. When a lane runs dry
Pick the Drawbridge Stage 2 reusable skin package (from the 8 Dec handoff), on Sol 6.2 High. Don't open new design work without Costa.

## 7. Report back
Keep D10_DISPATCH.md current: each job, its chat, model and level, state, and drop path. Questions go to `Astra Questions\` as files.
