#!/usr/bin/env python3
"""G-DLM-NUMWORD-TEMPLATE: learned number words in REPL code templates."""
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
    tmp=OUT/'nw_worker_tmp.l';parts=[code.strip()]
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
 'sub5':(['(sub5 10)','(sub5 8)'],['5','3']),
 'mul9':(['(mul9 3)','(mul9 2)'],['27','18']),
 'add4':(['(add4 6)','(add4 2)'],['10','6']),
 'mll-tok-push':(['(car (mll-tok-push (list 1 2) 5))','(car (cdr (mll-tok-push (list 1 2) 5)))'],['5','1']),
 'add10':(['(add10 5)','(add10 10)'],['15','20']),
 'sub6':(['(sub6 10)','(sub6 8)'],['4','2']),
 'mul8':(['(mul8 3)','(mul8 2)'],['24','16']),
}
def main():
    nw=ROOT/'data/maru_number_words.tsv';axioms=ROOT/'data/maru_code_axioms.tsv';templates=ROOT/'data/maru_code_templates.tsv'
    reqsA=[('add seven to a number','add7',OUT/'nw_add7.l'),
           ('subtract five from a number','sub5',OUT/'nw_sub5.l'),
           ('multiply a number by nine','mul9',OUT/'nw_mul9.l'),
           ('add 4 to a number','add4',OUT/'nw_add4.l'),
           ('put a value at the front of a list','mll-tok-push',OUT/'nw_push.l')]
    state=OUT/'numword_state.l'
    linesA=[':dualreset',f':dualnumlearn {nw}',f':dualcodelearn {axioms}',f':dualtemplearn {templates}']
    linesA += [f':code {r} {f}' for r,fn,f in reqsA]
    linesA += [f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    numA=re.search(r'@@CMD \(dualnumlearn ([^\n]*?)\)@@',outA)
    tplA=re.search(r'@@CMD \(dualtemplearn ([^\n]*?)\)@@',outA)
    codesA=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outA)
    genA=[]
    for (r,efn,f),cs in zip(reqsA,codesA):
        p=cs.split('|');fn=p[0] if p else '';sup=p[1] if len(p)>1 else '0'
        code=f.read_text().strip() if f.exists() else ''
        calls,exp=TESTS[efn];wok,vals=worker_run(code,calls) if code else (False,[])
        genA.append({'req':r,'expected':efn,'fn':fn,'support':sup,'code':code,'vals':vals,'expected_vals':exp,'exact':wok and vals==exp})
    reqsB=[('add ten to a number','add10',OUT/'nw_add10_load.l'),
           ('subtract six from a number','sub6',OUT/'nw_sub6_load.l'),
           ('multiply a number by eight','mul8',OUT/'nw_mul8_load.l')]
    linesB=[f':load {state}',':dualstatus']+[f':code {r} {f}' for r,fn,f in reqsB]
    rcB,outB,timeB=run_repl(linesB)
    codesB=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outB)
    genB=[]
    for (r,efn,f),cs in zip(reqsB,codesB):
        p=cs.split('|');fn=p[0] if p else '';sup=p[1] if len(p)>1 else '0'
        code=f.read_text().strip() if f.exists() else ''
        calls,exp=TESTS[efn];wok,vals=worker_run(code,calls) if code else (False,[])
        genB.append({'req':r,'expected':efn,'fn':fn,'support':sup,'code':code,'vals':vals,'expected_vals':exp,'exact':wok and vals==exp})
    linesC=[':dualreset',f':dualtemplearn {templates}',':code add seven to a number out/nw_ctrl.l',':dualstatus']
    rcC,outC,timeC=run_repl(linesC)
    codesC=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outC)
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0,
      'A_numword_learned':bool(numA and numA.group(1)=='rows|10|words|10'),
      'A_templates_learned':bool(tplA and tplA.group(1)=='rows|9|templates|3'),
      'A_codegen_5_correct':len(codesA)==5 and len(genA)==5 and all(g['fn']==g['expected'] and int(g['support'] or 0)>0 and g['exact'] for g in genA),
      'A_source_defs':all('(define-function' in g['code'] for g in genA),
      'A_state_saved':state.exists() and 'pv-dual-saved-numwords' in state.read_text(errors='ignore') and 'pv-dual-saved-templates' in state.read_text(errors='ignore'),
      'B_load_codegen_3_correct':len(codesB)==3 and len(genB)==3 and all(g['fn']==g['expected'] and int(g['support'] or 0)>0 and g['exact'] for g in genB),
      'B_no_learning_commands':all(':dualnumlearn' not in x and ':dualtemplearn' not in x and ':dualcodelearn' not in x for x in linesB),
      'C_without_numwords_none':bool(codesC) and codesC[0].startswith('none|0|'),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0650','timing':{'A':timeA,'B':timeB,'C':timeC},
         'A':{'numlearn':numA.group(1) if numA else None,'templearn':tplA.group(1) if tplA else None,'gen':genA,'save':str(state)},
         'B':{'gen':genB},'C':{'code':codesC[0] if codesC else None},'checks':checks,'pass':ok}
    (OUT/'numword_template_audit.json').write_text(json.dumps(res,indent=2))
    print('NW timing',res['timing'],'A learn',res['A']['numlearn'],res['A']['templearn'])
    print('NW A',[(g['expected'],g['fn'],g['support'],g['exact'],g['code']) for g in genA])
    print('NW B',[(g['expected'],g['fn'],g['support'],g['exact'],g['code']) for g in genB])
    print('NW C',codesC[0] if codesC else None)
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-NUMWORD-TEMPLATE','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
