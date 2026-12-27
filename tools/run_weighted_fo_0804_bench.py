#!/usr/bin/env python3
"""G-DLM-WEIGHTED-FO-0804: grounded FO weighted proof hypergraph."""
import json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MARU=Path('/research/maru_v0.0034')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def parse_atom(s): return tuple(s.strip().split())
def parse_body(s):
    s=s.strip()
    if ';' not in s: return [tuple([w]) for w in s.split()]
    return [parse_atom(x.strip()) for x in s.split(';') if x.strip()]
def load_theory(path):
    facts={}; tpls=[]
    for ln in Path(path).read_text().splitlines():
        if not ln.strip(): continue
        f=[x.strip() for x in ln.split('\t')]
        if f[0]=='F': facts[f[1]]=(parse_atom(f[2]),int(f[3]))
        elif f[0]=='R': tpls.append((f[1],parse_atom(f[2]),parse_body(' '.join(f[4:])),int(f[3])))
    return facts,tpls
def ground(facts,tpls):
    consts=sorted(set(x for atom,w in facts.values() for x in atom[1:] if not x.startswith('?')))
    rules={}
    def subst(atom,vars,vals):
        mp=dict(zip(vars,vals)); return tuple(mp.get(x,x) for x in atom)
    for rid,head,body,w in tpls:
        vars_=sorted(set(x for a in [head]+body for x in a if isinstance(x,str) and x.startswith('?')))
        def assigns(i,cur):
            if i==len(vars_):
                yield list(cur); return
            for c in consts:
                yield from assigns(i+1,cur+[c])
        for vals in assigns(0,[]):
            gid=rid if not vars_ else rid+'#'+'_'.join(vals)
            gh=subst(head,vars_,vals); gb=[subst(b,vars_,vals) for b in body]
            rules[gid]=(gh,w,gb)
    return rules
def enum_proofs(goal,facts,rules,depth=12):
    out=[]
    for fid,(atom,w) in facts.items():
        if atom==goal: out.append({'id':fid,'w':w,'supp':{fid}})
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
                w=rw; supp={rid}
                for k in kids: w*=k['w']; supp|=k['supp']
                out.append({'id':rid,'w':w,'supp':supp})
    return out
def metrics(goal,facts,rules):
    ps=enum_proofs(goal,facts,rules)
    if not ps:
        return {'count':0,'integral':0,'min':0,'max':0,'shapley_sum':0,'mobius_sum':0,
                'universe':[],'support_weights':{},'mobius':{}}
    universe=sorted(set().union(*[p['supp'] for p in ps]))
    n=len(universe); idx={x:i for i,x in enumerate(universe)}; size=1<<n
    pm=[(sum(1<<idx[s] for s in p['supp']),p['w']) for p in ps]
    f=[sum(w for m,w in pm if (m&mask)==m) for mask in range(size)]
    sh={}
    for i,u in enumerate(universe):
        bit=1<<i; ssum=0
        for mask in range(size):
            if mask&bit: continue
            k=bin(mask).count('1')
            ssum+=math.factorial(k)*math.factorial(n-k-1)*(f[mask|bit]-f[mask])
        sh[u]=ssum
    mob={}
    for mask in range(size):
        val=0
        for sub in range(size):
            if (sub&mask)==sub:
                d=bin(mask).count('1')-bin(sub).count('1')
                val+=(-1 if d%2 else 1)*f[sub]
        mob[mask]=val
    supw={u:sum(p['w'] for p in ps if u in p['supp']) for u in universe}
    return {'count':len(ps),'integral':sum(p['w'] for p in ps),
      'min':min(p['w'] for p in ps),'max':max(p['w'] for p in ps),
      'shapley_sum':sum(sh.values()),'mobius_sum':sum(mob.values()),
      'universe':universe,'support_weights':supw,'mobius':{m:v for m,v in mob.items() if v}}
def run_session(lines,timeout=60):
    files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/'src/agent/run.l')]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    t=time.time(); p=subprocess.run([str(MARU/'runtime/maru-socket')]+files,
      input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-t,2)
def cmds(out): return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def vals(s):
    p=s.split('|'); arr=p[2].split(';') if len(p)>2 and p[2]!='none' else []
    out=[]
    for x in arr:
        try: out.append(int(x))
        except: out.append(x)
    return out
