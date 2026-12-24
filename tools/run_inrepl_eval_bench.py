#!/usr/bin/env python3
"""G-DLM-INREPL-EVAL: safe Maru Lisp evaluator inside DLM REPL."""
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
def parse_apply(out):return re.findall(r'@@CMD \(dualapply ([^\n]*?)\)@@',out)
def parse_talk(out):return re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',out)
def parse_explain(out):return re.findall(r'@@CMD \(explain ([^\n]*?)\)@@',out)
def main():
    nw=ROOT/'data/maru_number_words.tsv';axioms=ROOT/'data/maru_code_axioms.tsv'
    single=ROOT/'data/maru_code_templates.tsv';multi=ROOT/'data/maru_code_multislot.tsv'
    divf=ROOT/'data/dual_div.l';state=OUT/'inrepl_eval_state.l'
    linesA=[':dualreset',f':dualnumlearn {nw}',f':dualcodelearn {axioms}',
            f':dualtemplearn {single}',f':dualtemplearn {multi}',
            f':code add 7 to a number {OUT}/ev_add7.l',
            ':dualapply add7 5',':talk what did it return',':explain',
            ':talk change 7 to 9',':dualapply add9 5',
            f':code multiply a number by 6 and add 2 {OUT}/ev_lin62.l',
            ':dualapply lin 4',':talk replace 6 with 4',':dualapply lin 3',
            f':codeload {divf}',
            ':dualapply add7 10',':dualapply dual-div 8 2',
            ':dualapply dual-div 4 0',':dualapply nofn 1',':dualapply dual-div 4',
            f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    appA=parse_apply(outA)
    talksA=parse_talk(outA)
    explainsA=parse_explain(outA)
    statusA=re.findall(r'@@CMD \(dualstatus ([^\n]*?)\)@@',outA)
    linesB=[f':load {state}']+[f':dualapply {x}' for x in ['add9 5','lin 3','dual-div 8 2']]+[':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    appB=parse_apply(outB)
    linesC=[':dualreset',':dualapply add7 5',':dualstatus']
    rcC,outC,timeC=run_repl(linesC)
    appC=parse_apply(outC)
    expA=['add7|ok|12','add9|ok|14','lin|ok|26','lin|ok|14',
          'add7|ok|17','dual-div|ok|4',
          'dual-div|error|div0','nofn|error|unknown-fn','dual-div|error|arity']
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0,
      'A_apply_values':appA==expA,
      'A_context_followup':bool(talksA and talksA[0]=='it returned 12.'),
      'A_explain_mentions_add7':bool(explainsA and 'add7' in explainsA[0] and '+' in explainsA[0] and '12' in explainsA[0]),
      'A_state_saved':state.exists() and 'pv-dual-saved-fns' in state.read_text(errors='ignore'),
      'B_load_apply_values':appB==['add9|ok|14','lin|ok|14','dual-div|ok|4'],
      'B_no_learning_commands':all(':dualnumlearn' not in x and ':dualtemplearn' not in x and ':dualcodelearn' not in x for x in linesB),
      'C_unknown_none':bool(appC) and appC[0].endswith('|error|unknown-fn'),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0654','timing':{'A':timeA,'B':timeB,'C':timeC},
         'A':{'apply':appA,'expected':expA,'talks':talksA,'explain':explainsA,'status':statusA},
         'B':{'apply':appB},'C':{'apply':appC},'checks':checks,'pass':ok}
    (OUT/'inrepl_eval_audit.json').write_text(json.dumps(res,indent=2))
    print('EVAL timing',res['timing'])
    print('EVAL A',appA)
    print('EVAL B',appB,'C',appC)
    print('EVAL talks',talksA,'explain',explainsA[:1],'status',statusA)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-INREPL-EVAL','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
