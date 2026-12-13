import re,sys
# per game-log section of a raw Mesa dump: the shader programs built there (material uniforms + light features). Output is short.
last='(start)'; cur=set(); sh=[]
rx=re.compile(r'\(declare \([^)]*uniform[^)]*\) .* ([A-Za-z_0-9]+)\)\s*$')
for l in open(sys.argv[1],errors='replace'):
    if re.match(r'^(A19|LK|SURVIVAL|SURVDROP|WFXWARM|LITKEY) ',l):
        if not re.search(r'LONG .*(stage|tail)|EVENT',l): last=l.strip()[:60]
        continue
    if l.startswith('( function main'):
        sh.append((last,cur)); cur=set(); continue
    m=rx.search(l)
    if m: cur.add(m.group(1))
F=['omni_lights','spot_lights','area_lights','directional_lights','directional_shadow','radiance_map','refprobe','color_buffer','depth_buffer','screen_texture','canvas','multimesh','lightmap']
seen=None
for i in range(0,len(sh)-1,2):
    u=sh[i][1]|sh[i+1][1]
    if sh[i][0]!=seen: seen=sh[i][0]; print('== after:',seen)
    feat=[k for k in F if any(k in x for x in u)]
    mats=sorted(x[2:] for x in u if x.startswith('m_'))
    print('   feat[%s] mat[%s]'%(' '.join(feat),' '.join(mats)[:170]))
print('programs',len(sh)//2)
