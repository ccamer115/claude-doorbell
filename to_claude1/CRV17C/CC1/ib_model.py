# Model of world.gd _host_tick's input queue for ONE joiner, line for line (queue cut 12, run cap 4, INPUTBUDGET allow/spent, bank 6).
import math, sys
def sim(arrivals, budget, bank=6.0):
    q=[]; credit=None; dropped=0; ran_total=0; backlog=[]
    for a in arrivals:
        q.extend([0]*a)
        while len(q)>12: q.pop(0); dropped+=1
        cap=4
        if budget:
            c=min(bank,(bank if credit is None else credit)+1.0); credit=c; cap=min(4,int(math.floor(c)))
        ran=0
        while q and ran<cap: q.pop(0); ran+=1
        if budget: credit=max(0.0,credit-ran)
        ran_total+=ran; backlog.append(len(q))
    return dict(sent=sum(arrivals),ran=ran_total,dropped=dropped,end_backlog=backlog[-1],max_backlog=max(backlog),mean_backlog_last60=sum(backlog[-60:])/60)
def show(name, arr):
    o=sim(arr,False); n=sim(arr,True)
    print(f"{name:44s} OFF ran {o['ran']:5d} drop {o['dropped']:4d} backlog end {o['end_backlog']:2d} (last-1s mean {o['mean_backlog_last60']:.1f}) | ON ran {n['ran']:5d} drop {n['dropped']:4d} backlog end {n['end_backlog']:2d} (last-1s mean {n['mean_backlog_last60']:.1f})")
T=600
show("L1 steady 1 input/tick, 10 s", [1]*T)
show("L2 jitter: 0,2,0,2 ... (bunched packets)", [0,2]*(T//2))
show("L3 jitter: 0,0,3 ... (3 frames per packet)", [0,0,3]*(T//3))
spike=[1]*120+[0]*18+[18]+[1]*(T-139)
show("L4 one 300 ms lag spike, then 9 s normal", spike)
spike2=[1]*120+[0]*6+[6]+[1]*(T-127)
show("L5 one 100 ms lag spike", spike2)
# host slower than the joiner: joiner sends 60/s, host physics runs 45 ticks/s (step cap hit): 4 inputs per 3 host ticks
slow=[1,1,2]*(T//3)
show("L6 host at 45 ticks/s vs joiner 60 inputs/s", slow)
slow2=[1,1,1,2]*(T//4)
show("L7 host at 48 ticks/s vs joiner 60/s", slow2)
show("C1 cheat: 4 inputs every tick", [4]*T)
