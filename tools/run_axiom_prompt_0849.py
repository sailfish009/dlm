#!/usr/bin/env python3
"""G-DLM-AXIOM-PROMPT-0849: axiom-gated prompt evolution — S1 selects candidate prompt axioms; DLM Horn kernel / Maru VeIR catches errors; only verified axioms are retained in the evolving prompt."""
import argparse, hashlib, importlib.util, json, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0848'); MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0849.jsonl'; PREV=Path('/research/dlm_v0.0848/data/dialogue_timeseries_0848.jsonl')
sys.path.insert(0,str(ROOT/'tools')); import run_superintelligence1_deduction_assist as ded
spec=importlib.util.spec_from_file_location('ts845','/research/dlm_v0.0845/tools/run_dialogue_timeseries_0845.py')
base=importlib.util.module_from_spec(spec); spec.loader.exec_module(base)
base.ROOT=ROOT; base.LEDGER=LEDGER; base.OUT=OUT; base.BASE=BASE
spec2=importlib.util.spec_from_file_location('rep847','/research/dlm_v0.0847/tools/replicate_transfer_0847.py')
rep847=importlib.util.module_from_spec(spec2); spec2.loader.exec_module(rep847)
rep847.ROOT=ROOT; rep847.LEDGER=LEDGER; rep847.OUT=OUT; rep847.BASE=BASE
sha=base.sha; now=base.now
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()]
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
def R(rule_text):
    return ded.parse_rule(rule_text)
AXIOMS=[
 {'id':'h_transitive','kind':'horn','text':'anc(?x,?z) :- par(?x,?y) & anc(?y,?z)','description':'transitive recursive rule for ancestor-like relations (base direct rule exists)',
  'rule':[R('anc(?x,?z) :- par(?x,?y) & anc(?y,?z)')],
  'base':[R('anc(?x,?z) :- par(?x,?z)')],
  'facts':[ded.parse_atom('par(a,b)'),ded.parse_atom('par(b,c)'),ded.parse_atom('par(c,d)')],
  'pos':[ded.parse_atom('anc(a,c)'),ded.parse_atom('anc(a,d)'),ded.parse_atom('anc(b,d)')],
  'neg':[ded.parse_atom('anc(c,a)'),ded.parse_atom('anc(d,a)')]},
 {'id':'h_reverse','kind':'horn','text':'anc(?x,?z) :- par(?z,?x)','description':'reverse-direction rule for ancestor-like relations',
  'rule':[R('anc(?x,?z) :- par(?z,?x)')],
  'base':[R('anc(?x,?z) :- par(?x,?z)')],
  'facts':[ded.parse_atom('par(a,b)'),ded.parse_atom('par(b,c)'),ded.parse_atom('par(c,d)')],
  'pos':[ded.parse_atom('anc(a,c)'),ded.parse_atom('anc(a,d)'),ded.parse_atom('anc(b,d)')],
  'neg':[ded.parse_atom('anc(c,a)'),ded.parse_atom('anc(d,a)')]},
 {'id':'h_onehop','kind':'horn','text':'anc(?x,?z) :- par(?x,?z)','description':'direct one-hop only rule for ancestor-like relations',
  'rule':[R('anc(?x,?z) :- par(?x,?z)')],
  'base':[],
  'facts':[ded.parse_atom('par(a,b)'),ded.parse_atom('par(b,c)'),ded.parse_atom('par(c,d)')],
  'pos':[ded.parse_atom('anc(a,c)'),ded.parse_atom('anc(a,d)')],
  'neg':[ded.parse_atom('anc(c,a)')]},
 {'id':'h_sibling','kind':'horn','text':'sib(?x,?y) :- par(?z,?x) & par(?z,?y)','description':'shared-parent sibling rule',
  'rule':[R('sib(?x,?y) :- par(?z,?x) & par(?z,?y)')],
  'base':[],
  'facts':[ded.parse_atom('par(p,a)'),ded.parse_atom('par(p,b)'),ded.parse_atom('par(q,c)')],
  'pos':[ded.parse_atom('sib(a,b)'),ded.parse_atom('sib(b,a)')],
  'neg':[ded.parse_atom('sib(a,c)')]},
 {'id':'v_add_zero','kind':'veir','text':'x + 0 = x','description':'additive zero identity checked by Maru VeIR rewrite certificate','op':'addi','a':7,'b':0,'claim':7},
 {'id':'v_mul_one','kind':'veir','text':'x * 1 = x','description':'multiplicative one identity checked by Maru VeIR rewrite certificate','op':'muli','a':7,'b':1,'claim':7},
 {'id':'v_mul_zero','kind':'veir','text':'x * 0 = 0','description':'multiplicative zero identity checked by Maru VeIR rewrite certificate','op':'muli','a':7,'b':0,'claim':0},
 {'id':'v_bad_sub_self','kind':'veir','text':'x - x = 1','description':'candidate identity claiming x minus x equals one','op':'subi','a':7,'b':7,'claim':1},
]
def verify_horn(c):
    k=ded.HornKernel(c['base']+c['rule']); clo=k.closure(set(c['facts']))
    for p in c['pos']:
        if p not in clo:
            code='missing_'+re.sub(r'[^A-Za-z0-9_]','_',p[0]+'_'+'_'.join(p[1]))
            return {'verdict':'rejected','reason':code,'accepted':False}
    for n in c['neg']:
        if n in clo:
            code='forbidden_'+re.sub(r'[^A-Za-z0-9_]','_',n[0]+'_'+'_'.join(n[1]))
            return {'verdict':'rejected','reason':code,'accepted':False}
    return {'verdict':'accepted','reason':'all_positives_derived_no_negative_derived','accepted':True}
