#!/usr/bin/env python3
"""G-DLM-MEOW-SENTENCE-INTEGRAL: sentence-axiom proof integral over Meow state."""
import itertools, json, math, os, re, subprocess, sys, time
from pathlib import Path
from collections import Counter, defaultdict
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
STATE='/research/dlm_v0.0646/out/dual_state_B.l'
TRAIN=ROOT/'data/meow_train_3000.tsv'

def words(s): return re.findall(r'[a-z0-9]+',s.lower())
def unique(xs):
    out=[]
    for x in xs:
        if x not in out: out.append(x)
    return out
def split_sentences(s):
    ls=s.lower(); out=[]; st=0
    for i,ch in enumerate(ls):
        if ch in '.?!':
            part=ls[st:i].strip()
            if part: out.append(part+ch)
            st=i+1
    part=ls[st:].strip()
    if part: out.append(part+'.')
    return out

def load_meow():
    cats=[]; cue={}; totals={}; sent_order=defaultdict(list); sent_cnt=Counter()
    for line in TRAIN.read_text().splitlines():
        if not line.strip(): continue
        f=line.split('\t')
        if len(f)<3: continue
        inp,out,cat=f[0],f[1],f[2]
        if cat not in cats: cats.append(cat)
        for w in unique(words(inp)):
            cue[(cat,w)]=cue.get((cat,w),0)+1
        for s in split_sentences(out):
            if s not in sent_order[cat]: sent_order[cat].append(s)
            sent_cnt[(cat,s)]+=1
    for w in {w for (_,w) in cue}:
        totals[w]=sum(cue.get((c,w),0) for c in cats)
    top_sent={}
    for c in cats:
        best=''; bestn=0
        for s in sent_order[c]:
            n=sent_cnt[(c,s)]
            if n>bestn: best=s; bestn=n
        top_sent[c]=(best,bestn)
    return cats,cue,totals,top_sent

def classify(cats,cue,totals,prompt):
    ws=unique(words(prompt)); scores={}
    for c in cats:
        sc=0
        for w in ws:
            cc=cue.get((c,w),0)
            if cc>0: sc+=cc*1000//totals[w]
        scores[c]=sc
    best=max(cats,key=lambda c:(scores[c],-cats.index(c)))
    return best,scores[best],scores

def build_theory(cat,mode,prompt,cue,totals,top_sent,sentence_layer=False):
    pos=[w for w in unique(words(prompt)) if cue.get((cat,w),0)>0]
    facts=[]; rules=[]; axioms=[]
    for w in pos:
        fid='f_'+w; facts.append((fid,'w_'+w,1)); axioms.append(fid)
    for w in pos:
        cc=cue[(cat,w)]; tot=totals[w]
        wgt=cc if mode=='raw' else cc*1000//tot
        rid='r_'+w; rules.append((rid,cat,wgt,['w_'+w])); axioms.append(rid)
    support=0
    if sentence_layer:
        _,support=top_sent[cat]
        if support>0:
            rules.append(('s_top','ans',support,[cat])); axioms.append('s_top')
    return facts,rules,axioms,support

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
        for combo in itertools.product(*lists): out.append(('pr',idx,w,combo))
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
            'shapley_sum':sum(shap),'mobius':mob}
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=180,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def parse_cmds(out):
    return re.findall(r'@@CMD \((pint(?:meowsent|meow|query|credit|retract)[^\n]*?)\)@@',out)
def parse_sent(cmd):
    p=cmd.split(' ',1)[1].split('|'); return {'cat':p[0],'mode':p[1],'facts':int(p[2]),
        'rules':int(p[3]),'axioms':int(p[4]),'support':int(p[5])}
def parse_query(cmd):
    p=cmd[10:].split('|'); return {'goal':p[1],'proofs':int(p[2]),'integral':int(p[3]),
        'single':int(p[4]),'single_rev':int(p[5]),'integral_rev':int(p[6]),
        'verified':int(p[7]),'weights':sorted(int(x) for x in p[8].split('=',1)[1].split(',') if x)}
