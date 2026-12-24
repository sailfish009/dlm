#!/usr/bin/env python3
"""G-DLM-VERIFIED-WEB-CREDIT: local Shapley/Mobius over accumulated verified web axioms."""
import hashlib, json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
CACHE=ROOT/'data/web_axioms_cache'
STORE=OUT/'verified_axioms.tsv'
LEAN=os.environ.get('LEAN_BIN','/tmp/lean4/bin/lean')

def sha(b): return hashlib.sha256(b).hexdigest()
def run_cmd(args,timeout=60):
    p=subprocess.run(args,capture_output=True,text=True,timeout=timeout)
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=300,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)

def parse_store(path):
    rows=[]
    for line in path.read_text().splitlines()[1:]:
        if not line.strip(): continue
        f=line.split('\t')
        rows.append(f)
    return rows
def parse_credit_payload(payload):
    # payload = goal|n_ax|n_facts|n_rules|pintcredit|goal|n|whole|...
    idx=payload.find('pintcredit|')
    if idx<0: return None
    pre=payload[:idx].split('|')
    body=payload[idx:]
    f=body.split('|')
    # f = ['pintcredit', goal, n, whole, ids=..., ...] ; goal has spaces but no '|'
    if len(f)<8: return None
    d={'goal':f[1],'n':int(f[2]),'whole':int(f[3])}
    for part in f[4:]:
        k,_,v=part.partition('=')
        if k=='ids': d[k]=v.split(',') if v else []
        elif k=='shapley_sum': d[k]=int(v)
        else: d[k]=[int(x) for x in v.split(',') if x]
    d['prefix']=pre
    return d
def parse_wax_credit(out):
    res=[]
    for m in re.findall(r'@@CMD \(waxcredit ([^\n]*?)\)@@',out):
        res.append(parse_credit_payload(m))
    return res
def parse_queries(out):
    res=[]
    for m in re.findall(r'@@CMD \(pintquery ([^\n]*?)\)@@',out):
        f=m.split('|'); goal=f[1]; p=f[2:]
        res.append({'goal':goal,'proofs':int(p[0]),'integral':int(p[1]),
            'single':int(p[2]),'single_rev':int(p[3]),'integral_rev':int(p[4]),
            'verified':int(p[5]),'weights':sorted(int(x) for x in p[6].split('=',1)[1].split(',') if x)})
    return res
def parse_wax(out,tag):
    return re.findall(r'@@CMD \('+re.escape(tag)+r' ([^\n]*?)\)@@',out)

def credit_from_values(ids, V):
    n=len(ids); lim=1<<n; allm=lim-1
    vals=[]
    for mask in range(lim):
        S={ids[i] for i in range(n) if (mask>>i)&1}
        vals.append(V(S))
    whole=vals[allm]
    retract=[whole-vals[allm-(1<<i)] for i in range(n)]
    shap=[]; fac=math.factorial
    for i in range(n):
        bit=1<<i; s=0
        for mask in range(lim):
            if mask&bit: continue
            pc=mask.bit_count()
            s+=fac(pc)*fac(n-pc-1)*(vals[mask|bit]-vals[mask])
        shap.append(s)
    mob=[]
    for mask in range(lim):
        m=0
        for sub in range(lim):
            if (sub&mask)!=sub: continue
            d=mask.bit_count()-sub.bit_count()
            m+=vals[sub] if d%2==0 else -vals[sub]
        mob.append(m)
    return {'n':n,'whole':whole,'retract':retract,'shapley':shap,
            'shapley_sum':sum(shap),'mobius':mob,'ids':ids}

def fact_id(a,b,c): return f'ax_mul_{a}_{b}'
def all_facts(rows):
    facts={}
    for r in rows:
        if r[1]=='fact':
            _,a,b,c=r[2].split(); facts[(int(a),int(b),int(c))]=r[0]
    return facts
def canonical_axioms(rows):
    props=[r[0] for r in rows if r[1]=='property']
    facts=[r[0] for r in rows if r[1]=='fact']
    out=list(props)
    for i,fid in enumerate(facts):
        out.append(fid)
        if i==0:
            out.extend(['q_direct','q_has_product'])
    return out

