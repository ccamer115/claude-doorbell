# CC5 PC row: a stranger's PC joins over Wi-Fi (G22 Block C, after the Y4 SAFE row). Claude2 cloud, 15 Dec. Fiction: a video game.

**Why:** every LAN row so far ran on our own two machines, which already have firewall rules, saved settings and a Private network.
A friend on 26 Dec has none of that. This row turns the laptop into a stranger and walks the three things that stop a stranger:
**the firewall prompt, a Public / guest Wi-Fi, and an old build.**

**Machines:** PC = host (as usual, wired or Wi-Fi). Laptop = the friend, **on Wi-Fi**. About 25 min.
**Build:** the friend zip of the build under test (the same one the PC hosts). For W5, keep one OLDER friend zip (any earlier cut).
**Tool:** `FRIEND_NETCHECK.ps1` (this folder): read-only, changes nothing; prints OK/WARN/FAIL lines and `NETCHECK <worst>`.

## Facts the row relies on (from the code, x4v2 tree on 40c89b29+v7d)
- Game traffic: UDP **24567** (data/v67/net.json "port"); the long code can carry base+0..15.
- LAN finder: the host broadcasts once a second on UDP **24568** (port+1). The joiner LISTENS on 24568 (fps/v67/net/beacon.gd), so
  **the joiner's first start opens a listening socket and Windows shows the firewall prompt on the friend's PC too**, not only on the host.
  If the beacon is not heard (prompt cancelled, Public network, guest Wi-Fi isolation), the lobby asks for the code (type it or Ctrl+V).
- Firewall rules are per exe path: unzipping into a **new folder** = a stranger's state (no rule), with nothing to delete on the laptop.
- Old build: the host refuses the HELLO and the friend's lobby shows (client/merge02/net/version_v58.gd):
  "Cannot join: your game is build X but this server runs build Y. Install the build you were given for this test (the same version as the server) and start it again."
  Cloud pair proof: Y4 row B (../Y4/logs/y4_full_broken_join.txt line 5).
- Settings mismatch (only once X4 setprint is in the build): everyone sees in lobby chat
  "<name> started with different launcher settings from the host (...): everyone should start the same bat pair (SAFE with SAFE, SURVIVAL with SURVIVAL)".
- SAFE_JOIN.bat also checks the OneDrive mailbox for a host address; a stranger has no such file, so it goes straight to the LAN finder (as wanted).

## The row (in order)
| Step | Do | PASS | Write down |
|---|---|---|---|
| W0 | Laptop: unzip the friend zip into a NEW folder, e.g. `C:\ReachFriendTest_W\`. Run `powershell -NoProfile -ExecutionPolicy Bypass -File FRIEND_NETCHECK.ps1 -Exe C:\ReachFriendTest_W\ProjectReach.exe` | NETCHECK OK or WARN only; "no firewall rule for this exe yet" | network name + Private/Public; how many networks |
| W1 | PC: start `lan\SAFE_HOST.bat` | lobby shows the RCH code | the code |
| W2 | Laptop: double-click `SAFE_JOIN.bat` in the new folder. When Windows asks about the firewall, tick **Private**, press Allow | the prompt appears (or not: write it down); the lobby finds the host by itself within 10 s, joins, Start works, spawn + HUD | did the prompt appear; which boxes were ticked by default; seconds to "found"; photo of the prompt |
| W3 | Red of the firewall step: quit the friend, unzip again to `C:\ReachFriendTest_C\`, start SAFE_JOIN.bat there, press **Cancel** at the prompt. Run FRIEND_NETCHECK.ps1 on that exe | NETCHECK FAIL on a Block rule (the check bites); the game does NOT find the host by itself; typing (or Ctrl+V) the W1 code in the lobby code field joins | what the lobby said while it looked; did the typed code join |
| W4 | Public network: laptop Settings > Network > Wi-Fi > this network > **Public**. Start SAFE_JOIN.bat from the W2 folder (rule = Private only) | NETCHECK WARN on Public; no beacon; typed code joins (outbound traffic is allowed). Then set it back to **Private** | did the typed code join on Public |
| W5 | Old build: unzip the OLDER friend zip into `C:\ReachFriendTest_OLD\`, start its SAFE_JOIN.bat (allow Private) | friend's lobby shows "Cannot join: your game is build X but this server runs build Y ..." readable on screen; friend stays in the lobby, no crash; host keeps running, its log has the refusal | photo of the friend's screen; the host log line |
| W6 | Only if X4 setprint is in the build: laptop starts `SURVIVAL_JOIN.bat` (from W2 folder) against the SAFE host | the settings warning line appears in both lobby chats (print_mode warn: the join still goes ahead) | photo |
| W7 | Clean up: quit everything. Windows Security > Firewall > Allow an app: remove the ProjectReach entries for the three test folders; delete the folders; set the Wi-Fi back to Private if W4 was left | nothing of the test left | — |

**Optional W8 (if a second Wi-Fi exists, e.g. a phone hotspot or a guest network):** laptop joins the host from a guest / isolated Wi-Fi.
Expected: no beacon, ping fails (FRIEND_NETCHECK -HostAddr <host ip> WARN), the code does not join either. That is the "friend on the
guest Wi-Fi" failure: the runbook answer is "same Wi-Fi as the host, not the guest one".

## Verdict and what a failure changes
- W2 PASS + W5 PASS = a stranger can join and an old build is told why. W3/W4 must show the code fallback working; if the typed code
  does NOT join in W3 or W4, that is a real bug (the outbound path is blocked) -> ring with the log.
- If W2's prompt shows **Public ticked by default** or no prompt at all, update the friend card below and P5's runbook text.
- No switches flip here: the row tests the fallbacks and the words a friend reads.

## Friend card (5 lines, for the P5 runbook / the message to friends)
1. Unzip the folder you were sent anywhere (Desktop is fine). Join the SAME Wi-Fi as the host (not the guest Wi-Fi).
2. Double-click `SAFE_JOIN.bat` (or the bat the host names).
3. If Windows asks about the firewall: tick **Private networks**, press **Allow**.
4. The game finds the host by itself. If it says to type a code, type the code the host reads out (RCH-...) or paste it with Ctrl+V.
5. If it says "Cannot join: your game is build ...", you have an old copy: get the new zip from the host.