def parse_credit(cmd):
    p=cmd[11:].split('|'); d={'goal':p[1],'n':int(p[2]),'whole':int(p[3])}
    for part in p[4:]:
        k,_,v=part.partition('=')
        d[k]=v.split(',') if k=='ids' else ([int(x) for x in v.split(',') if x] if v else [])
    d['shapley_sum']=sum(d['shapley'])
    return d
def parse_retract(cmd):
    p=cmd[12:].split('|'); return {'id':p[0],'facts':int(p[1]),'rules':int(p[2]),'axioms':int(p[3])}

def main():
    cats,cue,totals,top_sent=load_meow()
    prompt='you look comfortable'
    pred,top_score,scores=classify(cats,cue,totals,prompt)
    raw_scores={c:sum(cue.get((c,w),0) for w in unique(words(prompt))) for c in cats}
    raw_top=max(cats,key=lambda c:(raw_scores[c],-cats.index(c)))
    sys.path.insert(0,'/research/MeowLLM'); from meow.eval_cases import EVAL_PROMPTS
    agg={'indom':0,'raw_ok':0,'norm_ok':0,'diff':0}
    for p,gold in EVAL_PROMPTS:
        if gold=='hard_negative': continue
        agg['indom']+=1; pr,_,_=classify(cats,cue,totals,p); agg['norm_ok']+=int(pr==gold)
        ws=unique(words(p)); rs={c:sum(cue.get((c,w),0) for w in ws) for c in cats}
        rt=max(cats,key=lambda c:(rs[c],-cats.index(c))); agg['raw_ok']+=int(rt==gold)
        agg['diff']+=int(rt!=pr)
    specs=[]
    def add_spec(name,cat,mode,prompt_text,do_credit=False):
        facts,rules,axioms,support=build_theory(cat,mode,prompt_text,cue,totals,top_sent,True)
        ws,total=integral('ans',facts,rules)
        qo={'weights':ws,'integral':total,'proofs':len(ws),'verified':len(ws),
            'single':first_weight('ans',facts,rules),
            'single_rev':first_weight('ans',facts,list(reversed(rules))),
            'integral_rev':integral('ans',facts,list(reversed(rules)))[1]}
        co=credits('ans',facts,rules,axioms) if do_credit else None
        specs.append({'name':name,'cat':cat,'mode':mode,'prompt':prompt_text,
            'facts':len(facts),'rules':len(rules),'axioms':axioms,'support':support,
            'q':qo,'credit':co})
    add_spec('naps_norm_sent','naps','norm',prompt,do_credit=True)
    rain_prompt='it just started raining hard'
    add_spec('rain_norm_sent','rain','norm',rain_prompt)
    # retraction oracle after removing f_look from naps sentence theory
    f0,r0,a0,s0=build_theory('naps','norm',prompt,cue,totals,top_sent,True)
    mask=(1<<len(a0))-1-(1<<a0.index('f_look'))
    rf,rr=active_subset(mask,f0,r0,a0)
    rws,rws_sum=integral('ans',rf,rr)
    ret_after_cue={'facts':len(rf),'rules':len(rr),'axioms':len(rf)+len(rr),
                   'weights':rws,'integral':rws_sum,'proofs':len(rws),'verified':len(rws)}
    sf0,sr0=active_subset((1<<len(a0))-1-(1<<a0.index('s_top')),f0,r0,a0)
    sws,ssum=integral('ans',sf0,sr0)
    ret_after_sent={'facts':len(sf0),'rules':len(sr0),'axioms':len(sf0)+len(sr0),
                    'proofs':len(sws),'integral':ssum}
    lines=[f':load {STATE}']
    for sp in specs:
        lines.append(f":pintmeowsent {sp['cat']} {sp['mode']} {sp['prompt']}")
        lines.append(':pintquery ans')
        if sp['credit'] is not None: lines.append(':pintcredit ans')
    # retract cue on fresh sentence theory
    lines += [f":pintmeowsent naps norm {prompt}",':pintretract f_look',':pintquery ans']
    # retract sentence rule on fresh sentence theory
    lines += [f":pintmeowsent naps norm {prompt}",':pintretract s_top',':pintquery ans']
    # absent category still has sentence rule but no cue proof
    lines += [f":pintmeowsent vacuum norm {prompt}",':pintquery ans',f":meowask {prompt}"]
    for p0,g0 in EVAL_PROMPTS: lines.append(f":meowask {p0}")
    rc1,out1,t1=run_repl(lines); rc2,out2,t2=run_repl(lines)
    cmds1=parse_cmds(out1); cmds2=parse_cmds(out2)
    seq=[]
    for c in cmds1:
        if c.startswith('pintmeowsent '): seq.append(('s',parse_sent(c)))
        elif c.startswith('pintquery '): seq.append(('q',parse_query(c)))
        elif c.startswith('pintcredit '): seq.append(('c',parse_credit(c)))
        elif c.startswith('pintretract '): seq.append(('r',parse_retract(c)))
    idx=0
    def expect(kind):
        nonlocal idx
        while idx<len(seq) and seq[idx][0]!=kind: idx+=1
        v=seq[idx][1] if idx<len(seq) else None; idx+=1; return v
    for sp in specs:
        sp['maru_sent']=expect('s'); sp['maru_q']=expect('q')
        sp['maru_credit']=expect('c') if sp['credit'] is not None else None
    retcue_sent=expect('s'); retcue_r=expect('r'); retcue_q=expect('q')
    retsent_sent=expect('s'); retsent_r=expect('r'); retsent_q=expect('q')
    vac_sent=expect('s'); vac_q=expect('q')
    meowalls=re.findall(r'@@CMD \(meowask ([^\n]*?)\)@@',out1)
    meowask=meowalls[0] if meowalls else ''
    checks={}
    checks['rc0']=rc1==0 and rc2==0
    checks['deterministic_twice']=cmds1==cmds2
    checks['no_learning_commands']=all(':meowingest' not in x and ':meowfit' not in x and ':dualcodelearn' not in x and ':dualtemplearn' not in x for x in lines)
    checks['meowask_top']=meowask.startswith(f'{pred}|{top_score}|')
    exp_meow=[]
    for p0,g0 in EVAL_PROMPTS:
        pc,ps,_=classify(cats,cue,totals,p0); exp_meow.append((pc,ps))
    got_meow=[]
    for txt in meowalls:
        pp=txt.split('|')
        got_meow.append((pp[0],int(pp[1])) if len(pp)>=2 else ('',-1))
    checks['meowask_38_unchanged']=len(meowalls)==len(EVAL_PROMPTS)+1 and got_meow[0]==(pred,top_score) and got_meow[1:]==exp_meow
    checks['aggregate_oracle']=agg['indom']>0 and agg['norm_ok']>agg['raw_ok'] and agg['diff']>0 and raw_top!=pred
    checks['top_sentence_naps_support']=specs[0]['support']==top_sent['naps'][1] and specs[0]['support']>0
    checks['top_sentence_rain_support']=specs[1]['support']==top_sent['rain'][1] and specs[1]['support']>0
    for sp in specs:
        mo=sp['q']; mq=sp['maru_q']; ms=sp['maru_sent']
        ok_s=(ms is not None and ms['cat']==sp['cat'] and ms['mode']==sp['mode']
              and ms['support']==sp['support'] and ms['axioms']==len(sp['axioms'])
              and ms['facts']==sp['facts'] and ms['rules']==sp['rules'])
        checks[f"{sp['name']}_sent_meta"]=ok_s
        ok_q=(mq is not None and mq['proofs']==mo['proofs'] and mq['integral']==mo['integral']
              and mq['weights']==mo['weights'] and mq['single']==mo['single']
              and mq['single_rev']==mo['single_rev'] and mq['integral_rev']==mo['integral_rev']
              and mq['verified']==mo['verified'])
        checks[f"{sp['name']}_query_exact"]=ok_q
        checks[f"{sp['name']}_integral_chain"]=mq is not None and mq['integral']==sp['support']*integral(sp['cat'],
            *build_theory(sp['cat'],sp['mode'],sp['prompt'],cue,totals,top_sent,False)[:2])[1] if sp['cat'] in cats else False
        if sp['credit'] is not None:
            co=sp['credit']; cm=sp['maru_credit']
            ok_c=(cm is not None and cm['n']==co['n'] and cm['whole']==co['whole']
                  and cm['retract']==co['retract'] and cm['shapley']==co['shapley']
                  and cm['shapley_sum']==co['shapley_sum'] and cm['mobius']==co['mobius']
                  and cm['ids']==sp['axioms'])
            checks[f"{sp['name']}_credit_exact"]=ok_c
            checks[f"{sp['name']}_shapley_invariant"]=cm is not None and sum(cm['shapley'])==math.factorial(cm['n'])*cm['whole']
            checks[f"{sp['name']}_sentence_retract_max"]=cm is not None and co['retract'][-1]==co['whole']
    checks['retract_cue_counts']=retcue_sent is not None and retcue_r is not None and retcue_r['id']=='f_look' and retcue_r['facts']==ret_after_cue['facts'] and retcue_r['rules']==ret_after_cue['rules'] and retcue_r['axioms']==ret_after_cue['axioms']
    checks['retract_cue_query']=retcue_q is not None and retcue_q['proofs']==ret_after_cue['proofs'] and retcue_q['integral']==ret_after_cue['integral'] and retcue_q['weights']==ret_after_cue['weights'] and retcue_q['verified']==ret_after_cue['verified']
    checks['retract_sent_counts']=retsent_sent is not None and retsent_r is not None and retsent_r['id']=='s_top' and retsent_r['facts']==ret_after_sent['facts'] and retsent_r['rules']==ret_after_sent['rules'] and retsent_r['axioms']==ret_after_sent['axioms']
    checks['retract_sent_query_zero']=retsent_q is not None and retsent_q['proofs']==ret_after_sent['proofs'] and retsent_q['integral']==ret_after_sent['integral'] and retsent_q['integral']==0
    checks['vacuum_sentence_zero']=vac_sent is not None and vac_q is not None and vac_q['proofs']==0 and vac_q['integral']==0
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0664','state':STATE,'train':str(TRAIN),'timing':{'run1':t1,'run2':t2},
         'prompt':prompt,'meowask':meowask,'oracle_ind':{'pred':pred,'score':top_score,'raw_top':raw_top,'raw_top_score':raw_scores[raw_top]},
         'top_sentences':{k:list(v) for k,v in top_sent.items()},'aggregate_oracle':agg,
         'specs':[{k:v for k,v in sp.items()} for sp in specs],
         'retract_cue':{'oracle':ret_after_cue,'line':retcue_r,'q':retcue_q},
         'retract_sent':{'oracle':ret_after_sent,'line':retsent_r,'q':retsent_q},
         'vacuum':{'sent':vac_sent,'q':vac_q},'checks':checks,'pass':ok}
    (OUT/'meow_sentence_proof_audit.json').write_text(json.dumps(res,indent=2))
    print('MSP meowask',meowask)
    for sp in specs:
        print('MSP',sp['name'],'support',sp['support'],'q',sp['maru_q'])
    print('MSP retract_cue',retcue_r,retcue_q,'retract_sent',retsent_r,retsent_q)
    print('MSP checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-MEOW-SENTENCE-INTEGRAL','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
