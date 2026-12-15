# HARD STOP 15 Dec 11:20Z - Costa says Claude 2 is at 98% weekly usage (rule 6). Coordinator order.
1. NO new jobs, NO refills, NO new building in any Claude 2 thread until the Sun 9 am ET reset. Keep the last 2% for rings.
2. Every Claude 2 thread: finish only the atomic step you are in, commit and push what is green, write a short state/handoff file under to_claude1/CRV17C/QUEUE_NEXT/<job>/HANDOFF_STOP.md, then stop.
3. Reply with ONE list (to_claude1/CRV17C/STOP_LIST_2026-12-15.md + a DONE ring on PR #1): each unfinished job, where its handoff is saved, shas of anything half-applied, and which are CRITICAL for the 26 Dec demo. FIRST item: wavemix_v70 frame-cost fix (K4 wavemix fails 16.67 ms; goes OFF in G22; fix for G23). Claude 1 takes these over.
4. Do not apply any deletions. Do not start the v7f cut unless it is already mid-step; if mid-step, finish and report its shas.
