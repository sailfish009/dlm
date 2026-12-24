#!/usr/bin/env python3
"""G-DLM-CODE-TASK-PIPE: compound codegen + in-REPL eval in one talk turn."""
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
def parse_task(txt):
    if not txt.startswith('task|'):return None
    p=txt.split('|',5)
    if len(p)<6:return None
    return {'fn':p[1],'support':p[2],'path':p[3],'status':p[4],'value':p[5]}
def parse_normal(txt):
    if txt.startswith(('task|','eval|','web|','code|','edit|')):return None
    p=txt.split('|',3)
    if len(p)>=4:
        try:s=int(p[2])
        except Exception:s=0
        return {'pred':p[0],'score':p[1],'support':s,'answer':p[3]}
    return {'pred':'context','score':'0','support':1,'answer':txt}
def main():
    nw=ROOT/'data/maru_number_words.tsv';axioms=ROOT/'data/maru_code_axioms.tsv'
    single=ROOT/'data/maru_code_templates.tsv';multi=ROOT/'data/maru_code_multislot.tsv'
    state=OUT/'code_task_state.l'
    promptsA=['write a function that adds seven to a number and evaluate it on 5',
              'create a function that multiplies a number by six and adds two and run it on 4',
              'make a function that adds eight to a number and apply it on ten']
    linesA=[':dualreset',f':dualnumlearn {nw}',f':dualcodelearn {axioms}',
            f':dualtemplearn {single}',f':dualtemplearn {multi}']
    linesA += [f':talk {promptsA[0]}',':talk what did it return',
               f':talk {promptsA[1]}',f':talk {promptsA[2]}',
               f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    tA=talks(outA)
    parsedA=[parse_task(tA[0]),parse_task(tA[2]),parse_task(tA[3])]
    expA=[('add7','2000','ok','12','(define-function add7 (x) (+ x 7))'),
          ('lin','3000','ok','26','(define-function lin (x) (+ (* x 6) 2))'),
          ('add8','2000','ok','18','(define-function add8 (x) (+ x 8))')]
    filesA=[]
    for p,exp in zip(parsedA,expA):
        code=''
        if p:
            pf=ROOT/p['path'];code=pf.read_text().strip() if pf.exists() else ''
        filesA.append({'parsed':p,'code':code,'expected':exp,'ok':bool(p and (p['fn'],p['support'],p['status'],p['value'],code)==exp)})
    # B load state only
    linesB=[f':load {state}',
            ':talk write a function that subtracts four from a number and run it on 9',
            ':talk evaluate add7 on 7',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    tB=talks(outB)
    btask=parse_task(tB[0]) if tB else None
    bcode=''
    if btask:
        pf=ROOT/btask['path'];bcode=pf.read_text().strip() if pf.exists() else ''
    # C Meow benchmark
    meow=Path('/research/dlm_v0.0646/out/dual_state_B.l')
    linesC=[f':load {meow}',f':dualnumlearn {nw}',f':dualtemplearn {single}',f':dualtemplearn {multi}']
    linesC += [f':talk {p}' for p,c in EVAL_PROMPTS]
    rcC,outC,timeC=run_repl(linesC)
    tC=talks(outC)
    weak=strict=0;cat_ok=0;in_dom=0;hijack=[]
    for (prompt,cat),m in zip(EVAL_PROMPTS,tC[:len(EVAL_PROMPTS)]):
        nr=parse_normal(m)
        if nr is None:
            hijack.append([prompt,m])
            if cat!='hard_negative':in_dom+=1
            continue
        wok,_=passes_filters(nr['answer'],None if cat=='hard_negative' else cat)
        sok,why=strict_ok(nr['answer'],cat)
        weak+=int(wok);strict+=int(sok)
        if cat!='hard_negative':
            in_dom+=1
            if nr['pred']==cat:cat_ok+=1
    # D control no templates
    rcD,outD,timeD=run_repl([':dualreset',':talk write a function that adds seven to a number and evaluate it on 5'])
    tD=talks(outD)
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0 and rcD==0,
      'A_compound_tasks_3':len(tA)>=4 and all(f['ok'] for f in filesA) and tA[1]=='it returned 12.',
      'A_expected_fns':[p['fn'] if p else None for p in parsedA]==['add7','lin','add8'],
      'A_state_saved':state.exists() and 'pv-dual-saved-fns' in state.read_text(errors='ignore'),
      'B_loaded_compound_sub4':btask is not None and btask['fn']=='sub4' and btask['status']=='ok' and btask['value']=='5' and bcode=='(define-function sub4 (x) (- x 4))',
      'B_eval_add7':len(tB)>=2 and tB[1]=='eval|add7|ok|14',
      'B_no_learning_commands':all(':dualnumlearn' not in x and ':dualtemplearn' not in x and ':dualcodelearn' not in x and ':codeload' not in x for x in linesB),
      'C_meow_no_hijack':len(hijack)==0,
      'C_meow_38_preserved':weak/38>=0.842 and strict/38>=0.842 and cat_ok/max(1,in_dom)>=0.80,
      'D_control_fallback':bool(tD) and not tD[0].startswith('task|'),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0658','timing':{'A':timeA,'B':timeB,'C':timeC,'D':timeD},
         'A':{'talks':tA,'files':filesA},'B':{'talks':tB,'task':btask,'code':bcode},
         'C':{'meow_weak':weak,'meow_strict':strict,'meow_cat':cat_ok,'meow_in_dom':in_dom,'hijack':hijack},
         'D':{'talks':tD},'checks':checks,'pass':ok}
    (OUT/'code_task_pipeline_audit.json').write_text(json.dumps(res,indent=2))
    print('CTP timing',res['timing'])
    print('CTP A',[(f['parsed'],f['code'],f['ok']) for f in filesA],'followup',tA[1] if len(tA)>1 else None)
    print('CTP B',tB,btask,bcode)
    print('CTP C meow',weak,strict,cat_ok,'/',in_dom,'hijack',len(hijack))
    print('CTP D',tD)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-CODE-TASK-PIPE','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