def main():
    checks={}; obs={}
    facts,tpls=load_theory(ROOT/'data/proof_integral_closure_theory.tsv')
    rules=ground(facts,tpls)
    met=metrics(('ancestor','a','d'),facts,rules)
    met_ret1=metrics(('ancestor','a','d'),{k:v for k,v in facts.items() if k!='f_ab'},rules)
    facts2, tpls2=load_theory(ROOT/'data/proof_integral_theory.tsv')
    rules2=ground(facts2,tpls2)
    met_old=metrics(('e',),facts2,rules2)
    lines=[':wgload data/proof_integral_closure_theory.tsv ancestor a d',':wgquery ancestor a d',':wgstatus',
      ':aquery (Goal ?g)',':avalues integral_weight (Goal ?g)',
      ':avalues support_weight (Fact f_ab ?a)',':avalues support_weight (Fact f_ac ?a)',
      ':aquery (Proof ?g ?i)',':avalues weight (Proof ?g ?i)',
      ':aquery (Mobius ?g ?m)',':avalues mobius_weight (Mobius ?g ?m)',
      ':aquery (Support ?g ?s)',':avalues support_weight (Support ?g ?s)',
      ':wgproposal z 999999',':wgquery z',
      ':wgretract f_ab',':wgquery ancestor a d',':wgretract f_ac',':wgquery ancestor a d',
      ':wgload data/proof_integral_theory.tsv e',':wgquery e']
    rc,out,el=run_session(lines); c=cmds(out); obs['session']=c
    by={}
    for t,p in c: by.setdefault(t,[]).append(p)
    wgq=by.get('wgquery',[]); av=by.get('avalues',[])
    checks['rc0']=rc==0 and 'FATAL' not in out and 'ERROR' not in out
    checks['closure_oracle']=(len(rules)==80 and met['count']==2 and met['integral']==4433
       and met['min']==1430 and met['max']==3003 and met['shapley_sum']==178738560
       and sorted(met['mobius'].values())==[1430,3003])
    checks['old_fixture_oracle']=(met_old['count']==2 and met_old['integral']==399 and met_old['shapley_sum']==287280)
    checks['wgload']=by.get('wgload',[])[:1]==['ancestor a d|2|4433|1']
    checks['wgquery']=wgq[0]=='ancestor a d|2|4433|1430|3003|178738560|4433|proved'
    checks['status']=by.get('wgstatus',[])[:1]==['ancestor a d|1|4|80|97']
    checks['goal_atoms']=(by.get('aquery',[])[0].startswith('1|') and av[0:1]==['integral_weight|1|4433'])
    checks['proof_atoms']=(by.get('aquery',[])[1].startswith('2|')
       and sorted(vals(av[3]))==[1430,3003])
    checks['mobius_atoms']=(by.get('aquery',[])[2].startswith('2|')
       and sorted(vals(av[4]))==sorted(met['mobius'].values()))
    checks['support_atoms']=(by.get('aquery',[])[3].startswith('8|')
       and sorted(vals(av[5]))==sorted(met['support_weights'].values())
       and av[1:2]==['support_weight|1|1430'] and av[2:3]==['support_weight|1|3003'])
    checks['proposal_negative']=(by.get('wgproposal',[])[:1]==['z|999999'] and wgq[1]=='z|0|0|0|0|0|0|abstain')
    checks['retract_f_ab']=(by.get('wgretract',[])[0:1]==['f_ab|1|3003|2']
       and wgq[2]==f"ancestor a d|1|3003|3003|3003|{met_ret1['shapley_sum']}|{met_ret1['mobius_sum']}|proved")
    checks['retract_f_ac']=(by.get('wgretract',[])[1:2]==['f_ac|0|0|3']
       and wgq[3]=='ancestor a d|0|0|0|0|0|0|abstain')
    checks['old_fixture_reload']=(by.get('wgload',[])[1:2]==['e|2|399|1']
       and wgq[4]=='e|2|399|84|315|287280|399|proved')
    rp=subprocess.run([sys.executable,str(ROOT/'tools/run_core3_bench.py')],cwd=str(ROOT),
      capture_output=True,text=True,timeout=180)
    (OUT/'regress_v0800_verify.txt').write_text((rp.stdout or '')+(rp.stderr or ''))
    checks['core_regression']=rp.returncode==0 and 'G-DLM-CLEAN-CORE-0800 PASS' in (rp.stdout or '')+(rp.stderr or '')
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0804','runtime':'maru_v0.0029','timing':el,
      'closure_oracle':met,'old_fixture_oracle':met_old,'checks':checks,'observed':obs,'pass':ok}
    (OUT/'weighted_fo_0804_audit.json').write_text(json.dumps(audit,indent=2))
    print('VWFO checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('FAILS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-WEIGHTED-FO-0804','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
