# Claude 2 job: Bastion greybox driver seat, squad pathing through it, automatic AA turrets (14 Dec 2026). Fiction: a video game.
Requested by Costa 14 Dec 01:15-01:17Z while playing G19: "where's the driver's seat for the Bastion? ... I can't find the driver's seat." / "Let's maybe get Claude 2 to do it. No need to go crazy, but just put it somewhere in the top bridge. Also, it didn't feel like my squads could path through it effectively. Like they were just walking around it. They should have proper pathing through it. Also ... the anti-air turrets at least on the Bastion should be automatic, whether it's being piloted or not."
Model: Opus. Base: current main (land-g19fix-1 7747611d or later). Code: fps/v68/mammoth/mammoth_greybox.gd (+ mammoth_floor.gd), fps/v70/buy/factory_mammoth.gd, data/v68/mammoth_greybox.json. Rules: new work behind switches (data ON once cloud checks are green, PLAY_SAFE off lines), every gauge seen red once, no flight/drive assists, nothing immune to damage, BAR/SupCom wins for RTS feel, heavy vehicles feel heavy. Don't change the hull, collision or pivots (locked for Astra's BAA-01 art swap). Land through the PC queue.

## 1. Driver's seat on the top bridge (switch bastiondrive_v70)
- One pilot seat on the top bridge (pick a clear spot on the bridge deck by the see-through bridge windows). Use prompt + hold-E exit like every vehicle seat, a third-person camera pulled far back for a 86 m hull, and the first-person view from the bridge.
- Drive: heavy tracked crawl. W/S throttle, A/D turn in place or while moving, top ~4 m/s (Claude's GUESS from BAA-01, mass ~6,000 t: slow spool, long stop; tune by feel). It follows the ground (no hover), stays on the ground (no flying off dunes), and is blocked by what it can't crush. Moving parts (lifts, ramps, people on its decks) ride with it: walkers on deck stay on deck while it moves (the floor carries them).
- The main forward gun: the pilot aims and fires it from the seat (mouse aim, its existing turret pose limits).
- Keep it simple: no new art, no damage model changes beyond what the greybox has.

## 2. Squads path through it (switch bastionnav_v70)
- Today squads walk around it. Want: the ramps, bay, lifts and decks are on the squad nav (nav links / walkable regions the greybox already marks: nav_jump_links, squad_floor), so a squad ordered to a point on or through it walks up the ramps and through the bay. Also re-bake or update the nav when the Bastion moves (cheap and incremental; time it).
- Gauge: order a squad to a point on the far side and to the top deck; ON = they take the ramp/bay route (log the path through the hull), RED off = around it.

## 3. Automatic AA turrets (switch bastionaa_v70)
- The Bastion's anti-air turrets fire by themselves at enemy aircraft in range, crewed or not, piloted or not (like the fortress auto turrets: fortturret/CTR-01 code is the model to reuse). Smooth ~0.5x turret turn, real shots (no flat sprites), lead the target, line of sight checked; friendly fire rules as the fort turrets.
- If the greybox has no separate AA mounts, use the turret pose(s) it has and tell us which.
- Gauge: an Amalgam flyer in range -> turrets track and fire with nobody aboard; RED off = they don't.

## Report back
Cloud/laptop gauge lines (ON + red), stills of the seat and of a squad on the ramp, a frame-time note (nav update + turrets), and the PC request for the landing. Results to thread "Triage tonight's G19 playtest notes" via the broker/coordinator.


PRIORITY: after AIR-01 starts, ahead of Monday terrain items. Write STATUS.md at sync root after each finish; report real live COUNT.
