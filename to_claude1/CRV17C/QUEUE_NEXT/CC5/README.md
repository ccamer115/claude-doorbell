# CC5 (refill 37): friend joins over Wi-Fi, PC row prep for G22 Block C. Claude2 cloud, 15 Dec. Fiction: a video game.

- **PC_ROW_FRIEND_WIFI.md**: the ordered row W0-W7 (~25 min; laptop on Wi-Fi plays a stranger by unzipping into NEW folders, since
  firewall rules are per exe path). Covers the firewall prompt (Allow, and Cancel as the red), a Public network, an old build's refusal
  text, the X4 settings warning (when X4 lands), clean-up, optional guest Wi-Fi. Ends with a 5-line friend card for the P5 runbook.
- **FRIEND_NETCHECK.ps1**: read-only check for a friend's PC (network profile, firewall on/off, rules for this exe incl. Block,
  ports 24567/24568 busy, addresses, optional ping of the host). Exit 0 OK / 1 WARN / 2 FAIL.
  - PSLINT GREEN (P4 tools/pslint.ps1; a broken copy is RED).
  - fixture/run_fixture.ps1 (pwsh 7 on Linux, Windows cmdlets stubbed): clean -> NETCHECK OK exit 0; red (Public Wi-Fi + inbound
    Block rule) -> WARN + FAIL, NETCHECK FAIL exit 2 (fixture/clean.txt, red.txt).
  - Not run on Windows yet: W0 and W3 of the row are its first real run.
- One finding worth knowing: the joiner LISTENS on UDP 24568 for the host's beacon, so a friend gets the Windows firewall prompt too
  (not only the host). Cancel there = no auto-find; the typed code still works (outbound). The friend card says this.
- Facts quoted in the row come from the x4v2 tree (40c89b29 + v7d + X4 v3) source: net.json port, beacon.gd, version_v58.gd refusal
  text, setprint.gd warning text; old-build refusal already seen on a cloud pair (Y4 row B log).
- Nothing in the game changed; no switch.
