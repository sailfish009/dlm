#!/usr/bin/env python3
"""G-DLM-REPL-MEOW-DEDUCE: REPL-native deductive MeowLLM benchmark.
Learning runs in the actual DLM/Maru REPL; Python only prepares TSV data and
independently evaluates outputs with MeowLLM's rules/eval_cases."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
sys.path.insert(0,'/research/MeowLLM')
from maru_runtime import require_runtime, channel_files
from meow.rules import passes_filters, has_cat_vocab, has_required_category_vocab, count_words
from meow.eval_cases import EVAL_PROMPTS
M=Path('/research/MeowLLM')
PUBLISHED_WEAK=0.842
def strict_ok(text,cat):
    ok,why=passes_filters(text,None if cat=='hard_negative' else cat)
    if not ok:return False,why
    if cat not in ('hard_negative','nonsense_questions'):
        ok2,why2=has_required_category_vocab(text,cat)
        if not ok2:return False,why2
    if cat=='hard_negative' and not has_cat_vocab(text):return False,'no_cat'
    if count_words(text)<=6:return False,'short'
    return True,''
def run_repl(train_path,limit_prompts=None):
    maru=require_runtime(); root=ROOT
    cmd=[maru]+channel_files(root=root)+[str(root/'src/agent/meow_repl_run.l')]
    prompts=EVAL_PROMPTS if limit_prompts is None else limit_prompts
    lines=[':meowreset',f':meowingest {train_path}',':meowfit',':meowstatus']+[f':meowask {p}' for p,c in prompts]
    st=time.time()
    p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=240,cwd=str(root),env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    el=round(time.time()-st,2)
    out=(p.stdout or '')+(p.stderr or '')
    msgs=re.findall(r'@@CMD \(meowask ([^\n]*?)\)@@',out)
    rows=[]
    for (prompt,cat),m in zip(prompts,msgs):
        parts=m.split('|',3)
        pred,score,support,text=(parts+['']*4)[:4]
        wok,_=passes_filters(text,None if cat=='hard_negative' else cat)
        sok,why=strict_ok(text,cat)
        try:support_i=int(support)
        except Exception:support_i=0
        rows.append({'prompt':prompt,'gold':cat,'pred':pred,'score':score,
                     'support':support_i,'weak':bool(wok),'strict':bool(sok),
                     'strict_reason':why,'output':text})
    ingest_m=re.search(r'@@CMD \(meowingest rows (\d+) cats (\d+) sentences (\d+) words (\d+) cueupdates (\d+)\)@@',out)
    status_m=re.search(r'@@MEOW-STATUS \(meowstatus rows (\d+) cats (\d+) sentences (\d+) words (\d+) cueupdates (\d+)\)@@',out)
    stvals=[int(x) for x in ingest_m.groups()] if ingest_m else None
    endvals=[int(x) for x in status_m.groups()] if status_m else None
    return {'rc':p.returncode,'time':el,'out_tail':out[-1500:],'rows':rows,
            'ingest':stvals,'end_status':endvals,
            'ready':'@@MEOW-READY' in out,'repl_out':'@@MEOW-OUT' in out,
            'raw_cmd_count':len(msgs)}
def summarize(rows,prompts):
    n=len(rows);weak=sum(r['weak'] for r in rows);strict=sum(r['strict'] for r in rows)
    in_dom=[r for r in rows if r['gold']!='hard_negative']
    cat_ok=sum(1 for r in in_dom if r['pred']==r['gold'])
    return {'n':n,'weak_pass':weak,'weak_rate':round(weak/n,4) if n else 0,
            'strict_pass':strict,'strict_rate':round(strict/n,4) if n else 0,
            'in_domain_n':len(in_dom),'in_domain_correct':cat_ok,
            'in_domain_rate':round(cat_ok/len(in_dom),4) if in_dom else 0,
            'proof_support_positive':all(r['support']>0 for r in rows),
            'weak_failures':[r for r in rows if not r['weak']],
            'strict_failures':[r for r in rows if not r['strict']]}
def main():
    OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
    train=ROOT/'data/meow_train_3000.tsv';ctrl=ROOT/'data/meow_train_3000_shuffled.tsv'
    # leakage check independent of learning
    evalset={p for p,c in EVAL_PROMPTS}
    tr_inputs=set()
    with open(train) as f:
        for line in f:
            parts=line.rstrip('\n').split('\t')
            if len(parts)>=3:tr_inputs.add(parts[0].strip())
    no_leak=len(evalset & tr_inputs)==0
    learned=run_repl(train)
    ctrl_res=run_repl(ctrl)
    ls=summarize(learned['rows'],EVAL_PROMPTS)
    cs=summarize(ctrl_res['rows'],EVAL_PROMPTS)
    # trivial constant weak-gate demonstration
    const_rows=[]
    for p,cat in EVAL_PROMPTS:
        txt='hello.'
        wok,_=passes_filters(txt,None if cat=='hard_negative' else cat)
        sok,why=strict_ok(txt,cat)
        const_rows.append({'weak':bool(wok),'strict':bool(sok),'reason':why})
    const={'weak_rate':round(sum(r['weak'] for r in const_rows)/len(const_rows),4),
           'strict_rate':round(sum(r['strict'] for r in const_rows)/len(const_rows),4)}
    ing=learned['ingest'];end=learned['end_status']
    checks={
      'rc0_both':learned['rc']==0 and ctrl_res['rc']==0,
      'repl_learning_session':learned['ready'] and learned['repl_out'] and learned['raw_cmd_count']==len(EVAL_PROMPTS),
      'ingest_3000_cats15':bool(ing and end and ing[0]==3000 and end[0]==3000 and ing[1]==15 and end[1]==15 and end[2]>0 and end[3]>0 and end[4]>0),
      'no_eval_leak':no_leak,
      'category_ge_80pct':ls['in_domain_rate']>=0.80,
      'weak_ge_meow_published':ls['weak_rate']>=PUBLISHED_WEAK,
      'strict_ge_meow_published':ls['strict_rate']>=PUBLISHED_WEAK,
      'proof_support_all_positive':ls['proof_support_positive'],
      'shuffled_control_lower':cs['strict_rate']<=0.50 and (ls['strict_rate']-cs['strict_rate'])>=0.25,
      'strict_gate_nonvacuous':const['weak_rate']>=PUBLISHED_WEAK and const['strict_rate']<PUBLISHED_WEAK,
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0643','benchmark':'MeowLLM EVAL_PROMPTS 38',
         'published_meowllm_weak_overall':PUBLISHED_WEAK,
         'train_file':str(train),'train_rows':3000,'learning':'DLM/Maru REPL :meowingest/:meowfit/:meowask',
         'python_role':'TSV conversion + independent MeowLLM rules evaluator only',
         'learned':{'summary':ls,'time':learned['time'],'ingest':ing,'end_status':end,'rows':learned['rows']},
         'control_shuffled':{'summary':cs,'time':ctrl_res['time'],'rows':ctrl_res['rows']},
         'trivial_constant_hello':const,
         'leak_check':{'eval_prompt_overlap':len(evalset & tr_inputs),'no_eval_leak':no_leak},
         'checks':checks,'pass':ok}
    (OUT/'meow_repl_deduce_audit.json').write_text(json.dumps(res,indent=2))
    print('MEOW-REPL learned cat',ls['in_domain_correct'],'/',ls['in_domain_n'],
          'weak',ls['weak_pass'],'/',ls['n'],'strict',ls['strict_pass'],'/',ls['n'],
          'proof_support_all',ls['proof_support_positive'])
    print('MEOW-REPL shuffled weak',cs['weak_pass'],'/',cs['n'],'strict',cs['strict_pass'],'/',cs['n'])
    print('MEOW-REPL trivial hello weak',const['weak_rate'],'strict',const['strict_rate'],
          'published MeowLLM weak',PUBLISHED_WEAK)
    print('MEOW-REPL ingest',ing,'status',end,'leak',len(evalset&tr_inputs))
    if not ok:
        print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
        for r in ls['strict_failures']:print('FAIL',r['gold'],r['pred'],r['strict_reason'],r['output'])
    print('G-DLM-REPL-MEOW-DEDUCE','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
