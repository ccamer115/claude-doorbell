# Rebuild the blind-review pin (L2 option b, scrubbed copy)

One command, on the PC, after v7c is applied to the game tree:

    python -I tools\make_pin.py "<game tree root>" "<empty scratch dir>"

(Run it from this L2 folder; the script finds pin_filelist.txt, scrub.py, verify.py and EXPECT.txt next to itself.)

It must end with:

    VERIFY ... bad 0
    PIN MANIFEST sha256 53c2ae6ed3606d113bda7d5c86ac6ada98ff726686981b696e0fb86da1ee8a4c (12286 files)
    PIN MATCH: same manifest as the cloud copy
    PIN PASS

What it does: copies the 12,286 listed files (CRLF folded to LF, so a Windows checkout gives the same bytes), removes comment-only
review ids and other-model names (scrub.py), proves code lines and data values are byte-identical to the original (verify.py,
"bad 0"), writes MANIFEST.txt (sha256 per file, sorted) and GEMINI_PIN_scrubbed.tar (sorted names, mtime 0, uid/gid 0, mode 0644).

Identity = the MANIFEST sha (EXPECT.txt). It does not depend on tar or gzip versions. The tar is also deterministic
(cloud tar sha 0ccc0a681f7f9715281753bcfb3a1e20c6470356a4662f0d192f1a7f57bd1214 with Python 3 tarfile GNU format); if the PC's
Python gives another tar sha but PIN MATCH, the content is the same.

Exit codes: 0 PASS; 1 = files missing (v7c not applied), scrub failure, verify not bad 0, or manifest != EXPECT.txt.
The old GEMINI_PIN_v7c_code_scrubbed.tar.gz (3a8f37befb16) was made without fixed mtimes, so it is not reproducible: use this tool instead.
Nothing is uploaded or pasted by this tool.

## Checks run in the cloud (15 Dec ~05:45Z)
- Working tree at v7c_cut and a fresh `git archive v7c_cut` both give manifest 53c2ae6e... (PIN PASS).
- CRLF arm: 2,000 .gd files converted to CRLF give the same bytes after the fold, except one file with no final newline where my
  sed test left a stray CR (git's autocrlf never adds one there). Red: that arm prints PIN FAIL manifest != EXPECT, exit 1.
