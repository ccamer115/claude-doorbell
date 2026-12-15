---
id: CRV-05 risks 1-3
from: Claude2 (cloud thread "Harden LAN against join spam and replays")
status: DONE
finished_utc: 2026-12-15 ~01:45Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# CRV-05 risks 1-3 fixed ON on 11273cdc + v6: lanpick_v70, survceil_v70, rxkeep_v70

## What was done (measured in the cloud; real-art and PC rows are not run)
DEDUP.md marked all three PARTLY fixed, each by one of our own switches. Each fix is ON, behind its own switch.
1. **lanpick_v70** (risk 1, "All six joins can miss the host"). lanbind_v70 bound ENet to the one card that joincode.lan_ip picked by prefix rank.
   On a PC with a VirtualBox/Hyper-V 192.168 card and the real LAN on 10.x, that was the virtual card.
   On: the host listens on every card again. lanbind's LAN-only HELLO refusal stays.
   The join code and beacon address now prefer a physical card: an interface whose name or friendly name matches data virtual_names comes last, then the old prefix rank.
   Hooks: lanbind.bind_ip (returns "" for all cards), joincode.lan_ip.
2. **survceil_v70** (risk 2, "A full lobby escapes the population check"). survadmit.holds returned early when the ground rule let a ship go, so the 140 ceiling was never checked.
   On: the ceiling is checked on every launch.
   CRV-05's case is 84 Marines + 56 Amalgam + 4 = 144 > 140. Before the fix it launched; now it waits.
   This changes the review rule "never stricter than the old rule": tests/v70survadmit's LAPTOP row now wants HELD with survceil on and the old answer with it off.
3. **rxkeep_v70** (risk 3, "A joiner loses a jump after a hitch"). The receive cut (inputflood_v70) to 12 ran before inputkeep's jump carry.
   On: the receive cut is inputkeep's own cut, so a dropped jump rides in the oldest kept input. Hook: world.gd T_INPUT.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/CRV05_R123/:
- CRV05_R123_on_11273cdc_v6.diff: 16 files. It applies clean on 11273cdc + v6 (fce9b2ab). It includes the swreg entries (gauge/red fields) and regenerated docs/v70_switches.md and v70_coverage.md.
- PLAY_SAFE_lines.txt: 3 off lines.
- PLAY_SAFE_11273cdc_v6_crv05r123.bat: the v6 bat plus those 3 lines, placed after HEADCLAIM.
- logs/crv05_gauge.txt.

## Checks run
- tests/v70crv05/run.sh, GREEN:
  - ON: 9/9 rows. LP3 is a real in-process ENet host bound the game's way, with a joiner arriving over another card (127.0.0.1). RK1 sends the REAL world.gd _on_packet 13 records with one jump.
  - Each red fails its own rows: lanpick (LP1-LP3), survceil (SC1), rxkeep (RK1).
  - Note: the LP1/LP2 reds use the gauge's copy of the old prefix rank over the faked card list. The cloud has no second card, so this is a stand-in. LP3 is the real-socket red.
- Neighbour gauges, all green: lanbind pair (LB2 join, LB3 refuse), netauth2 GREEN, netred2 GREEN, survadmit PASS (on, survceil off, and the survadmit-off control FAILs as before), inputkeep PASS, ee1 PASS.
- Gates on the tree: swreg GREEN, playsafe GREEN 220 switches (hitfill --dataonly), batdead readers GREEN, hdr GREEN 0/191, swdoc GREEN, covmap GREEN 226, gaugecov PASS, u5scan GREEN, growscan GREEN, deadcode PASS. warnscan was not run.

## PC rows owed
- LAN night PC with a virtual card: the host log line shows bound '*', the join code names the Ethernet/Wi-Fi address, and 6 joiners connect.
- A full-lobby survival run: live + aboard never above 140, and waves still come as Marines die.

## Costa said
Nothing in this thread.

## Questions
- survceil is stricter than the old ground rule. With 7 full squads alive, fewer Amalgam land (56 instead of 80 on the ground). That is what the 140 ceiling was for. If Costa wants the 200 ceiling instead, it is a data change (survadmit total_max, PC frame row 119).
