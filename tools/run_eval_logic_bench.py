#!/usr/bin/env python3
"""G-DLM-EVAL-LOGIC: and/or/cond evaluator + colon command routing fix."""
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
    ws=ROOT/'data/dual_mll_ws.l';dm=ROOT/'data/dual_mll_delim.l';cd=ROOT/'data/dual_cond.l'
    state=OUT/'eval_logic_state.l'
    linesA=[':dualreset',f':codeload {ws}',f':codeload {dm}',f':codeload {cd}',
            ':dualapply mll-ws? 32',':dualapply mll-ws? 65',
            ':dualapply mll-delim? 40',':dualapply mll-delim? 65',
            ':dualapply dual-sign -5',':dualapply dual-sign 0',':dualapply dual-sign 5',
            f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    appA=apps(outA)
    expA=['mll-ws?|ok|true','mll-ws?|ok|()','mll-delim?|ok|true','mll-delim?|ok|()',
          'dual-sign|ok|-1','dual-sign|ok|0','dual-sign|ok|1']
    linesB=[f':load {state}',
            ':dualapply mll-ws? 9',':dualapply mll-delim? 59',':dualapply dual-sign -10']
    rcB,outB,timeB=run_repl(linesB)
    appB=apps(outB)
    rcC,outC,timeC=run_repl([':dualreset',':dualapply mll-ws? 32'])
    appC=apps(outC)
    checks={
      'rc0_all':rcA==0 and rcB==0 and rcC==0,
      'A_values_exact':appA==expA,
      'A_no_web_hook_intercept':('@@WD-TURN' not in outA),
      'A_state_saved':state.exists() and 'pv-dual-saved-fns' in state.read_text(errors='ignore'),
      'B_load_values':appB==['mll-ws?|ok|true','mll-delim?|ok|true','dual-sign|ok|-1'],
      'B_no_learning_commands':all(':codeload' not in x and ':dualtemplearn' not in x for x in linesB),
      'C_control_unknown':appC==['mll-ws?|error|unknown-fn'],
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0659','timing':{'A':timeA,'B':timeB,'C':timeC},
         'A':{'apply':appA,'expected':expA,'wd_turn':('@@WD-TURN' in outA)},
         'B':{'apply':appB},'C':{'apply':appC},'checks':checks,'pass':ok}
    (OUT/'eval_logic_audit.json').write_text(json.dumps(res,indent=2))
    print('EL timing',res['timing'])
    print('EL A',appA,'wd_turn',res['A']['wd_turn'])
    print('EL B',appB,'C',appC)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-EVAL-LOGIC','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
