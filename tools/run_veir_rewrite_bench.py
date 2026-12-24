#!/usr/bin/env python3
"""G-DLM-VEIR-REWRITE-LEARN: learned IR rewrite lemmas + proof-integral support."""
import importlib.util, json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; FIX=ROOT/'data/veir_ir'; STORE=OUT/'verified_axioms_v2.tsv'
MARU28=Path('/research/maru_v0.0028')
# import independent IR oracle (parse/validate/eval with block args)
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
    for m in re.findall(r'@@CMD \('+re.escape(tag)+r' ([^\n]*?)\)@@',out):
        parts=m.split('|')
        if parts and parts[0]!=tag: parts=[tag]+parts
        res.append(parts)
    return res
def parse_queries(out):
    res=[]
    for m in re.findall(r'@@CMD \(pintquery ([^\n]*?)\)@@',out):
        f=m.split('|'); goal=f[1]; p=f[2:]
        res.append({'goal':goal,'proofs':int(p[0]),'integral':int(p[1]),
            'single':int(p[2]),'single_rev':int(p[3]),'integral_rev':int(p[4]),
            'verified':int(p[5]),'weights':sorted(int(x) for x in p[6].split('=',1)[1].split(',') if x)})
    return res
def parse_credits(out):
    res=[]
    for m in re.findall(r'@@CMD \(pintcredit ([^\n]*?)\)@@',out):
        f=m.split('|')
        d={'goal':f[1],'n':int(f[2]),'whole':int(f[3])}
        for part in f[4:]:
            k,_,v=part.partition('=')
            if k=='ids': d[k]=v.split(',') if v else []
            elif k=='shapley_sum': d[k]=int(v)
            else: d[k]=[int(x) for x in v.split(',') if x]
        res.append(d)
    return res
def parse_trace(out):
    res=[]
    for m in re.findall(r'@@CMD \(rwtrace ([^\n]*?)\)@@',out):
        if m.startswith('rwtrace|'): m=m[len('rwtrace|'):]
        parts=m.split('|',1)
        n=int(parts[0]); recs=[]
        if n>0 and len(parts)>1 and parts[1]:
            for r in parts[1].split('~'): recs.append(r.split('|'))
        res.append({'n':n,'records':recs})
    return res
def credit_from_values(ids,V):
    n=len(ids); lim=1<<n; allm=lim-1; fac=math.factorial; vals=[]
    for mask in range(lim):
        S={ids[i] for i in range(n) if (mask>>i)&1}; vals.append(V(S))
    whole=vals[allm]
    ret=[whole-vals[allm-(1<<i)] for i in range(n)]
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
    return {'n':n,'whole':whole,'retract':ret,'shapley':shap,
            'shapley_sum':sum(shap),'mobius':mob,'ids':ids}
def proof_count(goal,facts,rules,path=()):
    if goal in path: return 0
    n=0
    if goal in facts: n+=1
    for head,body in rules:
        if head!=goal: continue
        prod=1
        for b in body:
            c=proof_count(b,facts,rules,path+(goal,))
            prod*=c
        n+=prod
    return n

def support_oracle(sources):
    # sources order matches learned lemma order
    axioms=[]; fmap={}; rmap={}
    for s in sources:
        fid=f'fact_{s}'; rid=f'support_lem_{s[3:]}'
        fmap[fid]=f'verified_{s}'
        rmap[rid]=('rw_support',[f'verified_{s}'])
        axioms += [fid,rid]
    def V(S):
        facts={fmap[k] for k in S if k in fmap}
        rules=[rmap[k] for k in S if k in rmap]
        return proof_count('rw_support',facts,rules)
    return axioms,V

