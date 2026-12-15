# Python port (2D pitch plane) of fps/v69/stallflight/stallflight.gd travel() + fps/v68/freefall/freefall.gd accel/step_velocity.
import math, json, sys
G=9.8
LIFT_G=2.0; DRAG_G=0.08; STALL_DEG=18.0; STALL_CL=0.1; STALL_FALL=2.5; QCAP=12.0
def cl(a):
    x=abs(a)
    v = x/STALL_DEG if x<=STALL_DEG else max(STALL_CL, 1-(x/STALL_DEG-1)*STALL_FALL)
    return math.copysign(v,a) if a!=0 else 0.0
def level_drag_g(v,vr,induced,drag):
    q=max(0.05,(v/max(1,vr))**2); c=min(1.0,1.0/max(1e-4,LIFT_G*q)); return q*(drag+induced*c*c)
def thrust_g(v,top,base,static):
    if static<=base: return base
    k=min(1.0,max(0.0,(v/max(1,top))**2)); return static+(base-static)*k
def setup(p):
    top0=p['top']; vr=0.4*top0; drag=DRAG_G
    if p.get('own',0)>0:
        vr2=p['own']*math.sqrt(LIFT_G); drag*= (vr2/max(1,vr))**2; vr=vr2
    vs=vr/math.sqrt(LIFT_G); top=top0*p.get('top_x',1.0)
    return vr,drag,vs,top
def static_at(h,p):
    s=p.get('static',0.6); f=p.get('fade_from',0); t=p.get('fade_to',0); hi=p.get('alt_static',0.6)
    if f<=0 or t<=f or s<=hi: return s
    return s+(hi-s)*min(1,max(0,(h-f)/(t-f)))
def accel(th,vx,vy,vr,drag,induced,sdrag,qcap):
    spd=math.hypot(vx,vy); ax,ay=0.0,-G
    if spd<0.01: return ax,ay,0,False
    hx,hy=vx/spd,vy/spd; q=min((spd/vr)**2,qcap)
    fx,fy=math.cos(th),math.sin(th); ux,uy=-math.sin(th),math.cos(th)
    a=math.degrees(math.atan2(-(vx*ux+vy*uy),(vx*fx+vy*fy))); c=cl(a); st=abs(a)>STALL_DEG
    d=ux*hx+uy*hy; lx,ly=ux-hx*d,uy-hy*d; n=math.hypot(lx,ly)
    if n>1e-4: ax+=lx/n*LIFT_G*G*q*c; ay+=ly/n*LIFT_G*G*q*c
    cd=drag+induced*c*c+(sdrag if st else 0); ax-=hx*G*q*cd; ay-=hy*G*q*cd
    return ax,ay,a,st
def run(p, th_deg, v0, path_deg, T=120, h0=500.0, dt=1/60, stop_on_stall=True):
    vr,drag,vs,top=setup(p); ind=p.get('induced',3.2); sd=p.get('stall_drag',0.6)
    qcap=max(QCAP,(1.15*max(top*p.get('boost_x',1) if p.get('boost_x',0) else top,p['top'])/vr)**2)
    base=level_drag_g(top,vr,ind,drag)
    th=math.radians(th_deg); vx=v0*math.cos(math.radians(path_deg)); vy=v0*math.sin(math.radians(path_deg)); h=h0; t=0
    while t<T:
        spd=math.hypot(vx,vy); tg=thrust_g(spd,top,base,static_at(h,p))
        ax,ay,a,st=accel(th,vx,vy,vr,drag,ind,sd,qcap)
        vx+=ax*dt+math.cos(th)*tg*G*dt; vy+=ay*dt+math.sin(th)*tg*G*dt; h+=vy*dt; t+=dt
        if st and stop_on_stall: return dict(t=t,v=math.hypot(vx,vy),dh=h-h0,a=a)
    return dict(t=None,v=math.hypot(vx,vy),dh=h-h0)
def level_min(p,h=300.0):
    vr,drag,vs,top=setup(p); ind=p.get('induced',3.2); base=level_drag_g(top,vr,ind,drag)
    v=vs
    while v<top:
        if thrust_g(v,top,base,static_at(h,p))>=level_drag_g(v,vr,ind,drag)-1e-9: return v
        v+=0.25
    return top
def climb75(p,h0=300.0):
    vr,drag,vs,top=setup(p)
    # level at top speed; the nose goes to 75 deg and is held; time until the wing stalls
    return run(p,75.0,top,75.0,h0=h0)
def dive30(p):
    vr,drag,vs,top=setup(p)
    r=run(p,-30.0,top,-30.0,T=30,h0=5000,stop_on_stall=False)
    return r['v']
def summary(p):
    vr,drag,vs,top=setup(p)
    c=climb75(p); c4=climb75(p,h0=3000.0) if p.get('fade_from',0)>0 else None
    return dict(stall=round(vs,1),top_eff=round(top,1),level_min=round(level_min(p),1),
        climb75_s=None if c['t'] is None else round(c['t'],1), climb75_v=round(c['v'],1), climb75_dh=round(c['dh']),
        climb75_hi_s=None if (c4 is None or c4['t'] is None) else round(c4['t'],1),
        dive30_v=round(dive30(p),1))
if __name__=='__main__':
    p=json.loads(sys.argv[1]); print(json.dumps(summary(p)))
