#!/usr/bin/env python3
"""G-DLM-VEIR-REWRITE-DERIVE: all-path rewrite derivations + proof credits."""
import importlib.util, json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; FIX=ROOT/'data/veir_ir'; STORE=OUT/'verified_axioms_v2.tsv'; MARU28=Path('/research/maru_v0.0028')
spec=importlib.util.spec_from_file_location('vo',ROOT/'tools/run_veir_blockargs_bench.py')
VO=importlib.util.module_from_spec(spec); spec.loader.exec_module(VO)

def run_repl(lines):
    env=dict(os.environ); env['MARU_ROOT']=str(MARU28)
    cmd=[require_runtime()]+channel_files(root=ROOT,maru_root=MARU28)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=180,cwd=str(ROOT),env=env)
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def parse_payload(out,tag):
    res=[]
    for m in re.findall(r'@@CMD \('+re.escape(tag)+r' (.*)\)@@',out):
        parts=m.split('|')
        if parts and parts[0]!=tag: parts=[tag]+parts
        res.append(parts)
    return res
def parse_queries(out):
    res=[]
    for m in re.findall(r'@@CMD \(pintquery (.*)\)@@',out):
        f=m.split('|'); goal=f[1]; p=f[2:]
        res.append({'goal':goal,'proofs':int(p[0]),'integral':int(p[1]),'single':int(p[2]),
          'single_rev':int(p[3]),'integral_rev':int(p[4]),'verified':int(p[5]),
          'weights':sorted(int(x) for x in p[6].split('=',1)[1].split(',') if x)})
    return res
def parse_credits(out):
    res=[]
    for m in re.findall(r'@@CMD \(pintcredit (.*)\)@@',out):
        f=m.split('|'); d={'goal':f[1],'n':int(f[2]),'whole':int(f[3])}
        for part in f[4:]:
            k,_,v=part.partition('=')
            if k=='ids': d[k]=v.split(',') if v else []
            elif k=='shapley_sum': d[k]=int(v)
            else: d[k]=[int(x) for x in v.split(',') if x]
        res.append(d)
    return res

# ---------- independent term-level oracle ----------
def tkey(t): return t if isinstance(t,str) else f"({t[0]} {tkey(t[1])} {tkey(t[2])})"
def t_rewrites(t):
    if isinstance(t,str): return []
    op,l,r=t; out=[]
    if op=='arith.addi' and tkey(l)>tkey(r): out.append(('comm',(op,r,l)))
    if op=='arith.addi' and isinstance(l,tuple) and l[0]=='arith.addi':
        a,b=l[1],l[2]; out.append(('assoc',(op,a,(op,b,r))))
    for side,ch in [('L',l),('R',r)]:
        for k,nt in t_rewrites(ch):
            out.append((k,(op,nt,r) if side=='L' else (op,l,nt)))
    return out
def t_flatten(t,out):
    if not isinstance(t,tuple): out.append(t)
    else: t_flatten(t[1],out); t_flatten(t[2],out); return out
def t_canon(t):
    arr=[]; t_flatten(t,arr); arr=sorted(arr)
    def build(xs): return xs[0] if len(xs)==1 else ('arith.addi',xs[0],build(xs[1:]))
    return build(arr)
def t_paths(src,tgt,maxd=7):
    res=[]
    def dfs(t,path,seen):
        if tkey(t)==tgt: res.append((path,t)); return
        if len(path)>=maxd: return
        for k,nt in t_rewrites(t):
            if nt in seen: continue
            dfs(nt,path+[k],seen|{nt})
    dfs(src,[],{src}); return res
def extract_term_from_ir(path,fname):
    # independent extraction from parsed IR
    funcs=VO.parse_ir(path); f=next(x for x in funcs if x['name']==fname)
    defs={}
    ret=None
    for b in f['blocks']:
        for o in b['ops']:
            if o['op']=='arith.addi': defs[o['res']]=o['args']
            if o['op']=='func.return' and ret is None and o['args']: ret=o['args'][0]
    def resolve(v):
        if v not in defs: return v
        a,b=defs[v]; return ('arith.addi',resolve(a),resolve(b))
    return resolve(ret)
