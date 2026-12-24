#!/usr/bin/env python3
"""G-DLM-MEOW-PROOF-INTEGRAL: learned Meow cue axioms vs proof integral."""
import itertools, json, math, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
STATE='/research/dlm_v0.0646/out/dual_state_B.l'
TRAIN=ROOT/'data/meow_train_3000.tsv'

def words(s):
    return re.findall(r'[a-z0-9]+',s.lower())
def unique(xs):
    out=[]
    for x in xs:
        if x not in out: out.append(x)
    return out

def load_meow():
    cats=[]; cue={}; totals={}
    for line in TRAIN.read_text().splitlines():
        if not line.strip(): continue
        f=line.split('\t')
        if len(f)<3: continue
        inp,out,cat=f[0],f[1],f[2]
        if cat not in cats: cats.append(cat)
        for w in unique(words(inp)):
            cue[(cat,w)]=cue.get((cat,w),0)+1
    # md-cue-total sums cue counts over cats
    allkeys={w for (c,w) in cue}
    for w in allkeys:
        totals[w]=sum(cue.get((c,w),0) for c in cats)
    return cats,cue,totals

def classify(cats,cue,totals,prompt):
    ws=unique(words(prompt)); scores={}
    for c in cats:
        sc=0
        for w in ws:
            cc=cue.get((c,w),0)
            if cc>0:
                sc+=cc*1000//totals[w]
        scores[c]=sc
    best=max(cats,key=lambda c:(scores[c],-cats.index(c)))
    return best,scores[best],scores

def build_theory(cat,mode,prompt,cue,totals):
    pos=[w for w in unique(words(prompt)) if cue.get((cat,w),0)>0]
    facts=[]; rules=[]; axioms=[]
    for w in pos:
        fid='f_'+w; facts.append((fid,'w_'+w,1)); axioms.append(fid)
    for w in pos:
        cc=cue[(cat,w)]; tot=totals[w]
        wgt=cc if mode=='raw' else cc*1000//tot
        rid='r_'+w; rules.append((rid,cat,wgt,['w_'+w])); axioms.append(rid)
    return facts,rules,axioms

def all_proofs(goal,facts,rules,path=(),depth=12):
    if depth<=0 or goal in path: return []
    out=[]
    for fid,atom,w in facts:
        if atom==goal: out.append(('given',fid,w))
    path2=path+(goal,)
    for idx,(rid,head,w,body) in enumerate(rules):
        if head!=goal: continue
        lists=[all_proofs(b,facts,rules,path2,depth-1) for b in body]
        if any(not x for x in lists): continue
        for combo in itertools.product(*lists):
            out.append(('pr',idx,w,combo))
    return out

def pweight(p):
    if p[0]=='given': return p[2]
    v=p[2]
    for k in p[3]: v*=pweight(k)
    return v

def integral(goal,facts,rules):
    ws=sorted(pweight(p) for p in all_proofs(goal,facts,rules))
    return ws,sum(ws)

def first_weight(goal,facts,rules):
    ps=all_proofs(goal,facts,rules)
    return pweight(ps[0]) if ps else 0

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
            'shapley_sum':sum(shap),'mobius':mob,'values':vals}

def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=180,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)

def parse_cmds(out):
    return re.findall(r'@@CMD \((pint(?:meow|query|credit|retract|load|status)[^\n]*?)\)@@',out)
def parse_meow(cmd):
    p=cmd.replace('pintmeow ','').split('|'); return {'cat':p[0],'mode':p[1],'words':int(p[2]),'facts':int(p[3]),'rules':int(p[4]),'axioms':int(p[5])}
def parse_query(cmd):
    p=cmd[10:].split('|'); return {'goal':p[1],'proofs':int(p[2]),'integral':int(p[3]),'single':int(p[4]),
        'single_rev':int(p[5]),'integral_rev':int(p[6]),'verified':int(p[7]),
        'weights':sorted(int(x) for x in p[8].split('=',1)[1].split(',') if x)}
