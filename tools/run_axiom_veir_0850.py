#!/usr/bin/env python3
"""G-DLM-AXIOM-VEIR-0850: dedicated Maru VeIR-gated arithmetic prompt axiom dialogue; accepted identities retained as prompt axioms, invalid identity caught by VeIR counterexample."""
import argparse, hashlib, importlib.util, json, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0849'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0850.jsonl'; PREV=Path('/research/dlm_v0.0849/data/dialogue_timeseries_0849.jsonl')
sys.path.insert(0,str(ROOT/'tools'))
spec=importlib.util.spec_from_file_location('ax849','/research/dlm_v0.0849/tools/run_axiom_prompt_0849.py')
m49=importlib.util.module_from_spec(spec); spec.loader.exec_module(m49)
# retarget loaded modules to v0850 tree/ledger/out
m49.ROOT=ROOT; m49.OUT=OUT; m49.LEDGER=LEDGER; m49.BASE=BASE
m49.base.ROOT=ROOT; m49.base.OUT=OUT; m49.base.LEDGER=LEDGER; m49.base.BASE=BASE
m49.rep847.ROOT=ROOT; m49.rep847.OUT=OUT; m49.rep847.LEDGER=LEDGER; m49.rep847.BASE=BASE
sha=m49.sha; now=m49.now
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()]
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='axiom_veir_turn']; target=[r for r in rows if r.get('kind')=='axiom_veir_target_eval']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=42)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0849']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    labels=[f'veir_turn{i}' for i in (1,2,3,4)]
    by={r['label']:r for r in turns}
    checks['four_veir_turns']=all(l in by for l in labels)
    checks['veir_evidence_present']=all(by[l]['metrics'].get('verification',{}).get('veir_rc')==0 and 'cert_ok' in by[l]['metrics'].get('verification',{}) for l in labels if l in by)
    checks['all_accepted_kept_rejected_absent']=all(
        (by[l]['metrics'].get('verdict')!='accepted' or by[l]['metrics'].get('axiom_text') in by[l]['metrics'].get('verified_axioms_after',[])) and
        (by[l]['metrics'].get('verdict')!='rejected' or by[l]['metrics'].get('axiom_text') not in by[l]['metrics'].get('verified_axioms_after',[]))
        for l in labels if l in by)
    checks['bad_identity_rejected']=any(by[l]['metrics'].get('selected_axiom')=='v_bad_sub_self' and by[l]['metrics'].get('verdict')=='rejected' for l in labels if l in by)
    checks['three_sound_identities_accepted']=sum(1 for l in labels if l in by and by[l]['metrics'].get('selected_axiom') in ('v_add_zero','v_mul_one','v_mul_zero') and by[l]['metrics'].get('verdict')=='accepted')==3
    checks['target_final_sound_12']=(len(target)>=1 and target[-1]['metrics'].get('target_final_sound')==12)
    checks['selected_unique']=(len({by[l]['metrics'].get('selected_axiom') for l in labels if l in by})==4)
    report=OUT/'axiom_veir_0850_report.txt'
    lines=['VEIR-GATED ARITHMETIC PROMPT AXIOM DIALOGUE (v0.0850)','']
    for l in labels:
        if l in by:
            m=by[l]['metrics']; v=m.get('verification',{}); lines.append(f"{l}: selected={m.get('selected_axiom')} text={m.get('axiom_text')} verdict={m.get('verdict')} reason={m.get('counterexample_or_reason')} pre={v.get('pre_val')} post={v.get('post_val')} cert_ok={v.get('cert_ok')} cv_ok={v.get('cv_ok')} retained={len(m.get('verified_axioms_after',[]))}")
    if target:
        m=target[-1]['metrics']; lines.append(f"target_eval_with_retained_axioms: first={m.get('target_initial_correct')}/12 mean_checks={m.get('target_mean_checks')} final={m.get('target_final_sound')}/12 retained={len(m.get('verified_axioms_texts',[]))}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'axiom_veir_0850.json'
    js.write_text(json.dumps({'version':'dlm_v0.0850','gate':'G-DLM-AXIOM-VEIR-0850','gpu_used':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'turns':[by[l]['metrics'] for l in labels if l in by],'target':[t['metrics'] for t in target]},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        # prior verified Horn axioms from v0849 ledger tail
        prevrows=ledger_lines(); horn_turns=[r for r in prevrows if r.get('kind')=='axiom_prompt_turn']
        horn_verified=list(horn_turns[-1]['metrics'].get('verified_axioms_after',[])) if horn_turns else []
        veir_cands=[c for c in m49.AXIOMS if c['kind']=='veir']
        tasks=m49.rep847.make_tasks(); guide=m49.base.GuideDLM(); llm=m49.base.LLMChoice()
        verified=list(horn_verified); rejected=[]; history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
        remaining=list(veir_cands)
        for turn in (1,2,3,4):
            opts=[f"{c['id']} - {c['description']}: {c['text']}" for c in remaining]
            state=f"Verified prompt axioms so far: {list(verified)}\nRejected errors caught: {[r['id']+':'+r['reason'] for r in rejected]}"
            prompt='You are Superintelligence-1 choosing the next arithmetic prompt axiom. Only VeIR-certified identities should be retained; invalid identities must be rejected.\n'+state+'\nChoose the candidate arithmetic identity to verify.'
            best,scores=llm.choose(prompt,opts)
            cand=remaining.pop(best)
            R('Superintelligence-1',f"veir_turn={turn} propose={cand['id']} text={cand['text']} scores={[round(x,3) for x in scores]}")
            res=m49.verify_veir(cand)
            R('DLM-VeIR-verifier',f"axiom={cand['id']} verdict={res['verdict']} reason={res['reason']} pre={res.get('pre_val')} post={res.get('post_val')} cert_ok={res.get('cert_ok')} cv_ok={res.get('cv_ok')}")
            gresp=m49.base.strip_tag(guide.cmd(':axcheck '+cand['id']+' '+res['verdict']))
            R('DLM-guide',gresp)
            before=list(verified)
            if res['accepted']:
                verified.append(cand['text']); R('DLM-prompt-store',f"retained VeIR-verified axiom {cand['text']} (verified_count={len(verified)})")
            else:
                rejected.append({'id':cand['id'],'reason':res['reason']}); R('DLM-error-store',f"VeIR caught error for {cand['id']}: {res['reason']}; not retained")
            rec={'kind':'axiom_veir_turn','label':f'veir_turn{turn}','version':'dlm_v0.0850','timestamp':now(),
                 'metrics':{'selected_axiom':cand['id'],'axiom_kind':'veir','axiom_text':cand['text'],'verdict':res['verdict'],'counterexample_or_reason':res['reason'],
                    'verification':{k:v for k,v in res.items() if k in ('accepted','reason','veir_rc','pre_val','post_val','cert_ok','cv_ok')},
                    'verified_axioms_before':before,'verified_axioms_after':list(verified),'rejected_errors':list(rejected),'guide_response':gresp},
                 'transcript':str(OUT/f'axiom_veir_{turn}_transcript.txt'),'transcript_sha256':''}
            ledger_append(rec)
            print('APPEND veir_turn',turn,'selected',cand['id'],'verdict',res['verdict'],'reason',res['reason'][:70],'verified',len(verified))
        gresp=m49.base.strip_tag(guide.cmd(':axreport')); R('DLM-guide',gresp)
        (OUT/'axiom_veir_0850_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        tm,btr,bjs=m49.eval_targets(guide,llm,tasks,'with_retained_axioms',verified)
        ledger_append({'kind':'axiom_veir_target_eval','label':'target_eval_with_retained_axioms','version':'dlm_v0.0850','timestamp':now(),
             'metrics':{'target_initial_correct':tm['initial_correct'],'target_mean_checks':tm['mean_checks'],'target_final_sound':tm['final_sound'],
                        'target_recovered':tm['recovered'],'target_attempts':tm['attempts_total'],'verified_axioms_texts':list(verified)},
             'transcript':str(btr),'transcript_sha256':sha(btr),'json_sha256':sha(bjs)})
        print('APPEND target with retained axioms first',tm['initial_correct'],'mean',tm['mean_checks'],'final',tm['final_sound'],'verified',len(verified))
        guide.close()
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0850','gate':'G-DLM-AXIOM-VEIR-0850','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_axiom_veir_0850.py'),'guide_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),'dialogue_sha256':sha(OUT/'axiom_veir_0850_dialogue.txt') if (OUT/'axiom_veir_0850_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'axiom_veir_0850_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_axiom_veir_0850.py'),manifest['guide_sha256']==sha(ROOT/'src/dlm/experiment_guide.l')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['base_grammar_untouched']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0850','gate':'G-DLM-AXIOM-VEIR-0850','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'axiom_veir_0850_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('VEIR850 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('VEIR850 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-AXIOM-VEIR-0850','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
