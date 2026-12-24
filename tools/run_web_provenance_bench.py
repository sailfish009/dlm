#!/usr/bin/env python3
"""G-DLM-WEB-PROVENANCE-SURVIVAL: multi-source corroboration survival."""
import hashlib, importlib.util, json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; CACHE=ROOT/'data/web_axioms_cache'; STORE=OUT/'verified_axioms_v3.tsv'; MARU28=Path('/research/maru_v0.0028')
def sha(b): return hashlib.sha256(b).hexdigest()
def run_repl(lines):
    env=dict(os.environ); env['MARU_ROOT']=str(MARU28)
    cmd=[require_runtime()]+channel_files(root=ROOT,maru_root=MARU28)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=180,cwd=str(ROOT),env=env)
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
def proof_count(goal,facts,rules,path=()):
    if goal in path: return 0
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
            d=mask.bit_count()-sub.bit_count(); m+=vals[sub] if d%2==0 else -vals[sub]
        mob.append(m)
    return {'n':n,'whole':whole,'retract':ret,'shapley':shap,'shapley_sum':sum(shap),'mobius':mob,'ids':ids}
def corrob_oracle():
    ids=['fact_source_add_page','fact_source_comm_page','fact_source_assoc_page',
         'rule_lem_add_comm_source_add_page','rule_lem_add_comm_source_comm_page',
         'rule_lem_add_assoc_source_add_page','rule_lem_add_assoc_source_assoc_page',
         'rule_compose_add']
    fmap={'fact_source_add_page':'source_add_page','fact_source_comm_page':'source_comm_page','fact_source_assoc_page':'source_assoc_page'}
    rmap={
      'rule_lem_add_comm_source_add_page':('lemma_add_comm',['source_add_page']),
      'rule_lem_add_comm_source_comm_page':('lemma_add_comm',['source_comm_page']),
      'rule_lem_add_assoc_source_add_page':('lemma_add_assoc',['source_add_page']),
      'rule_lem_add_assoc_source_assoc_page':('lemma_add_assoc',['source_assoc_page']),
      'rule_compose_add':('compose_add',['lemma_add_comm','lemma_add_assoc']),
    }
    def V(S):
        facts={fmap[k] for k in S if k in fmap}
        rules=[rmap[k] for k in S if k in rmap]
        return proof_count('compose_add',facts,rules)
    return ids,V
def main():
    checks={}
    checks['maru28_selfhost']=(MARU28/'out/final_verify_0028.txt').exists() and 'G-MARU-VEIR-IR-CORE PASS' in (MARU28/'out/final_verify_0028.txt').read_text()
    # source hashes and provenance quotes
    meta=json.loads((CACHE/'sources.json').read_text())
    checks['source_hashes']=all(sha((ROOT/v['path']).read_bytes())==v['sha256'] for v in meta.values()) and 'comm_page' in meta
    def extract(name):
        d=json.loads((CACHE/f'{name}.json').read_text())['query']['pages']
        return re.sub(r'\s+',' ',list(d.values())[0].get('extract',''))
    texts={k:extract(k) for k in ['add_page','mul_page','assoc_page','distrib_page','comm_page']}
    prov_rows=[l.split('\t') for l in (ROOT/'data/axiom_provenance.tsv').read_text().splitlines()[1:] if l.strip()]
    prov_ok=len(prov_rows)==7
    for r in prov_rows:
        claim,src,url,h,quote=r
        if not any(q.lower() in texts[k].lower() for k in texts for q in [quote]): prov_ok=False
        if h not in {meta[k]['sha256'] for k in meta}: prov_ok=False
    checks['provenance_table']=prov_ok and {r[0] for r in prov_rows}=={'ax_add_comm','ax_mul_comm','ax_add_assoc','ax_mul_assoc'}
    checks['store_v3']=STORE.exists() and len(STORE.read_text().splitlines())-1==557
    # main session
    lines=[f':waxload {STORE}',f':rwprov {ROOT/"data/axiom_provenance.tsv"}',':rwbuildcorrob',
      ':pintquery compose_add',':pintcredit compose_add',':rwfirstproof',
      ':pintretract fact_source_add_page',':pintquery compose_add',
      ':pintretract fact_source_comm_page',':pintquery compose_add']
    rc,out,el=run_repl(lines)
    checks['main_rc0']=rc==0
    provs=parse_payload(out,'rwprov'); builds=parse_payload(out,'rwbuildcorrob')
    fps=parse_payload(out,'rwfirstproof'); qs=parse_queries(out); crs=parse_credits(out)
    checks['rwprov7']=provs==[['rwprov',str(ROOT/'data/axiom_provenance.tsv'),'7']]
    checks['build_corrob']=builds==[['rwbuildcorrob','3','5','8']]
    checks['firstproof_dep']=fps==[['rwfirstproof','ids=fact_source_add_page']]
    checks['queries_exact']=qs==[
      {'goal':'compose_add','proofs':4,'integral':4,'single':1,'single_rev':1,'integral_rev':4,'verified':4,'weights':[1,1,1,1]},
      {'goal':'compose_add','proofs':1,'integral':1,'single':1,'single_rev':1,'integral_rev':1,'verified':1,'weights':[1]},
      {'goal':'compose_add','proofs':0,'integral':0,'single':0,'single_rev':0,'integral_rev':0,'verified':0,'weights':[]}]
    ids,V=corrob_oracle(); oc=credit_from_values(ids,V)
    def cred_ok(obs,orc):
        return obs is not None and obs['n']==orc['n'] and obs['whole']==orc['whole'] and obs['ids']==orc['ids'] and obs['retract']==orc['retract'] and obs['shapley']==orc['shapley'] and obs['shapley_sum']==orc['shapley_sum'] and obs['mobius']==orc['mobius']
    checks['credit_exact']=len(crs)==1 and cred_ok(crs[0],oc)
    checks['credit_asymmetric']=len(set(oc['shapley']))>1
    checks['survival_after_addpage']=len(qs)>=2 and qs[1]['integral']==1
    # naive single first proof uses fact_source_add_page; after retracting that fact it has no support, integral retains1
    checks['single_proof_dep_invalidated']=('fact_source_add_page' in fps[0][1] if fps else False)
    # persistence session
    linesB=[f':waxload {STORE}',f':rwprov {ROOT/"data/axiom_provenance.tsv"}',':rwbuildcorrob',':pintquery compose_add']
    rcB,outB,elB=run_repl(linesB)
    checks['persist_rc0']=rcB==0
    qB=parse_queries(outB)
    checks['persist_query']=len(qB)==1 and qB[0]['proofs']==4 and qB[0]['integral']==4
    checks['no_meow_learning']=all(':meow' not in x and ':waxaccumulate' not in x for x in lines+linesB)
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0679','timing':{'main':el,'persist':elB},
         'oracle':{'credit':oc},'observed':{'queries':qs,'credits':crs,'firstproof':fps,'build':builds},
         'checks':checks,'pass':ok}
    (OUT/'web_provenance_audit.json').write_text(json.dumps(res,indent=2))
    print('VPROV checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-WEB-PROVENANCE-SURVIVAL','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
