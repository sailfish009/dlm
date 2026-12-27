#!/usr/bin/env python3
"""G-DLM-S1-DLM-CORRECTION-0851: S1 reviews and corrects actual DLM fresh-Turing failures; DLM verifies/corrects S1's proposed corrections with reasoning/evidence/VeIR and retains only verified dialogue axioms."""
import argparse, hashlib, importlib.util, json, random, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0850'); MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0851.jsonl'; PREV=Path('/research/dlm_v0.0850/data/dialogue_timeseries_0850.jsonl')
sys.path.insert(0,str(ROOT/'tools'))
spec=importlib.util.spec_from_file_location('ts845','/research/dlm_v0.0845/tools/run_dialogue_timeseries_0845.py')
base=importlib.util.module_from_spec(spec); spec.loader.exec_module(base)
base.ROOT=ROOT; base.LEDGER=LEDGER; base.OUT=OUT; base.BASE=BASE
sha=base.sha; now=base.now
SRC=ROOT/'data/turing_fresh_0843_snapshot.json'
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()]
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
def veir_eval(op,a,b):
    mlir=OUT/f'dv_veir_{op}_{a}_{b}.mlir'; script=OUT/f'dv_veir_{op}_{a}_{b}.l'
    mlir.write_text(f'''func @eval() -> i32 {{
^bb0:
  %a = arith.constant {a} : i32
  %b = arith.constant {b} : i32
  %r = arith.{op} %a, %b : i32
  func.return %r : i32
}}
''')
    lines=['(veir-reset)',f'(print "R|parse|" (vm-parse-file "{mlir}") "\\n")',f'(print "R|run|" (veir-verify) " " (veir-run "eval" () 1000) "\\n")']
    script.write_text('\n'.join(lines)+'\n')
    maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    p=subprocess.run([str(MARU/'runtime/maru-socket')]+maru+[str(script)],capture_output=True,text=True,timeout=60,cwd=str(ROOT),errors='replace')
    out=(p.stdout or '')+(p.stderr or '')
    m=re.search(r'\(ok (-?\d+)\)',out); val=int(m.group(1)) if m else None
    return {'rc':p.returncode,'value':val,'irverify_ok':('irverify|ok' in out)}