def proof_count(goal,facts,rules,path=()):
    if goal in path:return 0
    n=1 if goal in facts else 0
    for head,body in rules:
        if head!=goal: continue
        prod=1
        for b in body: prod*=proof_count(b,facts,rules,path+(goal,))
        n+=prod
    return n
def credit_from_values(ids,V):
    n=len(ids); lim=1<<n; allm=lim-1; fac=math.factorial; vals=[]
    for mask in range(lim):
        S={ids[i] for i in range(n) if (mask>>i)&1}; vals.append(V(S))
    whole=vals[allm]; ret=[whole-vals[allm-(1<<i)] for i in range(n)]
    shap=[]
    for i in range(n):
        bit=1<<i; s=0
        for mask in range(lim):
            if mask&bit: continue
            pc=mask.bit_count(); s+=fac(pc)*fac(n-pc-1)*(vals[mask|bit]-vals[mask])
        shap.append(s)
    mob=[]
    for mask in range(lim):
        m=0
        for sub in range(lim):
            if (sub&mask)!=sub: continue
            d=mask.bit_count()-sub.bit_count()
            m+=vals[sub] if d%2==0 else -vals[sub]
        mob.append(m)
    return {'n':n,'whole':whole,'retract':ret,'shapley':shap,'shapley_sum':sum(shap),'mobius':mob,'ids':ids}
def derive_oracle(paths):
    # paths labels order corresponding to DLM path_1,path_2
    axioms=['fact_add_comm','fact_add_assoc','rule_lem_comm','rule_lem_assoc']
    facts_map={'fact_add_comm':'ax_add_comm','fact_add_assoc':'ax_add_assoc'}
    rules_map={'rule_lem_comm':('lemma_add_comm',['ax_add_comm']),
               'rule_lem_assoc':('lemma_add_assoc',['ax_add_assoc'])}
    for i,p in enumerate(paths,1):
        rid=f'path_{i}'; axioms.append(rid)
        body=["lemma_add_comm" if k=='comm' else "lemma_add_assoc" for k in p]
        rules_map[rid]=('rewrite_target',body)
    def V(S):
        facts={facts_map[k] for k in S if k in facts_map}
        rules=[rules_map[k] for k in S if k in rules_map]
        return proof_count('rewrite_target',facts,rules)
    return axioms,V