def parse_credit(cmd):
    p=cmd[11:].split('|'); d={'goal':p[1],'n':int(p[2]),'whole':int(p[3])}
    for part in p[4:]:
        k,_,v=part.partition('=')
        d[k]=v.split(',') if k=='ids' else ([int(x) for x in v.split(',') if x] if v else [])
    d['shapley_sum']=sum(d['shapley']) if 'shapley' in d else 0
    return d
def parse_retract(cmd):
    p=cmd[12:].split('|'); return {'id':p[0],'facts':int(p[1]),'rules':int(p[2]),'axioms':int(p[3])}

def main():
    cats,cue,totals=load_meow()
    prompt='you look comfortable'
    mp=['naps','being_picked_up']
    clas={}
    for c in mp: clas[c]=build_theory(c,'norm',prompt,cue,totals)
    # oracle query/credit specs
    specs=[]
    def add_spec(name,cat,mode,prompt_text,do_credit=False):
        facts,rules,axioms=build_theory(cat,mode,prompt_text,cue,totals)
        ws,total=integral(cat,facts,rules)
        qo={'weights':ws,'integral':total,'proofs':len(ws),'verified':len(ws),
            'single':first_weight(cat,facts,rules),
            'single_rev':first_weight(cat,facts,list(reversed(rules))),
            'integral_rev':integral(cat,facts,list(reversed(rules)))[1]}
        co=credits(cat,facts,rules,axioms) if do_credit else None
        specs.append({'name':name,'cat':cat,'mode':mode,'prompt':prompt_text,
                      'facts':len(facts),'rules':len(rules),'axioms':axioms,
                      'q':qo,'credit':co})
    add_spec('naps_raw','naps','raw',prompt)
    add_spec('naps_norm','naps','norm',prompt,do_credit=True)
    add_spec('bp_raw','being_picked_up','raw',prompt)
    add_spec('bp_norm','being_picked_up','norm',prompt)
    rain_prompt='it just started raining hard'
    add_spec('rain_norm','rain','norm',rain_prompt,do_credit=True)
    spray_cat='vacuum'; sp_f,sp_r,sp_a=build_theory(spray_cat,'norm',prompt,cue,totals)
    sp_q={'weights':[],'integral':0,'proofs':0,'verified':0,'single':0,'single_rev':0,'integral_rev':0}
    # oracle inductive top and aggregate raw/norm stats
    pred,top_score,scores=classify(cats,cue,totals,prompt)
    raw_scores={c:sum(cue.get((c,w),0) for w in unique(words(prompt))) for c in cats}
    raw_top=max(cats,key=lambda c:(raw_scores[c],-cats.index(c)))
    eq_categories=list(cats)
    # aggregate over the 38 saved prompts file? use Meow EVAL_PROMPTS via data? import package
    sys.path.insert(0,'/research/MeowLLM')
    from meow.eval_cases import EVAL_PROMPTS
    agg={'indom':0,'raw_ok':0,'norm_ok':0,'diff':0}
    for p,gold in EVAL_PROMPTS:
        if gold=='hard_negative': continue
        agg['indom']+=1
        pr,sc,ss=classify(cats,cue,totals,p); agg['norm_ok']+=int(pr==gold)
        ws=unique(words(p)); rs={c:sum(cue.get((c,w),0) for w in ws) for c in cats}
        rt=max(cats,key=lambda c:(rs[c],-cats.index(c))); agg['raw_ok']+=int(rt==gold)
        agg['diff']+=int(rt!=pr)
    # reload after retract; test retraction on naps norm
    ret_facts,ret_rules=active_subset((1<<len(specs[1]['axioms']))-1-(1<<specs[1]['axioms'].index('f_look')),
        *build_theory('naps','norm',prompt,cue,totals)[:2], specs[1]['axioms'])
    ret_ws,ret_total=integral('naps',ret_facts,ret_rules)
    ret_o={'id':'f_look','facts':len(ret_facts),'rules':len(ret_rules),'axioms':len(ret_facts)+len(ret_rules),
           'query':{'weights':ret_ws,'integral':ret_total,'proofs':len(ret_ws),'verified':len(ret_ws)}}
    lines=[f':load {STATE}']
    for sp in specs:
        lines.append(f":pintmeow {sp['cat']} {sp['mode']} {sp['prompt']}")
        lines.append(f":pintquery {sp['cat']}")
        if sp['credit'] is not None:
            lines.append(f":pintcredit {sp['cat']}")
    lines += [f":pintmeow {spray_cat} norm {prompt}",f":pintquery {spray_cat}",
              f":pintmeow naps norm {prompt}",':pintretract f_look',':pintquery naps',
              f":meowask {prompt}"]
    rc1,out1,t1=run_repl(lines)
    rc2,out2,t2=run_repl(lines)
    cmds1=parse_cmds(out1); cmds2=parse_cmds(out2)
    parsed_naps_raw=None; parsed_naps_norm=None; parsed_bp_raw=None; parsed_bp_norm=None
    parsed_rain=None; credit_naps=None; credit_rain=None
    parsed_spray=None; parsed_retract=None; parsed_retract_q=None
    # parse ordered dialogue
    idx=0
    def nextq(goal):
        nonlocal idx
        # scan forward to matching query; parser output order matches commands
        return None
    cmd=cmds1
    # Because queries repeat goal names, consume in order
    qi=0; ci=0
    seq=[]
    for c in cmd:
        if c.startswith('pintmeow '): seq.append(('meow',parse_meow(c)))
        elif c.startswith('pintquery '): seq.append(('q',parse_query(c)))
        elif c.startswith('pintcredit '): seq.append(('c',parse_credit(c)))
        elif c.startswith('pintretract '): seq.append(('r',parse_retract(c)))
    idx=0
    def expect(kind):
        nonlocal idx
        while idx<len(seq) and seq[idx][0]!=kind: idx+=1
        v=seq[idx][1] if idx<len(seq) else None; idx+=1; return v
    # first four specs
    meow_objs=[]
    for sp in specs:
        meow_objs.append(expect('meow'))
        qo=expect('q')
        co=expect('c') if sp['credit'] is not None else None
        sp['maru_meow']=meow_objs[-1]; sp['maru_q']=qo; sp['maru_credit']=co
    spray_meow=expect('meow'); parsed_spray=expect('q')
    ret_meow=expect('meow'); parsed_retract=expect('r'); parsed_retract_q=expect('q')
    # meowask is not pint so parse from stdout separately
    m=re.search(r'@@CMD \(meowask ([^\n]*?)\)@@',out1)
    meowask=m.group(1) if m else ''
    checks={}
    checks['rc0']=rc1==0 and rc2==0
    checks['deterministic_twice']=cmds1==cmds2
    checks['no_learning_commands']=all(':meowingest' not in x and ':meowfit' not in x and ':dualcodelearn' not in x and ':dualtemplearn' not in x for x in lines)
    checks['meowask_topscore']=meowask.startswith(f'{pred}|{top_score}|')
    checks['oracle_ind_top']=pred in cats and raw_top in cats and raw_top!=pred and raw_scores[raw_top]>raw_scores[pred] and top_score>0
    checks['aggregate_oracle']=agg['indom']>0 and agg['norm_ok']>agg['raw_ok'] and agg['diff']>0
    for sp in specs:
        mq=sp['maru_q']; mo=sp['q']; mc=sp['maru_meow']
        ok_m=(mc is not None and mc['cat']==sp['cat'] and mc['mode']==sp['mode']
              and mc['axioms']==len(sp['axioms']) and mc['facts']==sp['facts'] and mc['rules']==sp['rules'])
        checks[f"{sp['name']}_meow"]=ok_m
        ok_q=(mq is not None and mq['proofs']==mo['proofs'] and mq['integral']==mo['integral']
              and mq['weights']==mo['weights'] and mq['single']==mo['single']
              and mq['single_rev']==mo['single_rev'] and mq['integral_rev']==mo['integral_rev']
              and mq['verified']==mo['verified'])
        checks[f"{sp['name']}_query_exact"]=ok_q
        if sp['credit'] is not None:
            co=sp['credit']; cm=sp['maru_credit']
            ok_c=(cm is not None and cm['n']==co['n'] and cm['whole']==co['whole']
                  and cm['retract']==co['retract'] and cm['shapley']==co['shapley']
                  and cm['shapley_sum']==co['shapley_sum'] and cm['mobius']==co['mobius']
                  and cm['ids']==sp['axioms'])
            checks[f"{sp['name']}_credit_exact"]=ok_c
            checks[f"{sp['name']}_shapley_invariant"]=sum(cm['shapley'])==math.factorial(cm['n'])*cm['whole'] if cm else False
    checks['naps_norm_beats_bp_norm']=next(s['maru_q']['integral'] for s in specs if s['name']=='naps_norm') > next(s['maru_q']['integral'] for s in specs if s['name']=='bp_norm')
    checks['raw_top_differs']=next(s['maru_q']['integral'] for s in specs if s['name']=='bp_raw') > next(s['maru_q']['integral'] for s in specs if s['name']=='naps_raw')
    checks['norm_matches_inductive']=next(s['maru_q']['integral'] for s in specs if s['name']=='naps_norm')==top_score
    checks['rain_order_invariant']=next(s['maru_q'] for s in specs if s['name']=='rain_norm')['integral']==next(s['maru_q'] for s in specs if s['name']=='rain_norm')['integral_rev']
    checks['rain_single_order_sensitive']=next(s['maru_q'] for s in specs if s['name']=='rain_norm')['single']!=next(s['maru_q'] for s in specs if s['name']=='rain_norm')['single_rev']
    checks['vacuum_empty']=spray_meow is not None and spray_meow['axioms']==0 and parsed_spray is not None and parsed_spray['proofs']==0 and parsed_spray['integral']==0
    checks['retract_counts']=ret_meow is not None and ret_meow['cat']=='naps' and ret_meow['axioms']==4 and parsed_retract is not None and parsed_retract['id']=='f_look' and parsed_retract['facts']==1 and parsed_retract['rules']==2 and parsed_retract['axioms']==3
    checks['retract_query_exact']=parsed_retract_q is not None and parsed_retract_q['proofs']==ret_o['query']['proofs'] and parsed_retract_q['integral']==ret_o['query']['integral'] and parsed_retract_q['weights']==ret_o['query']['weights'] and parsed_retract_q['verified']==ret_o['query']['verified']
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0663','state':STATE,'train':str(TRAIN),'timing':{'run1':t1,'run2':t2},
         'prompt':prompt,'meowask':meowask,'oracle_ind':{'pred':pred,'score':top_score,'raw_top':raw_top,'raw_top_score':raw_scores[raw_top]},
         'aggregate_oracle':agg,'specs':[{k:v for k,v in sp.items() if k not in ('maru_meow','maru_q','maru_credit')} | {'maru_q':sp['maru_q'],'maru_meow':sp['maru_meow'],'maru_credit':sp['maru_credit']} for sp in specs],
         'spray':{'meow':spray_meow,'q':parsed_spray},'retract':{'meow':ret_meow,'line':parsed_retract,'q':parsed_retract_q,'oracle':ret_o},
         'checks':checks,'pass':ok}
    (OUT/'meow_proof_integral_audit.json').write_text(json.dumps(res,indent=2))
    print('MPI meowask',meowask)
    for sp in specs:
        print('MPI',sp['name'],'q',sp['maru_q'],'oracle',sp['q'],'credit_ok',checks.get(f"{sp['name']}_credit_exact"))
    print('MPI agg',agg)
    print('MPI checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-MEOW-PROOF-INTEGRAL','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
