#!/usr/bin/env python3
"""G-DLM-VERIFIED-ADDITION-AXIOMS: addition web table + cross-operation credits."""
import hashlib, json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
CACHE=ROOT/'data/web_axioms_cache'
OLD_STORE=OUT/'verified_axioms.tsv'
ADD_CAND=ROOT/'data/web_axiom_add_candidates.tsv'
LEAN=os.environ.get('LEAN_BIN','/tmp/lean4/bin/lean')

def sha(b): return hashlib.sha256(b).hexdigest()
def run_cmd(args,timeout=120):
    p=subprocess.run(args,capture_output=True,text=True,timeout=timeout)
    return p.returncode,(p.stdout or '')+(p.stderr or '')
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=600,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def parse_tsv(path):
    out=[]
    for line in path.read_text().splitlines():
        if not line.strip(): continue
        f=line.split('\t')
        if f[0]=='id': continue
        out.append(f)
    return out
def parse_queries(out):
    res=[]
    for m in re.findall(r'@@CMD \(pintquery ([^\n]*?)\)@@',out):
        f=m.split('|'); goal=f[1]; p=f[2:]
        res.append({'goal':goal,'proofs':int(p[0]),'integral':int(p[1]),
            'single':int(p[2]),'single_rev':int(p[3]),'integral_rev':int(p[4]),
            'verified':int(p[5]),'weights':sorted(int(x) for x in p[6].split('=',1)[1].split(',') if x)})
    return res
def parse_credit_payload(payload):
    idx=payload.find('pintcredit|')
    if idx<0: return None
    pre=payload[:idx].split('|'); body=payload[idx:]; f=body.split('|')
    d={'goal':f[1],'n':int(f[2]),'whole':int(f[3])}
    for part in f[4:]:
        k,_,v=part.partition('=')
        if k=='ids': d[k]=v.split(',') if v else []
        elif k=='shapley_sum': d[k]=int(v)
        else: d[k]=[int(x) for x in v.split(',') if x]
    d['prefix']=pre; return d
def parse_wax_credit(out):
    return [parse_credit_payload(m) for m in re.findall(r'@@CMD \(waxcredit ([^\n]*?)\)@@',out)]
def parse_wax(out,tag):
    return re.findall(r'@@CMD \('+re.escape(tag)+r' ([^\n]*?)\)@@',out)
def parse_retract(out):
    res=[]
    for m in re.findall(r'@@CMD \(pintretract ([^\n]*?)\)@@',out):
        f=m.split('|'); res.append({'id':f[0],'facts':int(f[1]),'rules':int(f[2]),'axioms':int(f[3])})
    return res

def credit_from_values(ids,V):
    n=len(ids); lim=1<<n; allm=lim-1; fac=math.factorial
    vals=[]
    for mask in range(lim):
        S={ids[i] for i in range(n) if (mask>>i)&1}; vals.append(V(S))
    whole=vals[allm]
    retract=[whole-vals[allm-(1<<i)] for i in range(n)]
    shap=[]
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
def expected_query(goal,count):
    return {'goal':goal,'proofs':count,'integral':count,'single':1 if count else 0,
            'single_rev':1 if count else 0,'integral_rev':count,'verified':count,
            'weights':[1]*count}
def parse_add_table(raw):
    toks=[]
    for line in raw.splitlines():
        s=line.strip()
        if not s.startswith('|'): continue
        if s.startswith(('|-','|+','|}','|{')): continue
        p=s[1:]
        if '|' in p: p=p.rsplit('|',1)[1]
        p=p.strip()
        if re.fullmatch(r'\d+',p): toks.append(int(p))
        elif p in ('+','='): toks.append(p)
    eqs=[]; i=0
    while i+4<len(toks):
        if isinstance(toks[i],int) and toks[i+1]=='+' and isinstance(toks[i+2],int) and toks[i+3]=='=' and isinstance(toks[i+4],int):
            eqs.append((toks[i],toks[i+2],toks[i+4])); i+=5
        else: i+=1
    return eqs

