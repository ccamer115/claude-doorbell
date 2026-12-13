# python twin of fps/v70/ringshape/ringshape.gd placement (for the P2 gauges): y = lowest ground under the piece's footprint + dy - 15 % height - tilt sink
import json, math, sys
import numpy as np
B=2600.0
raw=np.fromfile(sys.argv[1],dtype='<u2').reshape(6001,6001)
def h_at(x,z):
    c=int(round((x+3000)/1)) ; return None
H=lambda x,z: float(raw[int(round(z/2+3000))][int(round(x/2+3000))])*0.005-50.0
pc=json.load(open(sys.argv[2]))['pieces']; props=json.load(open(sys.argv[3]))
def foot(p):
    dx,dy,dz=p['dim']; hx,hz=dx/2,dz/2; c,s=math.cos(p['yaw']),math.sin(p['yaw']); x,z=p['x'],p['z']
    yield x,z
    for kx,kz in ((hx,hz),(-hx,hz),(hx,-hz),(-hx,-hz)): yield x+kx*c+kz*s, z-kx*s+kz*c
add=[]
for p in pc:
    base=min(H(x,z) for x,z in foot(p))
    w=min(p['dim'][0],p['dim'][2]); sink=0.5*w*math.sin(math.radians(p['rv']['tilt_deg']))
    r={k:p[k] for k in ('mesh','x','z','yaw','dim','nav','kind')}; r['y']=round(base+p['dy']-0.15*p['dim'][1]-sink,3); add.append(r)
props['props']=props['props']+add
json.dump(props,open(sys.argv[4],'w'))
print('added',len(add))
