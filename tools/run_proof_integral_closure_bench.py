#!/usr/bin/env python3
"""G-DLM-PROOF-INTEGRAL-EXISTENTIAL: existential body variables via grounding."""
import itertools, json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
CLOSURE=ROOT/'data/proof_integral_closure_theory.tsv'
FO=ROOT/'data/proof_integral_fo_theory.tsv'

def parse_term(t):
    return ('var',t[1:]) if t.startswith('?') else t
def parse_atom(s):
    toks=s.split(); return (toks[0],tuple(parse_term(x) for x in toks[1:]))
def is_var(x): return isinstance(x,tuple) and len(x)==2 and x[0]=='var'
def atom_vars(a): return [x for x in a[1] if is_var(x)]
def subst_term(x,mp): return mp.get(x,x) if is_var(x) else x
def subst_atom(a,mp): return (a[0],tuple(subst_term(x,mp) for x in a[1]))
def ground(a): return all(not is_var(x) for x in a[1])
def parse_theory(path):
    facts=[]; raw_rules=[]; axioms=[]
    for raw in path.read_text().splitlines():
        line=raw.strip()
        if not line or line.startswith('#'): continue
        f=[x.strip() for x in line.split('\t')]
        if f[0]=='F' and len(f)>=4:
            facts.append((f[1],parse_atom(f[2]),int(f[3]))); axioms.append(f[1])
        elif f[0]=='R' and len(f)>=5:
            b=f[4]
            body=[parse_atom(x) for x in (b.split(';') if ';' in b else b.split()) if x.strip()]
            raw_rules.append((f[1],parse_atom(f[2]),int(f[3]),body)); axioms.append(f[1])
    return facts,raw_rules,axioms

def collect_consts(facts):
    res=[]
    for fid,atom,w in facts:
        for x in atom[1]:
            if not is_var(x) and x not in res: res.append(x)
    return res
def rule_vars(head,body):
    res=[]
    for a in [head]+body:
        for x in atom_vars(a):
            if x not in res: res.append(x)
    return res

def ground_rules(raw_rules,facts):
    consts=collect_consts(facts); out=[]; existential=False
    for rid,head,w,body in raw_rules:
        hv={x for x in atom_vars(head)}
        bv={x for a in body for x in atom_vars(a)}
        if bv-hv: existential=True
        vs=rule_vars(head,body)
        if not vs:
            out.append((rid,head,w,body)); continue
        for vals in itertools.product(consts,repeat=len(vs)):
            mp=dict(zip(vs,vals))
            out.append((rid,subst_atom(head,mp),w,[subst_atom(a,mp) for a in body]))
    return out,existential

def proof_weights(goal,facts,rules,path=(),depth=12):
    if depth<=0 or goal in path: return []
    out=[]
    for fid,atom,w in facts:
        if atom==goal: out.append(w)
    path2=path+(goal,)
    for rid,head,w,body in rules:
        if head!=goal: continue
        lists=[proof_weights(b,facts,rules,path2,depth-1) for b in body]
        if any(not xs for xs in lists): continue
        for combo in itertools.product(*lists):
            prod=w
            for x in combo: prod*=x
            out.append(prod)
    return out
def integral(goal,facts,rules):
    ws=sorted(proof_weights(goal,facts,rules)); return ws,sum(ws)
def first_weight(goal,facts,rules,path=(),depth=12):
    if depth<=0 or goal in path: return 0
    for fid,atom,w in facts:
        if atom==goal: return w
    path2=path+(goal,)
    for rid,head,w,body in rules:
        if head!=goal: continue
        prod=w; ok=True
        for b in body:
            bw=first_weight(b,facts,rules,path2,depth-1)
            if bw==0: ok=False; break
            prod*=bw
        if ok: return prod
    return 0
def active_subset(mask,facts,rules,axioms):
    on={axioms[i] for i in range(len(axioms)) if (mask>>i)&1}
    return [f for f in facts if f[0] in on],[r for r in rules if r[0] in on]
