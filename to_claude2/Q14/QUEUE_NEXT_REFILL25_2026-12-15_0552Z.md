# REFILL 25 (15 Dec 05:52Z): sweep/re-checks idle; 42 unowned items from your own N2 table. Same rules (ON, PLAY_SAFE, gauge+red, failing test first; deletions = lists only). Cut against v7c.1 once the stack thread lands it (fold N6 547c1e2b + dupkeys values.wait_s).
O1. N8-N12 (bodyguard, dropcmp controller.gd:757, savehard, datalits, claimtime): one switch each, failing test first.
O2. N13-N20 from N2/NEW_ITEMS.md, cheapest first.
O3. N21-N28.
O4. N29-N36.
O5. N37-N49 (the rest); anything that needs PC/art becomes a row, not a block.
O6. dupkeys: also values.wait_s in autorejoin.json (not covered by 547c1e2b): ship the fix as 547c1e2b-b so dupkeys goes GREEN, and run the Godot playsafe_gate on the N1 bat.
Each owner thread claims a batch and pushes handbacks in the usual ring; no waiting for Costa.
