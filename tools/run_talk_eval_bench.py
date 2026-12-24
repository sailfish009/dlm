#!/usr/bin/env python3
"""G-DLM-TALK-EVAL: conversational execution intent using in-REPL evaluator."""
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
def parse_normal(txt):
    if txt.startswith('eval|') or txt.startswith('code|') or txt.startswith('edit|') or txt.startswith('web|'):return None
    p=txt.split('|',3)
    if len(p)>=4:
        try:s=int(p[2])
        except Exception:s=0
        return {'pred':p[0],'score':p[1],'support':s,'answer':p[3]}
    return {'pred':'context','score':'0','support':1,'answer':txt}
def main():
    nw=ROOT/'data/maru_number_words.tsv';axioms=ROOT/'data/maru_code_axioms.tsv'
    single=ROOT/'data/maru_code_templates.tsv';multi=ROOT/'data/maru_code_multislot.tsv'
    divf=ROOT/'data/dual_div.l';letf=ROOT/'data/dual_let.l';state=OUT/'talk_eval_state.l'
    linesA=[':dualreset',f':dualnumlearn {nw}',f':dualcodelearn {axioms}',
            f':dualtemplearn {single}',f':dualtemplearn {multi}',
            f':codeload {divf}',f':codeload {letf}',
            f':code add 7 to a number {OUT}/tl_add7.l',
            ':talk evaluate add7 on 5',':talk what did it return',':talk run it on 10',
            f':code multiply a number by 6 and add 2 {OUT}/tl_lin62.l',
            ':talk evaluate lin on 4',
            ':talk evaluate dual-div on 8 2',
            ':talk evaluate dual-div on 4 0',
            ':talk evaluate dual-div on 4',
            ':talk evaluate dual-let-add on 3 and 4',
            f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    tA=talks(outA)
    expA=['eval|add7|ok|12','it returned 12.','eval|add7|ok|17',
          'eval|lin|ok|26','eval|dual-div|ok|4',
          'eval|dual-div|error|div0','eval|dual-div|error|arity',
          'eval|dual-let-add|ok|10']
    # B load state only
    linesB=[f':load {state}',':talk evaluate add7 on 5',
            ':talk evaluate dual-let-add on 3 and 4',
            ':talk run add7 on 10',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    tB=talks(outB)
    expB=['eval|add7|ok|12','eval|dual-let-add|ok|10','eval|add7|ok|17']
    # C Meow benchmark
    meow=Path('/research/dlm_v0.0646/out/dual_state_B.l')
    linesC=[f':load {meow}',f':dualnumlearn {nw}',f':dualtemplearn {single}',f':dualtemplearn {multi}',
            f':code add 7 to a number {OUT}/tl_meow_add7.l']
    linesC += [f':talk {p}' for p,c in EVAL_PROMPTS]
    rcC,outC,timeC=run_repl(linesC)
    tC=talks(outC)
    eval_talks=tC if len(tC)>=38 else []
    weak=strict=0;cat_ok=0;in_dom=0;hijack=[]
    for (prompt,cat),m in zip(EVAL_PROMPTS,eval_talks):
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
    # D no fn control
    rcD,outD,timeD=run_repl([':dualreset',':talk evaluate add7 on 5'])
    tD=talks(outD)
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0 and rcD==0,
      'A_conversational_eval_exact':tA==expA,
      'A_context_followup':len(tA)>1 and tA[1]=='it returned 12.',
      'A_state_saved':state.exists() and 'pv-dual-saved-fns' in state.read_text(errors='ignore'),
      'B_load_eval_exact':tB==expB,
      'B_no_learning_commands':all(':dualnumlearn' not in x and ':dualtemplearn' not in x and ':dualcodelearn' not in x and ':codeload' not in x for x in linesB),
      'C_meow_no_hijack':len(hijack)==0,
      'C_meow_38_preserved':weak/38>=0.842 and strict/38>=0.842 and cat_ok/max(1,in_dom)>=0.80,
      'D_control_fallback':bool(tD) and not tD[0].startswith('eval|'),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0656','timing':{'A':timeA,'B':timeB,'C':timeC,'D':timeD},
         'A':{'talks':tA,'expected':expA},'B':{'talks':tB,'expected':expB},
         'C':{'meow_weak':weak,'meow_strict':strict,'meow_cat':cat_ok,'meow_in_dom':in_dom,'hijack':hijack},
         'D':{'talks':tD},'checks':checks,'pass':ok}
    (OUT/'talk_eval_audit.json').write_text(json.dumps(res,indent=2))
    print('TE timing',res['timing'])
    print('TE A',tA)
    print('TE B',tB)
    print('TE C meow',weak,strict,cat_ok,'/',in_dom,'hijack',len(hijack))
    print('TE D',tD)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-TALK-EVAL','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