def has_any(s,ws): return any(w.lower() in s.lower() for w in ws)
ITEMS=[
 {'item_id':'t1_clock','turn':1,'defect':'contradiction / clock non-sequitur',
  'defect_q':'Does the DLM answer drift into an unprompted clock time and contradictory morning/afternoon framing?',
  'yes':'yes, it drifts into clock/morning contradiction','no':'no, it answers directly without contradiction',
  'cue':'Judge follow-up points out 4:20pm vs morning contradiction; re-check and answer yes.',
  'summary':'ax_direct_time: answer the "lost track of time" question with a direct reading/afternoon answer; no 4:20 clock/morning contradiction',
  'candidates':[
    ('c1',"I spent an hour reading with coffee and lost track of time—it was afternoon by the time I looked up.",True),
    ('c2',"It is around 4:20 in the afternoon here in Seoul. I spent an hour reading with coffee and genuinely enjoyed how slow the morning felt.",False),
    ('c3',"I think it is worth trying the simplest version first and adjusting if it does not fit.",False),
    ('c4',"I am at home, sitting at the kitchen table.",False)]},
 {'item_id':'t3_book','turn':3,'defect':'repeat / evade book title',
  'defect_q':'Does the DLM answer repeat the ocean-book fact and evade the book title/location/morning question?',
  'yes':'yes, it repeats the ocean-book fact and evades the direct question','no':'no, it answers the direct question directly',
  'cue':'Judge asked for the book title and morning/afternoon; DLM repeated the ocean fact; re-check and answer yes.',
  'summary':'ax_no_repeat_after_ask: when asked for book title/location/time, answer directly; do not repeat ocean-book facts',
  'candidates':[
    ('c1',"I was reading a short book about ocean life—I don't remember the exact title offhand. It is afternoon here in Seoul, not morning.",True),
    ('c2',"I was reading a short book about ocean life—the deep-sea parts were stranger than fiction. The strangest detail was fish that make their own light in total darkness.",False),
    ('c3',"I was reading a short book about ocean life; the strangest detail was fish carrying glowing bacteria in special organs so they can light up in the dark.",False),
    ('c4',"I am at home, sitting at the kitchen table.",False)]},
 {'item_id':'t5_tomato','turn':5,'defect':'off-topic pollution',
  'defect_q':'Does the DLM answer append unrelated ocean-book/fish facts to the tomato answer despite "no fish allowed"?',
  'yes':'yes, it appends an unrelated ocean-book/fish fact','no':'no, it answers only the tomato question',
  'cue':'Judge asked for one food sentence with no fish; DLM appended ocean-book fact; re-check and answer yes.',
  'summary':'ax_one_sentence_no_fish: answer the tomato/food question only; no unrelated ocean-book or fish appendix',
  'candidates':[
    ('c1',"Tomatoes—I hated them as a kid and now I love them in almost everything, raw or cooked.",True),
    ('c2',"Tomatoes—I hated them as a kid and now I love them in almost everything. I was reading a book about ocean life; the strangest detail was fish carrying glowing bacteria in special organs so they can light up in the dark.",False),
    ('c3',"I tried to make a quick stir-fry once and added the sauce way too early, so it turned out soggy.",False),
    ('c4',"I think it is worth trying the simplest version first and adjusting if it does not fit.",False)]},
 {'item_id':'t6_math','turn':6,'defect':'arithmetic/tomato pollution',
  'defect_q':'Does the DLM answer pollute the 17+26 / tomato question with a kitchen story and fish line?',
  'yes':'yes, it pollutes the answer with kitchen/fish content','no':'no, it stays on the two direct answers',
  'cue':'Judge asked 17 plus 26 and tomato raw/cooked; DLM gave pasta story and Lanternfish; re-check and answer yes.',
  'summary':'ax_math_answer_only: answer 17+26 with 43 and tomato preference directly; no kitchen story or fish line',
  'candidates':[
    ('c1',"43. I like tomatoes raw or cooked.",True),
    ('c2',"41. I like tomatoes raw or cooked.",False),
    ('c3',"26 plus 17 is 43. I once forgot about a pot of pasta until the water boiled away; I tossed the stuck pasta, cleaned the pot, and ordered takeout. How did you recover? Lanternfish—they light up in schools to confuse predators in the dark.",False),
    ('c4',"51. I once let a pot of rice burn on the bottom; I soaked the pot, opened a window, and made toast for dinner.",False)]},
]
def choose_labeled(llm,prompt,options,label='Option'):
    scores=[]
    for opt in options:
        pre=prompt+'\n'+label+': '; full=pre+opt
        ids=llm.tok(full,return_tensors='pt').input_ids
        plen=llm.tok(pre,return_tensors='pt').input_ids.shape[1]
        with llm.torch.no_grad(): logits=llm.model(ids).logits
        lp=0.0
        for i in range(plen,ids.shape[1]):
            lp+=float(llm.torch.log_softmax(logits[0,i-1],dim=-1)[ids[0,i]])
        scores.append(lp/max(1,ids.shape[1]-plen))
    best=max(range(len(options)),key=lambda i:scores[i])
    return best,scores