def main():
    checks={}
    # Maru core artifacts
    checks['maru28_selfhost']=(MARU28/'out/final_verify_0028.txt').exists() and 'G-MARU-VEIR-IR-CORE PASS' in (MARU28/'out/final_verify_0028.txt').read_text()
    src_ok=VO.validate(VO.parse_ir(FIX/'rewrite_proof.mlir'))[0]
    checks['fixture_valid']=src_ok
    # main session
    learned=OUT/'learned_lemmas.tsv'
    lines=[f':waxload {STORE}',':rwlearn',':rwcheck',
      f':veirload {FIX/"rewrite_proof.mlir"}',':veirverify',':veirrun rwproof 1 2 3 4',
      ':rwderive rwproof',':rwbuildderiv',':pintquery rewrite_target',':pintcredit rewrite_target',
      f':rwsave {learned}',
      ':waxdrop ax_add_assoc',':rwcheck',':rwderive rwproof',':rwbuildderiv',':pintquery rewrite_target']
    rc,out,el=run_repl(lines)
    checks['main_rc0']=rc==0
    learns=parse_payload(out,'rwlearn'); rwchecks=parse_payload(out,'rwcheck')
    derives=parse_payload(out,'rwderive'); builds=parse_payload(out,'rwbuildderiv')
    qs=parse_queries(out); crs=parse_credits(out)
    verifies=parse_payload(out,'irverify'); runs=parse_payload(out,'irrun')
    checks['rwlearn_ok']=learns==[['rwlearn','3','ids=lem_add_comm,lem_add_assoc,lem_mul_comm']]
    checks['verify_run_10']=any(v[1]=='ok' for v in verifies) and runs==[['irrun','rwproof','ok','10']]
    # oracle term paths
    src_term=extract_term_from_ir(FIX/'rewrite_proof.mlir','rwproof')
    tgt=tkey(t_canon(src_term))
    opaths=t_paths(src_term,tgt,7)
    opath_labels=[tuple(p) for p,_ in opaths]
    # parse derive outputs: fields ['rwderive','rwproof','2','target=...','paths=...']
    d0=derives[0] if len(derives)>0 else []
    d1=derives[1] if len(derives)>1 else []
    def parse_derive(d):
        if len(d)<5 or d[0]!='rwderive': return None
        return {'func':d[1],'n':int(d[2]),'target':d[3][len('target='):],'paths':[tuple(x.split(',')) for x in d[4][len('paths='):].split(';') if x]}
    pd0=parse_derive(d0); pd1=parse_derive(d1)
    checks['derive_before']=pd0 is not None and pd0['n']==len(opath_labels) and pd0['target']==tgt and sorted(pd0['paths'])==sorted(opath_labels)
    checks['derive_after_drop_zero']=pd1 is not None and pd1['n']==0
    checks['build_exact']=builds==[['rwbuildderiv','2','4','6'],['rwbuildderiv','0','0','0']]
    checks['query_exact']=qs==[
      {'goal':'rewrite_target','proofs':2,'integral':2,'single':1,'single_rev':1,'integral_rev':2,'verified':2,'weights':[1,1]},
      {'goal':'rewrite_target','proofs':0,'integral':0,'single':0,'single_rev':0,'integral_rev':0,'verified':0,'weights':[]}]
    # oracle credit over observed path order (DLM path_1/2 labels)
    if pd0: ids,V=derive_oracle(pd0['paths']); oc=credit_from_values(ids,V)
    else: oc=None
    def cred_ok(obs,orc):
        return obs is not None and orc is not None and obs['n']==orc['n'] and obs['whole']==orc['whole'] and obs['ids']==orc['ids'] and obs['retract']==orc['retract'] and obs['shapley']==orc['shapley'] and obs['shapley_sum']==orc['shapley_sum'] and obs['mobius']==orc['mobius']
    checks['credit_exact']=len(crs)==1 and cred_ok(crs[0],oc)
    checks['rwcheck_before_after']=rwchecks==[['rwcheck','ok','3'],['rwcheck','error','lem_add_assoc:unverified_source']]
    # semantic oracle: source term and canonical target agree for sample vectors
    def eval_term(t,env):
        if isinstance(t,str): return env.get(t,0)
        a=eval_term(t[1],env); b=eval_term(t[2],env)
        return a+b if t[0]=='arith.addi' else a-b
    sem=True
    for vals in [(1,2,3,4),(-2,5,7,11),(0,0,0,0)]:
        env={'%a':vals[0],'%b':vals[1],'%c':vals[2],'%d':vals[3]}
        if eval_term(src_term,env)!=eval_term(t_canon(src_term),env): sem=False
    checks['term_semantics_oracle']=sem
    checks['saved_lemmas']=learned.exists()
    # persistence session (no rwlearn)
    linesB=[f':waxload {STORE}',f':rwload {learned}',':rwcheck',
            f':veirload {FIX/"rewrite_proof.mlir"}',':rwderive rwproof',
            ':rwbuildderiv',':pintquery rewrite_target']
    rcB,outB,elB=run_repl(linesB)
    checks['persist_rc0']=rcB==0
    dB=parse_payload(outB,'rwderive'); bB=parse_payload(outB,'rwbuildderiv'); qB=parse_queries(outB)
    checks['persist_derive']=len(dB)==1 and parse_derive(dB[0]) is not None and parse_derive(dB[0])['n']==2
    checks['persist_build_query']=bB==[['rwbuildderiv','2','4','6']] and len(qB)==1 and qB[0]['proofs']==2 and qB[0]['integral']==2
    checks['persist_no_learn']=all(':rwlearn' not in x for x in linesB)
    checks['no_meow_learning']=all(':meow' not in x and ':waxaccumulate' not in x for x in lines+linesB)
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0676','maru_root':str(MARU28),'timing':{'main':el,'persist':elB},
         'oracle':{'target':tgt,'paths':opath_labels,'credit':oc},
         'observed':{'derives':derives,'builds':builds,'queries':qs,'credits':crs},
         'checks':checks,'pass':ok}
    (OUT/'veir_derive_audit.json').write_text(json.dumps(res,indent=2))
    print('VRD paths',opath_labels,'obs',pd0['paths'] if pd0 else None)
    print('VRD checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-VEIR-REWRITE-DERIVE','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