def main():
    checks={}
    # provenance / Lean lineage
    meta=json.loads((CACHE/'sources.json').read_text())
    hashes_ok=True
    for k,v in meta.items():
        if sha((ROOT/v['path']).read_bytes())!=v['sha256']: hashes_ok=False
    checks['source_hashes_ok']=hashes_ok
    checks['store_exists']=STORE.exists()
    rows=parse_store(STORE) if STORE.exists() else []
    checks['store_row_count']=len(rows)>0 and len({r[0] for r in rows})==len(rows)
    r1_lean=OUT/'axiom_proofs_r1.lean'; r2_lean=OUT/'axiom_proofs_r2.lean'; bad_lean=OUT/'axiom_bad.lean'
    lrc,lout=run_cmd([LEAN,'--version'],30)
    checks['lean_available']=lrc==0 and 'Lean (version' in lout
    r1_rc,_=run_cmd([LEAN,str(r1_lean)],60)
    r2_rc,_=run_cmd([LEAN,str(r2_lean)],60)
    bad_rc,_=run_cmd([LEAN,str(bad_lean)],30)
    checks['lean_r1_ok']=r1_rc==0
    checks['lean_r2_ok']=r2_rc==0
    checks['lean_bad_rejected']=bad_rc!=0
    h1=sha(r1_lean.read_bytes()); h2=sha(r2_lean.read_bytes())
    cert_ok=True
    for r in rows:
        if len(r)<14: cert_ok=False; continue
        if r[10] != (h1 if r[9]=='r1' else h2): cert_ok=False
        if r[11]!='lean' or r[13]!='verified': cert_ok=False
        if not any(r[5]==v['sha256'] for v in meta.values()): cert_ok=False
    checks['store_cert_lineage']=cert_ok and len(rows)>0
    # oracle facts/canonical axioms
    facts=all_facts(rows); prop_ids={r[0] for r in rows if r[1]=='property'}
    checks['store_has_comm_and_table']=('ax_mul_comm' in prop_ids and len(facts)>0)
    full_ax=canonical_axioms(rows)
    # local axiom sets expected
    def used_mul_pair(a,b,c,comm=True):
        used={'q_direct',fact_id(a,b,c)}
        if comm and (b,a,c) in facts: used.add('ax_mul_comm'); used.add(fact_id(b,a,c))
        return [x for x in full_ax if x in used]
    def used_has_product(cval):
        used={'q_has_product','q_direct','ax_mul_comm'}
        for (a,b,c),fid in facts.items():
            if c==cval: used.add(fid)
        return [x for x in full_ax if x in used]
    def V_mul_pair(a,b,c):
        def V(S):
            n=0
            if 'q_direct' in S and fact_id(a,b,c) in S: n+=1
            if 'ax_mul_comm' in S and (b,a,c) in facts and fact_id(b,a,c) in S: n+=1
            return n
        return V
    def V_has_product(cval):
        cells=[(a,b,c) for (a,b,c) in facts if c==cval]
        def V(S):
            if 'q_has_product' not in S: return 0
            n=0
            for a,b,c in cells:
                if 'q_direct' in S and fact_id(a,b,c) in S: n+=1
                if 'ax_mul_comm' in S and (b,a,c) in facts and fact_id(b,a,c) in S: n+=1
            return n
        return V
    ids_mp=used_mul_pair(12,9,108)
    ids_hp=used_has_product(12)
    ids_mp_after=used_mul_pair(12,9,108,comm=False)
    o_mp=credit_from_values(ids_mp,V_mul_pair(12,9,108))
    o_hp=credit_from_values(ids_hp,V_has_product(12))
    # after retract ax_mul_comm: only q_direct and fact(12,9)
    def V_mp_after(S):
        return 1 if ('q_direct' in S and fact_id(12,9,108) in S) else 0
    o_mp_after=credit_from_values(ids_mp_after,V_mp_after)
    # DLM session
    lines=[f':waxload {STORE}',':waxbuild',
           ':waxcredit mul_pair 12 9 108',
           ':waxcredit has_product 12',
           ':pintquery has_product 12',
           ':pintretract ax_mul_comm',
           ':waxcredit mul_pair 12 9 108',
           ':waxstatus']
    rc,out,el=run_repl(lines)
    checks['repl_rc0']=rc==0
    creds=parse_wax_credit(out)
    qs=parse_queries(out)
    st=parse_wax(out,'waxstatus')
    checks['credit_count']=len(creds)==3 and all(c is not None for c in creds)
    checks['no_learning_commands']=all(':meowingest' not in x and ':meowfit' not in x and ':waxaccumulate' not in x and ':waxwritelean' not in x for x in lines)
    checks['waxstatus_verified']=len(st)==1 and st[0].split('|')[:3]==['0',str(len(rows)),'0']
    def obs_match(obs,orc,nf,nr):
        return (obs is not None and obs['n']==orc['n'] and obs['whole']==orc['whole']
                and obs['ids']==orc['ids'] and obs['retract']==orc['retract']
                and obs['shapley']==orc['shapley'] and obs['shapley_sum']==orc['shapley_sum']
                and obs['mobius']==orc['mobius']
                and obs['prefix'][1]==str(orc['n']) and obs['prefix'][2]==str(nf)
                and obs['prefix'][3]==str(nr))
    checks['credit_mul_pair_exact']=obs_match(creds[0],o_mp,2,2)
    checks['credit_has_product_exact']=obs_match(creds[1],o_hp,6,18)
    checks['credit_after_retract_exact']=obs_match(creds[2],o_mp_after,1,1)
    checks['shapley_invariant_mp']=o_mp['shapley_sum']==math.factorial(o_mp['n'])*o_mp['whole']
    checks['shapley_invariant_hp']=o_hp['shapley_sum']==math.factorial(o_hp['n'])*o_hp['whole']
    checks['mobius_nonzero']=any(x!=0 for x in o_mp['mobius']) and any(x!=0 for x in o_hp['mobius'])
    exp_q={'goal':'has_product 12','proofs':12,'integral':12,'single':1,'single_rev':1,
           'integral_rev':12,'verified':12,'weights':[1]*12}
    checks['theory_restored_after_credit']=qs==[exp_q]
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0670','lean':{'version':lout.strip(),'r1_rc':r1_rc,'r2_rc':r2_rc,'bad_rc':bad_rc},
         'store':{'rows':len(rows),'facts':len(facts),'axioms_full':len(full_ax)},
         'timing':{'repl':el},'oracle':{'mul_pair':o_mp,'has_product':o_hp,'mul_pair_after_retract':o_mp_after},
         'observed':{'credits':creds,'queries':qs,'status':st,'raw':out[-6000:]},
         'checks':checks,'pass':ok}
    (OUT/'verified_credit_audit.json').write_text(json.dumps(res,indent=2))
    print('VCREDIT time',el,'store',len(rows),'facts',len(facts))
    print('VCREDIT mul_pair',creds[0] if creds else None)
    print('VCREDIT has_product whole',creds[1]['whole'] if len(creds)>1 and creds[1] else None,'shapley_sum',creds[1]['shapley_sum'] if len(creds)>1 and creds[1] else None)
    print('VCREDIT after_retract',creds[2] if len(creds)>2 else None)
    print('VCREDIT checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-VERIFIED-WEB-CREDIT','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
