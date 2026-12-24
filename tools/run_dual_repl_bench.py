#!/usr/bin/env python3
"""G-DLM-DUAL-REPL-BRIDGE: DLM REPL NL dialogue + Maru Lisp bridge benchmark."""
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
    st=time.time()
    p=subprocess.run(cmd,input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=240,cwd=str(ROOT),env={**os.environ,'MARU_ROOT':'/research/maru_v0.0027'})
    el=round(time.time()-st,2)
    return p.returncode,(p.stdout or '')+(p.stderr or ''),el
def worker_run(code,calls):
    tmp=OUT/'dual_worker_tmp.l'
    parts=[code.strip()]
    for i,expr in enumerate(calls):
        parts.append(f'(print "@@DUAL R{i} " {expr} "@@\\n")')
    tmp.write_text('\n'.join(parts)+'\n')
    try:
        p=subprocess.run([str(BARE),str(BOOT),str(tmp)],capture_output=True,text=True,timeout=10)
        out=(p.stdout or '')+(p.stderr or '')
        vals=[]
        for i in range(len(calls)):
            m=re.search(r'@@DUAL R'+str(i)+r' (.*?)@@',out,re.S)
            vals.append(m.group(1).strip() if m else 'MISSING')
        return p.returncode==0 and all(v!='MISSING' for v in vals),vals,out
    except Exception as e:
        return False,[],str(e)
