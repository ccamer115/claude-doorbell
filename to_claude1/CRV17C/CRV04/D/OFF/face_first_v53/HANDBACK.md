# face_first_v53: STAYS OFF, superseded (written reason, no diff). 2026-12-14T15:08Z (date -u), Claude2 cloud thread "Clear red items"
- Strategy game (fleet travel), not the desert demo.
- The play value is fixed in code: sim/operational/movement/travel_v53/loader.gd PLAY_FLAGS {"face_first_v53": false} is merged OVER the data on read, so the data flag is informational only.
- The behaviour itself ships ON under its V54 successor: travel_v54/loader.gd PLAY_FLAGS "face_first_v54": true ("V53's face_first_v53 behaviour ON ... the V53 stall is fixed at its cause by anchor_follow_v54", data/movement/travel_v54.json). So nothing is OFF in play: v53's own arm is the pre-fix version kept for OLDMODEL put-back (force_v52).
- Reason already written in data/movement/travel_v53.json _note (V53 4 h stop: the MJTRIP facing stall), and superseded per travel_v54.json.
- Action: none. Retire candidate together with the whole V53 travel loader when the strategy game's OLDMODEL put-backs are retired (Costa's call; code deletion).
