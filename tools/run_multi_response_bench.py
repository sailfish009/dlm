#!/usr/bin/env python3
"""G-DLM-MULTI-RESPONSE: prompt-conditioned multi-response Meow selection."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'));sys.path.insert(0,'/research/MeowLLM')
from maru_runtime import require_runtime, channel_files
from meow.eval_cases import EVAL_PROMPTS
from meow.rules import passes_filters, has_cat_vocab, has_required_category_vocab, count_words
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
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time();p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=180,cwd=str(ROOT),env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def talks(out):return re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',out)
def main():
    meow=Path('/research/dlm_v0.0646/out/dual_state_B.l')
    prompts=[p for p,c in EVAL_PROMPTS]
    lines=[f':load {meow}']+[f':talk {p}' for p in prompts]+[f':talk {p}' for p in prompts]
    rc,out,el=run_repl(lines)
    ts=talks(out)
    first=ts[:38];second=ts[38:76]
    rows=[]
    weak=strict=0;cat_ok=0;in_dom=0
    for (prompt,cat),m in zip(EVAL_PROMPTS,first):
        p=m.split('|',3);pred,score,sup,text=(p+['']*4)[:4]
        wok,_=passes_filters(text,None if cat=='hard_negative' else cat)
        sok,why=strict_ok(text,cat)
        weak+=int(wok);strict+=int(sok)
        try:si=int(sup)
        except Exception:si=0
        if cat!='hard_negative':
            in_dom+=1
            if pred==cat:cat_ok+=1
        rows.append({'prompt':prompt,'gold':cat,'pred':pred,'score':score,'support':si,
                     'weak':bool(wok),'strict':bool(sok),'why':why,'output':text})
    unique=len(set(r['output'] for r in rows))
    baseline=15
    base_path=Path('/research/dlm_v0.0643/out/meow_repl_deduce_audit.json')
    if base_path.exists():
        try:
            ba=json.loads(base_path.read_text())
            baseline=len(set(x['output'] for x in ba['learned']['rows']))
        except Exception:pass
    checks={
      'rc0':rc==0,
      'talk_count_76':len(ts)==76,
      'unique_ge_30':unique>=30,
      'unique_gt_baseline':unique>baseline,
      'weak_ge_842':weak/38>=0.842,
      'strict_ge_842':strict/38>=0.842,
      'category_ge_80':cat_ok/max(1,in_dom)>=0.80,
      'support_positive':all(r['support']>0 for r in rows),
      'deterministic_repeat':first==second,
      'no_learning_commands':all(':meowingest' not in x and ':meowfit' not in x and ':dualtemplearn' not in x for x in lines),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0661','time':el,'unique':unique,'baseline_unique':baseline,
         'weak':weak,'strict':strict,'category_ok':cat_ok,'in_domain':in_dom,
         'rows':rows,'first_equals_second':first==second,'checks':checks,'pass':ok}
    (OUT/'multi_response_audit.json').write_text(json.dumps(res,indent=2))
    print('MR unique',unique,'baseline',baseline,'weak',weak,'strict',strict,'cat',cat_ok,'/',in_dom,'det',first==second)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-MULTI-RESPONSE','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
