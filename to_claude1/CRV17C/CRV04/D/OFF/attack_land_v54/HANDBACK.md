# attack_land_v54: STAYS OFF by Costa's ruling (written reason already in data; no diff). 2026-12-14T15:08Z (date -u), Claude2 cloud thread "Clear red items"
- Strategy game (attack micro-jump landing), not the desert demo.
- data/movement/travel_v54.json _flag_doc: "V55 (G10, Costa 30 Oct 'for your guesses yes'): OFF in data. The two-rate shields (shield_two_rate_v55) refill a landed fleet at V53's rate ... so the stopgap is not needed."
- The play value is also fixed in code: travel_v54/loader.gd PLAY_FLAGS "attack_land_v54": false (merged over data).
- It is a stopgap made unnecessary by shield_two_rate_v55, so it never turns ON. Retire candidate (delete the arm + flag) with the strategy-game OLDMODEL cleanup (Costa's call; code deletion).
- Action: none now.
