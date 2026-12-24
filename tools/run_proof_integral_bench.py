#!/usr/bin/env python3
"""G-DLM-PROOF-INTEGRAL: independent oracle vs DLM REPL deductive weight access."""
import itertools, json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
THEORY=ROOT/'data/proof_integral_theory.tsv'
DEPTH=12

def parse_theory(path):
    facts=[]; rules=[]; axioms=[]
    for raw in path.read_text().splitlines():
        line=raw.strip()
        if not line or line.startswith('#'): continue
        f=[x.strip() for x in line.split('\t')]
        if f[0]=='F' and len(f)>=4:
            facts.append((f[1],f[2],int(f[3]))); axioms.append(f[1])
        elif f[0]=='R' and len(f)>=5:
            rules.append((f[1],f[2],int(f[3]),f[4].split()))
            axioms.append(f[1])
    return facts,rules,axioms

def all_proofs(goal, facts, rules, path=(), depth=DEPTH):
    """Independent enumeration of finite ground Horn proof trees."""
    if depth<=0 or goal in path: return []
    out=[]
    for fid,atom,w in facts:
        if atom==goal:
            out.append(('given',fid,w))
    path2=path+(goal,)
    for idx,(rid,head,w,body) in enumerate(rules):
        if head!=goal: continue
        child_lists=[all_proofs(b,facts,rules,path2,depth-1) for b in body]
        if any(not xs for xs in child_lists): continue
        for combo in itertools.product(*child_lists):
            out.append(('pr',idx,w,combo))
    return out

def pweight(p):
    if p[0]=='given': return p[2]
    prod=p[2]
    for k in p[3]: prod*=pweight(k)
    return prod

def integral(goal, facts, rules):
    ps=all_proofs(goal,facts,rules)
    return sorted(pweight(p) for p in ps), sum(pweight(p) for p in ps)

def subset_active(mask, facts, rules, axioms):
    on={axioms[i] for i in range(len(axioms)) if (mask>>i)&1}
    af=[f for f in facts if f[0] in on]
    ar=[r for r in rules if r[0] in on]
    return af,ar

def all_subset_values(goal, facts, rules, axioms):
    n=len(axioms)
    vals=[]
    for mask in range(1<<n):
        af,ar=subset_active(mask,facts,rules,axioms)
        vals.append(integral(goal,af,ar)[1])
    return vals

def credits(goal, facts, rules, axioms):
    n=len(axioms); lim=1<<n; allm=lim-1
    vals=all_subset_values(goal,facts,rules,axioms)
    whole=vals[allm]
    retract=[whole-vals[allm-(1<<i)] for i in range(n)]
    shap=[]
    fac=math.factorial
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
            if (sub & mask)!=sub: continue
            d=mask.bit_count()-sub.bit_count()
            m += vals[sub] if d%2==0 else -vals[sub]
        mob.append(m)
    return {'values':vals,'whole':whole,'retract':retract,
            'shapley':shap,'shapley_sum':sum(shap),
            'mobius':mob,'n':n,
            'invariant_ok':sum(shap)==fac(n)*whole}

def first_proof_weight(goal, facts, rules):
    ps=all_proofs(goal,facts,rules)
    return pweight(ps[0]) if ps else 0

def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=180,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)

def parse_commands(out):
    return re.findall(r'@@CMD \((pint(?:load|query|credit|retract|status)[^\n]*?)\)@@',out)

def parse_query(cmd):
    p=cmd.split('|')
    return {'tag':p[0],'goal':p[1],'proofs':int(p[2]),'integral':int(p[3]),
            'single':int(p[4]),'single_rev':int(p[5]),'integral_rev':int(p[6]),
            'verified':int(p[7]),
            'weights':sorted(int(x) for x in p[8].split('=',1)[1].split(',') if x)}

def parse_credit(cmd):
    p=cmd.split('|')
    d={'tag':p[0],'goal':p[1],'n':int(p[2]),'whole':int(p[3])}
    for part in p[4:]:
        k,_,v=part.partition('=')
        if k=='ids': d[k]=v.split(',') if v else []
        else: d[k]=[int(x) for x in v.split(',') if x]
    d['shapley_sum']=d['shapley_sum'][0] if isinstance(d['shapley_sum'],list) else d['shapley_sum']
    return d

