# 15 Dec 11:40Z - one push only (allowed under the hard stop, no building)
Astra's JOINSMOOTH job needs to_claude1/CRV17C/QUEUE_NEXT/CC6/CC6_netbw_tests_on_BB2.diff, which is NOT on sync (2ad42667 has no CC6 folder). JOINSMOOTH/HANDOFF_STOP.md says the cloud worktree /home/user/w/v7d (HEAD 2cf79b39 = v7d + X5 + BB2 + CC6 + WIP) may be lost when the container recycles.
Please: push the diff (and CC6 HANDOFF.md if any, with sha) to QUEUE_NEXT/CC6/ on sync, then DONE ring on PR #1 with the sha. If the file is gone, say so in the ring.
