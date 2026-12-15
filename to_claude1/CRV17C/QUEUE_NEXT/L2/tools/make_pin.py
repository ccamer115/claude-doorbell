"""make_pin.py: rebuild the blind-review upload copy (L2 option b) from a game tree, deterministically. Fiction: a video game.

  python -I make_pin.py <game tree root> <out dir>

Steps (all inside <out dir>; the game tree is only read, never written):
  1. copy every file in pin_filelist.txt (next to this script) from the tree into <out>/orig/, CRLF -> LF (so a Windows checkout gives the same bytes)
  2. copy orig/ to scrubbed/ and run scrub.py on it (comment-only scrub)
  3. run verify.py orig/ vs scrubbed/: must print "bad 0" (code lines and data values byte-identical), else exit 1
  4. write MANIFEST.txt (sha256 + path of every scrubbed file, sorted) and print its sha256: this is the pin's identity
  5. write GEMINI_PIN_scrubbed.tar (sorted names, mtime 0, uid/gid 0, mode 0644: same bytes on every machine with the same Python tarfile)
Exit 0 only when every file was found, verify says bad 0, and (if EXPECT.txt is next to this script) the manifest sha matches it.
"""
import hashlib,os,shutil,subprocess,sys,tarfile,io
HERE=os.path.dirname(os.path.abspath(__file__))
def main():
    if len(sys.argv)!=3: print(__doc__); return 2
    tree,out=os.path.abspath(sys.argv[1]),os.path.abspath(sys.argv[2])
    lst=os.path.join(HERE,'pin_filelist.txt')
    names=[l.strip() for l in open(lst,encoding='utf-8') if l.strip()]
    orig,scr=os.path.join(out,'orig'),os.path.join(out,'scrubbed')
    for d in (orig,scr):
        if os.path.exists(d): shutil.rmtree(d)
    missing=0
    for n in names:
        src=os.path.join(tree,*n.split('/'))
        if not os.path.isfile(src): print('MISSING',n); missing+=1; continue
        b=open(src,'rb').read().replace(b'\r\n',b'\n')
        dst=os.path.join(orig,*n.split('/')); os.makedirs(os.path.dirname(dst),exist_ok=True)
        open(dst,'wb').write(b)
    if missing: print('PIN FAIL: %d files missing (is v7c applied to this tree?)'%missing); return 1
    shutil.copytree(orig,scr)
    r=subprocess.run([sys.executable,'-I',os.path.join(HERE,'scrub.py'),scr,lst]); 
    if r.returncode: print('PIN FAIL: scrub'); return 1
    r=subprocess.run([sys.executable,'-I',os.path.join(HERE,'verify.py'),orig,scr,lst],capture_output=True,text=True)
    print(r.stdout.strip().splitlines()[-1] if r.stdout.strip() else r.stderr)
    if r.returncode: print('PIN FAIL: verify'); return 1
    lines=[]
    for n in sorted(names):
        lines.append('%s  %s\n'%(hashlib.sha256(open(os.path.join(scr,*n.split('/')),'rb').read()).hexdigest(),n))
    man=''.join(lines).encode('utf-8'); open(os.path.join(out,'MANIFEST.txt'),'wb').write(man)
    msha=hashlib.sha256(man).hexdigest()
    tp=os.path.join(out,'GEMINI_PIN_scrubbed.tar')
    with tarfile.open(tp,'w',format=tarfile.GNU_FORMAT) as tf:
        for n in sorted(names):
            data=open(os.path.join(scr,*n.split('/')),'rb').read()
            ti=tarfile.TarInfo(n); ti.size=len(data); ti.mtime=0; ti.mode=0o644; ti.uid=ti.gid=0; ti.uname=ti.gname=''
            tf.addfile(ti,io.BytesIO(data))
    tsha=hashlib.sha256(open(tp,'rb').read()).hexdigest()
    print('PIN MANIFEST sha256 %s (%d files)'%(msha,len(names)))
    print('PIN TAR      sha256 %s  %s'%(tsha,tp))
    exp=os.path.join(HERE,'EXPECT.txt')
    if os.path.isfile(exp):
        want=open(exp).read().split()[0]
        if want!=msha: print('PIN FAIL: manifest %s != EXPECT %s'%(msha,want)); return 1
        print('PIN MATCH: same manifest as the cloud copy')
    print('PIN PASS'); return 0
if __name__=='__main__': sys.exit(main())
