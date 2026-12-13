import struct,re,json,math,numpy as np
from scipy import ndimage as ndi
d='/tmp/bardata/x_supreme_isthmus_v2.1/'
raw=open(d+'maps/supreme_green.smf','rb').read()
(ver,mid,mapx,mapy,sq,tps,ts,hmin,hmax,hptr,*_)=struct.unpack('<iiiiiiiffiiiiiii',raw[16:80])
txt=open(d+'mapinfo.lua',errors='replace').read()
hmin=float(re.search(r"\n\s*minheight\s*=\s*(-?[\d.]+)",txt).group(1)); hmax=float(re.search(r"\n\s*maxheight\s*=\s*(-?[\d.]+)",txt).group(1))
W=mapx+1; h=hmin+np.frombuffer(raw,'<u2',W*(mapy+1),hptr).reshape(mapy+1,W).astype(np.float32)/65535*(hmax-hmin)
S=8.0; gz,gx=np.gradient(h,S); sl=np.degrees(np.arctan(np.hypot(gx,gz)))
land=h>-20; tank=land&(sl<27); bot=land&(sl<54)
o={}
# mesas: connected high ground (>= 250 e) components
hi=h>=250; lab,n=ndi.label(hi)
mes=[]
for i in range(1,n+1):
    m=lab==i; a=m.sum()*S*S
    if a<200000: continue
    ys,xs=np.nonzero(m); cx,cz=xs.mean()*S,ys.mean()*S
    edge=m&~ndi.binary_erosion(m)
    ring=ndi.binary_dilation(m,iterations=6)&~m
    mes.append({'cx':round(cx),'cz':round(cz),'area_e2':int(a),'equiv_diam_e':round(2*math.sqrt(a/math.pi)),'top_e':round(float(h[m].max())),'floor_e':round(float(np.median(h[ring]))),
      'edge_cliff_pct':round(float((sl[edge]>=54).mean()*100)),'edge_tank_pct':round(float((sl[edge]<27).mean()*100)),'touches_border':bool(xs.min()==0 or ys.min()==0 or xs.max()==W-1 or ys.max()==mapy)})
o['high_ground_ge250e']=mes
# central mesas: gaps to water on each side (tank passable width around)
water=h<=-20
dw=ndi.distance_transform_edt(~water)*S
for mm in mes:
    if mm['touches_border']: continue
    m=(lab==lab[int(mm['cz']/S),int(mm['cx']/S)])
    dm=ndi.distance_transform_edt(~m)*S
    # passage width: cells with dm+dw approx minimal... take min over the mesa boundary ring of (distance to nearest deep water)
    ringc=ndi.binary_dilation(m,iterations=2)&~m
    vals=dw[ringc]; mm['min_gap_to_deep_water_e']=round(float(vals.min())); mm['p10_gap_e']=round(float(np.percentile(vals,10)))
# islets in lakes
isl=land&ndi.binary_fill_holes(water|land)  # placeholder
lab2,n2=ndi.label(land)
sizes=ndi.sum(np.ones_like(h),lab2,range(1,n2+1))*S*S
main=np.argsort(sizes)[-2:]+1
isles=[(s) for i,s in enumerate(sizes,1) if i not in main]
isles=np.array(isles); o['islets']={'count':int(len(isles)),'count_ge_20000e2':int((isles>=20000).sum()),'median_area_e2':float(np.median(isles)) if len(isles) else 0,'max_area_e2':float(isles.max()) if len(isles) else 0}
# do the two halves connect by tank?
labt,nt=ndi.label(tank); st=ndi.sum(np.ones_like(h),labt,range(1,nt+1))*S*S; big=np.argsort(st)[::-1][:3]+1
o['tank_components_top3_share_of_tank']=[round(float(st[b-1]/st.sum())*100,1) for b in big]
# isthmus cross sections: along the diagonal from the NE plain to the SW plain, perpendicular widths of tank ground
diag=[]
for t in np.linspace(0.25,0.75,21):
    cx,cz=t*mapx*S, (1-t)*mapy*S   # anti-diagonal (NE at top right x high z low)
    # perpendicular direction to anti-diagonal = (1,1)/sqrt2
    run=[];cur=0;best=0;segs=[]
    for s in np.arange(-6000,6000,8):
        x=cx+s/math.sqrt(2); z=cz+s/math.sqrt(2)
        i,j=int(z/S),int(x/S)
        okk= 0<=i<=mapy and 0<=j<W and tank[i,j]
        if okk: cur+=8
        elif cur: segs.append(cur); cur=0
    if cur: segs.append(cur)
    segs=[s for s in segs if s>=80]
    diag.append({'t':round(float(t),3),'x':round(cx),'z':round(cz),'tank_segments_e':segs,'sum_e':int(sum(segs))})
o['isthmus_sections']=diag
# layers: share of tank ground within 1500 e of the isthmus centre at different height bands
yy,xx=np.mgrid[0:mapy+1,0:W]
c=(np.hypot(xx*S-mapx*S/2,yy*S-mapy*S/2)<2000)&land
o['centre_height_bands']={b:round(float(((h>=a)&(h<bb)&c).sum()/c.sum()*100),1) for b,(a,bb) in {'<30':(-99,30),'30-80':(30,80),'80-150':(80,150),'150-250':(150,250),'>=250':(250,999)}.items()}
json.dump(o,open('/tmp/ms3/si_extra.json','w'),indent=1); print(json.dumps(o,indent=None)[:5000])