TESTS_EQ={
 'mti-min': (['(mti-min 3 7)','(mti-min 9 2)'],['3','2'],'3'),
 'mll-tok-push': (['(car (mll-tok-push (list 1 2) 5))','(car (cdr (mll-tok-push (list 1 2) 5)))'],['5','1'],'5'),
 'mti-list-node?': (['(mti-list-node? (list 1))','(mti-list-node? 3)'],['true','()'],'true'),
 'dual-inc': (['(dual-inc 4)','(dual-inc 9)'],['5','10'],'5'),
}
def main():
    data_meow=ROOT/'data/meow_train_3000.tsv'
    data_code=ROOT/'data/maru_code_axioms.tsv'
    sample=ROOT/'data/dual_sample.l'
    # Session A: NL learn/talk + code axioms + NL->code generation + codeload
    linesA=[':dualreset',':meowreset',f':meowingest {data_meow}',':meowfit',
            f':dualcodelearn {data_code}',':dualstatus']
    linesA += [f':talk {p}' for p,c in EVAL_PROMPTS]
    reqs=['give me the smaller number of two values',
          'put a value at the front of a list',
          'test if a value is a pair']
    outfiles=[OUT/f'dual_gen_{i}.l' for i in range(3)]
    for req,of in zip(reqs,outfiles):
        linesA.append(f':code {req} {of}')
    linesA.append(f':codeload {sample}')
    linesA.append(':explain')
    linesA.append(':dualstatus')
    rcA,outA,timeA=run_repl(linesA)
    # parse Session A
    talks=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outA)
    nl_rows=[]
    for (prompt,cat),m in zip(EVAL_PROMPTS,talks):
        parts=m.split('|',3)
        pred,score,support,text=(parts+['']*4)[:4]
        wok,_=passes_filters(text,None if cat=='hard_negative' else cat)
        sok,why=strict_ok(text,cat)
        try:support_i=int(support)
        except Exception:support_i=0
        nl_rows.append({'prompt':prompt,'gold':cat,'pred':pred,'score':score,
                        'support':support_i,'weak':bool(wok),'strict':bool(sok),
                        'strict_reason':why,'output':text})
    weak=sum(r['weak'] for r in nl_rows);strict=sum(r['strict'] for r in nl_rows)
    in_dom=[r for r in nl_rows if r['gold']!='hard_negative']
    cat_ok=sum(1 for r in in_dom if r['pred']==r['gold'])
    ingest_m=re.search(r'@@CMD \(meowingest rows (\d+) cats (\d+) sentences (\d+) words (\d+) cueupdates (\d+)\)@@',outA)
    codelearn_m=re.search(r'@@CMD \(dualcodelearn (rows\|\d+\|\d+)\)@@',outA)
    gen_cmds=re.findall(r'@@CMD \(dualcode ([^\n]*?)\)@@',outA)
    parse_cmds=re.findall(r'@@CMD \(dualparse ([^\n]*?)\)@@',outA)
    explain_cmds=re.findall(r'@@CMD \(explain ([^\n]*?)\)@@',outA)
    # evaluate generated files with worker
    expected_fns=['mti-min','mll-tok-push','mti-list-node?']
    gen_details=[];gen_ok=True;all_worker_exact=True
    for i,(cmdstr,exp_fn,of) in enumerate(zip(gen_cmds,expected_fns,outfiles)):
        parts=cmdstr.split('|')
        fn=parts[0] if parts else '';support=parts[1] if len(parts)>1 else '0';path=parts[2] if len(parts)>2 else ''
        code=Path(path).read_text().strip() if Path(path).exists() else ''
        calls,expected,primary=TESTS_EQ.get(exp_fn,([],[],''))
        wok,wvals,wout=worker_run(code,calls) if code else (False,[],'')
        exact=wok and wvals==expected
        if exact:all_worker_exact=True
        else:all_worker_exact=False
        if fn!=exp_fn or int(support or 0)<=0:gen_ok=False
        resfile=OUT/f'dual_result_{i}.txt';resfile.write_text((wvals[0] if wvals else '')+'\n')
        gen_details.append({'request':reqs[i],'expected_fn':exp_fn,'selected_fn':fn,
                            'support':support,'path':path,'code':code,
                            'worker_vals':wvals,'worker_expected':expected,
                            'worker_exact':exact,'primary_result':(wvals[0] if wvals else ''),
                            'result_file':str(resfile)})
    # worker for sample
    sample_code=sample.read_text().strip();s_calls,s_exp,s_primary=TESTS_EQ['dual-inc']
    s_wok,s_wvals,s_wout=worker_run(sample_code,s_calls)
    sample_exact=s_wok and s_wvals==s_exp
    sample_result_file=OUT/'dual_sample_result.txt';sample_result_file.write_text((s_wvals[0] if s_wvals else '')+'\n')
    # Session B: same-session codeload + observe + talk follow-up + explain for 3 generated + sample
    linesB=[':dualreset',f':dualcodelearn {data_code}',':dualstatus']
    for i,(fn,det) in enumerate(zip(expected_fns,gen_details)):
        f=det['path'];rf=det['result_file']
        linesB += [f':codeload {f}',f':dualobserve {rf}',':talk what did it return',':explain']
    linesB += [f':codeload {sample}',f':dualobserve {sample_result_file}',
               ':talk what did it return',':explain',':dualstatus']
    rcB,outB,timeB=run_repl(linesB)
    parsesB=re.findall(r'@@CMD \(dualparse ([^\n]*?)\)@@',outB)
    observesB=re.findall(r'@@CMD \(dualobserve ([^\n]*?)\)@@',outB)
    talksB=re.findall(r'@@CMD \(dualtalk ([^\n]*?)\)@@',outB)
    explainsB=re.findall(r'@@CMD \(explain ([^\n]*?)\)@@',outB)
    statusB=re.findall(r'@@CMD \(dualstatus ([^\n]*?)\)@@',outB)
    followups=[];all_follow=True;all_parse=True;all_explain=True
    expected_seq=[('mti-min',2,'if',gen_details[0]['primary_result']),
                  ('mll-tok-push',2,'cons',gen_details[1]['primary_result']),
                  ('mti-list-node?',1,'pair?',gen_details[2]['primary_result']),
                  ('dual-inc',1,'+',s_wvals[0] if s_wvals else '')]
    for idx,(fn,arity,head,result) in enumerate(expected_seq):
        parse_txt=parsesB[idx] if idx<len(parsesB) else ''
        pp=parse_txt.split('|')
        p_ok=(len(pp)>=3 and pp[0]==fn and pp[1]==str(arity) and pp[2]==head)
        if not p_ok:all_parse=False
        talk_txt=talksB[idx] if idx<len(talksB) else ''
        t_ok=(result in talk_txt)
        if not t_ok:all_follow=False
        exp_txt=explainsB[idx] if idx<len(explainsB) else ''
        e_ok=(fn in exp_txt and result in exp_txt)
        if not e_ok:all_explain=False
        followups.append({'fn':fn,'parse':parse_txt,'parse_ok':p_ok,'talk':talk_txt,
                          'talk_ok':t_ok,'explain':exp_txt,'explain_ok':e_ok,
                          'result_expected':result})
    checks={
      'rc0_sessions':rcA==0 and rcB==0,
      'repl_session_A':('@@DUAL-OUT (repl' in outA) and ('@@DUAL-READY' in outA),
      'repl_session_B':('@@DUAL-OUT (repl' in outB) and ('@@DUAL-STATUS' in outB),
      'ingest_meow_3000':bool(ingest_m and int(ingest_m.group(1))==3000 and int(ingest_m.group(2))==15),
      'dualcodelearn_3':bool(codelearn_m and codelearn_m.group(1)=='rows|3|3'),
      'nl_count_38':len(talks)==38,
      'nl_weak_ge_842':weak/38>=0.842,
      'nl_strict_ge_842':strict/38>=0.842,
      'nl_category_ge_80':cat_ok/len(in_dom)>=0.80,
      'nl_support_positive':all(r['support']>0 for r in nl_rows),
      'codegen_selected_correct':len(gen_cmds)==3 and gen_ok,
      'codegen_worker_exact':all_worker_exact,
      'sample_worker_exact':sample_exact,
      'codeload_parse_ok':all_parse,
      'observe_recorded':len(observesB)==4,
      'followup_return_ok':all_follow and len(talksB)==4,
      'explain_ok':all_explain and len(explainsB)==4,
      'session_turns_tracked':bool(statusB and int(statusB[-1].split('|')[0])>=12),
    }
    ok=all(checks.values())
    res={'version':'dlm_v0.0645','sessions':{'A_seconds':timeA,'B_seconds':timeB,'rcA':rcA,'rcB':rcB},
         'nl':{'weak':weak,'strict':strict,'n':38,'in_domain_correct':cat_ok,'in_domain_n':len(in_dom),
               'weak_rate':round(weak/38,4),'strict_rate':round(strict/38,4),
               'in_domain_rate':round(cat_ok/len(in_dom),4),'rows':nl_rows},
         'code_examples':{'learned':codelearn_m.group(1) if codelearn_m else None,'gen':gen_details,
                          'sample':{'code':sample_code,'worker_vals':s_wvals,'expected':s_exp,'exact':sample_exact}},
         'session_B':{'parse':parsesB,'observe':observesB,'talk':talksB,'explain':explainsB,'status':statusB,'followups':followups},
         'checks':checks,'pass':ok}
    (OUT/'dual_repl_bridge_audit.json').write_text(json.dumps(res,indent=2))
    print('DUAL NL weak/strict/cat',weak,'/',strict,'/',cat_ok,'/',len(in_dom))
    print('DUAL codegen',[(d['expected_fn'],d['selected_fn'],d['support'],d['worker_exact'],d['primary_result']) for d in gen_details])
    print('DUAL sample',s_wvals,s_exp,sample_exact,'sessionB status',statusB[-1] if statusB else None)
    print('DUAL followups',[(f['fn'],f['parse_ok'],f['talk_ok'],f['explain_ok'],f['talk']) for f in followups])
    if not ok:
        print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
        for r in nl_rows:
            if not r['strict']:print('NLFAIL',r['gold'],r['pred'],r['strict_reason'],r['output'])
    print('G-DLM-DUAL-REPL-BRIDGE','PASS' if ok else 'FAIL')
    if not ok:sys.exit(1)
if __name__=='__main__':main()
