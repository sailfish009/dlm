#!/usr/bin/env python3
"""G-DLM-DUAL-PERSIST: dual REPL save/load across fresh Maru processes."""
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
    st=time.time();p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=240,cwd=str(ROOT),env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-st,2)
def worker_run(code,calls):
    tmp=OUT/'persist_worker_tmp.l';parts=[code.strip()]
    for i,expr in enumerate(calls):parts.append(f'(print "@@DUAL R{i} " {expr} "@@\\n")')
    tmp.write_text('\n'.join(parts)+'\n')
    p=subprocess.run([str(BARE),str(BOOT),str(tmp)],capture_output=True,text=True,timeout=10)
    out=(p.stdout or '')+(p.stderr or '')
    vals=[]
    for i in range(len(calls)):
        m=re.search(r'@@DUAL R'+str(i)+r' (.*?)@@',out,re.S)
        vals.append(m.group(1).strip() if m else 'MISSING')
    return p.returncode==0 and all(v!='MISSING' for v in vals),vals
def main():
    meow_tsv=ROOT/'data/meow_train_3000.tsv'; code_tsv=ROOT/'data/maru_code_axioms.tsv'
    stateA=OUT/'dual_state_A.l'; stateB=OUT/'dual_state_B.l'
    # A1: learn, generate 3 code files, save
    reqs=['give me the smaller number of two values','put a value at the front of a list','test if a value is a pair']
    expected_fn=['mti-min','mll-tok-push','mti-list-node?']
    files=[OUT/f'persist_gen_{i}.l' for i in range(3)]
    linesA=[':dualreset',':meowreset',f':meowingest {meow_tsv}',':meowfit',f':dualcodelearn {code_tsv}',f':save {stateA}',':meowstatus',':dualstatus']
    for r,f in zip(reqs,files):linesA.append(f':code {r} {f}')
    linesA.append(f':save {stateA}')  # overwrite with lastfn from generation included
    rcA,outA,timeA=run_repl(linesA)
    ing=re.search(r'@@CMD \(meowingest rows (\d+) cats (\d+) sentences (\d+) words (\d+) cueupdates (\d+)\)@@',outA)
    codel=re.search(r'@@CMD \(dualcodelearn (rows\|\d+\|\d+)\)@@',outA)
    gen_cmds=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outA)
    gen_ok=len(gen_cmds)==3
    worker_ok=True;gen_info=[]
    tests={'mti-min':(['(mti-min 3 7)','(mti-min 9 2)'],['3','2']),
           'mll-tok-push':(['(car (mll-tok-push (list 1 2) 5))','(car (cdr (mll-tok-push (list 1 2) 5)))'],['5','1']),
           'mti-list-node?':(['(mti-list-node? (list 1))','(mti-list-node? 3)'],['true','()'])}
    for i,(cmdstr,efn,of) in enumerate(zip(gen_cmds,expected_fn,files)):
        p=cmdstr.split('|');fn=p[0] if p else '';support=p[1] if len(p)>1 else '0'
        code=of.read_text().strip() if of.exists() else ''
        calls,exp=tests[efn];wok,vals=worker_run(code,calls) if code else (False,[])
        exact=wok and vals==exp
        if fn!=efn or int(support or 0)<=0 or not exact:gen_ok=False;worker_ok=False
        gen_info.append({'expected':efn,'fn':fn,'support':support,'vals':vals,'exact':exact})
    # A2: load stateA in fresh process, load generated min, observe result 3, save stateB
    minfile=files[0];resfile=OUT/'persist_min_result.txt';resfile.write_text('3\n')
    linesA2=[f':load {stateA}',f':codeload {minfile}',f':dualobserve {resfile}',f':save {stateB}',':dualstatus']
    rcA2,outA2,timeA2=run_repl(linesA2)
    # B: fresh process loads stateB only, no learning commands
    linesB=[f':load {stateB}',':meowstatus',':dualstatus']
    linesB += [f':talk {p}' for p,c in EVAL_PROMPTS]
    linesB += [f':code {reqs[0]} {OUT}/persist_regen_min.l',':talk what did it return',':explain',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    # C: empty no-load control
    linesC=[':dualstatus',':meowstatus',':talk hey miso are you there']
    rcC,outC,timeC=run_repl(linesC)
    talks=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outB)
    nl_rows=[];weak=strict=0
    for (prompt,cat),m in zip(EVAL_PROMPTS,talks[:38]):
        parts=m.split('|',3);pred,score,support,text=(parts+['']*4)[:4]
        wok,_=passes_filters(text,None if cat=='hard_negative' else cat)
        sok,why=strict_ok(text,cat);weak+=int(wok);strict+=int(sok)
        try:si=int(support)
        except Exception:si=0
        nl_rows.append({'gold':cat,'pred':pred,'support':si,'weak':bool(wok),'strict':bool(sok),'why':why,'out':text})
    in_dom=[r for r in nl_rows if r['gold']!='hard_negative']
    cat_ok=sum(1 for r in in_dom if r['pred']==r['gold'])
    statusB=re.findall(r'@@CMD \(dualstatus ([^\n]*?)\)@@',outB)
    meowstatusB=re.findall(r'@@CMD \(meowstatus ([^\n]*?)\)@@',outB)
    loadout=re.search(r'@@CMD \(loaded ([^\n]*?)\)@@',outB)
    codeB=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outB)
    talk_follow=talks[38] if len(talks)>38 else ''
    expB=re.findall(r'@@CMD \(explain ([^\n]*?)\)@@',outB)
    talksC=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outC)
    empty_talk=talksC[-1] if talksC else ''
    checks={
      'rc0':rcA==0 and rcA2==0 and rcB==0 and rcC==0,
      'stateA_saved':stateA.exists() and stateA.stat().st_size>10000 and 'pv-md-saved-cue' in stateA.read_text(errors='ignore'),
      'stateB_saved':stateB.exists() and stateB.stat().st_size>10000 and 'pv-dual-saved-fn' in stateB.read_text(errors='ignore'),
      'A1_ingest_3000_cats15':bool(ing and int(ing.group(1))==3000 and int(ing.group(2))==15),
      'A1_codelearn_3':bool(codel and codel.group(1)=='rows|3|3'),
      'A1_codegen_worker_ok':gen_ok and worker_ok and len(gen_info)==3,
      'B_loaded_state':bool(loadout and 'rules 0' in loadout.group(0)) and bool(meowstatusB and meowstatusB[0].startswith('rows 3000 cats 15')),
      'B_no_learning_commands':all(':meowingest' not in x and ':meowfit' not in x and ':dualcodelearn' not in x for x in linesB),
      'B_nl_38':len(talks)>=38 and weak/38>=0.842 and strict/38>=0.842 and cat_ok/len(in_dom)>=0.80,
      'B_nl_support_positive':all(r['support']>0 for r in nl_rows),
      'B_code_regen_correct':len(codeB)==1 and codeB[0].split('|')[0]==expected_fn[0] and int(codeB[0].split('|')[1])>0,
      'B_saved_result_followup':('it returned 3.' in talk_follow),
      'B_saved_result_explain':bool(expB and 'mti-min' in expB[-1] and '3' in expB[-1]),
      'B_turns_loaded_plus_new':bool(statusB and int(statusB[-1].split('|')[0])>=4),
      'C_empty_control':('@@CMD (meowstatus rows 0 cats 0' in outC) and ('hello.' in empty_talk),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0646','timing':{'A1':timeA,'A2':timeA2,'B':timeB,'C':timeC},
         'A':{'ingest':ing.groups() if ing else None,'codelearn':codel.group(1) if codel else None,'gen':gen_info},
         'B':{'load':loadout.group(0) if loadout else None,'meowstatus':meowstatusB[0] if meowstatusB else None,
              'nl':{'weak':weak,'strict':strict,'n':38,'in_domain_correct':cat_ok,'in_domain_n':len(in_dom),
                    'weak_rate':round(weak/38,4),'strict_rate':round(strict/38,4),
                    'in_domain_rate':round(cat_ok/len(in_dom),4),'support_pos':all(r['support']>0 for r in nl_rows),
                    'rows':nl_rows},
              'code_regen':codeB[0] if codeB else None,'followup':talk_follow,
              'explain':expB[-1] if expB else None,'status':statusB[-1] if statusB else None},
         'C_control':{'talk':empty_talk,'meowstatus_present':('rows 0 cats 0' in outC)},
         'checks':checks,'pass':ok}
    (OUT/'dual_persist_audit.json').write_text(json.dumps(res,indent=2))
    print('PERSIST timing',res['timing'],'state sizes',stateA.stat().st_size if stateA.exists() else 0,stateB.stat().st_size if stateB.exists() else 0)
    print('PERSIST B NL',weak,'/',strict,'/',cat_ok,'/',len(in_dom),'status',statusB[-1] if statusB else None)
    print('PERSIST B follow',talk_follow,'explain',expB[-1] if expB else None,'code',codeB[0] if codeB else None)
    print('PERSIST C talk',empty_talk)
    if not ok:
        print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DLM-DUAL-PERSIST','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