def credits(goal,facts,rules,axioms):
    n=len(axioms); lim=1<<n; allm=lim-1; vals=[]
    for mask in range(lim):
        af,ar=active_subset(mask,facts,rules,axioms)
        vals.append(integral(goal,af,ar)[1])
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
            'shapley_sum':sum(shap),'mobius':mob}
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=180,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def parse_cmds(out):
    return re.findall(r'@@CMD \((pint(?:load|query|credit|retract)[^\n]*?)\)@@',out)
def parse_load(cmd):
    p=cmd.split(' ',1)[1].split('|'); return {'facts':int(p[0]),'rules':int(p[1]),'axioms':int(p[2])}
def parse_query(cmd):
    f=cmd.split(' ',1)[1].split('|'); goal=f[1]; p=f[2:]
    return {'goal':goal,'proofs':int(p[0]),'integral':int(p[1]),'single':int(p[2]),
        'single_rev':int(p[3]),'integral_rev':int(p[4]),'verified':int(p[5]),
        'weights':sorted(int(x) for x in p[6].split('=',1)[1].split(',') if x)}
def parse_credit(cmd):
    f=cmd.split(' ',1)[1].split('|'); d={'goal':f[1],'n':int(f[2]),'whole':int(f[3])}
    for part in f[4:]:
        k,_,v=part.partition('=')
        d[k]=v.split(',') if k=='ids' else ([int(x) for x in v.split(',') if x] if v else [])
    d['shapley_sum']=sum(d['shapley']); return d
def parse_retract(cmd):
    p=cmd.split(' ',1)[1].split('|'); return {'id':p[0],'facts':int(p[1]),'rules':int(p[2]),'axioms':int(p[3])}

def make_oracle(path):
    facts,raw_rules,axioms=parse_theory(path)
    grules,existential=ground_rules(raw_rules,facts)
    def query(g):
        atom=parse_atom(g); ws,total=integral(atom,facts,grules)
        return {'goal':g,'proofs':len(ws),'integral':total,'weights':ws,'verified':len(ws),
                'single':first_weight(atom,facts,grules),
                'single_rev':first_weight(atom,facts,list(reversed(grules))),
                'integral_rev':integral(atom,facts,list(reversed(grules)))[1]}
    return {'facts':facts,'rules':grules,'axioms':axioms,'existential':existential,
            'query':query,'credit':lambda g:credits(parse_atom(g),facts,grules,axioms),
            'subset':lambda mask: active_subset(mask,facts,grules,axioms)}

