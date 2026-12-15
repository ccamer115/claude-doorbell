# Hostile review: CRV05_R123 (lanpick / survceil / rxkeep), diff on 11273cdc+v6 - Claude2 FF3 thread, 15 Dec ~01:35Z
Tree /home/user/w/rv = 11273cdc + v6 + the diff (apply clean). Re-ran tests/v70crv05/run.sh: GREEN (ON 9/9, each red fails its rows) = matches the handback.
PLAY_SAFE: 3 lines present (PLAY_SAFE_lines.txt). Env check (fresh process, the real readers): REACH_<X>_V70=off -> on()=false for all three; unset -> true. OK.

## 1 lanpick: MED (scoring) - it re-opens the "0.0.0.0 bind" Gemini scored
bind_all() == on(): the host listens on every card again. lanbind_v70 was the fix for Gemini CRV-03 area 18 "0.0.0.0 bind" (README v3 row 18
evidence names lanbind_v70). With lanpick ON that evidence is no longer true; a re-review sees the wildcard bind again.
The risk-1 cause was the PICK (prefix rank chose the virtual card), and lanpick.lan_ip() already fixes the pick. Suggest: keep the one-card bind,
bound to lanpick.lan_ip() (physical first), and make bind-all a data value (values.bind_all false) for the rare host on two real networks.
Then LP2 wants bind == the physical card, LP3 joiner over that card's address. Keep LB2/LB3.
If the stack keeps bind-all: update README row 18 + lanbind's swreg note so the pack doesn't claim a fix that is turned off.

## 2 survceil: MED - a full friendly side can starve the waves forever (soft lock)
over(): all_alive (BOTH teams) + aboard + n > ceiling holds the ship, even with 0 Amalgam on the ground. Friendly count alone can reach it:
laptop ceiling total_max_laptop = 100; 7 seats x marinelan squad_cap 12 = 84, + a Cicada load (n) > 16 -> no ship ever launches; Marines only die
to Amalgam -> nothing changes -> survival stops spawning (and B7 churn showed orphan Marines outlive their buyer, so rejoins can push the friendly
count higher). Before survceil the ground rule (alive_cov = Amalgam) always let a load in.
Suggest: a floor - never hold when Amalgam alive (alive_cov) + aboard == 0 (or < one load), or count the ceiling against max(friendly, ...)
for the friendly share only. Gauge row SC4: 96 Marines, 0 Amalgam, n 8 on the laptop ceiling -> must launch (red = this diff).

## 3 rxkeep: LOW
rxkeep.trim carries the jump through inputkeep.cut even when inputkeep_v70 is OFF (PLAY_SAFE sets REACH_INPUTKEEP_V70=off): PLAY_SAFE then still
gets the new carry on receive. Gate it on inputkeep.on() too (off = inputflood's plain cut), or say in the PLAY_SAFE note that rxkeep owns it.

## 4 gauge honesty: LOW
- g_crv05 overwrites REACH_<X>_V70 itself (lines 26/28), so the env line is never what turns a red on; the swreg "red" field should name
  `-- red=<x>` (not env), and a run with the env set reads PASS (looks like an inert red to tools/v70 tier runners).
- LP1/LP2 red rows run the gauge's own copy of the old rank (_old_rank) over the faked cards, not the real reader with the switch off (handback
  says so). LP3 is the only real-path red. Fine for tonight; note it in the swreg red text.
