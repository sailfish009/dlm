#!/usr/bin/env python3
"""G-DLM-MEOW-HEADTOHEAD: direct MeowLLM checkpoint vs DLM v0.0643 evaluation."""
import json, random, statistics, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,'/research/MeowLLM')
sys.path.insert(0,str(ROOT/'tools'))
from meow.inference import load_model, chat_once
from meow.tokenizer import MeowTokenizer
from meow.eval_cases import EVAL_PROMPTS
from meow.rules import passes_filters, has_cat_vocab, has_required_category_vocab, count_words
CKPT=Path('/research/MeowLLM/checkpoints/best.pt')
TOK=Path('/research/MeowLLM/checkpoints/tokenizer.json')
DLM_AUDIT=Path('/research/dlm_v0.0643/out/meow_repl_deduce_audit.json')
OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
def strict_ok(text,cat):
    ok,why=passes_filters(text,None if cat=='hard_negative' else cat)
    if not ok:return False,why
    if cat not in ('hard_negative','nonsense_questions'):
        ok2,why2=has_required_category_vocab(text,cat)
        if not ok2:return False,why2
    if cat=='hard_negative' and not has_cat_vocab(text):return False,'no_cat'
    if count_words(text)<=6:return False,'short'
    return True,''
def main():
    if not CKPT.exists():raise SystemExit('missing checkpoint '+str(CKPT))
    dlm=json.loads(DLM_AUDIT.read_text())
    dlm_s=dlm['learned']['summary']
    dlm_weak=dlm_s['weak_pass'];dlm_strict=dlm_s['strict_pass'];dlm_n=dlm_s['n']
    model,cfg=load_model(CKPT,device='cpu')
    tok=MeowTokenizer.from_file(TOK)
    # sampling 10 seeds, temperature 0.8 top_k 40
    import torch
    seeds=list(range(10));per_seed=[]
    for seed in seeds:
        torch.manual_seed(seed);random.seed(seed)
        weak=strict=0;rows=[]
        for p,c in EVAL_PROMPTS:
            out=chat_once(model,tok,p,device='cpu',temperature=0.8,top_k=40,max_new_tokens=60)
            wok,_=passes_filters(out,None if c=='hard_negative' else c)
            sok,why=strict_ok(out,c)
            weak+=int(wok);strict+=int(sok)
            rows.append({'prompt':p,'gold':c,'output':out,'weak':bool(wok),'strict':bool(sok),'strict_reason':why})
        per_seed.append({'seed':seed,'weak':weak,'strict':strict,'rows':rows})
    weak_vals=[r['weak'] for r in per_seed];strict_vals=[r['strict'] for r in per_seed]
    # greedy top_k=1
    torch.manual_seed(0)
    gweak=gstrict=0
    for p,c in EVAL_PROMPTS:
        out=chat_once(model,tok,p,device='cpu',temperature=1.0,top_k=1,max_new_tokens=60)
        wok,_=passes_filters(out,None if c=='hard_negative' else c)
        sok,_=strict_ok(out,c)
        gweak+=int(wok);gstrict+=int(sok)
    summary={'n':len(EVAL_PROMPTS),'seeds':seeds,
             'sampling_weak_mean':round(statistics.mean(weak_vals),3),
             'sampling_strict_mean':round(statistics.mean(strict_vals),3),
             'sampling_weak_max':max(weak_vals),'sampling_strict_max':max(strict_vals),
             'sampling_weak_min':min(weak_vals),'sampling_strict_min':min(strict_vals),
             'sampling_weak_mean_rate':round(statistics.mean(weak_vals)/len(EVAL_PROMPTS),4),
             'sampling_strict_mean_rate':round(statistics.mean(strict_vals)/len(EVAL_PROMPTS),4),
             'greedy_weak':gweak,'greedy_strict':gstrict,
             'greedy_weak_rate':round(gweak/len(EVAL_PROMPTS),4),
             'greedy_strict_rate':round(gstrict/len(EVAL_PROMPTS),4)}
    checks={
      'checkpoint_loaded':model.num_parameters()>3_000_000,
      'published_weak_reproduced':0.78<=summary['sampling_weak_mean_rate']<=0.90,
      'dlm_audit_loaded':dlm_s['n']==38 and dlm_weak==36 and dlm_strict==36,
      'dlm_beats_weak_mean_and_max':dlm_weak>statistics.mean(weak_vals) and dlm_weak>max(weak_vals),
      'dlm_beats_strict_mean_and_max':dlm_strict>statistics.mean(strict_vals) and dlm_strict>max(strict_vals),
      'dlm_beats_greedy_both':dlm_weak>gweak and dlm_strict>gstrict,
    }
    ok=all(checks.values())
    res={'meowllm_checkpoint':str(CKPT),'params':model.num_parameters(),
         'meowllm':summary,'meowllm_per_seed':[{k:v for k,v in r.items() if k!='rows'} for r in per_seed],
         'dlm_v0643':{'weak':dlm_weak,'strict':dlm_strict,'n':dlm_n,
                      'weak_rate':dlm_s['weak_rate'],'strict_rate':dlm_s['strict_rate'],
                      'in_domain_correct':dlm_s['in_domain_correct'],
                      'in_domain_n':dlm_s['in_domain_n'],
                      'in_domain_rate':dlm_s['in_domain_rate']},
         'checks':checks,'pass':ok}
    (OUT/'meow_headtohead_audit.json').write_text(json.dumps(res,indent=2))
    print('HEADTOHEAD MeowLLM weak mean/max',summary['sampling_weak_mean'],summary['sampling_weak_max'],
          'strict mean/max',summary['sampling_strict_mean'],summary['sampling_strict_max'],
          'greedy',gweak,gstrict)
    print('HEADTOHEAD DLM weak',dlm_weak,'/38 strict',dlm_strict,'/38 cat',dlm_s['in_domain_correct'],'/',dlm_s['in_domain_n'])
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-MEOW-HEADTOHEAD','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
