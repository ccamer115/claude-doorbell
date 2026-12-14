import json,sys
names=None
for O in sys.argv[1:]:
    print("##",O)
    print("| arm | nodes | far nodes | "+" | ".join(["anvil_pad_N","anvil_pad_SE","ring_mid_E_in","ring_edge_SW_in","anvil_overview_NE"])+" | worst draws | worst tris |")
    print("|"+"---|"*10)
    for a in ["TODAY","N2","C512","C512PAL","C512FAR","COMBO","COMBO256"]:
        try: d=json.load(open(f"{O}/{a}.json"))
        except Exception: continue
        wd=0;wt=0;row=[]
        for c in d["cams"]:
            dr=c["draws_visible"]+c["draws_shadow"]; t=c["tris_visible"]+c["tris_shadow"]; wd=max(wd,dr); wt=max(wt,t)
            row.append(f'{dr} ({c["draws_visible"]}+{c["draws_shadow"]}) / {t/1e6:.2f} M')
        print(f'| {a} | {d["multimesh_nodes"]} | {d.get("rockfar_far_nodes",0)} | '+" | ".join(row)+f' | **{wd}** | **{wt/1e6:.2f} M** |')