def main():
    facts,rules,axioms=parse_theory(THEORY)
    n=len(axioms)
    goals=['e','d','z']
    qoracle={}
    for g in goals:
        ws,total=integral(g,facts,rules)
        qoracle[g]={'weights':ws,'integral':total,'proofs':len(ws),
                    'single':first_proof_weight(g,facts,rules),
                    'single_rev':first_proof_weight(g,facts,list(reversed(rules))),
                    'integral_rev':integral(g,facts,list(reversed(rules)))[1],
                    'verified':len(ws)}
    coracle={g:credits(g,facts,rules,axioms) for g in ['e','d']}
    ret_id=axioms[0]
    ret_idx=axioms.index(ret_id)
    efacts,erules=subset_active((1<<n)-1-(1<<ret_idx),facts,rules,axioms)
    ret_oracle={'id':ret_id,'weights':integral('e',efacts,erules)[0],
                'integral':integral('e',efacts,erules)[1],
                'facts':len(efacts),'rules':len(erules),'axioms':n-1}
    base=[f':pintload {THEORY}']
    for g in goals: base.append(f':pintquery {g}')
    for g in ['e','d']: base.append(f':pintcredit {g}')
    base += [f':pintretract {ret_id}',':pintquery e',':pintstatus']
    rc1,out1,t1=run_repl(base)
    rc2,out2,t2=run_repl(base)
    cmds1=parse_commands(out1); cmds2=parse_commands(out2)
    q={}; q_after={}; c={}; retract_line=status_line=None; load_line=None
    seen_retract=False
    for cmd in cmds1:
        if cmd.startswith('pintload '): load_line=cmd
        elif cmd.startswith('pintquery '):
            qr=parse_query(cmd[10:])
            if seen_retract: q_after[qr['goal']]=qr
            else: q[qr['goal']]=qr
        elif cmd.startswith('pintcredit '):
            cr=parse_credit(cmd[11:])
            c[cr['goal']]=cr
        elif cmd.startswith('pintretract '): retract_line=cmd; seen_retract=True
        elif cmd.startswith('pintstatus '): status_line=cmd
    checks={}
    checks['rc0']=rc1==0 and rc2==0
    checks['command_count']=len(cmds1)==len(base)
    checks['load_counts']=load_line==f'pintload {len(facts)}|{len(rules)}|{n}'
    checks['query_e_exact']=q.get('e')=={**qoracle['e'],'tag':'pintquery','goal':'e'}
    checks['query_d_exact']=q.get('d')=={**qoracle['d'],'tag':'pintquery','goal':'d'}
    checks['query_z_zero']=q.get('z')=={**qoracle['z'],'tag':'pintquery','goal':'z'} and q['z']['proofs']==0 and q['z']['integral']==0
    checks['query_e_verified_all']=q.get('e',{}).get('verified')==qoracle['e']['proofs']
    checks['query_d_verified_all']=q.get('d',{}).get('verified')==qoracle['d']['proofs']
    checks['integral_order_invariant']=all(q[g]['integral']==q[g]['integral_rev'] for g in ['e','d'])
    checks['single_order_sensitive']=all(q[g]['single']!=q[g]['single_rev'] for g in ['e','d'])
    for g in ['e','d']:
        co=coracle[g]; cm=c.get(g,{})
        checks[f'credit_{g}_exact']=(cm.get('n')==co['n'] and cm.get('whole')==co['whole']
            and cm.get('ids')==axioms and cm.get('retract')==co['retract']
            and cm.get('shapley')==co['shapley'] and cm.get('shapley_sum')==co['shapley_sum']
            and cm.get('mobius')==co['mobius'])
        checks[f'credit_{g}_shapley_invariant']=co['invariant_ok'] and cm.get('shapley_sum')==math.factorial(n)*cm.get('whole',-1)
    checks['oracle_mobius_nonzero']=any(x!=0 for x in coracle['e']['mobius'])
    checks['oracle_retract_asymmetric']=len(set(coracle['e']['retract']))>1
    checks['retract_line']=retract_line==f'pintretract {ret_oracle["id"]}|{ret_oracle["facts"]}|{ret_oracle["rules"]}|{ret_oracle["axioms"]}'
    retract_q=q_after.get('e')
    checks['retract_query_exact']=retract_q is not None and retract_q['integral']==ret_oracle['integral'] and retract_q['proofs']==len(ret_oracle['weights']) and retract_q['weights']==ret_oracle['weights'] and retract_q['verified']==len(ret_oracle['weights'])
    checks['status_after_retract']=status_line==f'pintstatus {ret_oracle["facts"]}|{ret_oracle["rules"]}|{ret_oracle["axioms"]}|e|{ret_oracle["integral"]}|{len(ret_oracle["weights"])}'
    checks['deterministic_twice']=cmds1==cmds2
    checks['no_training_commands']=all(':meow' not in x and ':mse' not in x and ':dual' not in x for x in base)
    src=(ROOT/'src/dlm/proof_integral.l').read_text().lower()
    checks['no_training_apis']=all(x not in src for x in ['meowfit','mseingest','dual-templearn','optimizer','backprop'])
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0662','theory':str(THEORY),'axioms':axioms,
         'timing':{'run1':t1,'run2':t2},'queries':q,'credits':c,
         'oracle':{'queries':qoracle,'credits':coracle,'retract':ret_oracle},
         'queries_before_retract':q,'retract_query':retract_q,'load_line':load_line,'retract_line':retract_line,
         'status_line':status_line,'checks':checks,'pass':ok}
    (OUT/'proof_integral_audit.json').write_text(json.dumps(res,indent=2))
    print('PINT axioms',n,'query_e',q.get('e'))
    print('PINT credit_e whole',c.get('e',{}).get('whole'),'shapley_sum',c.get('e',{}).get('shapley_sum'))
    print('PINT retract',retract_line,'query_e_after',retract_q)
    print('PINT checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok:
        print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-PROOF-INTEGRAL','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
