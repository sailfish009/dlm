#!/usr/bin/env python3
"""G-DLM-MEOW-PROOF-RANK: full category proof-integral ranking in DLM REPL."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'));sys.path.insert(0,'/research/MeowLLM')
from maru_runtime import require_runtime, channel_files
from meow.eval_cases import EVAL_PROMPTS
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
STATE='/research/dlm_v0.0646/out/dual_state_B.l'
TRAIN=ROOT/'data/meow_train_3000.tsv'

def words(s): return re.findall(r'[a-z0-9]+',s.lower())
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
        for w in unique(words(inp)): cue[(cat,w)]=cue.get((cat,w),0)+1
    for w in {w for (_,w) in cue}:
        totals[w]=sum(cue.get((c,w),0) for c in cats)
    return cats,cue,totals
def scores(cats,cue,totals,prompt,mode):
    ws=unique(words(prompt)); out={}
    for c in cats:
        s=0
        for w in ws:
            cc=cue.get((c,w),0)
            if cc>0: s += cc if mode=='raw' else cc*1000//totals[w]
        out[c]=s
    order=sorted(cats,key=lambda c:(-out[c],cats.index(c)))
    return out,order[0],out[order[0]]
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=300,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def parse_rank(cmd):
    p=cmd.split('|')
    mode=p[0]; best=p[1]; sc=int(p[2])
    d={}
    if len(p)>3 and p[3]:
        for part in p[3].split(','):
            k,_,v=part.partition(':')
            d[k]=int(v)
    return {'mode':mode,'best':best,'score':sc,'scores':d}
def parse_meow(cmd):
    p=cmd.split('|'); return p[0],int(p[1]) if len(p)>1 and p[1].isdigit() else -1

def main():
    cats,cue,totals=load_meow()
    prompts=[(p,g) for p,g in EVAL_PROMPTS]
    lines=[f':load {STATE}']
    for p,g in prompts:
        lines.append(f':pintmeowrank norm {p}')
        lines.append(f':pintmeowrank raw {p}')
        lines.append(f':meowask {p}')
    # deterministic focal repeat (first two prompts, both modes)
    focal=prompts[:2]
    for p,g in focal:
        lines.append(f':pintmeowrank norm {p}')
        lines.append(f':pintmeowrank raw {p}')
    rc,out,el=run_repl(lines)
    ranks=[parse_rank(c) for c in re.findall(r'@@CMD \(pintmeowrank ([^\n]*?)\)@@',out)]
    meows=[parse_meow(c) for c in re.findall(r'@@CMD \(meowask ([^\n]*?)\)@@',out)]
    n=len(prompts)
    # first 2*n ranks belong to main loop, last 4 focal repeats
    main_ranks=ranks[:2*n]; focal_ranks=ranks[2*n:]
    checks={'rc0':rc==0,'rank_count':len(ranks)==2*n+4,'meow_count':len(meows)==n,
            'no_learning_commands':all(':meowingest' not in x and ':meowfit' not in x and ':dualcodelearn' not in x for x in lines)}
    norm_ok=raw_ok=ind_ok=0; indom=0; diff=0; mismatch=None
    rows=[]
    for i,(p,gold) in enumerate(prompts):
        nr=main_ranks[2*i]; rr=main_ranks[2*i+1]
        on,topn,sn=scores(cats,cue,totals,p,'norm')
        oraw,topr,sr=scores(cats,cue,totals,p,'raw')
        mn,mnsc=meows[i]
        if nr['mode']!='norm' or rr['mode']!='raw': mismatch=('mode',p)
        if nr['scores']!=on or nr['best']!=topn or nr['score']!=sn: mismatch=('norm',p)
        if rr['scores']!=oraw or rr['best']!=topr or rr['score']!=sr: mismatch=('raw',p)
        if (mn,mnsc)!=(topn,sn): mismatch=('meow',p,(mn,mnsc),(topn,sn))
        if gold!='hard_negative':
            indom+=1
            norm_ok+=int(nr['best']==gold); raw_ok+=int(rr['best']==gold)
            ind_ok+=int(mn==gold); diff+=int(nr['best']!=rr['best'])
        rows.append({'prompt':p,'gold':gold,'norm':nr,'raw':rr,'meowask':{'pred':mn,'score':mnsc},
                     'oracle_norm':{'best':topn,'score':sn},'oracle_raw':{'best':topr,'score':sr}})
    od=focal_ranks[0:2]; od2=focal_ranks[2:4]
    main_focal=main_ranks[:4]
    checks.update({
      'all_rank_scores_match_oracle':mismatch is None,
      'norm_matches_inductive_all_38':norm_ok==ind_ok and all(r['norm']['best']==r['meowask']['pred'] and r['norm']['score']==r['meowask']['score'] for r in rows),
      'norm_accuracy_ge_raw':norm_ok>raw_ok and diff>0,
      'norm_matches_oracle_accuracy':norm_ok==sum(1 for i,(p,g) in enumerate(prompts) if g!='hard_negative' and scores(cats,cue,totals,p,'norm')[1]==g),
      'raw_matches_oracle_accuracy':raw_ok==sum(1 for i,(p,g) in enumerate(prompts) if g!='hard_negative' and scores(cats,cue,totals,p,'raw')[1]==g),
      'focal_repeat_deterministic':len(focal_ranks)==4 and focal_ranks==main_focal,
    })
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0667','state':STATE,'timing':{'run':el},
         'counts':{'prompts':n,'ranks':len(ranks),'in_domain':indom,
                   'norm_ok':norm_ok,'raw_ok':raw_ok,'diff':diff,'inductive_ok':ind_ok},
         'mismatch':mismatch,'rows':rows,'checks':checks,'pass':ok}
    (OUT/'meow_rank_audit.json').write_text(json.dumps(res,indent=2))
    print('MRANK time',el,'counts',res['counts'])
    print('MRANK mismatch',mismatch)
    print('MRANK checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-MEOW-PROOF-RANK','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