def main():
    checks={}
    # source hashes / old lineage / add candidate oracle
    meta=json.loads((CACHE/'sources.json').read_text())
    checks['sources_hashed']=all(sha((ROOT/v['path']).read_bytes())==v['sha256'] for v in meta.values())
    old_rows=parse_tsv(OLD_STORE)
    lrc,lout=run_cmd([LEAN,'--version'],30)
    checks['lean_available']=lrc==0 and 'Lean (version' in lout
    r1_lean=OUT/'axiom_proofs_r1.lean'; r2_lean=OUT/'axiom_proofs_r2.lean'; bad_lean=OUT/'axiom_bad.lean'
    r1_rc,_=run_cmd([LEAN,str(r1_lean)],60); r2_rc,_=run_cmd([LEAN,str(r2_lean)],60); bad_rc,_=run_cmd([LEAN,str(bad_lean)],30)
    checks['old_lean_verified']=r1_rc==0 and r2_rc==0 and bad_rc!=0
    h1=sha(r1_lean.read_bytes()); h2=sha(r2_lean.read_bytes())
    old_ok=all(len(r)>=14 and r[11]=='lean' and r[13]=='verified'
               and r[10]==(h1 if r[9]=='r1' else h2) for r in old_rows)
    checks['old_store_lineage']=old_ok and len(old_rows)>0
    raw=json.loads((CACHE/'add_table.json').read_text())['parse']['wikitext']
    exp_add=parse_add_table(raw)
    checks['add_oracle_shape']=len(exp_add)>0 and all(a+b==c for a,b,c in exp_add) and len(exp_add)==len(set(exp_add))
    add_rows=parse_tsv(ADD_CAND)
    add_ok=len(add_rows)==len(exp_add)
    exp_add_set=set(exp_add)
    for r in add_rows:
        _,a,b,c=r[2].split(); a,b,c=int(a),int(b),int(c)
        if (a,b,c) not in exp_add_set: add_ok=False
        if r[6]!=f'{a} + {b} = {c}' or r[7]!='by decide' or r[8]!=f'add {a} {b} {c}':
            add_ok=False
        if r[5]!=meta['add_table']['sha256']: add_ok=False
    checks['add_candidates_match_web']=add_ok
    # prep DLM writes add Lean file
    prep=[f':waxloadcand {ADD_CAND}',f':waxwritelean {OUT/"add_table_proofs.lean"}', ':waxreset']
    prc,outp,tprep=run_repl(prep)
    add_lean=OUT/'add_table_proofs.lean'
    arc,alog=run_cmd([LEAN,str(add_lean)],60)
    (OUT/'add_table_lean.log').write_text(alog)
    checks['prep_dlm_rc0']=prc==0
    checks['add_lean_verified']=arc==0 and not re.search(r'\b(sorry|axiom)\b',add_lean.read_text())
    # write add certificate
    add_cert=OUT/'cert_add.tsv'
    ah=sha(add_lean.read_bytes())
    lines=[ '\t'.join(['id','status','stmt_hash','lean_file_hash','verifier','version','lean_stmt']) ]
    for r in add_rows:
        lines.append('\t'.join([r[0],'verified' if arc==0 else 'failed',sha(r[6].encode()),ah,'lean','4.37.1',r[6]]))
    add_cert.write_text('\n'.join(lines)+'\n')
    v2store=OUT/'verified_axioms_v2.tsv'
    # main accumulation + queries + credits + save
    linesA=[f':waxload {OLD_STORE}',f':waxloadcand {ADD_CAND}',f':waxaccumulate {add_cert}',
            ':waxbuild',
            ':pintquery mul_pair 12 9 108',':pintquery has_sum 4',':pintquery sum3 1 2 3 6',
            ':waxcredit mul_pair 12 9 108',':waxcredit has_sum 4',':waxcredit sum3 1 2 3 6',
            f':waxsave {v2store}',':waxstatus']
    rcA,outA,tA=run_repl(linesA)
    checks['main_rc0']=rcA==0
    accA=parse_wax(outA,'waxaccumulate'); buildA=parse_wax(outA,'waxbuild')
    qA=parse_queries(outA); crA=parse_wax_credit(outA); saveA=parse_wax(outA,'waxsave'); stA=parse_wax(outA,'waxstatus')
    checks['accum_add']=accA==[f'{len(add_rows)}|0|{len(old_rows)+len(add_rows)}|0']
    # theory counts oracle
    old_add=[r for r in old_rows if r[1]=='fact' and r[2].startswith('mul ')]
    mul_facts=[r for r in old_rows if r[1]=='fact' and r[2].startswith('mul ')]
    props={r[0] for r in old_rows if r[1]=='property'}
    # expected build counts derive: 3 rules per fact + sum3 left/right counts from add facts
    add_eqs=[tuple(map(int,r[2].split()[1:])) for r in add_rows]
    mul_eqs=[tuple(map(int,r[2].split()[1:])) for r in mul_facts]
    L=[]; R=[]
    for a,b,ab in add_eqs:
        for x,c,r in add_eqs:
            if x==ab: L.append((a,b,c,r))
    for b,c,bc in add_eqs:
        for a,y,r in add_eqs:
            if y==bc: R.append((a,b,c,r))
    facts_full=mul_eqs+add_eqs
    rules_expected=len(facts_full)*3+len(L)+len(R)
    axioms_expected=len(facts_full)+len(props)+5  # q_direct,q_has_product,q_add_direct,q_has_sum,q_sum3_left
    checks['build_exact']=buildA==[f'{len(facts_full)}|{rules_expected}|{axioms_expected}']
    q_mp=expected_query('mul_pair 12 9 108',2)
    q_hs=expected_query('has_sum 4',7)
    q_s3=expected_query('sum3 1 2 3 6',2)
    checks['queries_exact']=qA==[q_mp,q_hs,q_s3]
    # local credit oracle data
    mul_ids={f'{a}_{b}':f'ax_mul_{a}_{b}' for a,b,c in mul_eqs}
    add_ids={(a,b,c):f'ax_add_{a}_{b}' for a,b,c in add_eqs}
    mul_set=set(mul_eqs); add_set=set(add_eqs)
    def fact_gid(kind,a,b,c):
        return f'ax_mul_{a}_{b}' if kind=='mul' else f'ax_add_{a}_{b}'
    props_ordered=[r[0] for r in old_rows if r[1]=='property']
    # full axiom canonical order as wax-build adds them
    full_ax=list(props_ordered)
    if mul_facts:
        for i,r in enumerate(mul_facts):
            full_ax.append(r[0])
            if i==0: full_ax += ['q_direct','q_has_product']
    if add_rows:
        for i,r in enumerate(add_rows):
            full_ax.append(r[0])
            if i==0: full_ax += ['q_add_direct','q_has_sum']
    if add_rows: full_ax.append('q_sum3_left')
    # mul_pair local
    used_mp={'ax_mul_comm','q_direct',fact_gid('mul',12,9,108),fact_gid('mul',9,12,108)}
    ids_mp=[x for x in full_ax if x in used_mp]
    def V_mp(S):
        return (1 if ('q_direct' in S and fact_gid('mul',12,9,108) in S) else 0) + \
               (1 if ('ax_mul_comm' in S and (9,12,108) in mul_set and fact_gid('mul',9,12,108) in S) else 0)
    o_mp=credit_from_values(ids_mp,V_mp)
    # has_sum 4 local
    cells_hs=[(a,b,c) for a,b,c in add_eqs if c==4]
    used_hs={'ax_add_comm','q_add_direct','q_has_sum'} | {fact_gid('add',a,b,c) for a,b,c in cells_hs}
    ids_hs=[x for x in full_ax if x in used_hs]
    def V_hs(S):
        if 'q_has_sum' not in S: return 0
        n=0
        for a,b,c in cells_hs:
            if 'q_add_direct' in S and fact_gid('add',a,b,c) in S: n+=1
            if 'ax_add_comm' in S and (b,a,c) in add_set and fact_gid('add',b,a,c) in S: n+=1
        return n
    o_hs=credit_from_values(ids_hs,V_hs)
    # sum3 1 2 3 6 local
    need=[((1,2,3),(3,3,6)),((2,3,5),(1,5,6))]
    used_s3={'ax_add_assoc','q_sum3_left',fact_gid('add',1,2,3),fact_gid('add',3,3,6),
             fact_gid('add',2,3,5),fact_gid('add',1,5,6)}
    ids_s3=[x for x in full_ax if x in used_s3]
    def V_s3(S):
        left=1 if ('q_sum3_left' in S and fact_gid('add',1,2,3) in S and fact_gid('add',3,3,6) in S) else 0
        right=1 if ('ax_add_assoc' in S and fact_gid('add',2,3,5) in S and fact_gid('add',1,5,6) in S) else 0
        return left+right
    o_s3=credit_from_values(ids_s3,V_s3)
    def obs_match(obs,orc,nf,nr):
        return (obs is not None and obs['n']==orc['n'] and obs['whole']==orc['whole']
                and obs['ids']==orc['ids'] and obs['retract']==orc['retract']
                and obs['shapley']==orc['shapley'] and obs['shapley_sum']==orc['shapley_sum']
                and obs['mobius']==orc['mobius']
                and obs['prefix'][1]==str(orc['n']) and obs['prefix'][2]==str(nf)
                and obs['prefix'][3]==str(nr))
    checks['credit_mul_pair_exact']=len(crA)==3 and obs_match(crA[0],o_mp,2,2)
    checks['credit_has_sum_exact']=len(crA)==3 and obs_match(crA[1],o_hs,len(cells_hs),len(cells_hs)*2+3)
    checks['credit_sum3_exact']=len(crA)==3 and obs_match(crA[2],o_s3,4,2)
    checks['shapley_invariants']=(o_mp['shapley_sum']==math.factorial(o_mp['n'])*o_mp['whole']
        and o_hs['shapley_sum']==math.factorial(o_hs['n'])*o_hs['whole']
        and o_s3['shapley_sum']==math.factorial(o_s3['n'])*o_s3['whole'])
    checks['credit_mobius_nonzero']=all(any(x!=0 for x in o['mobius']) for o in [o_mp,o_hs,o_s3])
    checks['save_v2']=saveA and saveA[0].endswith(f'|{len(old_rows)+len(add_rows)}') and v2store.exists()
    checks['status_all_verified']=stA and stA[0].split('|')[:3]==['0',str(len(old_rows)+len(add_rows)),'0']
    # retraction/persistence session fresh load v2
    linesB=[f':waxload {v2store}',':waxbuild',
            ':pintquery sum3 1 2 3 6',':pintquery has_sum 4',
            ':pintretract ax_add_assoc',
            ':pintquery sum3 1 2 3 6',':pintquery has_sum 4',
            ':pintretract ax_add_comm',
            ':pintquery has_sum 4',':pintquery sum3 1 2 3 6']
    rcB,outB,tB=run_repl(linesB)
    checks['retract_rc0']=rcB==0
    qB=parse_queries(outB); rB=parse_retract(outB)
    checks['fresh_load_queries']=qB[:2]==[q_s3,q_hs]
    checks['after_retract_assoc']=qB[2:4]==[expected_query('sum3 1 2 3 6',1),q_hs]
    checks['after_retract_comm']=qB[4:]==[expected_query('has_sum 4',4),expected_query('sum3 1 2 3 6',1)]
    checks['retract_counts']=(len(rB)==2 and rB[0]['id']=='ax_add_assoc'
        and rB[0]['facts']==len(facts_full) and rB[0]['axioms']==axioms_expected-1
        and rB[1]['id']=='ax_add_comm' and rB[1]['facts']==len(facts_full)
        and rB[1]['axioms']==axioms_expected-2)
    # v2 saved lineage
    v2rows=parse_tsv(v2store) if v2store.exists() else []
    v2ok=len(v2rows)==len(old_rows)+len(add_rows)
    for r in v2rows:
        if len(r)<14 or r[11]!='lean' or r[13]!='verified': v2ok=False
        if r[9]=='add':
            if r[10]!=ah: v2ok=False
        else:
            if r[10]!=(h1 if r[9]=='r1' else h2): v2ok=False
    checks['v2_store_lineage']=v2ok
    checks['no_learning_commands']=all(':meowingest' not in x and ':meowfit' not in x for x in linesA+linesB+prep)
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0671','lean':{'version':lout.strip(),'old_r1_rc':r1_rc,'old_r2_rc':r2_rc,
            'bad_rc':bad_rc,'add_rc':arc},
         'counts':{'old_store':len(old_rows),'add':len(add_rows),'total':len(old_rows)+len(add_rows),
                   'facts':len(facts_full),'rules':rules_expected,'axioms':axioms_expected,
                   'sum3_left_rules':len(L),'sum3_right_rules':len(R)},
         'timing':{'prep':tprep,'main':tA,'retract':tB},
         'oracle':{'mul_pair':o_mp,'has_sum4':o_hs,'sum3':o_s3},
         'observed':{'queries':qA,'credits':crA,'retract_queries':qB,'retract_lines':rB,
                     'build':buildA,'accumulate':accA,'status':stA,'save':saveA},
         'checks':checks,'pass':ok}
    (OUT/'verified_addition_audit.json').write_text(json.dumps(res,indent=2))
    print('VADD counts',res['counts'],'lean rcs',r1_rc,r2_rc,bad_rc,arc)
    print('VADD queries',qA)
    print('VADD retract q',qB)
    print('VADD checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-VERIFIED-ADDITION-AXIOMS','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
