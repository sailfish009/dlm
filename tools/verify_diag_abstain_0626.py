#!/usr/bin/env python3
import json, re, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MARU=Path('/research/maru_v0.0027')
OUT=ROOT/'out'
def main():
    forms=['(+ 1 2)','(equal 1 2)','(list 1 2)','(car 5)','(foo 1 2)','foo','(if true (foo 1) 2)','0','true']
    fp=OUT/'abstain_forms.txt'; pp=OUT/'abstain_pred.txt'
    fp.write_text('\n'.join(forms)+'\n')
    if pp.exists(): pp.unlink()
    files=[]
    for line in (MARU/'channel.lst').read_text().splitlines():
        if line.strip():files.append(str(MARU/line.strip()))
    for line in (ROOT/'channel.lst').read_text().splitlines():
        if line.strip():files.append(str(ROOT/line.strip()))
    files.append(str(ROOT/'src/agent/maru_eval_learn_run.l'))
    lines=[f':load {ROOT}/out/mse_model_state.l',':msestatus',
           f':msepredict {fp} {pp}']
    p=subprocess.run([str(MARU/'runtime/maru-socket')]+files,
                     input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=120,cwd=str(ROOT))
    preds=[x.strip() for x in pp.read_text().splitlines() if x.strip()] if pp.exists() else []
    stm=re.search(r'@@CMD \(msestatus observed (\d+) features (\d+)',(p.stdout or '')+(p.stderr or ''))
    obs=int(stm.group(1)) if stm else 0
    checks={
      'rc0':p.returncode==0 and len(preds)==len(forms),
      'state_loaded':obs>0,
      'known_num':len(preds)>0 and preds[0]=='num',
      'known_bool_nil':len(preds)>1 and preds[1]=='nil',
      'known_list':len(preds)>2 and preds[2]=='list',
      'known_error':len(preds)>3 and preds[3].startswith('err-'),
      'unknown_head_abstain':len(preds)>4 and preds[4]=='abstain',
      'unknown_leaf_abstain':len(preds)>5 and preds[5]=='abstain',
      'nested_unknown_abstain':len(preds)>6 and preds[6]=='abstain',
      'zero_class':len(preds)>7 and preds[7]=='num-zero',
      'true_class':len(preds)>8 and preds[8]=='bool',
      'no_retrain':all(':mseingest' not in x and ':mslingest' not in x for x in lines),
    }
    ok=all(checks.values())
    (OUT/'diag_abstain_0626_audit.json').write_text(json.dumps({'forms':forms,'preds':preds,
        'observed':obs,'checks':checks,'pass':ok},indent=2))
    print('ABSTAIN preds',preds)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DIAG-ABSTAIN','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
