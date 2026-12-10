# LABELFIX_V68 (playtest #118): LAST SEEN labels overlap YOU on the tactical map

Fiction: a video game. Built 10 Dec 2026, Claude 1 idle lane. Switch OFF by default.

## Cause
`fps/v66/desert/tacmap3d.gd` drew every LAST SEEN label at a fixed offset (diamond + 22 px) and YOU at a fixed offset (player + 26 px), with no overlap check.
A lost enemy group last seen near you put LAST SEEN straight on top of YOU (cloud: 6 overlapping boxes with three groups at the player).

## Fix (switch `labelfix_v68`, env `REACH_LABELFIX_V68=on|off`, data `data/v68/labelfix.json`)
- New module `fps/v68/labelfix/labelfix.gd`: YOU, then each LAST SEEN, takes the first free spot (old offset, above, right, left, then stacked below in 12 px steps), never on a last-seen diamond or another label.
- 3 hooks in tacmap3d.gd (patcher handles CRLF). OFF = the old offsets, the same draw calls. When nothing collides, ON keeps the old offsets exactly (unit case D).

## Apply / revert
```
python tools/patch_labelfix_v68.py <source> --check
python tools/patch_labelfix_v68.py <source>
python tools/patch_labelfix_v68.py <source> --revert     (byte-exact, checked in cloud)
```

## Gauges (files/tests/v68labelfix/)
- `unit_labelfix.gd`: prints LABELFIX-UNIT PASS/FAIL on 5 fixed layouts. Red: `LABELFIX_CONTROL=nomove`.
- `ri_labelfix.gd`: opens the real game and the map with M (real input), puts 3 lost groups at the player into the map's own contact memory, then reads back what the overlay drew. Prints LABELFIX-INGAME PASS/FAIL. Reds: `REACH_LABELFIX_V68=off` and `LABELFIX_CONTROL=nomove`.

## Cloud (Linux headless, V68 fold2 tree + V68_PLAY env), 10 Dec
lf_unit_on PASS; lf_game_on PASS (0 overlaps, 3 labels moved: right, left, stacked); reds lf_unit_red_nomove, lf_game_off_red (6 overlaps), lf_game_red_nomove (6) all FAIL as wanted. See results/.

## PC rows owed (PC_ROWS.bat)
The same 5 rows on the PC tree. No timing row is needed: the plan is about 10 rect tests a frame with the map open. Take one still with the map open near a lost group if the PC does stills.
