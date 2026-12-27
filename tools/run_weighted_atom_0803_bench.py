#!/usr/bin/env python3
"""G-DLM-WEIGHTED-ATOM-0803: AtomSpace-style weighted proof hypergraph."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MARU=Path('/research/maru_v0.0034')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def load_theory(path):
    facts={}; rules={}
    for ln in Path(path).read_text().splitlines():
        if not ln.strip(): continue
        f=ln.split('\t')
        if f[0]=='F': facts[f[1]]=(f[2],int(f[3]))
        elif f[0]=='R': rules[f[1]]=(f[2],int(f[3]),f[4].split())
    return facts,rules
def enum_proofs(goal,facts,rules,depth=12):
    out=[]
    for fid,(atom,w) in facts.items():
        if atom==goal: out.append({'kind':'fact','id':fid,'weight':w,'support':{fid}})
    for rid,(head,rw,body) in rules.items():
        if head!=goal: continue
        combos=[[]]
        ok=True
        for b in body:
            ps=enum_proofs(b,facts,rules,depth-1)
            if not ps: ok=False; break
            combos=[c+[p] for c in combos for p in ps]
        if ok:
            for kids in combos:
                w=rw
                supp={rid}
                for k in kids:
                    w*=k['weight']; supp|=k['support']
                out.append({'kind':'rule','id':rid,'weight':w,'support':supp})
    return out
def metrics(goal,facts,rules):
    proofs=enum_proofs(goal,facts,rules)
    if not proofs:
        return {'count':0,'integral':0,'min':0,'max':0,'shapley_sum':0,'mobius_sum':0,
                'universe':[],'shapley':{},'mobius':{},'weights':[],'supports':[]}
    universe=sorted(set().union(*[p['support'] for p in proofs]))
    n=len(universe); idx={x:i for i,x in enumerate(universe)}; size=1<<n
    pm=[]
    for p in proofs:
        m=0
        for s in p['support']: m|=1<<idx[s]
        pm.append((m,p['weight']))
    f=[sum(w for m,w in pm if (m & mask)==m) for mask in range(size)]
    sh={}
    import math
    for i,u in enumerate(universe):
        bit=1<<i; ssum=0
        for mask in range(size):
            if mask & bit: continue
            k=bin(mask).count('1')
            ssum+=math.factorial(k)*math.factorial(n-k-1)*(f[mask|bit]-f[mask])
        sh[u]=ssum
    mob={}
    for mask in range(size):
        val=0
        for sub in range(size):
            if (sub & mask)==sub:
                d=bin(mask).count('1')-bin(sub).count('1')
                val+=(-1 if d%2 else 1)*f[sub]
        mob[mask]=val
    nonzero={m:v for m,v in mob.items() if v!=0}
    return {'count':len(proofs),'integral':sum(p['weight'] for p in proofs),
      'min':min(p['weight'] for p in proofs),'max':max(p['weight'] for p in proofs),
      'shapley_sum':sum(sh.values()),'mobius_sum':sum(mob.values()),'universe':universe,
      'shapley':sh,'mobius':nonzero,'weights':[p['weight'] for p in proofs],
      'supports':[sorted(p['support']) for p in proofs]}
def run_session(lines,timeout=60):
    files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/'src/agent/run.l')]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    t=time.time(); p=subprocess.run([str(MARU/'runtime/maru-socket')]+files,
      input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-t,2)
def cmds(out):
    return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def parse_vals_list(s):
    # key|n|v1;v2...
    p=s.split('|')
    vals=p[2].split(';') if len(p)>2 and p[2]!='none' else []
    def num(x):
        try: return int(x)
        except: return x
    return [num(x) for x in vals]
def main():
    checks={}; obs={}
    facts,rules=load_theory(ROOT/'data/proof_integral_theory.tsv')
    met=metrics('e',facts,rules)
    met_ret_a=metrics('e',{k:v for k,v in facts.items() if k!='f_a'},rules)
    met_ret_r3=metrics('e',{k:v for k,v in facts.items() if k!='f_a'},rules)
    lines=[':wgload data/proof_integral_theory.tsv e',':wgquery e',':wgstatus',
      ':aquery (Goal e)',':avalues integral_weight (Goal e)',':avalues shapley_sum_scaled (Goal e)',
      ':avalues proof_count (Goal e)',':aquery (Proof e ?i)',':avalues weight (Proof e ?i)',
      ':aquery (Mobius e ?m)',':avalues mobius_weight (Mobius e ?m)',
      ':aquery (Support e ?s)',':avalues support_weight (Support e ?s)',
      ':avalues shapley_scaled (Support e ?s)',
      ':avalues support_weight (Support e f_b)',':avalues shapley_scaled (Support e f_a)',
      ':wgproposal z 999999',':wgquery z',':avalues proposal_weight (Proposal z)',':wgquery e',
      ':wgretract f_a',':wgquery e',':wgretract r3',':wgquery e',':wgrevalidate',':wgstatus']
    rc,out,el=run_session(lines); c=cmds(out); obs['session']=c
    by={}
    for t,p in c: by.setdefault(t,[]).append(p)
    wgq=by.get('wgquery',[]); wgl=by.get('wgload',[])
    checks['rc0']=rc==0 and 'FATAL' not in out and 'ERROR' not in out
    checks['fixture_oracle']=(met['count']==2 and met['integral']==399 and met['min']==84 and met['max']==315
       and met['shapley_sum']==287280 and sorted(met['mobius'].values())==[84,315])
    checks['wgload']=wgl[:1]==['e|2|399|1']
    checks['wgquery_e']=wgq[0]==f"e|2|399|84|315|287280|399|proved"
    checks['goal_atom_values']=by.get('aquery',[])[:1]==['1|bind(none);atoms((Goal e))']
    av=by.get('avalues',[])
    checks['goal_values']=av[0:1]==['integral_weight|1|399'] and av[1:2]==['shapley_sum_scaled|1|287280']
    checks['proof_atoms']=(by.get('aquery',[])[1].startswith('2|')
       and sorted(parse_vals_list(av[3]))==sorted(met['weights']))
    checks['mobius_atoms']=(by.get('aquery',[])[2].startswith('2|')
       and sorted(parse_vals_list(av[4]))==sorted(met['mobius'].values()))
    supp_weights=[sum(p['weight'] for p in enum_proofs('e',facts,rules) if u in p['support']) for u in met['universe']]
    checks['support_atoms']=(by.get('aquery',[])[3].startswith('6|')
       and sorted(parse_vals_list(av[5]))==sorted(supp_weights)
       and sorted(parse_vals_list(av[6]))==sorted(met['shapley'].values()))
    checks['per_support_values']=(av[7:8]==['support_weight|1|399']
       and av[8:9]==[f"shapley_scaled|1|{met['shapley']['f_a']}"])
    checks['proposal_negative']=(by.get('wgproposal',[])[:1]==['z|999999']
       and wgq[1]=='z|0|0|0|0|0|0|abstain'
       and av[9:10]==['proposal_weight|1|999999'])
    checks['proposal_does_not_change_goal']=wgq[2]==wgq[0]
    checks['retract_f_a']=by.get('wgretract',[])[0:1]==['f_a|1|315|2'] and wgq[3]==f"e|1|315|315|315|{met_ret_a['shapley_sum']}|{met_ret_a['mobius_sum']}|proved"
    checks['retract_r3']=(by.get('wgretract',[])[1:2]==['r3|0|0|3']
       and wgq[4]=='e|0|0|0|0|0|0|abstain')
    checks['revalidate_epoch']=(by.get('wgrevalidate',[])[:1]==['0|0|4']
       and by.get('wgstatus',[])[-1].startswith('e|4|2|2|'))
    rp=subprocess.run([sys.executable,str(ROOT/'tools/run_core3_bench.py')],cwd=str(ROOT),
      capture_output=True,text=True,timeout=180)
    (OUT/'regress_v0800_verify.txt').write_text((rp.stdout or '')+(rp.stderr or ''))
    checks['core_regression']=rp.returncode==0 and 'G-DLM-CLEAN-CORE-0800 PASS' in (rp.stdout or '')+(rp.stderr or '')
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0803','runtime':'maru_v0.0029','timing':el,'oracle':met,
      'checks':checks,'observed':obs,'pass':ok}
    (OUT/'weighted_atom_0803_audit.json').write_text(json.dumps(audit,indent=2))
    print('VWA checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('FAILS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-WEIGHTED-ATOM-0803','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
