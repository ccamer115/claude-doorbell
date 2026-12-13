# BB1 hover audit: which craft can hover today, and which should

This audit follows Costa's hover ruling (19:48Z, via Claude1): no boost in HOVER, and only specific craft hover. It was run on Sun 13 Dec, around 20:00Z, in the cloud. Fiction: a video game.

**Tree:** v3 + main 895bbfae + N1b + diff-03 + seatbool, with flat stand-in ground (G16 stub_heights) and no art.

**Method:**
- `logs/hover_audit.gd --actor=list` reads the facts for all 11 flying craft in the desert game.
- Each hover-capable craft was then measured: seat the pilot, lift it 80 m, set HOVER (dropmode set_mode, the same call the Z key makes), hold Space+W for 10 s (phase A), then add Shift for 5 s (phase B).
- **Measured:** whether the hover tick flew, which hover model (heavy or light), the boost_active ticks, and the top flat speed.
- **From data:** the speed caps.

**Caveat on the measured speeds:** W pitches the nose down without stopping (there's no assist), so every craft ended near the ground. The measured top speeds are only a sanity check on the data caps; the caps themselves come from data.

**boosthover_v70 is SCRAPPED.** CRV17C/BOOSTFIGHTER now holds a SUPERSEDED.txt.

## Table
| Craft (actor) | Class | Can hover now? Scheme | Hover speed cap (data) / measured | Boost in hover now? (measured) | FLIGHT top | Proposed hover | Role reason |
|---|---|---|---|---|---|---|---|
| **Drawbridge** (pelican) | medium | **Y**: heavy (hoverweight row) | 40 m/s (top_mps) / 42.1 | **Y: Shift = rear engines** (0.25 g push along the nose), 296/300 ticks. Top speed unchanged (42.2 vs 42.1), because the engines fade past top_mps | 225 | **Y** | Troop dropship, VTOL. Slow and heavy, as Costa wants ("not as fast as a Sabre") |
| **Trebuchet** (vulture) | large | **Y**: heavy | 65 / 60.8 | **Y: Shift = rear engines** (0.3 g), 295/300. No top-speed gain (58.7 vs 60.8) | 243 | **Y** | VTOL gunship/transport, named by Costa |
| **Crossbow** (falcon) | small | **Y**: heavy | 75 / 48.1 (still building speed when it hit the ground) | N (0/300) | 180 | **Y** | VTOL, named by Costa |
| **Ballista** (hawk) | small | **Y**: heavy | 80 / 47.0 (same) | N (0/300) | 180 | **Y** ★ | Crossbow's sister VTOL (same heli rows) |
| **Moth** (banshee) | small | **Y**: light (jet with HOVER/FLIGHT, nohandover; Z toggles) | 55, boost 66 / 47.1 | **Y: Shift + Space = boost bar**, which raises the cap 55 → 66 (241/300) | 365 | **Y** | Named by Costa. Its hover top (55) sits over its 44 m/s stall, so W in HOVER can carry it into FLIGHT |
| **Moth, space** (space_banshee) | small | **Y**: light | 55 / 66, measured 47.1 | **Y** (241/300) | 365 | Y (same as Moth) | Same craft in space |
| **Lich** | large | **Y**: heavy | 30 / 31.9 | N (0/300) | 122 | **Y** | Amalgam heavy dropship |
| Cicada (phantom), Amalgam dropship (spirit) | medium | Y by data (hover list + hoverweight rows); AI only, not in the desert's pilot list | 40 | N (no rear engines) | 300 (crash table) | **Y** | Dropships, AI flown |
| **Lance** (sabre) | small | **N**: no dropmode, plane only | – | – | 325 | **N** | Fast fighter |
| **Bombard** (longsword) | medium | **N**: no dropmode, plane only | – | – | 300 | **N** | Fast bomber |
| Dragonfly (seraph) | small | **N** | – | – | 300 | **N** | Amalgam fighter-bomber |
| gigas | medium | **N** | – | – | 300 | **N** | Fixed-wing (no player-facing name found) |

## What this means
1. **The hover list already matches the ruling.**
   - No fast fixed-wing craft can hover today: Lance, Bombard, Dragonfly and gigas have no HOVER mode.
   - The backlog guessed that the Bombard and the jets were on the light-hover scheme. They are not: `jets_nohandover_v68` is false, and its jets list is empty.
   - The only light-hover craft are the two Moths.
   - So nothing needs to lose hover, unless Costa wants one of the ★ rows off.
2. **"No boost in hover" touches two different things:**
   - **(a) The Moth's boost bar in light hover.** Shift + Space raises its cap from 55 to 66 m/s. This is the one the ruling names; it gets removed.
   - **(b) Shift = rear engines on the Drawbridge and Trebuchet in heavy hover.** This came from Costa's 10 Dec Crash Lab design (hoverweight rear_thrust_g). It shows as boost_active and adds a push, but no top speed (measured above). **Costa's pick:**
     - ★ **remove it too**: no boost of any kind in HOVER, and Shift does nothing there.
     - **keep it**: it's an engine, not a boost, and the top speed is unchanged.

## Costa picks (tap)
1. Hover list: ★ **as proposed** (Drawbridge, Trebuchet, Crossbow, Ballista, Moth, Lich; dropships AI). The other option is to take out the Ballista.
2. Drawbridge and Trebuchet rear engines on Shift in HOVER: ★ **remove**, or keep.

## The diff waits for his pick
- Switch: `hovernoboost_v70`, **default OFF**, red env, PLAY_SAFE line, gauge.
- Scope: zero boost and cap in light hover, plus (b) if he picks remove.
- Not touching: C12 Drawbridge and the gunner seat.