def compose_oracle():
    axioms=['fact_add_comm','fact_add_assoc','rule_lem_comm','rule_lem_assoc','rule_compose']
    fmap={'fact_add_comm':'ax_add_comm','fact_add_assoc':'ax_add_assoc'}
    rmap={'rule_lem_comm':('lemma_add_comm',['ax_add_comm']),
          'rule_lem_assoc':('lemma_add_assoc',['ax_add_assoc']),
          'rule_compose':('compose_add',['lemma_add_comm','lemma_add_assoc'])}
    def V(S):
        facts={fmap[k] for k in S if k in fmap}
        rules=[rmap[k] for k in S if k in rmap]
        return proof_count('compose_add',facts,rules)
    return axioms,V

def credit_ok(obs,orc):
    return (obs is not None and obs['n']==orc['n'] and obs['whole']==orc['whole']
            and obs['ids']==orc['ids'] and obs['retract']==orc['retract']
            and obs['shapley']==orc['shapley'] and obs['shapley_sum']==orc['shapley_sum']
            and obs['mobius']==orc['mobius'])

def main():
    checks={}
    # Maru v0028 evidence / integration
    checks['maru28_source_exists']=(MARU28/'src/maru/source/veir-ir.l').exists()
    f28=MARU28/'out/final_verify_0028.txt'
    checks['maru28_selfhost_artifact']=f28.exists() and 'G-MARU-VEIR-IR-CORE PASS' in f28.read_text()
    checks['maru28_selfhost_log']=(MARU28/'out/selfhost28.log').exists() and 'PASS: self-host fixed point at generation 2' in (MARU28/'out/selfhost28.log').read_text()
    adapter=(ROOT/'src/dlm/veir_core.l').read_text()
    checks['adapter_thin']=('veir-parse-file' in adapter and 'veir-verify' in adapter
        and not re.search(r'\(define-function\s+vc-(parse-file|tokenize|verify-function|run-fn|fold-block)',adapter))
    rewrite_src=(ROOT/'src/dlm/veir_rewrite.l').read_text()
    checks['rewrite_no_core_dup']=not re.search(r'\(define-function\s+vc-(parse-file|tokenize|verify-function|run-fn)\b',rewrite_src)
    checks['rewrite_in_channel']=any(l.strip()=='src/dlm/veir_rewrite.l' for l in (ROOT/'channel.lst').read_text().splitlines())
    # Main DLM session
    learned=OUT/'learned_lemmas.tsv'
    lines=[f':waxload {STORE}',':rwlearn',':rwcheck',
      f':veirload {FIX/"rewrite_add.mlir"}',':veirverify',':veirrun rwadd 2 3 4',
      ':rwapply lem_add_assoc',':veirverify',':veirrun rwadd 2 3 4',
      ':rwapply lem_add_comm',':veirverify',':veirrun rwadd 2 3 4',':rwtrace',
      f':veirprint {OUT/"rewrite_add.rw.mlir"}',':veirreset',
      f':veirload {FIX/"rewrite_mul.mlir"}',':veirverify',':veirrun rwmul 2 3 4',
      ':rwapply lem_mul_comm',':veirverify',':veirrun rwmul 2 3 4',':rwtrace',
      f':veirprint {OUT/"rewrite_mul.rw.mlir"}',':veirreset',
      f':veirload {FIX/"fold_verified.mlir"}',':veirverify',':veirfoldc',':veirverify',
      ':veircertcheck',':veirrun foldv 5',f':veirprint {OUT/"fold_verified.cert.mlir"}',':veirreset',
      ':rwbuildsupport',':pintquery rw_support',':pintcredit rw_support',
      ':rwbuildcompose',':pintquery compose_add',':pintcredit compose_add',
      f':rwsave {learned}',
      ':waxdrop ax_add_assoc',':rwcheck',':rwapply lem_add_assoc',
      f':veirload {FIX/"rewrite_mul.mlir"}',':rwapply lem_mul_comm',':veirverify',':veirrun rwmul 2 3 4',
      ':rwbuildsupport',':pintquery rw_support',':rwbuildcompose',':pintquery compose_add']
    rc,out,el=run_repl(lines)
    checks['main_rc0']=rc==0
    for tag in ['rwlearn','rwcheck','rwapply','irverify','irrun','irfoldc','ircertcheck','rwbuildsupport','rwbuildcompose','rwsave']:
        pass
    learn=parse_payload(out,'rwlearn'); rwchecks=parse_payload(out,'rwcheck')
    applies=parse_payload(out,'rwapply'); verifies=parse_payload(out,'irverify')
    runs=parse_payload(out,'irrun'); traces=parse_trace(out)
    folds=parse_payload(out,'irfoldc'); cchecks=parse_payload(out,'ircertcheck')
    bsup=parse_payload(out,'rwbuildsupport'); bcomp=parse_payload(out,'rwbuildcompose')
    qs=parse_queries(out); crs=parse_credits(out)
    checks_d={}
    checks_d['rwlearn_exact']=learn==[['rwlearn','3','ids=lem_add_comm,lem_add_assoc,lem_mul_comm']]
    # rwcheck sequence: initial ok3; after drop error
    checks_d['rwcheck_exact']=(rwchecks==[['rwcheck','ok','3'],['rwcheck','error','lem_add_assoc:unverified_source']])
    checks_d['rwapply_exact']=(applies==[['rwapply','lem_add_assoc','1'],['rwapply','lem_add_comm','3'],
        ['rwapply','lem_mul_comm','2'],['rwapply','error','unverified_lemma:lem_add_assoc'],
        ['rwapply','lem_mul_comm','2']])
    checks_d['runs_exact']=(runs==[['irrun','rwadd','ok','9'],['irrun','rwadd','ok','9'],['irrun','rwadd','ok','9'],
        ['irrun','rwmul','ok','24'],['irrun','rwmul','ok','24'],
        ['irrun','foldv','ok','140'],['irrun','rwmul','ok','24']])
    checks_d['verifies_all_ok']=len(verifies)>=8 and all(v[0]=='irverify' and v[1]=='ok' for v in verifies)
    checks_d['trace_counts']=(len(traces)==2 and traces[0]['n']==4 and traces[1]['n']==2)
    checks_d['fold_regression']=(folds==[['irfoldc','3','1']] and cchecks==[['ircertcheck','ok','3']])
    checks_d['build_support']=(bsup==[['rwbuildsupport','3','3','6'],['rwbuildsupport','2','2','4']])
    checks_d['build_compose']=(bcomp==[['rwbuildcompose','2','3','5'],['rwbuildcompose','0','0','0']])
    # queries: rw_support3, compose1, rw_support2, compose0
    q_expect=[
      {'goal':'rw_support','proofs':3,'integral':3,'single':1,'single_rev':1,'integral_rev':3,'verified':3,'weights':[1,1,1]},
      {'goal':'compose_add','proofs':1,'integral':1,'single':1,'single_rev':1,'integral_rev':1,'verified':1,'weights':[1]},
      {'goal':'rw_support','proofs':2,'integral':2,'single':1,'single_rev':1,'integral_rev':2,'verified':2,'weights':[1,1]},
      {'goal':'compose_add','proofs':0,'integral':0,'single':0,'single_rev':0,'integral_rev':0,'verified':0,'weights':[]}]
    checks_d['queries_exact']=qs==q_expect
    # credits exact oracle full support and compose
    ids_s,V_s=support_oracle(['ax_add_comm','ax_add_assoc','ax_mul_comm'])
    o_s=credit_from_values(ids_s,V_s)
    ids_c,V_c=compose_oracle(); o_c=credit_from_values(ids_c,V_c)
    checks_d['credit_support_exact']=len(crs)==2 and credit_ok(crs[0],o_s)
    checks_d['credit_compose_exact']=len(crs)==2 and credit_ok(crs[1],o_c)
    # independent oracle on rewritten IR printed
    sem_ok=True
    for rel,fn,cases in [('rewrite_add.rw.mlir','rwadd',[[2,3,4],[-1,5,7]]),('rewrite_mul.rw.mlir','rwmul',[[2,3,4]])]:
        p=OUT/rel
        if not p.exists(): sem_ok=False; continue
        pf=VO.parse_ir(p); ok,_=VO.validate(pf)
        if not ok: sem_ok=False
        orig=VO.parse_ir(FIX/('rewrite_add.mlir' if 'add' in rel else 'rewrite_mul.mlir'))
        for a in cases:
            if VO.eval_ir(pf,fn,a)!=VO.eval_ir(orig,fn,a): sem_ok=False
    checks_d['rewritten_ir_oracle']=sem_ok
    # certified folded file oracle
    fp=OUT/'fold_verified.cert.mlir'; fok=fp.exists()
    if fok:
        pf=VO.parse_ir(fp); ok,_=VO.validate(pf)
        orig=VO.parse_ir(FIX/'fold_verified.mlir')
        fok=ok and VO.eval_ir(pf,'foldv',[5])==VO.eval_ir(orig,'foldv',[5])==('ok',140)
    checks_d['cert_folded_file_oracle']=fok
    checks_d['saved_lemmas']=learned.exists() and len(learned.read_text().splitlines())==4
    # Persistence session (no rwlearn)
    linesB=[f':waxload {STORE}',f':rwload {learned}',':rwcheck',
            f':veirload {FIX/"rewrite_add.mlir"}',':veirverify',':veirrun rwadd 2 3 4',
            ':rwapply lem_add_assoc',':veirverify',':veirrun rwadd 2 3 4']
    rcB,outB,elB=run_repl(linesB)
    checks_d['persist_rc0']=rcB==0
    checks_d['persist_load']=parse_payload(outB,'rwload')==[['rwload',str(learned),'3']]
    checks_d['persist_check']=parse_payload(outB,'rwcheck')==[['rwcheck','ok','3']]
    checks_d['persist_apply_run']=(parse_payload(outB,'rwapply')==[['rwapply','lem_add_assoc','1']]
        and parse_payload(outB,'irrun')==[['irrun','rwadd','ok','9'],['irrun','rwadd','ok','9']])
    checks_d['persist_no_learn']=all(':rwlearn' not in x for x in linesB)
    # Tampered lemma file
    tampered=OUT/'tampered_lemmas.tsv'
    if learned.exists():
        ls=learned.read_text().splitlines()
        out_l=[ls[0]]
        for line in ls[1:]:
            f=line.split('\t')
            if len(f)>=4 and f[0]=='lem_add_assoc':
                f[3]='forall a b : Nat, a + b = a'  # tampered claim
                line='\t'.join(f)
            out_l.append(line)
        tampered.write_text('\n'.join(out_l)+'\n')
    linesC=[f':waxload {STORE}',f':rwload {tampered}',':rwcheck',
            f':veirload {FIX/"rewrite_add.mlir"}',':rwapply lem_add_assoc']
    rcC,outC,elC=run_repl(linesC)
    checks_d['tamper_rc0']=rcC==0
    checks_d['tamper_check_reject']=parse_payload(outC,'rwcheck')==[['rwcheck','error','lem_add_assoc:unverified_source']]
    checks_d['tamper_apply_reject']=parse_payload(outC,'rwapply')==[['rwapply','error','unverified_lemma:lem_add_assoc']]
    checks_d['no_meow_learning']=all(':meow' not in x and ':waxaccumulate' not in x for x in lines+linesB+linesC)
    checks.update(checks_d)
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0675','maru_root':str(MARU28),'timing':{'main':el,'persist':elB,'tamper':elC},
         'oracle':{'support_credit':o_s,'compose_credit':o_c},
         'observed':{'queries':qs,'credits':crs,'folds':folds,'traces':traces,'build_support':bsup,'build_compose':bcomp},
         'checks':checks,'pass':ok}
    (OUT/'veir_rewrite_audit.json').write_text(json.dumps(res,indent=2))
    print('VRW checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-VEIR-REWRITE-LEARN','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