def main():
    co=make_oracle(CLOSURE); fo=make_oracle(FO)
    q_ad=co['query']('ancestor a d'); q_ac=co['query']('ancestor a c')
    cr_ad=co['credit']('ancestor a d')
    # retraction f_bd oracle
    axioms=co['axioms']; mask=(1<<len(axioms))-1-(1<<axioms.index('f_bd'))
    rf,rr=co['subset'](mask); rws,rt=integral(parse_atom('ancestor a d'),rf,rr)
    rrule_ids={r[0] for r in rr}
    ret_o={'id':'f_bd','facts':len(rf),'rules':len(rrule_ids),'axioms':len(rf)+len(rrule_ids),
           'proofs':len(rws),'integral':rt,'weights':rws,'verified':len(rws)}
    q_risk=fo['query']('risk alice')
    lines=[f':pintload {CLOSURE}',':pintquery ancestor a d',':pintquery ancestor a c',
           ':pintcredit ancestor a d',f':pintload {CLOSURE}',':pintretract f_bd',
           ':pintquery ancestor a d',f':pintload {FO}',':pintquery risk alice']
    rc1,out1,t1=run_repl(lines); rc2,out2,t2=run_repl(lines)
    cmds1=parse_cmds(out1); cmds2=parse_cmds(out2)
    seq=[]
    for c in cmds1:
        if c.startswith('pintload '): seq.append(('l',parse_load(c)))
        elif c.startswith('pintquery '): seq.append(('q',parse_query(c)))
        elif c.startswith('pintcredit '): seq.append(('c',parse_credit(c)))
        elif c.startswith('pintretract '): seq.append(('r',parse_retract(c)))
    idx=0
    def expect(kind):
        nonlocal idx
        while idx<len(seq) and seq[idx][0]!=kind: idx+=1
        v=seq[idx][1] if idx<len(seq) else None; idx+=1; return v
    l1=expect('l'); o_ad=expect('q'); o_ac=expect('q'); o_cr=expect('c')
    l2=expect('l'); o_ret=expect('r'); o_retq=expect('q'); l3=expect('l'); o_risk=expect('q')
    checks={
      'rc0':rc1==0 and rc2==0,
      'deterministic_twice':cmds1==cmds2,
      'no_learning_commands':all(':meow' not in x and ':dual' not in x for x in lines),
      'closure_load':l1=={'facts':len(co['facts']),'rules':len(co['axioms'])-len(co['facts']),'axioms':len(co['axioms'])},
      'theory_has_existential_var':co['existential'] is True,
      'query_ancestor_ad_exact':o_ad==q_ad,
      'query_ancestor_ac_exact':o_ac==q_ac,
      'query_ad_order_invariant':o_ad['integral']==o_ad['integral_rev'],
      'query_ad_single_order_sensitive':o_ad['single']!=o_ad['single_rev'],
      'credit_ancestor_ad_exact':(o_cr.get('n')==cr_ad['n'] and o_cr.get('whole')==cr_ad['whole']
           and o_cr.get('retract')==cr_ad['retract'] and o_cr.get('shapley')==cr_ad['shapley']
           and o_cr.get('shapley_sum')==cr_ad['shapley_sum'] and o_cr.get('mobius')==cr_ad['mobius']
           and o_cr.get('ids')==co['axioms']),
      'credit_shapley_invariant':o_cr.get('shapley_sum')==math.factorial(len(co['axioms']))*o_cr.get('whole',-1),
      'retract_counts':o_ret=={'id':'f_bd','facts':ret_o['facts'],'rules':ret_o['rules'],'axioms':ret_o['axioms']},
      'retract_query_exact':o_retq is not None and o_retq['proofs']==ret_o['proofs'] and o_retq['integral']==ret_o['integral'] and o_retq['weights']==ret_o['weights'] and o_retq['verified']==ret_o['verified'],
      'fo_load':l3=={'facts':len(fo['facts']),'rules':len(fo['axioms'])-len(fo['facts']),'axioms':len(fo['axioms'])},
      'fo_risk_compat':o_risk==q_risk,
    }
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0666','closure_theory':str(CLOSURE),'fo_theory':str(FO),
         'grounded_rule_count':len(co['rules']),'timing':{'run1':t1,'run2':t2},
         'oracle':{'ancestor_ad':q_ad,'ancestor_ac':q_ac,'credit_ancestor_ad':cr_ad,
                   'retract':ret_o,'fo_risk':q_risk},
         'observed':{'load1':l1,'query_ad':o_ad,'query_ac':o_ac,'credit':o_cr,
                     'load2':l2,'retract':o_ret,'retract_q':o_retq,'load3':l3,'risk':o_risk},
         'checks':checks,'pass':ok}
    (OUT/'proof_integral_closure_audit.json').write_text(json.dumps(res,indent=2))
    print('PCL ancestor a d',o_ad)
    print('PCL ancestor a c',o_ac)
    print('PCL credit whole',o_cr.get('whole'),'shapley_sum',o_cr.get('shapley_sum'))
    print('PCL retract',o_ret,o_retq)
    print('PCL fo risk',o_risk)
    print('PCL checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-PROOF-INTEGRAL-EXISTENTIAL','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
