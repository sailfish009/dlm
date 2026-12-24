#!/usr/bin/env python3
"""G-DLM-VEIR-LAW-DERIVE: web-verified mul assoc/distrib laws + derivations."""
import hashlib, importlib.util, json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; FIX=ROOT/'data/veir_ir'; CACHE=ROOT/'data/web_axioms_cache'; STORE=OUT/'verified_axioms_v2.tsv'; MARU28=Path('/research/maru_v0.0028'); LEAN=os.environ.get('LEAN_BIN','/tmp/lean4/bin/lean')
spec=importlib.util.spec_from_file_location('vo',ROOT/'tools/run_veir_blockargs_bench.py')
VO=importlib.util.module_from_spec(spec); spec.loader.exec_module(VO)
def sha(b): return hashlib.sha256(b).hexdigest()
def run_cmd(args,timeout=120,cwd=None):
    p=subprocess.run(args,capture_output=True,text=True,timeout=timeout,cwd=cwd)
    return p.returncode,(p.stdout or '')+(p.stderr or '')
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
# Independent term oracle with polynomial normal form
def tkey(t): return t if isinstance(t,str) else f"({t[0]} {tkey(t[1])} {tkey(t[2])})"
def to_poly(t):
    if isinstance(t,str): return [[t]]
    op,l,r=t; pl=to_poly(l); pr=to_poly(r)
    if op=='arith.addi': return pl+pr
    if op=='arith.muli':
        out=[]
        for m1 in pl:
            for m2 in pr:
                out.append(sorted(m1+m2))
        return out
    return [[t]]
def canon(t):
    if isinstance(t,str): return t
    op=t[0]
    if op in ('arith.addi','arith.muli'):
        def mterm(m): return m[0] if len(m)==1 else __import__('functools').reduce(lambda x,y:('arith.muli',x,y),m[1:],m[0])
        # build right assoc explicitly
        def build_m(m): return m[0] if len(m)==1 else ('arith.muli',m[0],build_m(m[1:]))
        def build_a(vs): return vs[0] if len(vs)==1 else ('arith.addi',vs[0],build_a(vs[1:]))
        terms=sorted([build_m(m) for m in to_poly(t)],key=tkey)
        return build_a(terms)
    return (op,canon(t[1]),canon(t[2]))
def t_rewrites(t):
    if isinstance(t,str): return []
    op,l,r=t; out=[]
    if op in ('arith.addi','arith.muli') and tkey(l)>tkey(r):
        lab='lem_add_comm' if op=='arith.addi' else 'lem_mul_comm'
        out.append((lab,(op,r,l)))
    if op in ('arith.addi','arith.muli') and isinstance(l,tuple) and l[0]==op:
        lab='lem_add_assoc' if op=='arith.addi' else 'lem_mul_assoc'
        out.append((lab,(op,l[1],(op,l[2],r))))
    if op=='arith.muli' and isinstance(r,tuple) and r[0]=='arith.addi':
        out.append(('lem_mul_distrib_left',('arith.addi',('arith.muli',l,r[1]),('arith.muli',l,r[2]))))
    if op=='arith.muli' and isinstance(l,tuple) and l[0]=='arith.addi':
        out.append(('lem_mul_distrib_right',('arith.addi',('arith.muli',l[1],r),('arith.muli',l[2],r))))
    for side,ch in [('L',l),('R',r)]:
        for k,nt in t_rewrites(ch):
            out.append((k,(op,nt,r) if side=='L' else (op,l,nt)))
    return out
def t_paths(src,maxd=7):
    tgt=tkey(canon(src)); res=[]
    def dfs(t,p,seen):
        if tkey(t)==tgt: res.append(p); return
        if len(p)>=maxd: return
        for k,nt in t_rewrites(t):
            if nt in seen: continue
            dfs(nt,p+[k],seen|{nt})
    dfs(src,[],{src}); return tgt,res
