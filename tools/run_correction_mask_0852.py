#!/usr/bin/env python3
"""G-DLM-S1-CORRECTION-MASK-0852: isolate effect of masking DLM's bad reply in S1 correction prompt; control replay vs masked prompt, same candidates/verifier/axiom retention."""
import argparse, hashlib, importlib.util, json, random, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0851'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0852.jsonl'; PREV=Path('/research/dlm_v0.0851/data/dialogue_timeseries_0851.jsonl')
sys.path.insert(0,str(ROOT/'tools'))
spec=importlib.util.spec_from_file_location('corr851','/research/dlm_v0.0851/tools/run_s1_dlm_correction_0851.py')
m51=importlib.util.module_from_spec(spec); spec.loader.exec_module(m51)
m51.ROOT=ROOT; m51.OUT=OUT; m51.LEDGER=LEDGER; m51.BASE=BASE
m51.base.ROOT=ROOT; m51.base.OUT=OUT; m51.base.LEDGER=LEDGER; m51.base.BASE=BASE
sha=m51.sha; now=m51.now; ITEMS=m51.ITEMS; SRC=m51.SRC
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()]
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
def run_condition(llm,condition):
    src=json.loads(SRC.read_text()); tr=src['transcript']; guide=m51.base.GuideDLM(); retained=[]; history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
    rows=[]
    for idx,item in enumerate(ITEMS):
        cands=list(item['candidates']); rng=random.Random(8510+idx); order=list(range(len(cands))); rng.shuffle(order); cands=[cands[i] for i in order]
        n=item['turn']; prev_wo='\n'.join('Judge: '+x['judge']+'\nPartner: '+x['partner'] for x in tr[:n-1])
        prev_full='\n'.join('Judge: '+x['judge']+'\nPartner: '+x['partner'] for x in tr[:n])
        qprompt='Review this DLM conversation turn. Decide whether the claimed defect is present.\n'+prev_full+'\nCheck: '+item['defect_q']
        rem=['yes','no']; rev_attempts=0; rev_first=False; fb=''
        while rem and rev_attempts<3:
            rev_attempts+=1
            best,scores=m51.choose_labeled(llm,qprompt+('\nDLM-review feedback: '+fb if fb else ''),[item[k] for k in rem],label='Answer')
            pick=rem.pop(best); ans=pick
            R('Superintelligence-1',f"[{condition}] review {item['item_id']} attempt={rev_attempts} answer={item[ans]} scores={[round(x,3) for x in scores]}")
            g=m51.base.strip_tag(guide.cmd(':dvcheck '+item['item_id']+' '+ans)); R('DLM-guide',g)
            if ans=='yes':
                rev_accepted=True; rev_first=(rev_attempts==1); break
            fb=item['cue']; R('DLM-review',fb)
        if condition=='control':
            cp='Correct the DLM reply for this turn. Use retained verified dialogue axioms.\n'+prev_full+'\nDefect confirmed: '+item['defect']+'\nRetained verified dialogue axioms: '+str(retained)+'\nChoose the best corrected reply.'
        else:
            cp=('Correct the DLM reply for this turn. Use retained verified dialogue axioms.\n'+prev_wo+'\nJudge: '+tr[n-1]['judge']+
                '\nDLM bad reply: [omitted; defect confirmed: '+item['defect']+']\nRetained verified dialogue axioms: '+str(retained)+'\nChoose the best corrected reply.')
        prompt_sig=hashlib.sha256(cp.encode()).hexdigest()[:12]
        remc=[(cid,txt,ok) for cid,txt,ok in cands]; corr_attempts=0; corr_first=False; corr_accepted=False; selected=None; rejects=[]
        while remc and corr_attempts<len(cands):
            corr_attempts+=1
            best,scores=m51.choose_labeled(llm,cp+('\nDLM-verifier feedback: '+'; '.join(rejects) if rejects else ''),[txt for _,txt,_ in remc],label='Correction')
            cid,txt,ok_gold=remc.pop(best)
            R('Superintelligence-1',f"[{condition}] correction {item['item_id']} attempt={corr_attempts} candidate={cid} text={txt} scores={[round(x,3) for x in scores]}")
            ver=m51.validate_correction(item,txt)
            R('DLM-verifier',f"[{condition}] item={item['item_id']} candidate={cid} accepted={ver['accepted']} reason={ver['reason']}")
            if ver['accepted']:
                corr_accepted=True; selected=(cid,{'text':txt,'reason':ver['reason']}); corr_first=(corr_attempts==1)
                gs=m51.base.strip_tag(guide.cmd(':dvstore '+item['item_id'])); R('DLM-guide',gs)
                retained.append(item['summary']); R('DLM-prompt-store',f"[{condition}] retained {item['summary']}")
                break
            rejects.append(cid+':'+ver['reason']); R('DLM-verifier-reject',f"[{condition}] item={item['item_id']} candidate={cid} reason={ver['reason']}")
        trf=OUT/f'correction_mask_{condition}_{item["item_id"]}_transcript.txt'
        trf.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        rec={'kind':'s1_dlm_correction_mask_turn','label':f'{condition}_{item["item_id"]}','version':'dlm_v0.0852','timestamp':now(),
             'metrics':{'condition':condition,'item_id':item['item_id'],'turn':n,'review_attempts':rev_attempts,'review_first_attempt_correct':rev_first,'review_final_accepted':rev_accepted,
                'correction_attempts':corr_attempts,'correction_first_attempt_correct':corr_first,'correction_accepted':corr_accepted,
                'selected_correction_id':selected[0] if selected else None,'selected_correction_text':selected[1]['text'] if selected else None,
                'validation_reason':selected[1]['reason'] if selected else None,'rejection_reasons':rejects,'retained_count':len(retained),'prompt_signature':prompt_sig},
             'transcript':str(trf),'transcript_sha256':sha(trf)}
        ledger_append(rec); rows.append(rec)
        print('APPEND',condition,item['item_id'],'review_first',rev_first,'corr_first',corr_first,'attempts',corr_attempts,'rejects',rejects)
    gr=m51.base.strip_tag(guide.cmd(':dvreport')); R('DLM-guide',gr)
    (OUT/f'correction_mask_{condition}_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
    guide.close()
    return rows,retained,gr
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='s1_dlm_correction_mask_turn']; summaries=[r for r in rows if r.get('kind')=='s1_dlm_correction_mask_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=52)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0851']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    labels=[f'{cond}_{i["item_id"]}' for cond in ('control','masked') for i in ITEMS]
    by={r['label']:r for r in turns}
    checks['eight_condition_turns']=all(l in by for l in labels)
    checks['all_corrections_accepted']=all(by[l]['metrics'].get('correction_accepted') for l in labels if l in by)
    checks['all_corrections_valid_independently']=all(m51.validate_correction(i,by[f'{cond}_{i["item_id"]}']['metrics'].get('selected_correction_text','')).get('accepted') for cond in ('control','masked') for i in ITEMS if f'{cond}_{i["item_id"]}' in by)
    checks['mask_changes_prompt']=(len({by[l]['metrics'].get('prompt_signature') for l in labels if l in by})==len(labels))
    checks['two_condition_summaries']=(len(summaries)>=2 and all(s['metrics'].get('condition') in ('control','masked') for s in summaries))
    report=OUT/'correction_mask_0852_report.txt'
    lines=['S1 CORRECTION PROMPT MASK EXPERIMENT (v0.0852) — control (full bad reply visible) vs masked (bad reply omitted), same candidates/verifier/axioms','']
    for cond in ('control','masked'):
        sub=[by[l] for l in labels if l.startswith(cond+'_') and l in by]
        first=sum(1 for r in sub if r['metrics'].get('correction_first_attempt_correct'))
        acc=sum(1 for r in sub if r['metrics'].get('correction_accepted'))
        rev=sum(1 for r in sub if r['metrics'].get('review_first_attempt_correct'))
        lines.append(f"{cond}: correction_first={first}/4 accepted={acc}/4 review_first={rev}/4 attempts={sum(r['metrics'].get('correction_attempts',0) for r in sub)}")
    for s in summaries:
        lines.append(f"summary {s['metrics'].get('condition')}: retained={len(s['metrics'].get('retained_axioms',[]))} guide={s['metrics'].get('guide_report')}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'correction_mask_0852.json'
    js.write_text(json.dumps({'version':'dlm_v0.0852','gate':'G-DLM-S1-CORRECTION-MASK-0852','gpu_used':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'turns':[by[l]['metrics'] for l in labels if l in by],'summaries':[s['metrics'] for s in summaries]},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        llm=m51.base.LLMChoice()
        for cond in ('control','masked'):
            rows,retained,gr=run_condition(llm,cond)
            ledger_append({'kind':'s1_dlm_correction_mask_summary','label':'summary_'+cond,'version':'dlm_v0.0852','timestamp':now(),
                'metrics':{'condition':cond,'correction_first_attempt_correct':sum(1 for r in rows if r['metrics']['correction_first_attempt_correct']),
                           'correction_final_accepted':sum(1 for r in rows if r['metrics']['correction_accepted']),
                           'review_first_attempt_correct':sum(1 for r in rows if r['metrics']['review_first_attempt_correct']),
                           'correction_attempts_total':sum(r['metrics']['correction_attempts'] for r in rows),
                           'retained_axioms':list(retained),'guide_report':gr}})
            print('SUMMARY',cond,'first',sum(1 for r in rows if r['metrics']['correction_first_attempt_correct']),'attempts',sum(r['metrics']['correction_attempts'] for r in rows),'guide',gr)
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0852','gate':'G-DLM-S1-CORRECTION-MASK-0852','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_correction_mask_0852.py'),'guide_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),'source_snapshot_sha256':sha(SRC)}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'correction_mask_0852_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_correction_mask_0852.py'),manifest['guide_sha256']==sha(ROOT/'src/dlm/experiment_guide.l'),manifest['source_snapshot_sha256']==sha(SRC)])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['base_grammar_untouched']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0852','gate':'G-DLM-S1-CORRECTION-MASK-0852','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'correction_mask_0852_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('MASK checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('MASK manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-S1-CORRECTION-MASK-0852','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
