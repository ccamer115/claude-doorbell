# ASTRA PM PASTE: a-skn01 SKN-01 wreck skins, RESUME after the reset (Claude2 draft, 14 Dec 2026). Fiction: a video game.

Same chat and rules as ASTRA_PM_PASTE_RESET_2026-12-10.md (models: PM Astra 6.2 High for design calls only; job chats Sol 6.2 High; helpers on lower models). The full brief is unchanged and still governs: `Handoff Documents\ASTRA_SKN01_WRECK_SKINS_2026-12-03.md` with Costa's seven answers (all A, 3 Dec 23:58Z). This paste only says where it stands and what runs next.

**Astra usage is ~13% (Costa 14 Dec ~07:00 ET). Run ONE vehicle at a time and stop at its gate. Push copying, hashing, contact sheets and first-pass QA to helpers.**

## Where it stands
- **Drawbridge = DONE on Astra's side.** SKN-01 Drawbridge Stage 2 (Round 6 package) APPROVED 10 Dec PM ("Claude does the binding checks"). Do not reopen it. Its package is the template for the others (one opaque hull shader, state masks, zero extra draws vs each pose).
- **Cicada and Dragonfly crash libraries are APPROVED** (VDMG-02 C Cicada R10, EWV-01 B Dragonfly R6, 10 Dec). Their accepted hull/piece meshes, survivable pose and release/settled signals are the geometry source (answers 2, 6, 7). No new crash sims.

## The rules in one place (from the brief + Costa 3 Dec, all still firm)
| state | when | surface |
|---|---|---|
| A normal | alive, and while falling and still steerable | clean skin; hit marks ok; no soot (an engine on fire may streak soot only downwind of that engine) |
| B crash-landed (survivable) | comes down without blowing up | SAME clean paint, scraped: bare metal at bent edges, chipped paint, sand/dust packed on the side that hit, cracked glass, oil streaks. VDMG geometry. NOT burnt |
| C exploded | blown up, air or ground | charred, driven by burn sources (engines, breaks, fireball side), never one even black; paint and markings survive in patches. MAD = soot, blistered paint, heat tint, glowing seams. Amalgam = violet-white crack glow cooling to dark GLASSY violet scorch, crazed shell |
| blend A -> C | from the kill until pieces stop | light/clean while falling; char spreads OUT from burn sources as pieces slow and settle (grown mask, never a fade or cross-dissolve); then hot -> smoulder -> cold, S ~1 min, M/L ~5 min, then fade |
- ONE material per vehicle with state parameters and masks. **Zero extra draws** vs intact, proven per pose.
- Out of scope: fire, smoke, sparks, sound (DFX-01 P2), breakup and crash sims (VDMG-02 / crash library), hitboxes (VDMG-01), game code (Claude binds behind a switch).
- Rupture bar (EWV-01 R) minimum; explosion standard = shot-down Drawbridge; wrecks dig in; real speed; no perfect circles, no splats; references welcome, never copy one specific existing design or texture.

## Run order (one at a time, stop at each Costa gate)
1. **Cicada** (Amalgam M): Stage 1 look board + films on the approved R10 crash library. Stop.
2. **Dragonfly** (Amalgam S): same, on the approved R6 crash library. Stop.
3. Round 2, other flyers that have an approved game model (list the rest as "waits for model"). **Trebuchet waits for its rebuild.** **Moth: skin the in-game Moth model only; never touch Banshee_UNT01_R2.**
4. Round 3 ground: Coyote, Bull, Bombardier pilots, then the rest of the Desert Firebase roster.
- **No Spirit wreck skin.** The capital ship is gone from the desert map (nospirit_v70, Costa 14 Dec).

## Texture budget: FLAGGED
No size budget is stated in any record we hold. **Assume the source texture set of each vehicle (same count and resolution as its approved intact skin; masks may pack into the channels of one extra map).** Write the MB per vehicle in the cost sheet, and put a Questions file to Costa if any vehicle needs more than its source set.

## Each Stage 2 package must pass the bind gate
LOD0-2 untouched or with matching masks per LOD; textures + masks at 1x and 2x; SKN01_PARAMS.md (each value ratified or GUESS); cost sheet (draws per state = intact, texture MB); negative controls (planted uniform black FAILS "not uniform"; planted soot on crash-landed FAILS "survivable = no char"; raised copy FAILS seating); PROVENANCE (original, sources listed); CURRENT.json sha256; zip. Claude runs `astra_bind_check.py` before binding behind `REACH_WRECKSKIN_V70` (data ON after Costa's look yes, env `REACH_WRECKSKIN_V70=off` restores today's vehdmg darkening).

## Drops
`OneDrive\Project Reach\Astra Drops\SKN-01\<Vehicle>\Round <n>\`, REVIEW.md first, DONE.txt last; log in D1x_DISPATCH.md. Questions as files in `Astra Questions\`, ★ on your pick.
