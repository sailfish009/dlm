#!/usr/bin/env python3
"""G-DLM-SESSION-MEMORY: conversational summary over shared dual history."""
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
def parse_memory(txt):
    if not txt.startswith('memory|'):return None
    p=txt.split('|',7)
    if len(p)<8:return None
    return {'total':int(p[1]),'web':int(p[2]),'code':int(p[3]),'eval':int(p[4]),
            'lastfn':p[5],'lastresult':p[6],'lasttopic':p[7]}
def parse_normal(txt):
    if txt.startswith(('memory|','task|','eval|','web|','code|','edit|')):return None
    p=txt.split('|',3)
    if len(p)>=4:
        try:s=int(p[2])
        except Exception:s=0
        return {'pred':p[0],'score':p[1],'support':s,'answer':p[3]}
    return {'pred':'context','score':'0','support':1,'answer':txt}
def main():
    nw=ROOT/'data/maru_number_words.tsv';axioms=ROOT/'data/maru_code_axioms.tsv'
    single=ROOT/'data/maru_code_templates.tsv';multi=ROOT/'data/maru_code_multislot.tsv'
    state=OUT/'session_memory_state.l'
    linesA=[':dualreset',':webreset',':webcycle 4 0',':talk what is water',
            f':dualnumlearn {nw}',f':dualcodelearn {axioms}',
            f':dualtemplearn {single}',f':dualtemplearn {multi}',
            ':talk write a function that adds seven to a number',
            ':talk change 7 to 9',':talk evaluate add9 on 5',
            ':talk what do you remember',f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    tA=talks(outA);mA=parse_memory(tA[-1]) if tA else None
    linesB=[f':load {state}',':talk what do you remember',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    tB=talks(outB);mB=parse_memory(tB[0]) if tB else None
    rcC,outC,timeC=run_repl([':dualreset',':talk what do you remember'])
    tC=talks(outC);mC=parse_memory(tC[0]) if tC else None
    # D Meow benchmark
    meow=Path('/research/dlm_v0.0646/out/dual_state_B.l')
    linesD=[f':load {meow}',f':dualnumlearn {nw}',f':dualtemplearn {single}',f':dualtemplearn {multi}']
    linesD += [f':talk {p}' for p,c in EVAL_PROMPTS]
    rcD,outD,timeD=run_repl(linesD)
    tD=talks(outD)
    weak=strict=0;cat_ok=0;in_dom=0;hijack=[]
    for (prompt,cat),m in zip(EVAL_PROMPTS,tD[:len(EVAL_PROMPTS)]):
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
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0 and rcD==0,
      'A_memory_exact':mA is not None and mA['total']==8 and mA['web']==2 and mA['code']==4 and mA['eval']==2 and mA['lastfn']=='add9' and mA['lastresult']=='14' and mA['lasttopic']=='water',
      'A_state_saved':state.exists() and 'pv-dual-saved-history' in state.read_text(errors='ignore'),
      'B_loaded_memory':mB is not None and mB['total']==9 and mB['web']==2 and mB['code']==4 and mB['eval']==2 and mB['lastfn']=='add9' and mB['lastresult']=='14',
      'B_no_learning_commands':all(':dualnumlearn' not in x and ':dualtemplearn' not in x and ':dualcodelearn' not in x and ':webcycle' not in x for x in linesB),
      'C_empty_memory':mC is not None and mC['total']==0 and mC['web']==0 and mC['code']==0 and mC['eval']==0,
      'D_meow_no_hijack':len(hijack)==0,
      'D_meow_38_preserved':weak/38>=0.842 and strict/38>=0.842 and cat_ok/max(1,in_dom)>=0.80,
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0660','timing':{'A':timeA,'B':timeB,'C':timeC,'D':timeD},
         'A':{'talks':tA,'memory':mA},'B':{'talks':tB,'memory':mB},
         'C':{'talks':tC,'memory':mC},
         'D':{'meow_weak':weak,'meow_strict':strict,'meow_cat':cat_ok,'meow_in_dom':in_dom,'hijack':hijack},
         'checks':checks,'pass':ok}
    (OUT/'session_memory_audit.json').write_text(json.dumps(res,indent=2))
    print('MEM timing',res['timing'])
    print('MEM A',tA[-1] if tA else None,'B',tB,'C',tC)
    print('MEM D meow',weak,strict,cat_ok,'/',in_dom,'hijack',len(hijack))
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-SESSION-MEMORY','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