def verify_veir(c):
    name=c['id']; mlir=OUT/f'veir_ax_{name}.mlir'; script=OUT/f'veir_ax_{name}.l'
    txt=f'''func @eval() -> i32 {{
^bb0:
  %a = arith.constant {c['a']} : i32
  %b = arith.constant {c['b']} : i32
  %r = arith.{c['op']} %a, %b : i32
  func.return %r : i32
}}
'''
    mlir.write_text(txt)
    lines=['(veir-reset)','(define-veir-rule "add-zero" "arith.addi" "zero_side")','(define-veir-rule "mul-one" "arith.muli" "one_side")','(define-veir-rule "mul-zero" "arith.muli" "zero_result")','(define-veir-rule "sub-self" "arith.subi" "self_zero")',
           f'(print "R|parse|" (vm-parse-file "{mlir}") "\\n")',f'(print "R|pre|" (veir-verify) " " (veir-run "eval" () 1000) "\\n")',
           f'(print "R|cert|" (vm-cert-rewrite-fold) "\\n")',f'(print "R|post|" (veir-verify) " " (veir-run "eval" () 1000) "\\n")',f'(print "R|cv|" (vm-cert-verify-all) "\\n")']
    script.write_text('\n'.join(lines)+'\n')
    maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    p=subprocess.run([str(MARU/'runtime/maru-socket')]+maru+[str(script)],capture_output=True,text=True,timeout=60,cwd=str(ROOT),errors='replace')
    out=(p.stdout or '')+(p.stderr or '')
    def get(tag):
        m=re.search(rf'^R\|{tag}\|(.*)$',out,re.M); return m.group(1) if m else ''
    pre=get('pre'); post=get('post'); cert=get('cert'); cv=get('cv')
    def runval(s):
        m=re.search(r'\(ok (-?\d+)\)',s); return int(m.group(1)) if m else None
    pre_val=runval(pre); post_val=runval(post)
    cert_ok=('cert-ok|1' in cert); cv_ok=('cert-ok|1' in cv)
    accepted=(p.returncode==0 and 'irverify|ok' in pre and 'irverify|ok' in post and pre_val==c['claim'] and post_val==c['claim'] and cert_ok and cv_ok)
    reason='certificate_ok_and_claim_matches' if accepted else f"veir_check_failed actual_pre={pre_val} actual_post={post_val} expected={c['claim']} cert_ok={cert_ok} cv_ok={cv_ok}"
    return {'verdict':'accepted' if accepted else 'rejected','reason':reason,'accepted':accepted,'veir_rc':p.returncode,'pre':pre,'post':post,'cert':cert,'cv':cv,'pre_val':pre_val,'post_val':post_val,'cert_ok':cert_ok,'cv_ok':cv_ok}
