# survceilfloor_v70: the survival ceiling can no longer starve the waves (review MED survceil soft-lock)
Cloud, 15 Dec ~04:05Z. Base 11273cdc + v6 + v7a + v7b (local commit f124459d = v7b diff applied on v7a). Default ON; PLAY_SAFE `set "REACH_SURVCEILFLOOR_V70=off"` (line right after REACH_SURVCEIL_V70).

## The bug (R123_review.md item 2)
survceil_v70 checks the firm ceiling (both teams live + aboard + load <= 140 PC / 100 laptop) on every launch. Marines only die to Amalgam, so if Marines alone fill the ceiling (laptop: 7 x 12 = 84 + a load over 16; orphan Marines outlive their buyer) and no Amalgam are left, every ship is held forever and survival stops spawning.

## Fix
- fps/v70/survceilfloor/survceilfloor.gd `lets(sv, n)`: true when Amalgam on the ground + aboard < ceilfloor_loads (1) x this load. survadmit.holds asks it on both ceiling paths (survceil's every-launch path and survadmit's own ceiling line): the ceiling never holds a ship then. The ground rule (cap_alive) is untouched.
- Worst case it adds one load over the ceiling (e.g. laptop 96 + 8 = 104 of 100), only while the Amalgam side is nearly empty.

## Checks
- New gauge tests/v70survceilfloor (run.sh GREEN): SF1 laptop 96 Marines / 0 Amalgam / load 8 launches; SF2 PC 136 Marines launches; SF3 survceil SC1 case still held; SF4 3 Amalgam < load launches; SF5 8 aboard held; SF6 ground rule still holds. Red `-- off`: SF1, SF2, SF4 FAIL.
- Neighbours GREEN: tests/v70crv05 (SC1-SC3 + reds), tests/v70survadmit RESULT PASS (LAPTOP row still held: 30 Amalgam >= load). logs/gauges.txt.
- Gates on the commit: swreg, dupkeys, playsafe (254), hdr, u5scan, growscan, gaugecov, comdrift, flagdoc, exledger, deadcode, rmflag GREEN. one_damage: only the pre-existing bastion/aa.gd:242.
- Not run: a real survival with 96 live Marines (cloud cannot field that lobby); the gauge drives the real survadmit/survceil code.

## Files
survceilfloor_on_v7b.diff (git diff v7b..commit; hdr also adds the test to survceil.gd's header), PLAY_SAFE_11273cdc_v7b_survceilfloor.bat (current REVIEW_STACK/v7 bat + the line), PC_ROW_SURVCEILFLOOR.bat (headless, seconds), SHA256.txt.
Note: REVIEW_STACK/v7/PLAY_SAFE_11273cdc_v7.bat now hashes cdc579fc (STATUS says v7b = 36214d2c); I added my line to the current file.
