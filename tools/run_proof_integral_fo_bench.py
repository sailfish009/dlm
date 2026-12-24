#!/usr/bin/env python3
"""G-DLM-PROOF-INTEGRAL-FO: quantified Horn proof integral vs independent oracle."""
import itertools, json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
FO=ROOT/'data/proof_integral_fo_theory.tsv'
GROUND=ROOT/'data/proof_integral_theory.tsv'

def parse_term(t):
    return ('var',t[1:]) if t.startswith('?') else t
def parse_atom(s):
    toks=s.split()
    return (toks[0],tuple(parse_term(x) for x in toks[1:]))
def is_var(x): return isinstance(x,tuple) and len(x)==2 and x[0]=='var'
def walk(t,s):
    while is_var(t) and t in s: t=s[t]
    return t
def unify(a,b,s):
    a=walk(a,s); b=walk(b,s)
    if a==b: return s
    if is_var(a):
        if b in s: return None
        s2=dict(s); s2[a]=b; return s2
    if is_var(b):
        if a in s: return None
        s2=dict(s); s2[b]=a; return s2
    return None
def unify_atom(a,b,s):
    if a[0]!=b[0] or len(a[1])!=len(b[1]): return None
    cur=dict(s)
    for x,y in zip(a[1],b[1]):
        cur=unify(x,y,cur)
        if cur is None: return None
    return cur
def subst_atom(a,s):
    return (a[0],tuple(walk(x,s) for x in a[1]))
def ground(a): return all(not is_var(x) for x in a[1])
def parse_theory(path):
    facts=[]; rules=[]; axioms=[]
    for raw in path.read_text().splitlines():
        line=raw.strip()
        if not line or line.startswith('#'): continue
        f=[x.strip() for x in line.split('\t')]
        if f[0]=='F' and len(f)>=4:
            facts.append((f[1],parse_atom(f[2]),int(f[3]))); axioms.append(f[1])
        elif f[0]=='R' and len(f)>=5:
            b=f[4]
            body=[parse_atom(x) for x in (b.split(';') if ';' in b else b.split()) if x.strip()]
            rules.append((f[1],parse_atom(f[2]),int(f[3]),body)); axioms.append(f[1])
    return facts,rules,axioms
def proof_weights(goal,facts,rules,path=(),depth=12):
    if depth<=0 or goal in path: return []
    out=[]
    for fid,atom,w in facts:
        if atom==goal: out.append(w)
    path2=path+(goal,)
    for rid,head,w,body in rules:
        s0=unify_atom(head,goal,{})
        if s0 is None: continue
        bs=[subst_atom(a,s0) for a in body]
        if any(not ground(b) for b in bs): continue
        lists=[proof_weights(b,facts,rules,path2,depth-1) for b in bs]
        if any(not x for x in lists): continue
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
        s0=unify_atom(head,goal,{})
        if s0 is None: continue
        bs=[subst_atom(a,s0) for a in body]
        if any(not ground(b) for b in bs): continue
        prod=w; ok=True
        for b in bs:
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
    f=cmd.split(' ',1)[1].split('|')
    goal=f[1]; p=f[2:]
    return {'goal':goal,'proofs':int(p[0]),'integral':int(p[1]),
        'single':int(p[2]),'single_rev':int(p[3]),'integral_rev':int(p[4]),
        'verified':int(p[5]),'weights':sorted(int(x) for x in p[6].split('=',1)[1].split(',') if x)}
def parse_credit(cmd):
    f=cmd.split(' ',1)[1].split('|')
    d={'goal':f[1],'n':int(f[2]),'whole':int(f[3])}
    for part in f[4:]:
        k,_,v=part.partition('=')
        d[k]=v.split(',') if k=='ids' else ([int(x) for x in v.split(',') if x] if v else [])
    d['shapley_sum']=sum(d['shapley'])
    return d
def parse_retract(cmd):
    body=cmd.split(' ',1)[1]; p=body.split('|'); return {'id':p[0],'facts':int(p[1]),'rules':int(p[2]),'axioms':int(p[3])}

