#!/usr/bin/env python3
"""G-DLM-TEMPLATE-SYNTH: REPL parameterized Maru code template induction."""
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
    tmp=OUT/'tpl_worker_tmp.l';parts=[code.strip()]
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
 'sub4':(['(sub4 10)','(sub4 8)'],['6','4']),
 'mul5':(['(mul5 6)','(mul5 2)'],['30','10']),
 'mll-tok-push':(['(car (mll-tok-push (list 1 2) 5))','(car (cdr (mll-tok-push (list 1 2) 5)))'],['5','1']),
 'add8':(['(add8 5)','(add8 10)'],['13','18']),
 'sub6':(['(sub6 10)','(sub6 8)'],['4','2']),
 'mul9':(['(mul9 3)','(mul9 2)'],['27','18']),
}
def main():
    axioms=ROOT/'data/maru_code_axioms.tsv';templates=ROOT/'data/maru_code_templates.tsv'
    reqs=[('add 7 to a number','add7',OUT/'tpl_add7.l'),
          ('subtract 4 from a number','sub4',OUT/'tpl_sub4.l'),
          ('multiply a number by 5','mul5',OUT/'tpl_mul5.l'),
          ('put a value at the front of a list','mll-tok-push',OUT/'tpl_push.l')]
    state=OUT/'template_state.l'
    linesA=[':dualreset',f':dualcodelearn {axioms}',f':dualtemplearn {templates}',':dualstatus']
    linesA += [f':code {r} {f}' for r,fn,f in reqs]
    linesA += [f':save {state}',':dualstatus']
    rcA,outA,timeA=run_repl(linesA)
    tl=re.search(r'@@CMD \(dualtemplearn ([^\n]*?)\)@@',outA)
    codesA=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outA)
    genA=[]
    for (r,efn,f),cs in zip(reqs,codesA):
        p=cs.split('|');fn=p[0] if p else '';sup=p[1] if len(p)>1 else '0'
        code=f.read_text().strip() if f.exists() else ''
        calls,exp=TESTS[efn];wok,vals=worker_run(code,calls) if code else (False,[])
        genA.append({'req':r,'expected':efn,'fn':fn,'support':sup,'code':code,'vals':vals,'expected_vals':exp,'exact':wok and vals==exp})
    # B: fresh load only, heldout new numbers and literal
    reqsB=[('add 8 to a number','add8',OUT/'tpl_add8_load.l'),
           ('subtract 6 from a number','sub6',OUT/'tpl_sub6_load.l'),
           ('multiply a number by 9','mul9',OUT/'tpl_mul9_load.l'),
           ('put a value at the front of a list','mll-tok-push',OUT/'tpl_push_load.l')]
    linesB=[f':load {state}',':dualstatus']+[f':code {r} {f}' for r,fn,f in reqsB]+[':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    loadB=re.search(r'@@CMD \(loaded ([^\n]*?)\)@@',outB)
    codesB=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outB)
    genB=[]
    for (r,efn,f),cs in zip(reqsB,codesB):
        p=cs.split('|');fn=p[0] if p else '';sup=p[1] if len(p)>1 else '0'
        code=f.read_text().strip() if f.exists() else ''
        calls,exp=TESTS[efn];wok,vals=worker_run(code,calls) if code else (False,[])
        genB.append({'req':r,'expected':efn,'fn':fn,'support':sup,'code':code,'vals':vals,'expected_vals':exp,'exact':wok and vals==exp})
    # C control no templearn/load
    linesC=[':dualreset',f':code add 7 to a number {OUT}/tpl_ctrl.l',':dualstatus']
    rcC,outC,timeC=run_repl(linesC)
    codesC=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outC)
    checks={
      'rc0':rcA==0 and rcB==0 and rcC==0,
      'A_template_learned':bool(tl and tl.group(1)=='rows|9|templates|3'),
      'A_codegen_4_correct':len(codesA)==4 and len(genA)==4 and all(g['fn']==g['expected'] and int(g['support'] or 0)>0 and g['exact'] for g in genA),
      'A_generated_sources':all('(define-function' in g['code'] for g in genA),
      'A_state_saved':state.exists() and state.stat().st_size>1000 and 'pv-dual-saved-templates' in state.read_text(errors='ignore'),
      'B_loaded':bool(loadB),
      'B_template_persisted_codegen':len(codesB)==4 and len(genB)==4 and all(g['fn']==g['expected'] and int(g['support'] or 0)>0 and g['exact'] for g in genB),
      'B_no_learning_commands':all(':dualtemplearn' not in x and ':dualcodelearn' not in x for x in linesB),
      'C_control_none':bool(codesC) and codesC[0].startswith('none|0|'),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0649','timing':{'A':timeA,'B':timeB,'C':timeC},
         'A':{'templearn':tl.group(1) if tl else None,'gen':genA,'save':str(state)},
         'B':{'load':loadB.group(0) if loadB else None,'gen':genB},
         'C':{'code':codesC[0] if codesC else None},
         'checks':checks,'pass':ok}
    (OUT/'template_synth_audit.json').write_text(json.dumps(res,indent=2))
    print('TPL timing',res['timing'],'learn',res['A']['templearn'])
    print('TPL A',[(g['expected'],g['fn'],g['support'],g['exact'],g['code']) for g in genA])
    print('TPL B',[(g['expected'],g['fn'],g['support'],g['exact'],g['code']) for g in genB])
    print('TPL C',codesC[0] if codesC else None,'loadB',res['B']['load'])
    if not ok:print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-TEMPLATE-SYNTH','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
