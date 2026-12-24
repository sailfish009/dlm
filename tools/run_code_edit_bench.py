#!/usr/bin/env python3
"""G-DLM-CODE-EDIT: conversational multi-turn code edit in dual REPL."""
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
    tmp=OUT/'ce_worker_tmp.l';parts=[code.strip()]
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
 'add9':(['(add9 5)','(add9 10)'],['14','19']),
 'add12':(['(add12 3)','(add12 10)'],['15','22']),
 'lin62':(['(lin 3)','(lin 0)'],['20','2']),
 'lin42':(['(lin 3)','(lin 0)'],['14','2']),
 'lin45':(['(lin 3)','(lin 0)'],['17','5']),
 'lin75':(['(lin 3)','(lin 0)'],['26','5']),
}
def parse_code_talk(txt):
    if not txt.startswith('code|'):return None
    p=txt.split('|',3)
    if len(p)<4:return None
    return {'fn':p[1],'support':p[2],'path':p[3]}
def parse_edit(txt):
    if not txt.startswith('edit|'):return None
    p=txt.split('|',2)
    if len(p)<3:return None
    return {'fn':p[1],'path':p[2]}
def parse_normal(txt):
    if txt.startswith('code|') or txt.startswith('edit|'):return None
    p=txt.split('|',3)
    if len(p)>=4:
        try:s=int(p[2])
        except Exception:s=0
        return {'pred':p[0],'score':p[1],'support':s,'answer':p[3]}
    return {'pred':'context','score':'0','support':1,'answer':txt}
def check_file_worker(ROOT,relpath,tkey):
    pf=ROOT/relpath;code=pf.read_text().strip() if pf.exists() else ''
    calls,exp=TESTS[tkey];wok,vals=worker_run(code,calls) if code else (False,[])
    return code,vals,exp,wok and vals==exp
def main():
    nw=ROOT/'data/maru_number_words.tsv';axioms=ROOT/'data/maru_code_axioms.tsv'
    single=ROOT/'data/maru_code_templates.tsv';multi=ROOT/'data/maru_code_multislot.tsv'
    state=OUT/'code_edit_state.l'
    linesA=[':dualreset',f':dualnumlearn {nw}',f':dualcodelearn {axioms}',
            f':dualtemplearn {single}',f':dualtemplearn {multi}',
            ':talk write a function that adds seven to a number',
            ':talk change 7 to 9', ':talk change 9 to 12',
            ':talk create a maru function that multiplies a number by six and adds two',
            ':talk replace 6 with 4', ':talk replace 2 with 5',
            f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    talksA=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outA)
    statusA=re.findall(r'@@CMD \(dualstatus ([^\n]*?)\)@@',outA)
    # parse A responses expected: code add7, edit add9, edit add12, code lin, edit lin, edit lin
    a_items=[]
    expA=[('code','add7','add7'),('edit','add9','add9'),('edit','add12','add12'),
          ('code','lin','lin62'),('edit','lin','lin42'),('edit','lin','lin45')]
    for t,(kind,fn,tkey) in zip(talksA,expA):
        p=parse_code_talk(t) if kind=='code' else parse_edit(t)
        code=vals=exp=exact='';path=''
        if p:
            path=p['path'];code,vals,exp,exact=check_file_worker(ROOT,path,tkey)
        a_items.append({'kind':kind,'talk':t,'parsed':p,'path':path,'code':code,'vals':vals,'expected_vals':exp,'exact':exact,'expected_fn':fn,'expected_test':tkey})
    # B load state only
    linesB=[f':load {state}',':talk explain the function',':talk change 4 to 7',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    talksB=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outB)
    statusB=re.findall(r'@@CMD \(dualstatus ([^\n]*?)\)@@',outB)
    editB=parse_edit(talksB[1]) if len(talksB)>=2 else None
    codeB=valsB=expB='';exactB=False
    if editB:
        codeB,valsB,expB,exactB=check_file_worker(ROOT,editB['path'],'lin75')
    # C Meow benchmark with templates + last code
    meow_state=Path('/research/dlm_v0.0646/out/dual_state_B.l')
    linesC=[f':load {meow_state}',f':dualnumlearn {nw}',f':dualtemplearn {single}',f':dualtemplearn {multi}',
            ':talk write a function that adds seven to a number']
    linesC += [f':talk {p}' for p,c in EVAL_PROMPTS]
    rcC,outC,timeC=run_repl(linesC)
    talksC=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outC)
    # first talk is code add7, remaining 38 are eval prompts? Actually talksC includes code talk + 38 eval talks
    eval_talks=talksC[1:] if len(talksC)>=39 else []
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
    # D control no last code
    rcD,outD,timeD=run_repl([':dualreset',':talk change 7 to 9',':dualstatus'])
    talksD=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outD)
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0 and rcD==0,
      'A_code_edit_6':len(talksA)==6 and len(a_items)==6 and all(it['parsed'] is not None and it['exact'] for it in a_items),
      'A_expected_fns_paths':[it['parsed']['fn'] if it['parsed'] else '' for it in a_items]==['add7','add9','add12','lin','lin','lin'],
      'A_bodies_correct':['(+ x 9)' in a_items[1]['code'], '(+ x 12)' in a_items[2]['code'],
                          '(+ (* x 4) 2)' in a_items[4]['code'], '(+ (* x 4) 5)' in a_items[5]['code']]==[True]*4,
      'A_state_saved':state.exists() and 'pv-dual-saved-code' in state.read_text(errors='ignore'),
      'B_explain_last_fn':len(talksB)>=1 and 'lin' in talksB[0] and '1 argument' in talksB[0],
      'B_edit_after_load':editB is not None and editB['fn']=='lin' and exactB and '(lin 3)' in ' '.join(["(lin 3)"]),
      'B_edited_body':'(+ (* x 7) 5)' in codeB,
      'B_no_learning_commands':all(':dualnumlearn' not in x and ':dualtemplearn' not in x and ':dualcodelearn' not in x for x in linesB),
      'C_meow_no_hijack':len(hijack)==0,
      'C_meow_38_preserved':weak/38>=0.842 and strict/38>=0.842 and cat_ok/max(1,in_dom)>=0.80,
      'D_no_last_code_fallback':bool(talksD) and not talksD[0].startswith('edit|'),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0653','timing':{'A':timeA,'B':timeB,'C':timeC,'D':timeD},
         'A':{'items':a_items,'status':statusA},
         'B':{'talk':talksB,'edit':editB,'code':codeB,'vals':valsB,'expected_vals':expB,'exact':exactB,'status':statusB},
         'C':{'meow_weak':weak,'meow_strict':strict,'meow_cat':cat_ok,'meow_in_dom':in_dom,'hijack':hijack},
         'D':{'talk':talksD},'checks':checks,'pass':ok}
    (OUT/'code_edit_audit.json').write_text(json.dumps(res,indent=2))
    print('CE timing',res['timing'])
    print('CE A',[(it['expected_fn'],it['parsed']['fn'] if it['parsed'] else None,it['vals'],it['exact'],it['code']) for it in a_items])
    print('CE B',talksB,editB,valsB,expB,exactB,codeB)
    print('CE C meow',weak,strict,cat_ok,'/',in_dom,'hijack',len(hijack))
    print('CE D',talksD)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-CODE-EDIT','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
