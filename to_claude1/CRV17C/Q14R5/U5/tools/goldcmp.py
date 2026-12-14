import json,glob,os,sys
IGN={'utc','time','tag','label','pid'}
def strip(o):
    if isinstance(o,dict): return {k:strip(v) for k,v in o.items() if k not in IGN}
    if isinstance(o,list): return [strip(v) for v in o]
    return o
for a in sorted(glob.glob(sys.argv[1]+'/*.json')):
    name=os.path.basename(a).split('_check_')[0]
    b=glob.glob(sys.argv[2]+'/%s_check_*.json'%name)[0]
    print(name,'IDENTICAL' if strip(json.load(open(a)))==strip(json.load(open(b))) else 'DIFFERS')
