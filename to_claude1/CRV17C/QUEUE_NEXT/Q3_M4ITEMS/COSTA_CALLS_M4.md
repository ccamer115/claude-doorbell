# M4 first-time walk: 5 calls for Costa (★ = my pick). Tap a letter per item.
Claude2, 15 Dec ~08:20Z. Stills in stills/. Fiction: a video game.

1. **The first minute is a 15 km Drawbridge flight to Firebase Anvil, with no skip** (stills/dropin_start.jpg).
   - A. Keep as is.
   - ★ B. After 10 s, add "Hold Tab: land at the pad now". The flight stays for anyone who wants it, and a new player can be on foot in seconds. This is a teleport-to-landed, not a flight assist.
   - C. Start on foot at Anvil and keep the flight as a menu option.

2. **The squad leader marker is a bare white letter "V"** floating at the right of the screen, with no legend (stills/squad_marker_V.jpg).
   - A. Keep.
   - ★ B. A small down-chevron (▼) in the squad green, plus the distance.
   - C. The word "SQUAD".
   - This is one data value (squad_v58 marker text) plus colour.

3. **There are two different fire-team buys.**
   - The shop (B) sells TROOPER FIRETEAM for 1200: four marines that follow you.
   - Requisition (U) sells MARINE FIRE TEAM for 200, which joins your squad. It shows as TROOPER FIRE TEAM, with "STAND-IN PICTURE".
   - Options:
     - ★ A. One price, 1200, and one name, "TROOPER FIRE TEAM", in both menus.
     - B. Keep both, but say why they differ.
     - C. Sell it only in the shop. This removes a requisition row, so it needs your OK.

4. **Starting points are 100,000** (data/v67/s4g.json start_credits; the note says you asked for extra money to test every row).
   - ★ A. Keep 100,000 for the 26 Dec demo, so friends can try everything.
   - B. 10,000 (your 5 Dec S4e figure), so buying means choosing.

5. **The requisition fire-team tile shows "STAND-IN PICTURE"** (stills/req_fireteam_standin.jpg).
   - ★ A. The art thread makes the tile picture from the Trooper render; it's a file drop, not a code change (goes on Q4's real-art list).
   - B. Hide the tag in play.

## Not for Costa (from the same walk)
- **Done in code:** seathelp_v70 is ON. After boarding, the seat message's second line says "H · this seat's controls". Before, only an "E EXIT" chip showed and the drive keys were hidden behind H.
- **Cloud-only:** the craft hint "Drawbridge pilot · LMB: roof missiles ..." stayed in the controls box about 15 s. It is a 3.5 s message in game time, and the cloud ran game time slowly (2-3 fps). No change; the PC will show 3.5 s.
- **Fine as is:** "Esc closes this menu. The world keeps running" (true in survival), and the death screen "KILLED / REDEPLOY IN 07 / Your squad is still alive".
