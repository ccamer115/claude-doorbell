from PIL import Image, ImageDraw, ImageFont
import numpy as np, sys
sys.argv=['x']
exec(open('/root/dd1/clear.py').read().split("f=sys.argv[1]")[0])
parts,d=load('/root/w/tJ/fps/assets/models/seraph-collision.json')
X,Zg,low,allp=underside(parts,rot(15))
W,H=1800,1150; im=Image.new('RGB',(W,H),(248,245,236)); dr=ImageDraw.Draw(im)
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',14); B=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',18); S=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',12)
PW,PH=590,540
def panel(i,title,sub):
    x0=10+(i%3)*(PW+5); y0=60+(i//3)*(PH+10)
    dr.rectangle((x0,y0,x0+PW,y0+PH),fill=(255,255,255),outline=(120,120,120))
    dr.text((x0+10,y0+8),title,font=B,fill=(20,20,20)); dr.multiline_text((x0+10,y0+32),sub,font=S,fill=(70,70,70),spacing=2)
    return x0,y0
def ground(x0,y,x1): dr.line((x0,y,x1,y),fill=(150,120,70),width=3)
def person(x,y,s,crouch=False,c=(30,90,200)):
    h=(1.15 if crouch else 1.8)*s; dr.rectangle((x-0.35*s,y-h,x+0.35*s,y),fill=c)
dr.text((10,12),"DD1 ring pieces from existing assets: side sections (scale bars in metres). Shapes inspired by the Kashyyyk/Geonosis video studies; arrangements are original.",font=B,fill=(0,0,0))
SC=lambda m: m  # helper
# 1 walk-under: real underside profile across width at mid-length, roll 15
x0,y0=panel(0,"1  Lean-to wreck (walk-under hull)  DATA ONLY","Seraph (Dragonfly) rolled 15 deg, high wing edge on an outcrop_keel rock.\nUnderside MEASURED from the game's Seraph collision proxy (5 convex parts).")
s=28; gy=y0+430; cx=x0+300
ground(x0+20,gy,x0+PW-20)
mid=low.shape[0]//2; xs=X[mid]; prof=low[mid]
top=np.full(prof.shape,np.nan)
P=[p@rot(15).T for p in parts]; ymin=np.vstack(P)[:,1].min()
for j,xv in enumerate(xs):
    if np.isfinite(prof[j]):
        y1=gy-prof[j]*s; dr.line((cx+xv*s,y1,cx+xv*s,y1-1),fill=(0,0,0))
pts=[(cx+xv*s,gy-v*s) for xv,v in zip(xs,prof) if np.isfinite(v)]
dr.line(pts,fill=(110,60,140),width=3)
# hull body silhouette approx: max y per x
mx=[]
for j,xv in enumerate(xs):
    ys=[]
    for p in P:
        q=p-np.array([0,ymin,0]); sel=np.abs(q[:,0]-xv)<0.6
        if sel.any(): ys.append(q[sel,1].max())
    if ys: mx.append((cx+xv*s,gy-max(ys)*s))
poly=pts+mx[::-1]
if len(poly)>3: dr.polygon(poly,fill=(200,180,215),outline=(110,60,140))
# keel rock under high edge
hx=cx+xs[np.where(np.isfinite(prof))[0][-1]]*s
dr.polygon([(hx-40,gy),(hx-10,gy-3.6*s),(hx+30,gy-3.0*s),(hx+60,gy)],fill=(196,160,110),outline=(120,90,50))
person(cx+3.2*s,gy,s); person(cx+0.9*s,gy,s,True,(40,150,60))
dr.line((cx+1.8*s,gy,cx+1.8*s,gy-2.0*s),fill=(200,0,0),width=2); dr.text((cx+1.9*s,gy-2.2*s),"2.0 m",font=S,fill=(200,0,0))
dr.multiline_text((x0+15,y0+450),"stand strip 2.0-3.8 m clear, ~4 m wide, 19-24 m long (roll 15)\ncrouch-only band 1.3-2.0 m beside it; keep 22 m off lane centrelines\ncollision: art LOD1 trimesh (the 5 convex parts would fill the gaps)",font=S,fill=(0,0,0),spacing=3)
dr.line((x0+20,y0+520,x0+20+5*s,y0+520),fill=(0,0,0),width=3); dr.text((x0+20,y0+524-18),"5 m",font=S,fill=(0,0,0))
# 2 arch hut
x0,y0=panel(1,"2  Arched-plinth hut  NEEDS NEW ART (Astra)","No arch/stilt piece exists (scanned 10 Anvil buildings + kits: 0 m2 stand-under).\nSpec below; greybox stand-in for route tests.")
s=30; gy=y0+430; cx=x0+300; ground(x0+20,gy,x0+PW-20)
dr.rectangle((cx-4.5*s,gy-2.6*s,cx+4.5*s,gy),fill=(185,190,180),outline=(80,80,80))
for ax in (-2.4,1.2):
    dr.rectangle((cx+ax*s,gy-2.4*s,cx+(ax+2.2)*s,gy),fill=(255,255,255),outline=(80,80,80))
dr.rectangle((cx-2.75*s,gy-5.4*s,cx+2.75*s,gy-2.6*s),fill=(205,210,195),outline=(80,80,80))
dr.polygon([(cx-3.3*s,gy-5.4*s),(cx,gy-6.8*s),(cx+3.3*s,gy-5.4*s)],fill=(160,165,150),outline=(80,80,80))
dr.line((cx-4.5*s,gy-2.6*s,cx-4.5*s,gy-3.6*s),fill=(80,80,80),width=3); dr.line((cx+4.5*s,gy-2.6*s,cx+4.5*s,gy-3.6*s),fill=(80,80,80),width=3)
dr.line((cx+4.5*s,gy-2.6*s,cx+9.2*s,gy),fill=(120,120,120),width=4); dr.text((cx+6.2*s,gy-2.0*s),"ramp <=30 deg",font=S,fill=(0,0,0))
person(cx-1.3*s,gy,s); person(cx+0.5*s,gy-2.6*s,s)
dr.multiline_text((x0+15,y0+450),"plinth 9 x 2.6 m, arches 2.3-2.5 m high x 2.0-2.5 m wide (both axes)\ndeck 2.6 m + 1.0 m parapet, room 5.5 m, roof 6.5-7 m\nhamlet 4-7 huts 15-30 m apart: vehicle gap 28-40 m, foot slots 4-8 m",font=S,fill=(0,0,0),spacing=3)
dr.line((x0+20,y0+520,x0+20+5*s,y0+520),fill=(0,0,0),width=3); dr.text((x0+20,y0+506),"5 m",font=S,fill=(0,0,0))
# 3 terrace wall
x0,y0=panel(2,"3  Terrace wall + 3 m stair gaps  DATA ONLY*","Wall kit unsc_titanium_R4 (16.2 x 2.25 m, height_scale 1.2 -> 2.7 m)\nor outcrop_stair x0.4 (8.0 x 2.8 x 3.6 m) for a wild look.")
s=26; gy=y0+380; cx=x0+300
dr.polygon([(x0+20,gy),(cx,gy),(cx,gy-2.7*s),(x0+PW-20,gy-2.7*s),(x0+PW-20,gy+30),(x0+20,gy+30)],fill=(232,215,180))
ground(x0+20,gy,cx); dr.line((cx,gy-2.7*s,x0+PW-20,gy-2.7*s),fill=(150,120,70),width=3)
dr.rectangle((cx-0.5*s,gy-2.9*s,cx,gy),fill=(150,160,165),outline=(60,60,60))
person(cx-3*s,gy,s); person(cx+4*s,gy-2.7*s,s)
dr.text((cx-4.6*s,gy-3.3*s),"2.6-2.9 m",font=S,fill=(200,0,0))
# plan view strip
py=y0+430; dr.text((x0+15,py-18),"plan: runs 50-110 m, 3 m foot gap every 30-50 m, vehicle gap >= 28 m every <= 200 m",font=S,fill=(0,0,0))
x=x0+20
for seg,gap,c in [(70,8,'foot'),(60,8,'foot'),(80,60,'veh'),(90,0,'')]:
    dr.rectangle((x,py,x+seg,py+8),fill=(110,120,125)); x+=seg
    if gap: dr.text((x+1,py+10),'3 m' if c=='foot' else '>=28 m',font=S,fill=(200,0,0)); x+=gap
dr.multiline_text((x0+15,y0+470),"MEASURED: only 1 natural 2.3-3.3 m step >= 30 m in the ring (pocket D,\n(-169, 1161), 42 m). *Elsewhere: pre-made ground patch (Terrain.stamp) =\nheight-map ruling + nav rebake. Ramp in each gap <= 30 deg (>= 4.9 m run).",font=S,fill=(0,0,0),spacing=3)
# 4 tilted plates
x0,y0=panel(3,"4  Climbable tilted crash plates  DATA ONLY","PELSITE_DEBRIS_WING_L / BOOM_L / POD_L (approved Pelican crash-site art)\nresting on boulder_table (2.3 m); trimesh collision as pelsite_wreck95.")
s=34; gy=y0+400; cx=x0+260; ground(x0+20,gy,x0+PW-20)
import math
L=6.0; t=math.radians(20)
p0=(cx-3*s,gy+0.2*s*0); p1=(cx-3*s+L*math.cos(t)*s,gy-L*math.sin(t)*s)
dr.polygon([p0,p1,(p1[0]+6,p1[1]+10),(p0[0]+6,p0[1]+4)],fill=(150,155,160),outline=(60,60,60))
dr.polygon([(p1[0]-30,gy),(p1[0]-15,gy-2.0*s),(p1[0]+25,gy-1.7*s),(p1[0]+40,gy)],fill=(196,160,110),outline=(120,90,50))
person(cx-0.2*s,gy-1.0*s,s,True,(40,150,60)); person(p1[0]+3.2*s,gy,s,c=(200,60,60))
dr.text((cx-1.5*s,gy-3.6*s),"tilt 15-28 deg, top edge 1.2-2.0 m",font=S,fill=(200,0,0))
dr.multiline_text((x0+15,y0+450),"stand on the plate, crouch behind its top lip; foot lip <= 0.25 m (buried 0.2 m)\nprop rock fills the gap under the plate (nobody wedges)\nwing_l size: read on the PC (art not in the cloud)",font=S,fill=(0,0,0),spacing=3)
# 5 ravine
x0,y0=panel(4,"5  Ravine trench  DATA ONLY, needs height ruling","Pre-made ground patch (groundstamp_v66 Terrain.stamp), lips faced with\ncliff_brow / cliff_flute at x0.3 (~3.5 m). Today: 96% of the ring < 15 deg.")
s=21; gy=y0+300; cx=x0+295
prof=[(-12,0),(-6,0),(-3.5,-3.5),(3.5,-3.5),(6,0),(12,0)]
dr.polygon([(cx+a*s,gy-b*s) for a,b in prof]+[(cx+12*s,gy+30),(cx-12*s,gy+30)],fill=(232,215,180),outline=(150,120,70))
dr.polygon([(cx-6*s,gy),(cx-4.6*s,gy-0.6*s),(cx-3.6*s,gy+3.0*s),(cx-4.8*s,gy+1.6*s)],fill=(196,160,110))
person(cx,gy+3.5*s,s); person(cx-8*s,gy,s,c=(200,60,60))
dr.text((cx+4.0*s,gy+1.2*s),"3-4 m",font=S,fill=(200,0,0)); dr.text((cx-1.6*s,gy+3.9*s),"floor 4-6 m",font=S,fill=(0,0,0)); dr.text((cx-1.5*s,gy-0.9*s),"top 10-14 m",font=S,fill=(0,0,0))
dr.multiline_text((x0+15,y0+430),"60-150 m long, 2-3 bends (sight 20-40 m inside), exits <= 30 deg\nevery 40-60 m staggered; vehicles cross only on >= 28 m un-cut bridges\nPC: confirm terrain_collide reads stamps; rebake nav",font=S,fill=(0,0,0),spacing=3)
# 6 maze plan
x0,y0=panel(5,"6  Undercut rock maze  DATA ONLY","boulder_sail tilted 15-25 deg, cliff_brow x0.35-0.5 anchors, outcrop_stair rim\n(walkable top 5.9 m). Scale/tilt = rockvary/ringvar mechanism, collision follows.")
rng=np.random.default_rng(3); cx=x0+300; cy=y0+290; R=200
dr.ellipse((cx-R,cy-R*0.9,cx+R,cy+R*0.9),outline=(200,200,200))
lanes=[[(-200,0),(-80,-30),(0,-90),(120,-60),(200,-80)],[(-200,0),(-60,10),(30,0),(120,40),(200,30)],[(-200,0),(-90,60),(-10,110),(110,120),(190,90)]]
for ln in lanes: dr.line([(cx+a,cy+b) for a,b in ln],fill=(230,200,120),width=10)
placed=0
for _ in range(900):
    a=rng.uniform(-190,190); b=rng.uniform(-170,170)
    if (a/R)**2+(b/(R*0.9))**2>1: continue
    ok=True
    for ln in lanes:
        for (p,q) in zip(ln,ln[1:]):
            P0=np.array(p);Q=np.array(q);V=Q-P0;t2=np.clip(np.dot([a,b]-P0,V)/np.dot(V,V),0,1)
            if np.linalg.norm(P0+t2*V-[a,b])<12: ok=False
    if not ok: continue
    r=rng.uniform(3,8); dr.ellipse((cx+a-r,cy+b-r*0.7,cx+a+r,cy+b+r*0.7),fill=(196,160,110),outline=(120,90,50)); placed+=1
    if placed>120: break
dr.rectangle((cx-R,cy-R*0.9-12,cx+R,cy-R*0.9),fill=(170,130,90)); dr.text((cx-60,cy-R*0.9-28),"rim (outcrop_stair tops 4-6 m)",font=S,fill=(0,0,0))
dr.multiline_text((x0+15,y0+492),"150-250 m; rocks 4-15 m apart; 3 braided foot lanes 5-20 m;\nvehicles bypass outside (>= 28 m)",font=S,fill=(0,0,0))
dr.line((x0+400,y0+480,x0+400+50,y0+480),fill=(0,0,0),width=3); dr.text((x0+400,y0+462),"~50 m",font=S,fill=(0,0,0))
im.save('/mnt/project-files/CRV17C/DD1/DD1_pieces.png')
