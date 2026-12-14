# ASTRA SKN-01: vehicle skin states (clean, crash-landed, exploded and charred)

Written 3 Dec 2026 by Claude (project thread "Brief Astra on wreck and damage skins").
Astra's working folder: a new `Experiments\SKN-01 <Chat> Wreck Skins 2026-12-03\` per chat (never another chat's folder).

Project Reach is a ground and air war game in Godot 4, first person up to a 60 m commander view. Everything in it is fiction. Costa is the art director. Nothing here is approved until he says so.

**Questions go as files** in `C:\Users\costa\Project Reach - Installation 00\Astra Questions\`, one file per question, named `<YYYY-MM-DD_HHMM>_SKN-01_<topic>.md`: the question, lettered options, your recommendation marked ★, and what you do meanwhile. Keep working on your ★ while you wait. Claude checks the folder and brings Costa's answers back; answered files get `_ANSWERED` added, never deleted.

---

## §0 First: find what already exists (mandatory)

Claude's sweep found this. It may be incomplete: search your own earlier chats, records and handoffs too, and write `SKN01_INVENTORY.md` in your new work folder. If something you find contradicts this brief, the record wins: say so in a Questions file and stop that part.

| What | Where | State (record) |
|---|---|---|
| **The game's current dead look (the thing Costa dislikes)** | `vehdmg_v58.gd` + `data/v58/vehdmg.json`; crash stand-in `Experiments\v66_lane_CRASH\source\fps\v66\crash\hulldmg.gd` | Wreck = the same model **darkened all over at once**, tilted and sunk ("never a new shape", because no art existed). The crash stand-in squashes the intact model's own parts. This is why dead vehicles read as burnt too early and too evenly. Your work replaces the darkening. |
| VDMG-01 ground vehicle damage states: `_DAMAGED.glb` (50 %), `_WRECK.glb` + `_WRECK_COLLISION.glb`, `FX_SMOKE_*` / `FX_FIRE_*` empties | brief `Handoff Documents\ASTRA_VDMG01_VEHICLE_HITBOXES_DAMAGE_2026-11-25.md`; drops `OneDrive\Project Reach\Astra Drops\VDMG-01\Round 1..3\`; `Handoff Documents\VDMG-01_HANDOFF.md` | Delivered for the old roster (Warthog = Coyote, Scorpion = Bull, Elephant = Tortoise, Wraith = Bombardier, Ghost = Flea, Shadow = Millipede, Scarab = Titan Beetle). Hitboxes partly approved; the damaged/wreck **geometry** is your bent-and-broken base for the ground crash-landed state. |
| VDMG-02 aircraft crash damage: 4 crushed areas per craft, detaching or crumpling engines, full wreck | `Handoff Documents\ASTRA_VDMG02_AIRCRAFT_CRASH_DAMAGE_2026-11-27.md` + `..._ADDENDUM_WING_BREAKUP_...` | Brief approved 27 Nov. Only the Drawbridge chat ran. |
| **Drawbridge (ex-Pelican) breakup, Addendum A Stage 2** | `Official Sprites\UNSC\craft\pelican_d77\vdmg02a_stage2\` (CURRENT.json); model `...\pelican_d77\air01_r4\` | **APPROVED + installed** 28 Nov. This is the explosion standard and the exploded-state geometry for the Drawbridge. |
| Explosion standard reference | `Astra Questions\REFERENCE_EXPLOSION_STANDARD\POINTER.md`; fireball = `OneDrive\Project Reach\Showcase\crash_hero_v2\` (switch crashhero_v66) | Approved 30 Nov / confirmed 3 Dec. |
| VDMG-02 C Cicada (ex-Phantom) shot-down damage + wreck | `Experiments\VDMG-02 C Cicada 2026-12-02\`; drops `Astra Drops\VDMG-02\Cicada\` | R1 failed (weak smoke, floating wreck) → R2; Cicada crash library method **approved 3 Dec**. |
| DFX-01 P2 shared flyer damage kit (smoke → blow up → wreck), MAD + Amalgam × S/M/L | `Experiments\DFX-01 P2 Flyers 2026-12-02\`; drop `Astra Drops\DFX-01\Phase 2 Flyers\Round 2\` (Cicada M, Dragonfly S, Crossbow check) | Round 2 delivered, awaiting Costa. Its stage 5 says "burning wreck … to smouldering, then to a cold scorched wreck". **Your skins are the surface that kit sits on**: match its timing and faction families, don't redo its fire or smoke. |
| DFX-01 ship fire/smoke R2-B (cinematic) | `Official Sprites\Shared\effects\dfx01-ship-damage\v1\` | APPROVED final 27 Nov. Look reference for fire on metal. |
| Crash site dressing (ST-2), terrain mark kit (KIT-2..5), crash library | `Astra Drops\ST-2\`, `Astra Drops\KIT-*\`, Cicada crash library R3 | ST-2 R2 and KIT-2..5 approved 3 Dec. Sand scuffs and dust on the crash-landed skin should match KIT colours. |
| Desert set-dressing hulks (Claude, 28 Nov) | project files `desert-wrecks/` (WRECK_*.glb, `WRECK_shared` palette) | Static scenery; not this job, but don't contradict their look. |
| Rename map (game files still use old names) | `/mnt/project-files/setting/RENAME_MAP_2026-11-30.csv` (copy on PC in Handoff Documents) | Use NEW names in everything you write. |

---

## §1 Why this exists

Costa, 3 Dec 23:01 UTC (crash system rulings, firm):
- "Vehicle stays **intact while player inputs still work**; breakup only when killed in the air."
- "**CHARRED skin ONLY if it blows up**, blended in as it stops (light/clean while falling)."
- "**Survivable crash-landing = clean skin, bent/broken/disabled, not burnt.**"
- Live flight physics in the air; the crash pose is chosen at ground contact from angle, speed, attitude, which part hits first, vehicle type, spin, sink rate and ground type.

Costa, 3 Dec 23:18 UTC: "Should we kick off something for Astra to do proper skins for exploded and normal vehicles?" His complaint: dead vehicles today look burnt too early and all one even colour.

So every vehicle gets **three skin states** plus **one blend**:

| State | When | Geometry | Surface |
|---|---|---|---|
| **A. Normal** | alive, and still falling while the player can steer | intact (or VDMG-02 crushed areas only if hit) | the real clean skin. Bullet scars and small hit marks are fine. **No soot, no charring.** An engine on fire may streak a little soot downwind of that engine only. |
| **B. Crash-landed (survivable)** | disabled craft or vehicle that comes down without blowing up | bent and broken: VDMG-01 `_DAMAGED`/`_WRECK` geometry for ground vehicles, VDMG-02 crushed areas + torn engines for flyers | **the same clean paint**, now scraped and scuffed: bare metal at bent edges and scrape lines, chipped paint at impact areas, sand and dust packed into the side that hit, cracked glass, oil or coolant streaks, broken lights. **Not burnt.** Reads at 50 m as "it crashed", not "it burned". |
| **C. Exploded** | killed (blown up), in the air or on the ground | breakup pieces (VDMG-02 style) or the full wreck | charred: heat-blistered and burnt-off paint, black soot, heat tint on bare metal (straw, blue, grey), glowing ember seams that cool, ash-grey burnt-out interiors, melted glass. **Not one even black.** Burn is heaviest where fire was (engines, fuel and ammo areas, breaks, the side facing the fireball) and patchy elsewhere, with some original paint and markings still showing. |
| **Blend A → C** | from the kill until the pieces come to rest | — | **Light/clean while falling** after the explosion; the char **spreads in as the pieces slow and stop**, from the burn sources outward (a grown mask, never a uniform fade or cross-dissolve). Then hot → smouldering → cold over the wreck's life (S class about 1 min, M and L about 5 min, Costa 2 Dec), embers dimming, then the fade-out. |

Faction families (from DFX-01 P2, keep them):
- **MAD** (Drawbridge, Trebuchet, Bombard, Crossbow, Ballista, Lance, ground vehicles): fuel fire on painted metal. Soot, blistered paint, heat tint, glowing seams.
- **Amalgam** (Cicada, Dragonfly, Moth, Yellowjacket, Horntail, Leech, Hawkmoth, bug vehicles): plasma. Violet-white heat glow in cracks cooling to **dark glassy scorch**, crazed and crackled shell, lavender vapour residue. Not a MAD soot look painted purple.

**References encouraged** (project rule): real burnt-out vehicles and aircraft wreck photos (crash investigation, war footage, scrapyards, wildfire car shells), film wrecks, and how games handle it (Battlefield and Squad burnt hulls, Helldivers 2 wrecks, Arma, War Thunder burning tanks, BAR/SupCom wreck fields, Halo vehicle wrecks). Build a mood board with sources in `SKN01_REFERENCES.md`. The only line: don't copy or match one specific existing design or texture. If something ends up close, change the one to three details that cause the match.

---

## §2 Standing rules that apply here

1. **The Rupture (EWV-01 R) is the minimum quality bar.** Redo internally 5 to 10 rounds before Costa sees it. Every round has `BAR_CHECK.md` with a side-by-side strip (your skin next to the Rupture and the Drawbridge Stage 2 explosion frames).
2. **Explosion standard:** the exploded state must look like the aftermath of the shot-down Drawbridge gasoline-style explosion (`REFERENCE_EXPLOSION_STANDARD\`), not a light scorch.
3. **Wrecks dig in, never ice-skate.** Every film shows wrecks seated in the sand with the trench and berms (KIT-2..5 marks), no floating. Raised-copy negative control stays.
4. **Real speed** in every film. **Nose-forward** flight; **light turbulence** on anything flying.
5. **No perfect circles** in any scorch or ground mark. **No splats**: no flat dark blobs on the paint; the burn must follow the panels, seams, edges and fire sources.
6. **Whole-scene draw budget (about 2,000 draws), beauty first, no low hard caps.** The skin states should cost **no extra draw calls**: one material per vehicle with a state parameter and masks (char amount, scrape amount, ember heat), not a second mesh or second material swapped in. If you think a state needs more, say so in a Questions file with numbers.
7. Wrecks are never immune to damage (rule 21) and stay crouch-enterable where they were before.
8. New names only. No ripped textures; free sources with provenance in `SOURCES.md`.

---

## §3 First, your opinion (then stop)

Write `SKN01_ROUND1_OPINION.md` (one or two pages):
1. How you build the three states and the blend for one vehicle: which textures or masks (for example: a baked burn-source mask, a scrape/edge-wear mask, a dust mask, a heat/ember mask, a cooled-char colour set) and one shader with parameters the game drives (`char_amount`, `char_spread` from sources, `heat` 1 → 0, `scrape_amount`, `dust_amount`). Keep it engine-real for Godot 4.
2. How the char **spreads** from burn sources as pieces settle, and the timing curve against the DFX-01 P2 fire stages (hot, smoulder, cold).
3. MAD vs Amalgam surface recipes.
4. How the crash-landed state reuses VDMG-01 / VDMG-02 geometry and where new geometry is needed.
5. Per-vehicle texture memory and the cost check plan.
6. Anything we haven't thought of, including "this can't be done well this way".

Then stop for Costa.

---

## §4 Order and stages (stop at every gate)

**Round 1 pilot (one chat each):** **Drawbridge** (MAD M, approved model + approved breakup), **Cicada** (Amalgam M, crash library approved), **Dragonfly** (Amalgam S). These three prove both families and both sizes.

**Round 2, the other flyers:** Bombard, Crossbow, Ballista, Lance, Moth, Yellowjacket, Horntail, Leech, Hawkmoth: only those that have an approved model in the game; list the rest in the inventory as "waits for model". **Trebuchet waits** for its rebuild (Sat 12 Dec brief `handoff/astra-d01/TREBUCHET_WEEKEND_REBUILD_BRIEF_FABLE52_2026-12-02.md`); do its skins on the rebuilt model.

**Round 3, ground vehicles:** pilot **Coyote** (MAD light) and **Bull** (MAD tracked) and one Amalgam bug (**Bombardier**), then the rest of the Desert Firebase roster. Ground vehicles use VDMG-01 geometry for crash-landed and wreck; "crash-landed" for ground means rolled or knocked out without exploding (disabled, wheels or treads off, bent) with the clean skin.

Per vehicle, per stage:
- **Stage 0:** inventory + opinion. Stop.
- **Stage 1 (look):** a board per vehicle: Normal, Crash-landed, Exploded hot, Exploded cold, at 20 m, 60 m (commander) and 300 m, in desert noon and evening light. Films at real speed, MP4 at 1x:
  - a **survivable crash landing** ending in state B (clean, bent, dusty, not burnt);
  - an **air kill** at the Drawbridge explosion standard: pieces stay light/clean while falling, char spreads in as they come to rest, then hot → smoulder → cold, sped-up time-lapse of the full wreck life clearly labelled;
  - a **ground kill** for ground vehicles;
  - a slow orbit of each state.
  Stop for Costa.
- **Stage 2 (package, after his yes):** the material and shader (reference only), all textures and masks at 1x and 2x, a parameter table (`SKN01_PARAMS.md`: every parameter, range, default, curve, each marked ratified or GUESS), a cost sheet (draws per state = same as intact, texture MB, shader cost), QA with negative controls (a planted uniform-black wreck must fail your "not uniform" check; a planted soot-on-crash-landed skin must fail your "survivable = no char" check; a raised copy must fail the seating check), README, provenance, ZIP with sha256.
- **Don't import into the game.** Claude binds it behind a switch and drives the parameters from the crash code.

**Out of scope:** fire, smoke, sparks and sound (DFX-01 P2 owns them), breakup clips and crash sims (VDMG-02 / crash library), hitboxes (VDMG-01), game code.

---

## §5 Where things go

- Work: `Experiments\SKN-01 <Chat> Wreck Skins 2026-12-03\` (one per chat).
- Drops: `OneDrive\Project Reach\Astra Drops\SKN-01\<Vehicle>\Round <n>\` with `REVIEW.md` first and `DONE.txt` last. Every film and still is reviewable on its own (Claude puts them on Costa's review page with Save and Share).
- Accepted packages later: `Official Sprites\<Faction>\<craft|vehicles>\<asset>\skins\v<N>\` + `CURRENT.json` (Claude installs; you don't).
- Don't touch `Versions\`, other experiments, accepted packages or `Official Sprites\Sound\SND-02`. Godot only through the shared lock, never stopping another lock holder. The PC is shared: don't start heavy renders while a timing run is going (check `Experiments\` lock files).

## §6 Hand back

`SKN01_HANDOFF.md`, updated at every stop: inventory summary, opinion, open questions (as Questions files), and per file its path, size, every number with its status, keeping package status (delivered, approved) and game status (not bound) separate.

## Already decided (don't ask)

- Intact while controllable; breakup only when killed in the air (Costa 3 Dec).
- Charred only when it blows up; clean while falling; char blends in as it stops (Costa 3 Dec).
- Survivable crash-landing = clean skin, bent/broken/disabled, not burnt (Costa 3 Dec).
- Wrecks stay: S about 1 min, M/L about 5 min, then fade (Costa 2 Dec).
- No fuel or cargo modelled; realistic weight by size (Costa 3 Dec). Burn sources come from engines, breaks and the fireball side, not from a fuel model.
- Explosion standard = shot-down Drawbridge, gasoline-style (Costa 3 Dec).
- Faction families MAD fire / Amalgam plasma (DFX-01 P2, 2 Dec).

## IDs

| ID | What |
|---|---|
| SKN-01 | this brief: vehicle skin states and char blend |
| VDMG-01 | ground vehicle damaged/wreck geometry + hitboxes |
| VDMG-02 | aircraft crushed areas, engines, breakup (Drawbridge Stage 2 approved; Cicada C) |
| DFX-01 P2 | shared flyer fire/smoke/wreck FX (MAD + Amalgam, S/M/L) |
| KIT-2..5 / ST-2 | terrain marks and crash-site dressing |
| EWV-01 R | the Rupture: minimum quality bar |