def main():
    facts,rules,axioms=parse_theory(FO)
    gf,gr,ga=parse_theory(GROUND)
    goals=['risk alice','hazard alice','risk bob']
    qo={}
    for g in goals:
        atom=parse_atom(g)
        ws,total=integral(atom,facts,rules)
        qo[g]={'goal':g,'weights':ws,'integral':total,'proofs':len(ws),'verified':len(ws),
               'single':first_weight(atom,facts,rules),
               'single_rev':first_weight(atom,facts,list(reversed(rules))),
               'integral_rev':integral(atom,facts,list(reversed(rules)))[1]}
    co={'risk alice':credits(parse_atom('risk alice'),facts,rules,axioms),
        'hazard alice':credits(parse_atom('hazard alice'),facts,rules,axioms)}
    # retraction f_exp
    mask=(1<<len(axioms))-1-(1<<axioms.index('f_exp'))
    rf,rr=active_subset(mask,facts,rules,axioms)
    rws,rt=integral(parse_atom('risk alice'),rf,rr)
    ret_o={'id':'f_exp','facts':len(rf),'rules':len(rr),'axioms':len(rf)+len(rr),
           'weights':rws,'integral':rt,'proofs':len(rws),'verified':len(rws)}
    # ground compatibility oracle
    gw,gt=integral(parse_atom('e'),gf,gr)
    gq={'goal':'e','weights':gw,'integral':gt,'proofs':len(gw),'verified':len(gw),
        'single':first_weight(parse_atom('e'),gf,gr),
        'single_rev':first_weight(parse_atom('e'),gf,list(reversed(gr))),
        'integral_rev':integral(parse_atom('e'),gf,list(reversed(gr)))[1]}
    lines=[f':pintload {FO}']
    for g in goals:
        lines.append(f':pintquery {g}')
        if g in co: lines.append(f':pintcredit {g}')
    lines += [f':pintload {FO}',':pintretract f_exp',':pintquery risk alice',
              f':pintload {GROUND}',':pintquery e']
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
    loads=[]; queries={}; obs_credits={}; retract_line=None; retract_q=None; ground_load=None; ground_q=None
    first_load=expect('l'); loads.append(first_load)
    for g in goals:
        queries[g]=expect('q')
        if g in co: obs_credits[g]=expect('c')
    second_load=expect('l'); retract_line=expect('r'); retract_q=expect('q')
    ground_load=expect('l'); ground_q=expect('q')
    checks={
      'rc0':rc1==0 and rc2==0,
      'deterministic_twice':cmds1==cmds2,
      'no_learning_commands':all(':meow' not in x and ':dual' not in x for x in lines),
      'fo_load':first_load=={'facts':len(facts),'rules':len(rules),'axioms':len(axioms)},
      'ground_load':ground_load=={'facts':len(gf),'rules':len(gr),'axioms':len(ga)},
    }
    for g in goals:
        checks[f'query_{g}_exact']=queries.get(g)==qo[g]
        if g=='risk bob': checks['query_absent_zero']=queries[g]['proofs']==0 and queries[g]['integral']==0
    checks['risk_order_invariant']=queries['risk alice']['integral']==queries['risk alice']['integral_rev']
    checks['risk_single_order_sensitive']=queries['risk alice']['single']!=queries['risk alice']['single_rev']
    checks['hazard_order_invariant']=queries['hazard alice']['integral']==queries['hazard alice']['integral_rev']
    for g in co:
        cm=obs_credits.get(g,{}); oo=co[g]
        ok=(cm.get('n')==oo['n'] and cm.get('whole')==oo['whole'] and cm.get('retract')==oo['retract']
            and cm.get('shapley')==oo['shapley'] and cm.get('shapley_sum')==oo['shapley_sum']
            and cm.get('mobius')==oo['mobius'] and cm.get('ids')==axioms)
        checks[f'credit_{g}_exact']=ok
        checks[f'credit_{g}_invariant']=cm.get('shapley_sum')==math.factorial(len(axioms))*cm.get('whole',-1)
    checks['retract_counts']=retract_line=={'id':'f_exp','facts':ret_o['facts'],'rules':ret_o['rules'],'axioms':ret_o['axioms']}
    checks['retract_query_exact']=retract_q is not None and retract_q['proofs']==ret_o['proofs'] and retract_q['integral']==ret_o['integral'] and retract_q['weights']==ret_o['weights'] and retract_q['verified']==ret_o['verified']
    checks['ground_query_e_exact']=ground_q==gq
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0665','fo_theory':str(FO),'ground_theory':str(GROUND),
         'timing':{'run1':t1,'run2':t2},'oracle':{'queries':qo,'credits':co,'retract':ret_o,'ground_query':gq},
         'observed':{'load_fo':first_load,'queries':queries,'credits':obs_credits,'retract':retract_line,'retract_q':retract_q,'ground_load':ground_load,'ground_q':ground_q},
         'checks':checks,'pass':ok}
    (OUT/'proof_integral_fo_audit.json').write_text(json.dumps(res,indent=2))
    print('PFO risk alice',queries.get('risk alice'))
    print('PFO hazard alice',queries.get('hazard alice'))
    print('PFO retract',retract_line,retract_q)
    print('PFO ground e',ground_q)
    print('PFO checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-PROOF-INTEGRAL-FO','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