def extract_term(path,fname):
    funcs=VO.parse_ir(path); f=next(x for x in funcs if x['name']==fname); defs={}; ret=None
    for b in f['blocks']:
        for o in b['ops']:
            if o['op'] in ('arith.addi','arith.muli'): defs[o['res']]=(o['op'],o['args'])
            if o['op']=='func.return' and ret is None and o['args']: ret=o['args'][0]
    def resolve(v):
        if v not in defs: return v
        op,a=defs[v]; return (op,resolve(a[0]),resolve(a[1]))
    return resolve(ret)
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
def derive_oracle(paths):
    usedset={k for p in paths for k in p}
    order=[x for x in ['lem_add_comm','lem_add_assoc','lem_mul_comm','lem_mul_assoc','lem_mul_distrib_left','lem_mul_distrib_right'] if x in usedset]
    src_map={'lem_add_comm':'ax_add_comm','lem_add_assoc':'ax_add_assoc','lem_mul_comm':'ax_mul_comm','lem_mul_assoc':'ax_mul_assoc','lem_mul_distrib_left':'ax_mul_distrib_left','lem_mul_distrib_right':'ax_mul_distrib_right'}
    atom_lemma={'lem_add_comm':'lemma_add_comm','lem_add_assoc':'lemma_add_assoc','lem_mul_comm':'lemma_mul_comm','lem_mul_assoc':'lemma_mul_assoc','lem_mul_distrib_left':'lemma_mul_distrib_left','lem_mul_distrib_right':'lemma_mul_distrib_right'}
    axioms=[]; fmap={}; rmap={}
    for l in order:
        fid='fact_'+src_map[l]; rid='rule_'+l
        fmap[fid]=src_map[l]; rmap[rid]=(atom_lemma[l],[src_map[l]])
        axioms += [fid,rid]
    for i,p in enumerate(paths,1):
        rid=f'path_{i}'; axioms.append(rid)
        rmap[rid]=('rewrite_target',[atom_lemma[k] for k in p])
    def V(S):
        facts={fmap[k] for k in S if k in fmap}
        rules=[rmap[k] for k in S if k in rmap]
        return proof_count('rewrite_target',facts,rules)
    return axioms,V
def parse_derive(d):
    if len(d)<5 or d[0]!='rwderive': return None
    return {'func':d[1],'n':int(d[2]),'target':d[3][len('target='):],
            'paths':[tuple(x.split(',')) for x in d[4][len('paths='):].split(';') if x]}
