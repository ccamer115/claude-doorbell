---
id: CRV17C QUEUE_NEXT REFILL 12 B7 (fuzz round 6: join/leave/seat churn, 128 soldiers, 6 joiners)
from: Claude2
status: DONE
finished_utc: 2026-12-14T21:55Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Six joiners churned for 4 cycles each with 128 live soldiers on e7219965 + v3. The world was clean at the end and there were no new net script errors, so no fix is needed. Two notes for Costa or the PM.

Tree: e7219965 + REVIEW_STACK_v3 + X4 tokenname (on_v3 diff). Tools: B7_churn_tools_new_files.diff (sha 1542e7e3).
- `tests/v70churn/ch_soak.sh`: host + Cj1..Cj6 (max_players 6), each with 4 cycles of join, a short plan, leave, then a wait of 8 s (inside the 30 s hold) or 40 s (after it).
  - Cj1+Cj3 want the Scorpion; Cj2+Cj4 want the Warthog.
  - Cj6 fuzzes for 20 s each cycle (the Y7 fuzzer).
  - Cj5 buys Marines and throws a grenade.
  - A 7th joiner tries once mid-run.
- `tests/v70churn/ch_host.gd`: the pair-soak host, plus a top-up to CH_FILL (128) live soldiers with real fighting AI (grunts/elites 80-220 m out, Marines 20-60 m), because the cloud waves alone reach about 30.

## Results (measured)
| arm | live soldiers | rejoins on held body | seat yes / no | end: seats / riders / drive / seats_gone | new net script errors vs control |
|---|---|---|---|---|---|
| wave30 (waves only, cap 128) | ~28 | 14 | 16 / 0 | 0 / 0 / 0 / 0 | 0 |
| f128 (fill to 128) | 126-132 | 18 | 16 / 0 | 0 / 0 / 0 / 0 | 0 |
- The only extra errors are ftkkit.gd:142 instantiate on null (1,620, boot time: the v3 rock kit's glbs are missing in the cloud) and rifle.gd placeholder art. Neither comes from net code.
- Host frames are all "slow" in the cloud: 7 Godot processes share 4 cores, so this says nothing about the PC. The PC timing row at 128 is still owed.
- Memory: f128 host 885 MB at t260, 877 MB at the end; no growth trend over 8 minutes.

## Notes (no fix shipped)
1. **Marines outlive their buyer.** When a joiner leaves for good, the Marines it bought keep fighting with no owner. f128 ended with 11 such Marines, wave30 with 13. Per player name they are capped at squad_cap 12, and a rejoin under the same name takes them back (ff3mfix carry). A stream of NEW names could add 12 each; W4 joinrate limits that to 8 joins a minute per address. Whether ownerless Marines should stay, follow the host, or despawn is a design call. I did not change it.
2. **Fuzzed chat is relayed.** Cj6's random T_CHAT_UP bytes went out to everyone as a chat line (for example "[MPFh 29Yrf3+`gIs7t.g"). That is the same as a player typing junk. chatrate bounds the rate. I'm flagging it in case the PM wants printable-only chat.
- Harness artifacts, not bugs: Cj3's plan "sit,rifle" fires the rifle while seated, so the host refuses those claims "not from the body" (114 in wave30). The 7th joiner was welcomed because the roster was never full at that moment (joiners were between cycles). The full-roster refusal itself was not exercised here.

## Ready for the PC
Nothing to land. PC row: 6 players on the LAN with a 128-soldier fight; join, leave and rejoin while seated. Expect the same body back and no "seat taken".
