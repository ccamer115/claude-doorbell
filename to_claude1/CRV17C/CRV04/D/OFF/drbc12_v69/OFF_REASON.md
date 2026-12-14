# drbc12_v69: STAYS OFF until Costa approves the C12 Drawbridge (2026-12-14T15:19:23Z, Claude2 cloud thread "Harden network play")
- What it is: Astra's DRB-01 C12 Drawbridge candidate model (Round 9) replacing the live D77 (model, hitboxes, seats, boarding, size), fps/v69/drbc12/drbc12.gd, called at the end of pelican77.gd apply().
- Why OFF: an art swap waiting on Costa. data/v69/drbc12.json: "Not approved: Costa rules after the host check." Costa is still giving notes on it (13 Dec 23:20Z cockpit view, 14 Dec 00:03Z one pane, 00:15Z gear bounce, 01:06Z rear turret and aft bay); each note is its own sub-switch, already ON in data and read only while drbc12_v69 is on.
- Not dead: called from pelican77.gd, ffx02 bind.gd, bfflight walkin.gd.
- Deciding row: Costa's PC host check of the C12 (with the 5 sub-switches). If he approves: data true, PLAY_SAFE REACH_DRBC12_V69=off, red = off arm gives the D77 model path.
- Open gap noted in the data: squad Marines do not take the rear gunner seat yet.
- ON date: the day Costa approves; this is his call, not a code gate.