def main():
    checks={}
    checks['maru28_selfhost']=(MARU28/'out/final_verify_0028.txt').exists() and 'G-MARU-VEIR-IR-CORE PASS' in (MARU28/'out/final_verify_0028.txt').read_text()
    # web cache / law candidates oracle
    meta=json.loads((CACHE/'sources.json').read_text())
    hashes_ok=all(sha((ROOT/v['path']).read_bytes())==v['sha256'] for v in meta.values())
    checks['web_hashes_ok']=hashes_ok and 'assoc_page' in meta and 'distrib_page' in meta
    def extract(path,key):
        return list(json.loads((CACHE/path).read_text())['query']['pages'].values())[0].get('extract','')
    assoc=extract('assoc_page.json','assoc_page'); dist=extract('distrib_page.json','distrib_page')
    def clean(x): return re.sub(r'\s+',' ',x)
    law_ok=('Associative property is a property of mathematical operations (like addition and multiplication).' in clean(assoc)
            and 'x∗(y+z)=(x∗y)+(x∗z)' in clean(dist)
            and '(y+z)∗x=(y∗x)+(z∗x)' in clean(dist))
    checks['law_quotes_web']=law_ok
    law_rows=[]
    for line in (ROOT/'data/web_axiom_law_candidates.tsv').read_text().splitlines()[1:]:
        if line.strip(): law_rows.append(line.split('\t'))
    checks['law_candidates3']=(len(law_rows)==3 and {r[0] for r in law_rows}=={'ax_mul_assoc','ax_mul_distrib_left','ax_mul_distrib_right'}
        and all(r[7] in ('Nat.mul_assoc','Nat.left_distrib','Nat.right_distrib') for r in law_rows))
    # lean verify law file (fresh DLM writes it)
    prep=[f':waxload {STORE}',f':waxloadcand {ROOT/"data/web_axiom_law_candidates.tsv"}',f':waxwritelean {OUT/"law_proofs.lean"}',':waxreset']
    rcP,outP,elP=run_repl(prep)
    checks['prep_rc0']=rcP==0
    lrc,lout=run_cmd([LEAN,str(OUT/'law_proofs.lean')],timeout=60)
    (OUT/'law_lean.log').write_text(lout)
    checks['lean_laws_ok']=lrc==0 and not re.search(r'\b(sorry|axiom)\b',(OUT/'law_proofs.lean').read_text())
    # certificate for 3 laws
    lh=sha((OUT/'law_proofs.lean').read_bytes())
    cert=OUT/'cert_laws.tsv'; cl=['\t'.join(['id','status','stmt_hash','lean_file_hash','verifier','version','lean_stmt'])]
    for r in law_rows:
        cl.append('\t'.join([r[0],'verified' if lrc==0 else 'failed',sha(r[6].encode()),lh,'lean','4.37.1',r[6]]))
    cert.write_text('\n'.join(cl)+'\n')
    v3=OUT/'verified_axioms_v3.tsv'; learned=OUT/'learned_lemmas.tsv'
    lines=[f':waxload {STORE}',f':waxloadcand {ROOT/"data/web_axiom_law_candidates.tsv"}',
      f':waxaccumulate {cert}',f':waxsave {v3}',
      ':rwlearn',':rwcheck',
      f':veirload {FIX/"rewrite_mul_assoc.mlir"}',':veirverify',':veirrun rwmula 2 3 4',
      ':rwderive rwmula',':rwbuildderiv',':pintquery rewrite_target',':pintcredit rewrite_target',':veirreset',
      f':veirload {FIX/"rewrite_distrib.mlir"}',':veirverify',':veirrun rwd 2 3 4 5',
      ':rwderive rwd',':rwbuildderiv',':pintquery rewrite_target',':pintcredit rewrite_target',
      f':rwsave {learned}',
      ':waxdrop ax_mul_distrib_left',':rwcheck',':rwderive rwd',':rwbuildderiv',':pintquery rewrite_target']
    rc,out,el=run_repl(lines)
    checks['main_rc0']=rc==0
    acc=parse_payload(out,'waxaccumulate'); saves=parse_payload(out,'waxsave')
    learns=parse_payload(out,'rwlearn'); rwchecks=parse_payload(out,'rwcheck')
    derives=parse_payload(out,'rwderive'); builds=parse_payload(out,'rwbuildderiv')
    qs=parse_queries(out); crs=parse_credits(out)
    verifies=parse_payload(out,'irverify'); runs=parse_payload(out,'irrun')
    checks['accumulate3']=acc==[['waxaccumulate','3','0','557','0']]
    checks['save_v3']=saves==[['waxsave',str(v3),'557']]
    checks['rwlearn6']=learns==[['rwlearn','6','ids=lem_add_comm,lem_add_assoc,lem_mul_comm,lem_mul_assoc,lem_mul_distrib_left,lem_mul_distrib_right']]
    checks['rwcheck_seq']=rwchecks==[['rwcheck','ok','6'],['rwcheck','error','lem_mul_distrib_left:unverified_source']]
    checks['verify_runs']=len(verifies)>=2 and all(v[1]=='ok' for v in verifies) and runs==[['irrun','rwmula','ok','24'],['irrun','rwd','ok','34']]
    # oracle derive targets/paths
    term_ma=extract_term(FIX/'rewrite_mul_assoc.mlir','rwmula'); tgt_ma,paths_ma=t_paths(term_ma)
    term_d=extract_term(FIX/'rewrite_distrib.mlir','rwd'); tgt_d,paths_d=t_paths(term_d)
    pd=[parse_derive(d) for d in derives]
    checks['derive_ma']=len(pd)>=1 and pd[0] is not None and pd[0]['n']==len(paths_ma) and pd[0]['target']==tgt_ma and sorted(pd[0]['paths'])==sorted(tuple(p) for p in paths_ma)
    checks['derive_distrib']=len(pd)>=2 and pd[1] is not None and pd[1]['n']==len(paths_d) and pd[1]['target']==tgt_d and sorted(pd[1]['paths'])==sorted(tuple(p) for p in paths_d)
    checks['derive_after_drop_zero']=len(pd)>=3 and pd[2] is not None and pd[2]['n']==0
    checks['build_exact']=builds==[['rwbuildderiv','1','2','3'],['rwbuildderiv','2','4','6'],['rwbuildderiv','0','0','0']]
    checks['queries_exact']=qs==[
      {'goal':'rewrite_target','proofs':1,'integral':1,'single':1,'single_rev':1,'integral_rev':1,'verified':1,'weights':[1]},
      {'goal':'rewrite_target','proofs':2,'integral':2,'single':1,'single_rev':1,'integral_rev':2,'verified':2,'weights':[1,1]},
      {'goal':'rewrite_target','proofs':0,'integral':0,'single':0,'single_rev':0,'integral_rev':0,'verified':0,'weights':[]}]
    def cred_ok(obs,orc):
        return obs is not None and orc is not None and obs['n']==orc['n'] and obs['whole']==orc['whole'] and obs['ids']==orc['ids'] and obs['retract']==orc['retract'] and obs['shapley']==orc['shapley'] and obs['shapley_sum']==orc['shapley_sum'] and obs['mobius']==orc['mobius']
    if pd[0]: ids,V=derive_oracle(pd[0]['paths']); oc_ma=credit_from_values(ids,V)
    else: oc_ma=None
    if pd[1]: ids,V=derive_oracle(pd[1]['paths']); oc_d=credit_from_values(ids,V)
    else: oc_d=None
    checks['credit_ma_exact']=len(crs)>=1 and cred_ok(crs[0],oc_ma)
    checks['credit_distrib_exact']=len(crs)>=2 and cred_ok(crs[1],oc_d)
    # semantic oracle for terms
    def eval_t(t,env):
        if isinstance(t,str): return env.get(t,0)
        a=eval_t(t[1],env); b=eval_t(t[2],env)
        return a+b if t[0]=='arith.addi' else a*b
    sem=True
    for (src, vs) in [(term_ma,[(2,3,4),(-1,5,7)]),(term_d,[(2,3,4,5),(-1,4,2,9)])]:
        f=(lambda t,e: eval_t(t,e))
        for vals in vs:
            if len(vals)==3: env={'%a':vals[0],'%b':vals[1],'%c':vals[2]}
            else: env={'%a':vals[0],'%b':vals[1],'%c':vals[2],'%d':vals[3]}
            if eval_t(src,env)!=eval_t(canon(src),env): sem=False
    checks['term_semantics_oracle']=sem
    checks['saved_lemmas']=learned.exists() and len(learned.read_text().splitlines())==7
    # persistence session no rwlearn
    linesB=[f':waxload {v3}',f':rwload {learned}',':rwcheck',
            f':veirload {FIX/"rewrite_distrib.mlir"}',':rwderive rwd',':rwbuildderiv',':pintquery rewrite_target']
    rcB,outB,elB=run_repl(linesB)
    checks['persist_rc0']=rcB==0
    dB=parse_payload(outB,'rwderive'); bB=parse_payload(outB,'rwbuildderiv'); qB=parse_queries(outB)
    checks['persist_check']=parse_payload(outB,'rwcheck')==[['rwcheck','ok','6']]
    checks['persist_derive']=len(dB)==1 and parse_derive(dB[0]) is not None and parse_derive(dB[0])['n']==2
    checks['persist_build_query']=bB==[['rwbuildderiv','2','4','6']] and len(qB)==1 and qB[0]['proofs']==2
    checks['persist_no_learn']=all(':rwlearn' not in x for x in linesB)
    checks['no_meow_learning']=all(':meow' not in x and ':waxaccumulate' not in x for x in linesB)
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0678','timing':{'prep':elP,'main':el,'persist':elB},
         'oracle':{'ma_target':tgt_ma,'ma_paths':paths_ma,'d_target':tgt_d,'d_paths':paths_d,'credit_ma':oc_ma,'credit_d':oc_d},
         'observed':{'derives':derives,'builds':builds,'queries':qs,'credits':crs},
         'checks':checks,'pass':ok}
    (OUT/'veir_law_audit.json').write_text(json.dumps(res,indent=2))
    print('VRLAW checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-VEIR-LAW-DERIVE','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
