#!/usr/bin/env python3
"""G-DLM-EVAL-REC-LET: recursion/let evaluator subset + fuel safety."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time();p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=120,cwd=str(ROOT),env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def apps(out):return re.findall(r'@@CMD \(dualapply ([^\n]*?)\)@@',out)
def main():
    rec=ROOT/'data/dual_rec.l';letf=ROOT/'data/dual_let.l';lets=ROOT/'data/dual_letseq.l'
    state=OUT/'eval_rec_let_state.l'
    linesA=[':dualreset',f':codeload {rec}',f':codeload {letf}',f':codeload {lets}',
            ':dualapply dual-fact 0',':dualapply dual-fact 5',':dualapply dual-fact 10',
            ':dualapply dual-fact 500',':dualapply dual-let-add 3 4',':dualapply dual-letseq 3',
            f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    appA=apps(outA)
    expA=['dual-fact|ok|1','dual-fact|ok|120','dual-fact|ok|3628800',
          'dual-fact|error|fuel','dual-let-add|ok|10','dual-letseq|ok|9']
    linesB=[f':load {state}',':dualapply dual-fact 5',':dualapply dual-let-add 3 4',':dualapply dual-letseq 3',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    appB=apps(outB)
    linesC=[':dualreset',':dualapply dual-fact 5']
    rcC,outC,timeC=run_repl(linesC)
    appC=apps(outC)
    checks={
      'rc0_all':rcA==0 and rcB==0 and rcC==0,
      'A_values_exact':appA==expA,
      'A_recursion_fuel_safe':appA and appA[3]=='dual-fact|error|fuel',
      'A_let_values':appA and appA[4]=='dual-let-add|ok|10' and appA[5]=='dual-letseq|ok|9',
      'A_state_saved':state.exists() and 'pv-dual-saved-fns' in state.read_text(errors='ignore'),
      'B_load_values':appB==['dual-fact|ok|120','dual-let-add|ok|10','dual-letseq|ok|9'],
      'B_no_learning_commands':all(':codeload' not in x and ':dualtemplearn' not in x for x in linesB),
      'C_control_unknown':appC==['dual-fact|error|unknown-fn'],
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0655','timing':{'A':timeA,'B':timeB,'C':timeC},
         'A':{'apps':appA,'expected':expA},'B':{'apps':appB},'C':{'apps':appC},
         'checks':checks,'pass':ok}
    (OUT/'eval_rec_let_audit.json').write_text(json.dumps(res,indent=2))
    print('RL timing',res['timing'])
    print('RL A',appA)
    print('RL B',appB,'C',appC)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-EVAL-REC-LET','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
