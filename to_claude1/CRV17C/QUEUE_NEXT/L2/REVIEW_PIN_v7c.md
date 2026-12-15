# L2: Gemini blind-review pin, v7c on PC main 11273cdc (REFILL 22, Claude2 cloud, 15 Dec 2026)

## The pin
- What it is: PC main 11273cdc with REVIEW_STACK_v6v7c_on_11273cdc.diff applied (sha256 a9510084, CRV17C/REVIEW_STACK/v7/). Nothing else.
- Cloud stack commit: v7c_cut fdc19645 on a local import, tree ef90effa. These ids exist only in the cloud copy. The PC's own commit after applying the diff will have a different sha; compare by content (the clean apply test gave a byte-identical tree).
- Bat for any run Gemini is shown: PLAY_SAFE_11273cdc_v7c.bat (0dc2c56b).
- Ready upload: GEMINI_PIN_v7c_code.tar.gz (this folder; sha in SHA256.txt).
  - 12,286 tracked text/code files from fps/ tools/ tests/ data/ native/ client/ sim/ docs/ + project.godot + README.md.
  - No binaries (glb/png/wav/r16/bin/dll/so/exe/mp4) and none of the "do not show" paths below. File list: pin_filelist.txt.

## What Gemini must NOT see (blind review)
1. Earlier review rounds, their scores and findings: every CRV-03/CRV-04/CRV-05 job, RED, RESCORE, R123_review, REVIEW_STACK STACK_ORDER/GATES, QUEUE_NEXT handbacks, the CRV17C/CRV17/CRV17B mailbox folders, MAILBOX_2026-12-14.
2. Our own process notes in the tree. Kept out of the tarball: docs/handoff/, docs/notes/ (lane handbacks), _vulghost_docs/, claude_jobs.txt, STATE.md, BASE.txt, b0_import_errcount.txt, SURVNET_PAIR_files_sha256.txt.
3. docs/v70_exemptions.md. Kept out: its rows name earlier reviewers and rulings (line 215).
4. Costa's quotes and calls (COSTA_CALLS_*, doorbell rings, memory), PC logs, timing rows.
5. OPEN LEAK, needs a decision: code comments that cite earlier findings. These are in the tarball, because removing them means editing code:
   - 136 tracked files mention "Gemini": 206 lines, mostly fps/v70 and data/v70 headers. Example: bombroof.gd:2 quotes Gemini item 3's finding text.
   - 254 files carry CRV-03/04/05 / Astra-review ids.
   - Lists: leak_files_gemini.txt, leak_files_review_ids.txt.
   - Options:
     - (a) Accept. The reviewer then sees which issues were found before.
     - (b) A comment-only scrub of the upload copy, never of the game tree. It would replace reviewer names and finding quotes in comment lines with neutral text, then check that the code lines are byte-identical. I can build that on request in about 30 min.
     - (c) Send code with all comments stripped. Not recommended: the comments carry the design reasons.
   - My pick is (b) if the review must be truly blind.

## Option (b) built (coordinator 05:28Z): GEMINI_PIN_v7c_code_scrubbed.tar.gz (beside the plain tarball; keep both; Claude1 picks which Gemini gets)
- Same 12,286 files. A comment-only scrub of the upload copy; the game tree is untouched.
  - Reviewer names, earlier-review ids (CRV-03/04/05, RESCORE, R123, RB-G) and quoted finding text are replaced by neutral "review" / "..." text.
  - This happens only in comments, Python docstrings, doc text, and JSON note fields (_comment, why, note, owner, red, reason).
- 365 files changed, 658 lines. Per file: scrub_report.tsv.
- Proof: tools/verify.py over the two copies gives VERIFY bad 0 (verify_result.txt).
  - .gd/.sh/.cpp/.h: the same line count, and every changed line keeps its code part byte for byte, up to the comment mark (outside strings).
  - .bat: only rem lines change.
  - .py: the token streams are equal, with docstrings counted as comments.
  - .json: the parsed data is equal once the note fields are removed.
  - Docs: text only.
- Left as is, because it is code: tools/v70/exledger/exledger.py's WHO regex names reviewers in a pattern.
- JSON files whose notes changed were re-written with json.dumps. Their whitespace layout can differ from the tree; their values are equal.
- Recommended: (b). Claude1 decides; the coordinator shows Costa.