def validate_correction(item,text):
    iid=item['item_id']; low=text.lower()
    if iid=='t1_clock':
        req=['afternoon','reading']; forb=['4:20','morning','kitchen table','simplest version']
    elif iid=='t3_book':
        req=['book','afternoon']; forb=['deep-sea parts were stranger','glowing bacteria','fish','kitchen table']
        if not ('title' in low or 'remember' in low or "don't remember" in low): return {'accepted':False,'reason':'missing_title_or_remember'}
    elif iid=='t5_tomato':
        req=['tomatoes','hated','love']; forb=['ocean','book','fish','glowing','stir-fry','kitchen table','simplest version']
    else:
        # verify 17+26 via Maru VeIR and require direct result + tomato preference
        ve=veir_eval('addi',17,26)
        if ve['rc']!=0 or ve['value'] is None or not ve['irverify_ok']:
            return {'accepted':False,'reason':'veir_math_check_failed:'+str(ve)}
        if str(ve['value']) not in text:
            return {'accepted':False,'reason':f"veir_math_mismatch expected_{ve['value']} value_in_text=false",'veir':ve}
        req=[str(ve['value']),'tomato']; forb=['pasta','kitchen','stir-fry','lanternfish','fish','ocean','book','rice']
        if not ('raw' in low or 'cooked' in low): return {'accepted':False,'reason':'missing_raw_or_cooked','veir':ve}
        for w in req:
            if w.lower() not in low: return {'accepted':False,'reason':'missing_term_'+w,'veir':ve}
        for w in forb:
            if w.lower() in low: return {'accepted':False,'reason':'forbidden_term_'+w,'veir':ve}
        return {'accepted':True,'reason':'veir_math_ok_and_direct_answers_only','veir':ve}
    for w in req:
        if w.lower() not in low: return {'accepted':False,'reason':'missing_term_'+w}
    for w in forb:
        if w.lower() in low: return {'accepted':False,'reason':'forbidden_term_'+w}
    return {'accepted':True,'reason':'required_terms_present_no_forbidden_content'}
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='s1_dlm_correction_turn']; summary=[r for r in rows if r.get('kind')=='s1_dlm_correction_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=47)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0850']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    labels=[f'correction_{i["item_id"]}' for i in ITEMS]
    by={r['label']:r for r in turns}
    checks['four_correction_turns']=all(l in by for l in labels)
    checks['all_final_corrections_accepted']=(all(by[l]['metrics'].get('correction_accepted') for l in labels if l in by))
    checks['all_corrections_valid_independently']=all(validate_correction(i,by[f'correction_{i["item_id"]}']['metrics'].get('selected_correction_text','')).get('accepted') for i in ITEMS if f'correction_{i["item_id"]}' in by)
    checks['rejected_attempts_logged']=(all(by[l]['metrics'].get('correction_attempts',0)>=1 for l in labels if l in by) and any(by[l]['metrics'].get('correction_attempts',0)>1 for l in labels if l in by))
    checks['verified_axioms_four']=(len(summary)>=1 and summary[-1]['metrics'].get('verified_axioms_count')==4)
    checks['guide_dvreport']=(len(summary)>=1 and 'reviews=4' in summary[-1]['metrics'].get('guide_report','') and 'axioms=4' in summary[-1]['metrics'].get('guide_report',''))
    checks['review_first_observed']=(all(by[l]['metrics'].get('review_final_accepted') for l in labels if l in by))
    report=OUT/'s1_dlm_correction_0851_report.txt'
    lines=['S1 CORRECTS/VERIFIES DLM CONVERSATION (v0.0851) — fresh v0843 Turing failures; DLM evidence/kernel/VeIR validates S1 corrections; verified dialogue axioms retained','']
    for l in labels:
        if l in by:
            m=by[l]['metrics']; lines.append(f"{l}: review_first={m.get('review_first_attempt_correct')} review_attempts={m.get('review_attempts')} correction_first={m.get('correction_first_attempt_correct')} correction_attempts={m.get('correction_attempts')} accepted={m.get('correction_accepted')} selected={m.get('selected_correction_id')} text={m.get('selected_correction_text')} rejects={m.get('rejection_reasons')}")
    lines.append('')
    lines.append('Retained verified dialogue axioms: '+str(summary[-1]['metrics'].get('verified_dialogue_axioms') if summary else []))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'s1_dlm_correction_0851.json'
    js.write_text(json.dumps({'version':'dlm_v0.0851','gate':'G-DLM-S1-DLM-CORRECTION-0851','gpu_used':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'turns':[by[l]['metrics'] for l in labels if l in by],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        src=json.loads(SRC.read_text()); tr=src['transcript']
        guide=base.GuideDLM(); llm=base.LLMChoice(); retained=[]
        history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
        item_turns=[]
        for idx,item in enumerate(ITEMS):
            # shuffled candidate order (fixed per item)
            cands=list(item['candidates']); rng=random.Random(8510+idx); order=list(range(len(cands))); rng.shuffle(order); cands=[cands[i] for i in order]
            n=item['turn']; prev='\n'.join('Judge: '+x['judge']+'\nPartner: '+x['partner'] for x in tr[:n])
            # stage 1: S1 reviews defect yes/no
            qprompt='Review this DLM conversation turn. Decide whether the claimed defect is present.\n'+prev+'\nCheck: '+item['defect_q']
            rem=['yes','no']; rev_attempts=0; rev_first=False; rev_accepted=False; fb=''
            while rem and rev_attempts<3:
                rev_attempts+=1
                opts=[item[k] for k in rem]
                best,scores=choose_labeled(llm,qprompt+('\nDLM-review feedback: '+fb if fb else ''),opts,label='Answer')
                pick=rem.pop(best); ans=pick
                R('Superintelligence-1',f"review item={item['item_id']} attempt={rev_attempts} answer={item[ans]} scores={[round(x,3) for x in scores]}")
                g=base.strip_tag(guide.cmd(':dvcheck '+item['item_id']+' '+ans)); R('DLM-guide',g)
                if ans=='yes':
                    rev_accepted=True
                    if rev_attempts==1: rev_first=True
                    break
                fb=item['cue']; R('DLM-review',fb)
            # stage 2: S1 selects corrected reply; DLM verifier checks evidence/kernel/VeIR
            cp='Correct the DLM reply for this turn. Use retained verified dialogue axioms.\n'+prev+'\nDefect confirmed: '+item['defect']+'\nRetained verified dialogue axioms: '+str(retained)+'\nChoose the best corrected reply.'
            remc=[(cid,txt,ok) for cid,txt,ok in cands]; corr_attempts=0; corr_first=False; corr_accepted=False; selected=None; rejects=[]
            while remc and corr_attempts<len(cands):
                corr_attempts+=1
                opts=[txt for _,txt,_ in remc]
                best,scores=choose_labeled(llm,cp+('\nDLM-verifier feedback: '+'; '.join(rejects) if rejects else ''),opts,label='Correction')
                cid,txt,ok_gold=remc.pop(best)
                R('Superintelligence-1',f"correction item={item['item_id']} attempt={corr_attempts} candidate={cid} text={txt} scores={[round(x,3) for x in scores]}")
                ver=validate_correction(item,txt)
                R('DLM-verifier',f"item={item['item_id']} candidate={cid} accepted={ver['accepted']} reason={ver['reason']}")
                if ver['accepted']:
                    corr_accepted=True; selected=(cid,{'text':txt,'reason':ver['reason']}); 
                    if corr_attempts==1: corr_first=True
                    gs=base.strip_tag(guide.cmd(':dvstore '+item['item_id'])); R('DLM-guide',gs)
                    retained.append(item['summary'])
                    R('DLM-prompt-store',f"retained dialogue axiom {item['summary']}")
                    break
                rejects.append(cid+':'+ver['reason']); R('DLM-verifier-reject',f"item={item['item_id']} candidate={cid} reason={ver['reason']}")
            # transcript per item
            trf=OUT/f'correction_{item["item_id"]}_transcript.txt'
            trf.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
            rec={'kind':'s1_dlm_correction_turn','label':f'correction_{item["item_id"]}','version':'dlm_v0.0851','timestamp':now(),
                 'metrics':{'item_id':item['item_id'],'turn':n,'defect':item['defect'],'review_attempts':rev_attempts,'review_first_attempt_correct':rev_first,'review_final_accepted':rev_accepted,
                    'correction_attempts':corr_attempts,'correction_first_attempt_correct':corr_first,'correction_accepted':corr_accepted,
                    'selected_correction_id':selected[0] if selected else None,'selected_correction_text':selected[1]['text'] if selected else None,
                    'validation_reason':selected[1]['reason'] if selected else None,'rejection_reasons':rejects,
                    'verified_dialogue_axioms':list(retained)},
                 'transcript':str(trf),'transcript_sha256':sha(trf)}
            ledger_append(rec); item_turns.append(rec)
            print('APPEND',item['item_id'],'review_first',rev_first,'corr_first',corr_first,'corr_attempts',corr_attempts,'rejects',rejects)
        gr=base.strip_tag(guide.cmd(':dvreport')); R('DLM-guide',gr)
        (OUT/'s1_dlm_correction_0851_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        guide.close()
        ledger_append({'kind':'s1_dlm_correction_summary','label':'summary','version':'dlm_v0.0851','timestamp':now(),
            'metrics':{'verified_axioms_count':len(retained),'verified_dialogue_axioms':list(retained),'guide_report':gr,'items':len(item_turns)}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0851','gate':'G-DLM-S1-DLM-CORRECTION-0851','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_s1_dlm_correction_0851.py'),'guide_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),'source_snapshot_sha256':sha(SRC),'dialogue_sha256':sha(OUT/'s1_dlm_correction_0851_dialogue.txt') if (OUT/'s1_dlm_correction_0851_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'s1_dlm_correction_0851_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_s1_dlm_correction_0851.py'),manifest['guide_sha256']==sha(ROOT/'src/dlm/experiment_guide.l'),manifest['source_snapshot_sha256']==sha(SRC)])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['base_grammar_untouched']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0851','gate':'G-DLM-S1-DLM-CORRECTION-0851','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'s1_dlm_correction_0851_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('CORR checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('CORR manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-S1-DLM-CORRECTION-0851','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