def verify_axiom(c): return verify_horn(c) if c['kind']=='horn' else verify_veir(c)
def eval_targets(guide,llm,tasks,label,verified_texts):
    history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
    initial=0; recovered=0; attempts_total=0; final_sound=0; rows=[]; digests=[]
    for ti,task in enumerate(tasks,1):
        opts=task['options']; g=base.strip_tag(guide.task(ti)); R('DLM-guide',g)
        remaining=list(range(len(opts))); attempts=0; accepted=False; fb=''
        while remaining and attempts<len(opts):
            attempts+=1; attempts_total+=1
            lib=('Verified axioms retained in prompt:\n'+'\n'.join(verified_texts)) if verified_texts else 'Verified axioms retained in prompt: none.'
            prompt=ded.task_prompt(task)+'\n'+lib+'\nPrompt style: plain\nChoose the rule structure that derives exactly the target positives and excludes negatives.\nDLM guide: '+g
            if attempts>1: prompt+='\nDLM kernel feedback: '+fb
            digests.append(hashlib.sha256(prompt.encode()).hexdigest()[:12])
            best,scores=llm.choose(prompt,[ded.canon_ruleset(opts[i]) for i in remaining])
            pick=remaining.pop(best); opt=opts[pick]
            R('Superintelligence-1',f"{label} task={task['name']} attempt={attempts} candidate_{pick+1} scores={[round(x,3) for x in scores]}")
            ok=ded.HornKernel(opt).satisfies(opt,task['facts'],task['pos'],task['neg'])
            if ok:
                fbt=base.strip_tag(guide.feedback(task['name'],attempts,'verified','none')); R('DLM-guide',fbt)
                final_sound+=1; accepted=True
                if attempts==1: initial+=1
                else: recovered+=1
                break
            code=base.counterexample(task,opt); fb=base.strip_tag(guide.feedback(task['name'],attempts,'rejected',code)); R('DLM-guide',fb); R('DLM-kernel',f"{label} task={task['name']} rejected counterexample={code}")
        rows.append({'task':task['name'],'attempts':attempts,'first_attempt_correct':(attempts==1),'accepted':accepted})
    tr=OUT/f'axiom_prompt_{label}_transcript.txt'; js=OUT/f'axiom_prompt_{label}_transcript.json'
    tr.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
    js.write_text(json.dumps({'label':label,'verified_axioms':list(verified_texts),'initial_correct':initial,'recovered':recovered,'final_sound':final_sound,'attempts_total':attempts_total,
        'mean_checks':round(attempts_total/len(tasks),3),'distinct_prompt_digests':len(set(digests)),'rows':rows,'history':history},ensure_ascii=False,indent=2))
    return {'label':label,'initial_correct':initial,'recovered':recovered,'final_sound':final_sound,'tasks':len(tasks),'attempts_total':attempts_total,
            'mean_checks':round(attempts_total/len(tasks),3),'distinct_prompt_digests':len(set(digests)),'verified_axioms':list(verified_texts)},tr,js
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='axiom_prompt_turn']; baseline=[r for r in rows if r.get('kind')=='axiom_prompt_baseline']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=37)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0848']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    checks['baseline_recorded']=(len(baseline)>=1)
    labels=[f'axiom_turn{i}' for i in (1,2,3,4)]
    by={r['label']:r for r in turns}
    checks['four_axiom_turns']=(all(l in by for l in labels))
    checks['all_target_evals_sound_12']=(len(baseline)>=1 and baseline[-1]['metrics'].get('target_final_sound')==12 and all(by[l]['metrics'].get('target_final_sound')==12 for l in labels if l in by))
    checks['verdict_evidence_present']=(all('verdict' in by[l]['metrics'] and 'verification' in by[l]['metrics'] for l in labels if l in by))
    checks['verified_retained_not_rejected']=all(
        (by[l]['metrics'].get('verdict')!='accepted' or by[l]['metrics'].get('axiom_text') in by[l]['metrics'].get('verified_axioms_after',[])) and
        (by[l]['metrics'].get('verdict')!='rejected' or by[l]['metrics'].get('axiom_text') not in by[l]['metrics'].get('verified_axioms_after',[]))
        for l in labels if l in by)
    checks['selected_unique']=(len({by[l]['metrics'].get('selected_axiom') for l in labels if l in by})==4)
    report=OUT/'axiom_prompt_0849_report.txt'
    lines=['AXIOM-GATED PROMPT EVOLUTION (v0.0849) — errors caught by DLM Horn kernel / Maru VeIR; verified axioms retained in prompt','']
    if baseline:
        m=baseline[-1]['metrics']; lines.append(f"baseline_no_axioms: target_first={m.get('target_initial_correct')}/12 target_mean_checks={m.get('target_mean_checks')} target_final={m.get('target_final_sound')}/12")
    for l in labels:
        if l in by:
            m=by[l]['metrics']; lines.append(f"{l}: selected={m.get('selected_axiom')} kind={m.get('axiom_kind')} verdict={m.get('verdict')} reason={m.get('counterexample_or_reason')} verified_after={len(m.get('verified_axioms_after',[]))} target_first={m.get('target_initial_correct')}/12 target_mean_checks={m.get('target_mean_checks')} target_final={m.get('target_final_sound')}/12")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'axiom_prompt_0849.json'
    js.write_text(json.dumps({'version':'dlm_v0.0849','gate':'G-DLM-AXIOM-PROMPT-0849','gpu_used':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'baseline':[b['metrics'] for b in baseline],'turns':[by[l]['metrics'] for l in labels if l in by]},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        tasks=rep847.make_tasks(); guide=base.GuideDLM(); llm=base.LLMChoice()
        verified=[]; rejected=[]; history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
        # baseline target evaluation
        bm,btr,bjs=eval_targets(guide,llm,tasks,'baseline_no_axioms',verified)
        ledger_append({'kind':'axiom_prompt_baseline','label':'baseline_no_axioms','version':'dlm_v0.0849','timestamp':now(),
            'metrics':{'target_initial_correct':bm['initial_correct'],'target_mean_checks':bm['mean_checks'],'target_final_sound':bm['final_sound'],
                       'target_recovered':bm['recovered'],'target_attempts':bm['attempts_total'],'verified_axioms_texts':[]},
            'transcript':str(btr),'transcript_sha256':sha(btr),'json_sha256':sha(bjs)})
        print('APPEND baseline target first',bm['initial_correct'],'mean',bm['mean_checks'])
        remaining=list(AXIOMS)
        for turn in (1,2,3,4):
            # S1 selects candidate axiom description
            opts=[f"{c['id']} ({c['kind']}) - {c['description']}: {c['text']}" for c in remaining]
            state=f"Verified axioms retained: {list(verified)}\nRejected errors caught: {[r['id']+':'+r['reason'] for r in rejected]}"
            prompt='You are Superintelligence-1 proposing the next prompt axiom for the S1<->DLM dialogue. Prompt must keep verified logic and avoid errors.\n'+state+'\nChoose the candidate axiom to verify and add if sound.'
            best,scores=llm.choose(prompt,opts)
            cand=remaining.pop(best)
            R('Superintelligence-1',f"turn={turn} propose={cand['id']} ({cand['kind']}) scores={[round(x,3) for x in scores]}")
            res=verify_axiom(cand)
            R('DLM-verifier',f"axiom={cand['id']} kind={cand['kind']} verdict={res['verdict']} reason={res['reason']}")
            gresp=base.strip_tag(guide.cmd(':axcheck '+cand['id']+' '+res['verdict']))
            R('DLM-guide',gresp)
            verified_before=list(verified)
            if res['accepted']:
                verified.append(cand['text'])
                R('DLM-prompt-store',f"retained axiom {cand['text']} (verified_count={len(verified)})")
            else:
                rejected.append({'id':cand['id'],'reason':res['reason']})
                R('DLM-error-store',f"error caught for {cand['id']}: {res['reason']}; not retained as axiom")
            tm,tTR,tjs=eval_targets(guide,llm,tasks,f'axiom_turn{turn}',verified)
            rec={'kind':'axiom_prompt_turn','label':f'axiom_turn{turn}','version':'dlm_v0.0849','timestamp':now(),
                 'metrics':{'selected_axiom':cand['id'],'axiom_kind':cand['kind'],'axiom_text':cand['text'],'verdict':res['verdict'],'counterexample_or_reason':res['reason'],
                    'verification':{k:v for k,v in res.items() if k in ('accepted','reason','veir_rc','pre_val','post_val','cert_ok','cv_ok')},
                    'verified_axioms_before':verified_before,'verified_axioms_after':list(verified),'rejected_errors':list(rejected),
                    'guide_response':gresp,'target_initial_correct':tm['initial_correct'],'target_mean_checks':tm['mean_checks'],
                    'target_final_sound':tm['final_sound'],'target_recovered':tm['recovered'],'target_attempts':tm['attempts_total']},
                 'transcript':str(tTR),'transcript_sha256':sha(tTR),'json_sha256':sha(tjs)}
            ledger_append(rec)
            print('APPEND turn',turn,'selected',cand['id'],'verdict',res['verdict'],'reason',res['reason'][:60],'target first',tm['initial_correct'],'mean',tm['mean_checks'],'verified',len(verified))
        gresp=base.strip_tag(guide.cmd(':axreport')); R('DLM-guide',gresp)
        (OUT/'axiom_prompt_0849_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        guide.close()
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0849','gate':'G-DLM-AXIOM-PROMPT-0849','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_axiom_prompt_0849.py'),'guide_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),'dialogue_sha256':sha(OUT/'axiom_prompt_0849_dialogue.txt') if (OUT/'axiom_prompt_0849_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'axiom_prompt_0849_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_axiom_prompt_0849.py'),manifest['guide_sha256']==sha(ROOT/'src/dlm/experiment_guide.l')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['base_grammar_untouched']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0849','gate':'G-DLM-AXIOM-PROMPT-0849','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'axiom_prompt_0849_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('AXIOM checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('AXIOM manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-AXIOM-PROMPT-0849','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
