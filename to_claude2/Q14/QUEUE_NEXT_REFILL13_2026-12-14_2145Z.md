# REFILL 13 (broker 21:45Z) - live 7; Costa's goal: no red on the tracker by Tue 15 Dec 8 am ET (13:00Z). Spawn a thread per item. Base e7219965 + v3. ON + red + gauge + PLAY_SAFE.
C1 Walk the tracker red list (library/tracker export if present, else STATUS/OFF_BACKLOG/PC_RED lists): for each red not already fixed in v3/v4, write the fix diff or the exact PC row that closes it. Report a table: red, fix diff or row, owner.
C2 rungpreset_v59 Wed 16 Dec walk check: pre-write the walk script so the PC runs one command.
C3 Cloud-run the 35 judged rows of PC_ROWS_TUE.ps1 as far as possible; fix harness bugs; list which need the PC.
C4 A second hostile review of v4 once it lands (hidden reds, missing reds, comment drift, sound gate, no-OFF rule).
C5 Memory: re-run the cloud 30-min memory soak on v4 with sharecap/growcap/tilecap on; report MB/min after warm-up.
C6 Cleanup: any file in the stack with a tracked backup/temp name, dead flags, stale PLAY_SAFE lines for removed switches.
C7 Idle-proof standing: pull the next open item from the Gemini score list or tracker reds.
