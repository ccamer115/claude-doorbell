import sys, json; sys.path.insert(0, '/home/user/w/shell/add2')
from vox import *; from merge import build, fine_pieces
def sub_grid(G, q):
    m = inside(G['g'], np.array(q, float), 1e-6)
    return dict(lo=G['lo'], shape=G['shape'], g=G['g'], air=G['air'] & m, forb=G['forb'] & m, inh=G['inh'] & m)
def split_piece(q, G, budget, cell=0.3, log=lambda s: None):
    Gs = sub_grid(G, q); q = np.array(q, float)
    groups, c = build(q, Gs, cell=cell, budget=budget, log=log)
    return fine_pieces(q, Gs, groups, c)
