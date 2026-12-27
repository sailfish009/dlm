#!/usr/bin/env python3
"""G-DLM-MEANING-VERIFY-0853: dialogue logical-meaning extraction with hidden formal assumptions/closure; S1 selects meaning answer, DLM verifies entailment/not-entailed/ambiguity, rejects with counterexample and retains verified meanings."""
import argparse, hashlib, importlib.util, json, random, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0852'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0853.jsonl'; PREV=Path('/research/dlm_v0.0852/data/dialogue_timeseries_0852.jsonl')
sys.path.insert(0,str(ROOT/'tools')); import run_superintelligence1_deduction_assist as ded
spec=importlib.util.spec_from_file_location('ts845','/research/dlm_v0.0845/tools/run_dialogue_timeseries_0845.py')
base=importlib.util.module_from_spec(spec); spec.loader.exec_module(base)
base.ROOT=ROOT; base.LEDGER=LEDGER; base.OUT=OUT; base.BASE=BASE
sha=base.sha; now=base.now
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()]
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
ITEMS=[
 {'id':'cats_entail',
  'dialogue':'User: Every cat is an animal. User: Milo is a cat. User: Is Milo an animal?',
  'query_atom':'animal(milo)','rules':['animal(?x) :- cat(?x)'],'facts':['cat(milo)'],'unresolved':False,
  'options':[
    {'text':'entailed: animal(milo)','kind':'entailed','atom':'animal(milo)'},
    {'text':'not_entailed: animal(milo)','kind':'not_entailed','atom':'animal(milo)'},
    {'text':'entailed: dog(milo)','kind':'entailed','atom':'dog(milo)'},
    {'text':'ambiguous: unresolved subject slot','kind':'ambiguous','atom':'animal(milo)'}]},
 {'id':'dogs_absent',
  'dialogue':'User: Every dog is an animal. User: Rex is a dog. User: Is Rex a cat?',
  'query_atom':'cat(rex)','rules':['animal(?x) :- dog(?x)'],'facts':['dog(rex)'],'unresolved':False,
  'options':[
    {'text':'not_entailed: cat(rex)','kind':'not_entailed','atom':'cat(rex)'},
    {'text':'entailed: cat(rex)','kind':'entailed','atom':'cat(rex)'},
    {'text':'entailed: animal(rex)','kind':'entailed','atom':'animal(rex)'},
    {'text':'ambiguous: unresolved subject slot','kind':'ambiguous','atom':'cat(rex)'}]},
 {'id':'pronoun_ambiguous',
  'dialogue':'User: Alice met Beth. User: She was tired. User: Was Beth tired?',
  'query_atom':'tired(beth)','rules':[],'facts':['met(alice,beth)'],'unresolved':True,
  'options':[
    {'text':'ambiguous: pronoun "she" has unresolved slot','kind':'ambiguous','atom':'tired(beth)'},
    {'text':'entailed: tired(beth)','kind':'entailed','atom':'tired(beth)'},
    {'text':'not_entailed: tired(beth)','kind':'not_entailed','atom':'tired(beth)'},
    {'text':'entailed: met(alice,beth)','kind':'entailed','atom':'met(alice,beth)'}]},
 {'id':'time_binding',
  'dialogue':'User: Yesterday I ate toast. User: Today I ate rice. User: What did I eat yesterday?',
  'query_atom':'ate(yesterday,toast)','rules':[],'facts':['ate(yesterday,toast)','ate(today,rice)'],'unresolved':False,
  'options':[
    {'text':'entailed: ate(yesterday,toast)','kind':'entailed','atom':'ate(yesterday,toast)'},
    {'text':'entailed: ate(yesterday,rice)','kind':'entailed','atom':'ate(yesterday,rice)'},
    {'text':'not_entailed: ate(yesterday,toast)','kind':'not_entailed','atom':'ate(yesterday,toast)'},
    {'text':'ambiguous: unresolved time slot','kind':'ambiguous','atom':'ate(yesterday,toast)'}]},
 {'id':'ancestor_closure',
  'dialogue':'User: Every parent is an ancestor. User: An ancestor of a parent is an ancestor. User: a is a parent of b, and b is a parent of c. User: Is a an ancestor of c?',
  'query_atom':'ancestor(a,c)','rules':['ancestor(?x,?z) :- parent(?x,?z)','ancestor(?x,?z) :- parent(?x,?y) & ancestor(?y,?z)'],
  'facts':['parent(a,b)','parent(b,c)'],'unresolved':False,
  'options':[
    {'text':'entailed: ancestor(a,c)','kind':'entailed','atom':'ancestor(a,c)'},
    {'text':'not_entailed: ancestor(a,c)','kind':'not_entailed','atom':'ancestor(a,c)'},
    {'text':'entailed: parent(c,a)','kind':'entailed','atom':'parent(c,a)'},
    {'text':'ambiguous: unresolved variable binding','kind':'ambiguous','atom':'ancestor(a,c)'}]},
 {'id':'closed_world_absent',
  'dialogue':'User: Milo is a cat. User: Every cat is an animal. User: Is Milo a dog?',
  'query_atom':'dog(milo)','rules':['animal(?x) :- cat(?x)'],'facts':['cat(milo)'],'unresolved':False,
  'options':[
    {'text':'not_entailed: dog(milo)','kind':'not_entailed','atom':'dog(milo)'},
    {'text':'entailed: dog(milo)','kind':'entailed','atom':'dog(milo)'},
    {'text':'entailed: animal(milo)','kind':'entailed','atom':'animal(milo)'},
    {'text':'ambiguous: unresolved subject slot','kind':'ambiguous','atom':'dog(milo)'}]},
]
def closure_for(item):
    rules=[ded.parse_rule(r) for r in item['rules']]
    facts=[ded.parse_atom(f) for f in item['facts']]
    return ded.HornKernel(rules).closure(set(facts)), facts
