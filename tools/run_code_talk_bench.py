#!/usr/bin/env python3
"""G-DLM-CODE-TALK: conversational NL->Maru code task routing in REPL."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'));sys.path.insert(0,'/research/MeowLLM')
from maru_runtime import require_runtime, channel_files
from meow.eval_cases import EVAL_PROMPTS
from meow.rules import passes_filters, has_cat_vocab, has_required_category_vocab, count_words
MARU=Path('/research/maru_v0.0027');BARE=MARU/'runtime/maru-socket';BOOT=MARU/'src/maru/boot.l'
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
def worker_run(code,calls):
    tmp=OUT/'ct_worker_tmp.l';parts=[code.strip()]
    for i,expr in enumerate(calls):parts.append(f'(print "@@DUAL R{i} " {expr} "@@\\n")')
    tmp.write_text('\n'.join(parts)+'\n')
    p=subprocess.run([str(BARE),str(BOOT),str(tmp)],capture_output=True,text=True,timeout=10)
    out=(p.stdout or '')+(p.stderr or '')
    vals=[]
    for i in range(len(calls)):
        m=re.search(r'@@DUAL R'+str(i)+r' (.*?)@@',out,re.S)
        vals.append(m.group(1).strip() if m else 'MISSING')
    return p.returncode==0 and all(v!='MISSING' for v in vals),vals
TESTS={
 'add7':(['(add7 5)','(add7 10)'],['12','17']),
 'lin':(['(lin 4)','(lin 0)'],['26','2']),
 'mll-tok-push':(['(car (mll-tok-push (list 1 2) 5))','(car (cdr (mll-tok-push (list 1 2) 5)))'],['5','1']),
 'add8':(['(add8 4)','(add8 10)'],['12','18']),
}
def parse_code_talk(txt):
    if not txt.startswith('code|'):return None
    p=txt.split('|',3)
    if len(p)<4:return None
    return {'prefix':'code','fn':p[1],'support':p[2],'path':p[3]}
def parse_normal(txt):
    if txt.startswith('code|'):return None
    p=txt.split('|',3)
    if len(p)>=4:
        try:s=int(p[2])
        except Exception:s=0
        return {'pred':p[0],'score':p[1],'support':s,'answer':p[3]}
    return {'pred':'context','score':'0','support':1,'answer':txt}
def main():
    nw=ROOT/'data/maru_number_words.tsv';axioms=ROOT/'data/maru_code_axioms.tsv'
    single=ROOT/'data/maru_code_templates.tsv';multi=ROOT/'data/maru_code_multislot.tsv'
    state=OUT/'code_talk_state.l'
    promptsA=['write a function that adds seven to a number',
              'create a maru function that multiplies a number by six and adds two',
              'make a function that puts a value at the front of a list']
    linesA=[':dualreset',f':dualnumlearn {nw}',f':dualcodelearn {axioms}',
            f':dualtemplearn {single}',f':dualtemplearn {multi}']
    linesA += [f':talk {p}' for p in promptsA]
    linesA += [f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    talksA=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outA)
    genA=[]
    for p,t in zip(promptsA,talksA):
        ct=parse_code_talk(t)
        code=''
        if ct:
            pf=ROOT/ct['path']
            code=pf.read_text().strip() if pf.exists() else ''
        wk=ct['fn'] if ct else ''
        calls,exp=TESTS.get(wk,([],[]))
        wok,vals=worker_run(code,calls) if code else (False,[])
        genA.append({'prompt':p,'talk':t,'parsed':ct,'code':code,'vals':vals,'expected':exp,'exact':wok and vals==exp})
    # B load state only, new code-talk and context/explain
    resfile=OUT/'ct_min_result.txt';resfile.write_text('12\n')
    linesB=[f':load {state}',':talk write a function that adds eight to a number',
            f':codeload {OUT}/dualtalk_gen_1.l',f':dualobserve {resfile}',
            ':talk what did it return',':explain',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    talksB=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outB)
    ctB=parse_code_talk(talksB[0]) if talksB else None
    codeB=''
    if ctB:
        pf=ROOT/ctB['path'];codeB=pf.read_text().strip() if pf.exists() else ''
    calls,exp=TESTS.get(ctB['fn'] if ctB else '',([],[]))
    wokB,valsB=worker_run(codeB,calls) if codeB else (False,[])
    explainB=re.findall(r'@@CMD \(explain ([^\n]*?)\)@@',outB)
    statusB=re.findall(r'@@CMD \(dualstatus ([^\n]*?)\)@@',outB)
    # C MeowLLM benchmark with loaded v0646 Meow state + code templates
    meow_state=Path('/research/dlm_v0.0646/out/dual_state_B.l')
    linesC=[f':load {meow_state}',f':dualnumlearn {nw}',f':dualtemplearn {single}',f':dualtemplearn {multi}']
    linesC += [f':talk {p}' for p,c in EVAL_PROMPTS]
    rcC,outC,timeC=run_repl(linesC)
    talksC=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outC)
    weak=strict=0;cat_ok=0;in_dom=0;code_hits=[]
    for (prompt,cat),m in zip(EVAL_PROMPTS,talksC):
        nr=parse_normal(m)
        if nr is None:
            code_hits.append([prompt,m])
            if cat!='hard_negative':in_dom+=1
            continue
        wok,_=passes_filters(nr['answer'],None if cat=='hard_negative' else cat)
        sok,why=strict_ok(nr['answer'],cat)
        weak+=int(wok);strict+=int(sok)
        if cat!='hard_negative':
            in_dom+=1
            if nr['pred']==cat:cat_ok+=1
    # D no-template control
    linesD=[':dualreset',':talk write a function that adds seven to a number']
    rcD,outD,timeD=run_repl(linesD)
    talksD=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outD)
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0 and rcD==0,
      'A_code_talk_3_files':len(talksA)==3 and len(genA)==3 and all(g['parsed'] is not None and int(g['parsed']['support'] or 0)>=1500 and g['exact'] for g in genA),
      'A_expected_fns':[g['parsed']['fn'] if g['parsed'] else '' for g in genA]==['add7','lin','mll-tok-push'],
      'A_sources_rendered':['(+ x 7)' in genA[0]['code'], '(+ (* x 6) 2)' in genA[1]['code'], 'mll-tok-push' in genA[2]['code']]==[True,True,True],
      'A_state_saved':state.exists() and 'pv-dual-saved-templates' in state.read_text(errors='ignore'),
      'B_code_talk_add8':ctB is not None and ctB['fn']=='add8' and wokB and valsB==exp,
      'B_followup':len(talksB)>=2 and talksB[1]=='it returned 12.',
      'B_explain':bool(explainB and 'add7' in explainB[-1] and '12' in explainB[-1]),
      'B_no_learning_commands':all(':dualnumlearn' not in x and ':dualtemplearn' not in x and ':dualcodelearn' not in x for x in linesB),
      'C_meow_no_code_prompt_hijack':len(code_hits)==0,
      'C_meow_38_preserved':weak/38>=0.842 and strict/38>=0.842 and cat_ok/max(1,in_dom)>=0.80,
      'D_control_fallback':bool(talksD) and not talksD[0].startswith('code|'),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0652','timing':{'A':timeA,'B':timeB,'C':timeC,'D':timeD},
         'A':{'gen':genA,'save':str(state)},
         'B':{'talk':talksB,'code':codeB,'vals':valsB,'explain':explainB,'status':statusB},
         'C':{'meow_weak':weak,'meow_strict':strict,'meow_cat':cat_ok,'meow_in_dom':in_dom,'code_hits':code_hits},
         'D':{'talk':talksD},'checks':checks,'pass':ok}
    (OUT/'code_talk_audit.json').write_text(json.dumps(res,indent=2))
    print('CT timing',res['timing'])
    print('CT A',[(g['parsed']['fn'] if g['parsed'] else None,g['parsed']['support'] if g['parsed'] else None,g['exact'],g['code']) for g in genA])
    print('CT B',talksB,ctB,valsB,explainB[-1] if explainB else None)
    print('CT C meow',weak,strict,cat_ok,'/',in_dom,'code hits',len(code_hits))
    print('CT D',talksD)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-CODE-TALK','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
