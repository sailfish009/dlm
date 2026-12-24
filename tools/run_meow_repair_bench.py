#!/usr/bin/env python3
"""G-DLM-MEOW-PROOF-REPAIR: retraction repair of failed proof-integral ranks."""
import json, os, re, subprocess, sys, time
from pathlib import Path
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
def weight(cue,totals,cat,w,mode):
    cc=cue.get((cat,w),0)
    if cc<=0: return 0
    return cc if mode=='raw' else cc*1000//totals[w]
def scores(cats,cue,totals,prompt,mode,blocked):
    ws=unique(words(prompt)); out={}
    for c in cats:
        s=0
        for w in ws:
            if f"{c}||{w}" in blocked: continue
            s+=weight(cue,totals,c,w,mode)
        out[c]=s
    return out
def best(cats,sc):
    return max(cats,key=lambda c:(sc[c],-cats.index(c)))
def repr_scores(cats,sc):
    return {'scores':sc,'best':best(cats,sc),'score':sc[best(cats,sc)]}
def repair(cats,cue,totals,gold,prompt,mode,blocked):
    sc=scores(cats,cue,totals,prompt,mode,blocked)
    gs=sc[gold]; old=best(cats,sc); new=dict(sc); cuts=[]
    for c in cats:
        if c==gold or sc[c] < gs: continue
        need=sc[c]-gs+1
        items=[]
        for w in unique(words(prompt)):
            if f"{c}||{w}" in blocked: continue
            wt=weight(cue,totals,c,w,mode)
            if wt>0: items.append((w,wt))
        items=sorted(items,key=lambda x:-x[1])
        s=0
        for w,wt in items:
            if s>=need: break
            cuts.append(f"{c}||{w}"); s+=wt; new[c]-=wt
    nb=best(cats,new)
    return {'mode':mode,'gold':gold,'old_best':old,'old_best_score':sc[old],
            'gold_score':gs,'count':len(cuts),'cuts':cuts,'new_best':nb,
            'new_score':new[nb],'new_gold':new[gold],'new_scores':new}
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time(); p=subprocess.run(cmd,input='\n'.join(lines)+'\n',
        capture_output=True,text=True,timeout=180,cwd=str(ROOT),
        env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def parse_repair(cmd):
    m=re.match(r'^([^|]*)\|([^|]*)\|([^|]*)\|(-?\d+)\|(-?\d+)\|(\d+)\|cuts=(.*?)\|new_best=([^|]*)\|new_score=(-?\d+)\|new_gold=(-?\d+)$',cmd)
    if not m: return None
    cuts=m.group(7)
    return {'mode':m.group(1),'gold':m.group(2),'old_best':m.group(3),
            'old_best_score':int(m.group(4)),'gold_score':int(m.group(5)),
            'count':int(m.group(6)),'cuts':cuts.split(',') if cuts else [],
            'new_best':m.group(8),'new_score':int(m.group(9)),'new_gold':int(m.group(10))}
def parse_block(cmd):
    key,n=cmd.rsplit('|',1); return {'key':key,'nblocks':int(n)}
def parse_rank(cmd):
    p=cmd.split('|',1)[1].split('|') if False else cmd.split('|')
    # command is 'pintmeowrank MODE|best|score|scores' (regex strips prefix/space)
    if p[0].startswith('pintmeowrank '): p=p[0].split(' ',1)[1:]
    mode=p[0]; bestc=p[1]; sc=int(p[2]); d={}
    if len(p)>3 and p[3]:
        for part in p[3].split(','):
            k,_,v=part.partition(':'); d[k]=int(v)
    return {'mode':mode,'best':bestc,'score':sc,'scores':d}
def parse_meow(cmd):
    p=cmd.split('|'); return p[0],int(p[1])

def main():
    cats,cue,totals=load_meow()
    rain_p='there is a big storm coming'; rain_g='rain'
    naps_p='what have you been up to today'; naps_g='naps'
    good_p='you look comfortable'; good_g='naps'
    o_rain=repair(cats,cue,totals,rain_g,rain_p,'norm',set())
    rain_blocked={f'{c}||{w}' for c in cats for w in unique(words(rain_p)) if f'{c}||{w}' in set(o_rain['cuts'])}
    o_rain_after=repr_scores(cats,scores(cats,cue,totals,rain_p,'norm',rain_blocked))
    o_naps=repair(cats,cue,totals,naps_g,naps_p,'norm',set())
    naps_blocked=set(o_naps['cuts'])
    o_naps_after=repr_scores(cats,scores(cats,cue,totals,naps_p,'norm',naps_blocked))
    o_good=repair(cats,cue,totals,good_g,good_p,'norm',set())
    o_good_after=repr_scores(cats,scores(cats,cue,totals,good_p,'norm',set()))
    o_meow_rain=repr_scores(cats,scores(cats,cue,totals,rain_p,'norm',set()))
    # Session A: rain repair twice, then block + rank + unchanged meowask
    linesA=[f':load {STATE}',
            f':pintmeowrepair norm {rain_g} {rain_p}',
            f':pintmeowrepair norm {rain_g} {rain_p}',
            ':pintmeowblock vacuum coming',
            f':pintmeowrank norm {rain_p}',
            f':meowask {rain_p}']
    rcA,outA,tA=run_repl(linesA)
    repsA=[parse_repair(c) for c in re.findall(r'@@CMD \(pintmeowrepair ([^\n]*?)\)@@',outA)]
    blkA=[parse_block(c) for c in re.findall(r'@@CMD \(pintmeowblock ([^\n]*?)\)@@',outA)]
    rankA=[parse_rank(c) for c in re.findall(r'@@CMD \(pintmeowrank ([^\n]*?)\)@@',outA)]
    meowA=[parse_meow(c) for c in re.findall(r'@@CMD \(meowask ([^\n]*?)\)@@',outA)]
    # Session B: naps repair, then blocks from oracle cuts + rank
    linesB=[f':load {STATE}',f':pintmeowrepair norm {naps_g} {naps_p}']
    for cut in o_naps['cuts']:
        c,w=cut.split('||',1); linesB.append(f':pintmeowblock {c} {w}')
    linesB.append(f':pintmeowrank norm {naps_p}')
    rcB,outB,tB=run_repl(linesB)
    repsB=[parse_repair(c) for c in re.findall(r'@@CMD \(pintmeowrepair ([^\n]*?)\)@@',outB)]
    blkB=[parse_block(c) for c in re.findall(r'@@CMD \(pintmeowblock ([^\n]*?)\)@@',outB)]
    rankB=[parse_rank(c) for c in re.findall(r'@@CMD \(pintmeowrank ([^\n]*?)\)@@',outB)]
    # Session C: correct prompt repair 0 cuts and rank
    linesC=[f':load {STATE}',f':pintmeowrepair norm {good_g} {good_p}',f':pintmeowrank norm {good_p}']
    rcC,outC,tC=run_repl(linesC)
    repsC=[parse_repair(c) for c in re.findall(r'@@CMD \(pintmeowrepair ([^\n]*?)\)@@',outC)]
    rankC=[parse_rank(c) for c in re.findall(r'@@CMD \(pintmeowrank ([^\n]*?)\)@@',outC)]
    def rep_ok(obs,orc):
        return (obs is not None and obs['mode']==orc['mode'] and obs['gold']==orc['gold']
                and obs['old_best']==orc['old_best'] and obs['old_best_score']==orc['old_best_score']
                and obs['gold_score']==orc['gold_score'] and obs['count']==orc['count']
                and obs['cuts']==orc['cuts'] and obs['new_best']==orc['new_best']
                and obs['new_score']==orc['new_score'] and obs['new_gold']==orc['new_gold'])
    def rank_ok(obs,orc,mode):
        return obs is not None and obs['mode']==mode and obs['best']==orc['best'] and obs['score']==orc['score'] and obs['scores']==orc['scores']
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0,
      'no_learning_commands':all(':meowingest' not in x and ':meowfit' not in x and ':dualcodelearn' not in x for x in linesA+linesB+linesC),
      'rain_repair_exact':len(repsA)==2 and all(rep_ok(r,o_rain) for r in repsA),
      'rain_repair_repeat_deterministic':len(repsA)==2 and repsA[0]==repsA[1],
      'rain_block_applied':len(blkA)==1 and blkA[0]['key']=='vacuum||coming' and blkA[0]['nblocks']==1,
      'rain_after_rank_exact':len(rankA)==1 and rank_ok(rankA[0],o_rain_after,'norm'),
      'rain_after_best_gold':len(rankA)==1 and rankA[0]['best']==rain_g,
      'rain_meowask_unchanged':len(meowA)==1 and meowA[0]==(o_meow_rain['best'],o_meow_rain['score']),
      'naps_repair_exact':len(repsB)==1 and rep_ok(repsB[0],o_naps),
      'naps_blocks_applied':len(blkB)==len(o_naps['cuts']) and [b['key'] for b in blkB]==o_naps['cuts'],
      'naps_after_rank_exact':len(rankB)==1 and rank_ok(rankB[0],o_naps_after,'norm'),
      'naps_after_best_gold':len(rankB)==1 and rankB[0]['best']==naps_g,
      'good_repair_exact':len(repsC)==1 and rep_ok(repsC[0],o_good),
      'good_no_cuts':len(repsC)==1 and repsC[0]['count']==0 and repsC[0]['cuts']==[],
      'good_rank_exact':len(rankC)==1 and rank_ok(rankC[0],o_good_after,'norm'),
    }
    ok=all(v is True for k,v in checks.items())
    res={'version':'dlm_v0.0668','state':STATE,'timing':{'rain':tA,'naps':tB,'good':tC},
         'oracle':{'rain':o_rain,'rain_after':o_rain_after,'rain_meow':o_meow_rain,
                   'naps':o_naps,'naps_after':o_naps_after,'good':o_good,'good_after':o_good_after},
         'observed':{'rain_repairs':repsA,'rain_block':blkA,'rain_rank':rankA,'rain_meow':meowA,
                     'naps_repair':repsB,'naps_blocks':blkB,'naps_rank':rankB,
                     'good_repair':repsC,'good_rank':rankC},
         'checks':checks,'pass':ok}
    (OUT/'meow_repair_audit.json').write_text(json.dumps(res,indent=2))
    print('MREP rain',repsA[0] if repsA else None)
    print('MREP rain_after',rankA[0] if rankA else None)
    print('MREP naps',repsB[0] if repsB else None)
    print('MREP naps_after',rankB[0] if rankB else None)
    print('MREP good',repsC[0] if repsC else None)
    print('MREP checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if v is not True))
    print('G-DLM-MEOW-PROOF-REPAIR','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
