#!/usr/bin/env python3
"""G-DLM-MULTISLOT-TEMPLATE: multi-slot REPL Maru template induction."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from maru_runtime import require_runtime, channel_files
MARU=Path('/research/maru_v0.0027');BARE=MARU/'runtime/maru-socket';BOOT=MARU/'src/maru/boot.l'
OUT=ROOT/'out';OUT.mkdir(exist_ok=True)
def run_repl(lines):
    cmd=[require_runtime()]+channel_files(root=ROOT)+[str(ROOT/'src/agent/dual_repl_run.l')]
    st=time.time();p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=120,cwd=str(ROOT),env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def worker_run(code,calls):
    tmp=OUT/'ms_worker_tmp.l';parts=[code.strip()]
    for i,expr in enumerate(calls):parts.append(f'(print "@@DUAL R{i} " {expr} "@@\\n")')
    tmp.write_text('\n'.join(parts)+'\n')
    try:
        p=subprocess.run([str(BARE),str(BOOT),str(tmp)],capture_output=True,text=True,timeout=10)
        out=(p.stdout or '')+(p.stderr or '')
        vals=[]
        for i in range(len(calls)):
            m=re.search(r'@@DUAL R'+str(i)+r' (.*?)@@',out,re.S)
            vals.append(m.group(1).strip() if m else 'MISSING')
        return p.returncode==0 and all(v!='MISSING' for v in vals),vals
    except Exception as e:return False,[str(e)]
TESTS={
 'add7':(['(add7 5)','(add7 10)'],['12','17']),
 'mll-tok-push':(['(car (mll-tok-push (list 1 2) 5))','(car (cdr (mll-tok-push (list 1 2) 5)))'],['5','1']),
 'lin62':(['(lin 4)','(lin 0)'],['26','2']),
 'lin75':(['(lin 4)','(lin 0)'],['33','5']),
 'lin93':(['(lin 2)','(lin 5)'],['21','48']),
 'lin104':(['(lin 2)','(lin 5)'],['24','54']),
 'sub6':(['(sub6 10)','(sub6 8)'],['4','2']),
}
def main():
    nw=ROOT/'data/maru_number_words.tsv';axioms=ROOT/'data/maru_code_axioms.tsv'
    single=ROOT/'data/maru_code_templates.tsv';multi=ROOT/'data/maru_code_multislot.tsv'
    reqsA=[('add seven to a number','add7',OUT/'ms_add7.l','add7'),
           ('multiply a number by 6 and add 2','lin',OUT/'ms_lin62.l','lin62'),
           ('multiply a number by seven and add five','lin',OUT/'ms_lin75.l','lin75'),
           ('put a value at the front of a list','mll-tok-push',OUT/'ms_push.l','mll-tok-push')]
    state=OUT/'multislot_state.l'
    linesA=[':dualreset',f':dualnumlearn {nw}',f':dualcodelearn {axioms}',
            f':dualtemplearn {single}',f':dualtemplearn {multi}',f':save {state}']
    linesA += [f':code {r} {f}' for r,efn,f,tk in reqsA]
    linesA += [f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    tpls=re.findall(r'@@CMD \(dualtemplearn ([^\n]*?)\)@@',outA)
    codesA=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outA)
    genA=[]
    for (r,efn,f,tk),cs in zip(reqsA,codesA):
        p=cs.split('|');fn=p[0] if p else '';sup=p[1] if len(p)>1 else '0'
        code=f.read_text().strip() if f.exists() else ''
        calls,exp=TESTS[tk];wok,vals=worker_run(code,calls) if code else (False,[])
        genA.append({'req':r,'expected_fn':efn,'fn':fn,'support':sup,'code':code,'vals':vals,'expected_vals':exp,'exact':wok and vals==exp})
    reqsB=[('multiply a number by 9 and add 3','lin',OUT/'ms_lin93_load.l','lin93'),
           ('multiply a number by ten and add four','lin',OUT/'ms_lin104_load.l','lin104'),
           ('subtract six from a number','sub6',OUT/'ms_sub6_load.l','sub6')]
    linesB=[f':load {state}',':dualstatus']+[f':code {r} {f}' for r,efn,f,tk in reqsB]
    rcB,outB,timeB=run_repl(linesB)
    codesB=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outB)
    genB=[]
    for (r,efn,f,tk),cs in zip(reqsB,codesB):
        p=cs.split('|');fn=p[0] if p else '';sup=p[1] if len(p)>1 else '0'
        code=f.read_text().strip() if f.exists() else ''
        calls,exp=TESTS[tk];wok,vals=worker_run(code,calls) if code else (False,[])
        genB.append({'req':r,'expected_fn':efn,'fn':fn,'support':sup,'code':code,'vals':vals,'expected_vals':exp,'exact':wok and vals==exp})
    linesC=[':dualreset',f':dualnumlearn {nw}',f':dualtemplearn {single}',
            f':code multiply a number by 6 and add 2 {OUT}/ms_ctrl.l',':dualstatus']
    rcC,outC,timeC=run_repl(linesC)
    codesC=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outC)
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0,
      'A_learn_single_multi':len(tpls)>=2 and tpls[0]=='rows|9|templates|3' and tpls[1]=='rows|4|templates|4',
      'A_codegen_4_correct':len(codesA)==4 and len(genA)==4 and all(g['fn']==g['expected_fn'] and int(g['support'] or 0)>0 and g['exact'] for g in genA),
      'A_multislot_bodies':'(+ (* x 6) 2)' in genA[1]['code'] and '(+ (* x 7) 5)' in genA[2]['code'],
      'A_state_saved':state.exists() and 'pv-dual-saved-templates' in state.read_text(errors='ignore'),
      'B_load_codegen_3_correct':len(codesB)==3 and len(genB)==3 and all(g['fn']==g['expected_fn'] and int(g['support'] or 0)>0 and g['exact'] for g in genB),
      'B_multislot_loaded':'(+ (* x 9) 3)' in genB[0]['code'] and '(+ (* x 10) 4)' in genB[1]['code'],
      'B_no_learning_commands':all(':dualnumlearn' not in x and ':dualtemplearn' not in x and ':dualcodelearn' not in x for x in linesB),
      'C_single_only_none':bool(codesC) and codesC[0].startswith('none|0|'),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0651','timing':{'A':timeA,'B':timeB,'C':timeC},
         'A':{'templearns':tpls,'gen':genA,'save':str(state)},
         'B':{'gen':genB},'C':{'code':codesC[0] if codesC else None},'checks':checks,'pass':ok}
    (OUT/'multislot_template_audit.json').write_text(json.dumps(res,indent=2))
    print('MSLOT timing',res['timing'],'learn',tpls)
    print('MSLOT A',[(g['expected_fn'],g['fn'],g['support'],g['exact'],g['code']) for g in genA])
    print('MSLOT B',[(g['expected_fn'],g['fn'],g['support'],g['exact'],g['code']) for g in genB])
    print('MSLOT C',codesC[0] if codesC else None)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-MULTISLOT-TEMPLATE','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
