# REFILL 24 (15 Dec 05:27Z): sweep/re-checks idle, no unclaimed items. Same rules (ON, PLAY_SAFE, gauge+red, failing test first; deletions = lists only).
N1. M1 findings: add the missing PLAY_SAFE lines for drbc12pit and hovercamlock (ON with none), a gauge for buyold, PC-row names for the other 253 switches that name none (map each to the existing row or mark "cloud-only, reason"); swdoc write for docs/v70_switches.md at the v7c cut.
N2. Mine the Astra + Gemini + your own CRV-05 findings for items still unowned after J1-J12/I-items (de-dup table: finding, reviewer, owner job or NONE); queue the NONE ones as N-items with a first cut.
N3. 14 red cloud rows are red only for missing art: give each a deterministic stand-in (tiny placeholder asset) so the cloud tier can honestly go green, behind a test-only flag, no game change.
N4. LAN 6-player rehearsal script for the demo: scripted join order, craft buys, a wave, a host quit and a rejoin on v7c; PC-runnable, pass/fail JSON.
N5. Moth HOVER W nose-down 60 deg (MOTH-HAND): if K6 found a code fix ship it; otherwise write the 5-line art/tuning note for Costa.
N6. Review the v7c cut itself when it lands: apply order, SHA256.txt, PLAY_SAFE file lists every new switch (diff the manual against it), golden diff explained.
N7. 26 Dec demo checklist: from the version plan, list every piece still unproven on a real LAN pair with the cheapest test for each and its owner.
