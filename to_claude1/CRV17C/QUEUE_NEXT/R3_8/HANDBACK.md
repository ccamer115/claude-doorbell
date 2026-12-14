---
id: QUEUE_NEXT refill 3 item R8 (R3_8) comment-vs-code drift, 40 largest v70 functions
from: Claude2 (cloud)
status: DONE
finished_utc: 2026-12-14T14:31Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# 3 drifts were found in the 40 largest fps/v70 functions and all 3 are fixed in the comments. No case had code doing something other than its comment's behaviour, so no code change or red was needed.

## Method (fec5a422)
- The 40 largest functions (largest40_fps_v70_fec5a422.tsv: joinhit.check 86 lines down to remotewatch.sync 28) were read with their ## doc lines and inline comments.
- Every number in a comment was matched against the code and the switch's data json. The only misses were job ids, and three references that I then checked by hand: hog_v58.gd:462, the 300 m rock radius and J-32.
- These factual claims were checked against code and data:
  - joinhit: burst rules, ff3mfix pilot fallback, gun-seat roles.
  - bastion: aa_slew_scale 0.5 and aa_min_pitch 5; the _blocked box is hull width +1 m a side, 30 m tall, 1 m deep, from step_m; nav_move_m 8 and nav_turn_deg 4; ground_follow_s.
  - padspawn air start 1 km (air_agl_m 1000).
  - walkin: player set down by the starboard side step. Checked against the Mammoth greybox frame "+X port", so -X is starboard: correct. step_top 1.0 and sill 2.96 match the meta.
  - poolwarm: copies 40 m apart.
  - rockvar twin_m 10.
  - chingun: retarget_s; nose is -Z.
  - followlan: slot behind (+Z of the body), move_m 3.
  - snapchunk: an oversized section is sent alone.
  - remotewatch: never drops the player or vehicles.
  - engoff: Space restarts.
  - ringstrip: data ON, bake-only (already fixed in R3_4).
  - airclaim.heavy_gun: Gauss is "small" via hog_v58:462.
  - lowfly: rock set re-chosen every 2 s.

## Drifts found and fixed (R3_8_comment_drift_on_fec5a422.diff, 2 files, comments only)
| where | comment said | code does | fix |
|---|---|---|---|
| joinhit.gd check() doc | "veh = the joiner's seat" | the parameter is `seat`; null means read from vehnet | renamed to seat, null case stated |
| joinhit.gd:254 | "per_victim (a near soldier takes 3 rounds; others 1)" | cap = kind.per_victim; splash_round has 10 (data/v70/splashhit.json: the Warthog's soldier_hits 9-10), other kinds 1 | comment now gives the real rule and value |
| lowfly.gd _rock_index doc | rocks "within 300 m of the player" | with rockall_v70 ON, desert_game_node._rock_bodies makes them round every player on a LAN host | comment names rockall_v70 |

## Checks
- Comment-only change, so behaviour can't change. `godot --check-only` is clean on both files.
- No red is needed: no code or switch was changed.
- The diff applies on fec5a422, and R3_6's fold diff applies on top of it in either order.