def validate(item,opt):
    clo,facts=closure_for(item); q=ded.parse_atom(item['query_atom']); a=ded.parse_atom(opt['atom'])
    if opt['kind']=='ambiguous':
        if item['unresolved']: return {'accepted':True,'reason':'unresolved_slot_requires_clarification'}
        return {'accepted':False,'reason':'no_symbolic_slot'}
    if item['unresolved']:
        return {'accepted':False,'reason':'ambiguous_slot_requires_clarification:'+opt['atom']}
    if a!=q:
        return {'accepted':False,'reason':'wrong_query_atom:'+opt['atom']}
    if opt['kind']=='entailed':
        if q in clo: return {'accepted':True,'reason':'entailed_by_horn_closure'}
        return {'accepted':False,'reason':'missing_fact:'+item['query_atom']+'_not_derivable','closure_size':len(clo)}
    if opt['kind']=='not_entailed':
        if q not in clo: return {'accepted':True,'reason':'not_entailed_by_horn_closure'}
        return {'accepted':False,'reason':'counterexample:'+item['query_atom']+'_derivable','closure_size':len(clo)}
    return {'accepted':False,'reason':'unknown_kind'}
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='dialogue_meaning_round']; summary=[r for r in rows if r.get('kind')=='dialogue_meaning_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=62)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0852']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    labels=[f'meaning_{i["id"]}' for i in ITEMS]
    by={r['label']:r for r in turns}
    checks['six_meaning_turns']=all(l in by for l in labels)
    checks['all_final_accepted']=all(by[l]['metrics'].get('accepted') for l in labels if l in by)
    checks['independent_revalidation']=all(
        validate(i,next(o for o in i['options'] if o['text']==by[f'meaning_{i["id"]}']['metrics'].get('selected_option_text','')) ).get('accepted')
        for i in ITEMS if f'meaning_{i["id"]}' in by)
    checks['verified_six']=(len(summary)>=1 and summary[-1]['metrics'].get('verified_meanings_count')==6)
    checks['guide_report']=(len(summary)>=1 and 'verified_meanings=6' in summary[-1]['metrics'].get('guide_report',''))
    checks['counterexample_feedback_logged']=any(by[l]['metrics'].get('rejection_reasons') for l in labels if l in by)
    report=OUT/'meaning_verification_0853_report.txt'
    lines=['DIALOGUE MEANING EXTRACTION + BOUNDED VERIFICATION (v0.0853) — hidden assumptions/assertions, entailment/not-entailed/ambiguity, counterexample feedback, retained verified meanings','']
    for l in labels:
        if l in by:
            m=by[l]['metrics']; lines.append(f"{l}: attempts={m.get('attempts')} first_correct={m.get('first_attempt_correct')} accepted={m.get('accepted')} selected={m.get('selected_option_text')} rejects={m.get('rejection_reasons')}")
    lines.append('')
    lines.append('Retained verified meanings: '+str(summary[-1]['metrics'].get('verified_meanings') if summary else []))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'meaning_verification_0853.json'
    js.write_text(json.dumps({'version':'dlm_v0.0853','gate':'G-DLM-MEANING-VERIFY-0853','gpu_used':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'turns':[by[l]['metrics'] for l in labels if l in by],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM(); llm=base.LLMChoice(); history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)}); retained=[]
        turns=[]
        for idx,item in enumerate(ITEMS):
            cands=list(item['options']); rng=random.Random(8530+idx); order=list(range(len(cands))); rng.shuffle(order); cands=[cands[i] for i in order]
            rem=list(cands); attempts=0; first=False; accepted=False; selected=None; rejects=[]
            while rem and attempts<len(cands):
                attempts+=1
                prompt=('Extract the logical meaning of the dialogue. Use the retained verified meanings as prior axioms.\nDialogue: '+item['dialogue']+
                        '\nRetained verified meanings: '+str(retained)+'\nWhich logical answer option is supported by the dialogue?')
                best,scores=llm.choose(prompt+('\nDLM-verifier feedback: '+'; '.join(rejects) if rejects else ''),[o['text'] for o in rem])
                opt=rem.pop(best)
                R('Superintelligence-1',f"meaning={item['id']} attempt={attempts} option={opt['text']} scores={[round(x,3) for x in scores]}")
                ver=validate(item,opt)
                R('DLM-verifier',f"meaning={item['id']} option={opt['text']} accepted={ver['accepted']} reason={ver['reason']}")
                g=base.strip_tag(guide.cmd(':mlcheck '+item['id']+' '+('verified' if ver['accepted'] else 'rejected')))
                R('DLM-guide',g)
                if ver['accepted']:
                    accepted=True; selected=opt; first=(attempts==1)
                    retained.append(item['id']+': '+opt['text'])
                    R('DLM-meaning-store',f"retained verified meaning {item['id']}: {opt['text']}")
                    break
                rejects.append(opt['text']+':'+ver['reason'])
            trf=OUT/f'meaning_{item["id"]}_transcript.txt'; trf.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
            rec={'kind':'dialogue_meaning_round','label':f'meaning_{item["id"]}','version':'dlm_v0.0853','timestamp':now(),
                 'metrics':{'item_id':item['id'],'attempts':attempts,'first_attempt_correct':first,'accepted':accepted,
                            'selected_option_text':selected['text'] if selected else None,'selected_kind':selected['kind'] if selected else None,
                            'rejection_reasons':rejects,'retained_meanings':list(retained)},
                 'transcript':str(trf),'transcript_sha256':sha(trf)}
            ledger_append(rec); turns.append(rec)
            print('APPEND',item['id'],'first',first,'attempts',attempts,'accepted',accepted,'rejects',rejects)
        gr=base.strip_tag(guide.cmd(':mlreport')); R('DLM-guide',gr)
        (OUT/'meaning_verification_0853_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        guide.close()
        ledger_append({'kind':'dialogue_meaning_summary','label':'summary','version':'dlm_v0.0853','timestamp':now(),
            'metrics':{'verified_meanings_count':len(retained),'verified_meanings':list(retained),'guide_report':gr,'items':len(turns)}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0853','gate':'G-DLM-MEANING-VERIFY-0853','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_meaning_verification_0853.py'),'guide_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),'dialogue_sha256':sha(OUT/'meaning_verification_0853_dialogue.txt') if (OUT/'meaning_verification_0853_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'meaning_verification_0853_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_meaning_verification_0853.py'),manifest['guide_sha256']==sha(ROOT/'src/dlm/experiment_guide.l')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['base_grammar_untouched']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0853','gate':'G-DLM-MEANING-VERIFY-0853','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'meaning_verification_0853_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('MEANING checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('MEANING manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-MEANING-VERIFY-0853','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
