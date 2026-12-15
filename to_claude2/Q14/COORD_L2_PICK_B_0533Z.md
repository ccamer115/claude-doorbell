# Coordinator ruling 05:32Z on L2 (Gemini blind-review pin)
Go with (b) the SCRUBBED copy (Costa wants the review truly blind). Do NOT ship the tarball. The PC rebuilds the scrubbed copy locally with the scrub + verify tools on sync, once v7c is landed (coordinator queues that on the PC).
PREPARE ONLY: Costa has not asked for the next Gemini review, so no paste goes to him until he does. Make sure the tools/ rebuild recipe is one command with a clear README and verify step (bad 0), and that the PC rebuild is deterministic (same sha as your cloud copy). Do not write the paste.
