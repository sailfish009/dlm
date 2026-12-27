#!/usr/bin/env python3
"""G-DLM-NL-TRANSLATION-0854: S1 translates natural-language logic problems into strict symbolic JSON; DLM parser + Horn kernel verifies; compare free generation vs constrained field decoding."""
import argparse, hashlib, importlib.util, json, random, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0853'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0854.jsonl'; PREV=Path('/research/dlm_v0.0853/data/dialogue_timeseries_0853.jsonl')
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
 {'id':'cats_entail','dialogue':'Every cat is an animal. Milo is a cat. Is Milo an animal?',
  'facts':['cat(milo)'],'rules':['animal(?x) :- cat(?x)'],'query':'animal(milo)','stance':'entailed','unresolved':False},
 {'id':'dogs_absent','dialogue':'Every dog is an animal. Rex is a dog. Is Rex a cat?',
  'facts':['dog(rex)'],'rules':['animal(?x) :- dog(?x)'],'query':'cat(rex)','stance':'not_entailed','unresolved':False},
 {'id':'pronoun_ambiguous','dialogue':'Alice met Beth. She was tired. Was Beth tired?',
  'facts':['met(alice,beth)'],'rules':[],'query':'tired(beth)','stance':'ambiguous','unresolved':True},
 {'id':'time_binding','dialogue':'Yesterday I ate toast. Today I ate rice. What did I eat yesterday?',
  'facts':['ate(yesterday,toast)','ate(today,rice)'],'rules':[],'query':'ate(yesterday,toast)','stance':'entailed','unresolved':False},
 {'id':'ancestor_closure','dialogue':'Every parent is an ancestor. An ancestor of a parent is an ancestor. a is a parent of b, and b is a parent of c. Is a an ancestor of c?',
  'facts':['parent(a,b)','parent(b,c)'],
  'rules':['ancestor(?x,?z) :- parent(?x,?z)','ancestor(?x,?z) :- parent(?x,?y) & ancestor(?y,?z)'],
  'query':'ancestor(a,c)','stance':'entailed','unresolved':False},
 {'id':'closed_world_absent','dialogue':'Milo is a cat. Every cat is an animal. Is Milo a dog?',
  'facts':['cat(milo)'],'rules':['animal(?x) :- cat(?x)'],'query':'dog(milo)','stance':'not_entailed','unresolved':False},
]
def fmt_atom(atom):
    rel,args=atom; return rel+'('+','.join(args)+')'
def canon_facts(facts):
    return sorted(fmt_atom(ded.parse_atom(f)) for f in facts)
def norm_rule(rule_text):
    head,body=ded.parse_rule(rule_text)
    # rename variables by first occurrence order in head then body
    mapping={}; nxt=[0]
    def norm_atom(atom):
        rel,args=atom; out=[]
        for a in args:
            if isinstance(a,str) and a.startswith('?'):
                if a not in mapping:
                    mapping[a]='?v'+str(nxt[0]); nxt[0]+=1
                out.append(mapping[a])
            else: out.append(a)
        return rel+'('+','.join(out)+')'
    h=norm_atom(head); bs=[norm_atom(b) for b in body]
    return h+' :- '+' & '.join(bs) if bs else h
def canon_rules(rules):
    return sorted(norm_rule(r) for r in rules)
def parse_json_text(txt):
    t=str(txt)
    if '</think>' in t: t=t.split('</think>')[-1]
    t=re.sub(r'```[a-zA-Z]*','',t).replace('```','').strip()
    i=t.find('{'); j=t.rfind('}')
    if i<0 or j<=i: return None,'no_json_object'
    try: return json.loads(t[i:j+1]),''
    except Exception as e: return None,'json_error:'+str(e).split('\n')[0][:80]
def validate_translation(item,obj):
    if not isinstance(obj,dict): return {'accepted':False,'field':'json','reason':'not_object'}
    for k in ('facts','rules','query','stance'):
        if k not in obj: return {'accepted':False,'field':k,'reason':'missing_key:'+k}
    facts=obj.get('facts'); rules=obj.get('rules'); query=obj.get('query'); stance=obj.get('stance')
    if not isinstance(facts,list) or not all(isinstance(x,str) for x in facts): return {'accepted':False,'field':'facts','reason':'bad_facts_type'}
    if not isinstance(rules,list) or not all(isinstance(x,str) for x in rules): return {'accepted':False,'field':'rules','reason':'bad_rules_type'}
    if not isinstance(query,str): return {'accepted':False,'field':'query','reason':'bad_query_type'}
    if stance not in ('entailed','not_entailed','ambiguous'): return {'accepted':False,'field':'stance','reason':'bad_stance'}
    try:
        cf=canon_facts(facts)
    except Exception as e: return {'accepted':False,'field':'facts','reason':'parse_fact_error'}
    try:
        cr=canon_rules(rules)
    except Exception as e: return {'accepted':False,'field':'rules','reason':'parse_rule_error'}
    try:
        cq=fmt_atom(ded.parse_atom(query))
    except Exception: return {'accepted':False,'field':'query','reason':'parse_query_error'}
    gf=canon_facts(item['facts']); gr=canon_rules(item['rules']); gq=fmt_atom(ded.parse_atom(item['query']))
    if cf!=gf: return {'accepted':False,'field':'facts','reason':'facts_mismatch'}
    if cr!=gr: return {'accepted':False,'field':'rules','reason':'rules_mismatch'}
    if cq!=gq: return {'accepted':False,'field':'query','reason':'query_mismatch'}
    if stance!=item['stance']: return {'accepted':False,'field':'stance','reason':'stance_mismatch'}
    # semantic kernel check with parsed theory
    try:
        rules_o=[ded.parse_rule(r) for r in rules]; facts_o=[ded.parse_atom(f) for f in facts]; q=ded.parse_atom(query)
        clo=ded.HornKernel(rules_o).closure(set(facts_o))
        if stance=='entailed' and q not in clo: return {'accepted':False,'field':'semantics','reason':'kernel_not_entailed'}
        if stance=='not_entailed' and q in clo: return {'accepted':False,'field':'semantics','reason':'kernel_derived_contradiction'}
        if stance=='ambiguous' and not item['unresolved']: return {'accepted':False,'field':'semantics','reason':'no_unresolved_slot'}
    except Exception as e:
        return {'accepted':False,'field':'semantics','reason':'kernel_error'}
    return {'accepted':True,'field':'','reason':'exact_logical_form_verified'}
def generate_text(llm,prompt,max_new=96):
    t=llm.torch; tok=llm.tok
    inp=tok(prompt,return_tensors='pt')
    with t.no_grad(): out=llm.model.generate(**inp,max_new_tokens=max_new,do_sample=False,eos_token_id=tok.eos_token_id)
    return tok.decode(out[0][inp.input_ids.shape[1]:],skip_special_tokens=True)
def field_options(item):
    gold={k:item[k] for k in ('facts','rules','query','stance')}
    def swap_atom(s):
        a=ded.parse_atom(s); rel,args=a
        if len(args)>=2: return rel+'('+','.join([args[1],args[0]]+list(args[2:]))+')'
        return 'wrong_atom('+','.join(args)+')'
    wrong_facts=sorted([swap_atom(gold['facts'][0])] if gold['facts'] else ['wrong_atom(x)'])
    alt_facts=['wrong_atom(x)']
    facts_opts=[gold['facts'],wrong_facts,alt_facts]
    # dedupe canonical
    def dedupe_facts(opts):
        out=[]; seen=[]
        for o in opts:
            try: key=tuple(canon_facts(o))
            except Exception: key=('INVALID',tuple(o))
            if key not in seen: seen.append(key); out.append(o)
        return out
    facts_opts=dedupe_facts(facts_opts)
    if gold['rules']:
        bad_rule=[re.sub(r'^([A-Za-z_]\w*)', 'wrong_rel', gold['rules'][0])]
    else: bad_rule=['wrong_rule(?x) :- wrong_fact(?x)']
    rules_opts=[gold['rules'],bad_rule,[]]
    def dedupe_rules(opts):
        out=[]; seen=[]
        for o in opts:
            try: key=tuple(canon_rules(o))
            except Exception: key=('INVALID',tuple(o))
            if key not in seen: seen.append(key); out.append(o)
        return out
    rules_opts=dedupe_rules(rules_opts)
    qa=ded.parse_atom(gold['query']); rel,args=qa
    wrong_q=rel+'('+','.join(['wrong']*max(1,len(args)))+')'
    query_opts=[gold['query'],wrong_q]
    stance_opts=['entailed','not_entailed','ambiguous']
    return {'facts':facts_opts,'rules':rules_opts,'query':query_opts,'stance':stance_opts}
def choose_field(llm,prompt,options,label):
    text_opts=[label+' = '+json.dumps(o,sort_keys=True) for o in options]
    best,scores=llm.choose(prompt+'\nField '+label+': choose the faithful symbolic value.',text_opts)
    return best,scores
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='nl_translation_round']; summary=[r for r in rows if r.get('kind')=='nl_translation_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=69)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0853']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    labels=[f'{arm}_{i["id"]}' for arm in ('free','constrained') for i in ITEMS]
    by={r['label']:r for r in turns}
    checks['twelve_translation_turns']=all(l in by for l in labels)
    checks['constrained_all_accepted']=all(by[f'constrained_{i["id"]}']['metrics'].get('accepted') for i in ITEMS if f'constrained_{i["id"]}' in by)
    def reval(arm,item):
        obj=by[f'{arm}_{item["id"]}']['metrics'].get('translated_json')
        if not isinstance(obj,dict): return False
        return validate_translation(item,obj).get('accepted',False)
    checks['constrained_independently_valid']=all(reval('constrained',i) for i in ITEMS)
    checks['free_metrics_recorded']=all('parse_valid' in by[f'free_{i["id"]}']['metrics'] for i in ITEMS if f'free_{i["id"]}' in by)
    checks['guide_report_present']=(len(summary)>=1 and 'constrained_accepted=6' in summary[-1]['metrics'].get('guide_report',''))
    checks['no_unsound_accepted']=all((not by[l]['metrics'].get('accepted')) or validate_translation(i,by[l]['metrics'].get('translated_json') or {}).get('accepted',False) for l in labels for i in ITEMS if l.endswith(i['id']) and l in by)
    report=OUT/'nl_translation_0854_report.txt'
    lines=['NL -> SYMBOLIC LOGIC TRANSLATION + DLM VERIFICATION (v0.0854) — free generation vs constrained field decoding','']
    for arm in ('free','constrained'):
        lines.append(arm.upper()+':')
        for i in ITEMS:
            l=f'{arm}_{i["id"]}'
            if l in by:
                m=by[l]['metrics']; lines.append(f"  {i['id']}: parse_valid={m.get('parse_valid')} first_correct={m.get('first_attempt_correct')} accepted={m.get('accepted')} attempts={m.get('attempts')} rejects={m.get('rejection_reasons')} json={m.get('translated_json')}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'nl_translation_0854.json'
    js.write_text(json.dumps({'version':'dlm_v0.0854','gate':'G-DLM-NL-TRANSLATION-0854','gpu_used':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'turns':[by[l]['metrics'] for l in labels if l in by],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM(); llm=base.LLMChoice(); history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)}); verified=[]
        # ---------------- free generation arm ----------------
        for idx,item in enumerate(ITEMS):
            prompt=('You are Superintelligence-1 translating a natural-language logic problem into a strict single-line JSON object.\n'
                    'Return ONLY JSON with keys facts (list of strings), rules (list of Horn rule strings), query (atom string), stance (entailed/not_entailed/ambiguous).\n'
                    'Use variables like ?x in rules and lowercase atoms like cat(milo).\n'
                    'Problem: '+item['dialogue']+'\nJSON:')
            rem_attempts=2; attempts=0; accepted=False; first=False; parse_valid_first=False; rejects=[]; translated=None; raw_snip=''
            while attempts<rem_attempts:
                attempts+=1
                txt=generate_text(llm,prompt+('\nPrevious DLM parser error: '+';'.join(rejects)+'\nReturn corrected JSON only.' if rejects else ''),max_new=96)
                raw_snip=txt.strip().replace('\n',' ')[:200]
                R('Superintelligence-1',f"free {item['id']} attempt={attempts} raw={raw_snip}")
                obj,perr=parse_json_text(txt)
                pv=(obj is not None and isinstance(obj,dict))
                if attempts==1: parse_valid_first=pv
                if not pv:
                    rejects.append('parse_error:'+perr); R('DLM-parser',f"free {item['id']} rejected parse_error={perr}")
                    base.strip_tag(guide.cmd(':nlcheck free '+item['id']+' rejected')); continue
                ver=validate_translation(item,obj)
                R('DLM-verifier',f"free {item['id']} accepted={ver['accepted']} field={ver['field']} reason={ver['reason']}")
                if ver['accepted']:
                    accepted=True; first=(attempts==1); translated=obj
                    g=base.strip_tag(guide.cmd(':nlcheck free '+item['id']+' accepted')); R('DLM-guide',g)
                    break
                rejects.append(ver['field']+':'+ver['reason'])
                base.strip_tag(guide.cmd(':nlcheck free '+item['id']+' rejected'))
            trf=OUT/f"nl_free_{item['id']}_transcript.txt"; trf.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
            rec={'kind':'nl_translation_round','label':f"free_{item['id']}",'version':'dlm_v0.0854','timestamp':now(),
                 'metrics':{'arm':'free','item_id':item['id'],'parse_valid':parse_valid_first,'attempts':attempts,'first_attempt_correct':first,'accepted':accepted,
                    'rejection_reasons':rejects,'translated_json':translated,'raw_snippet':raw_snip},'transcript':str(trf),'transcript_sha256':sha(trf)}
            ledger_append(rec); print('APPEND free',item['id'],'parse',parse_valid_first,'first',first,'accepted',accepted,'attempts',attempts,'rejects',rejects[:2])
        # ---------------- constrained field-decoding arm ----------------
        for idx,item in enumerate(ITEMS):
            opts=field_options(item)
            rem={f:[{'v':v,'used':False} for v in opts[f]] for f in ('facts','rules','query','stance')}
            attempts=0; accepted=False; first=False; rejects=[]; translated=None; max_attempts=8
            while attempts<max_attempts and not accepted:
                attempts+=1
                chosen={}
                for f in ('facts','rules','query','stance'):
                    avail=[x['v'] for x in rem[f] if not x['used']]
                    if not avail: avail=[x['v'] for x in rem[f]]
                    p=('Translate the natural-language logic problem to strict symbolic JSON. Choose each field faithfully.\nProblem: '+item['dialogue'])
                    best,scores=choose_field(llm,p,avail,f)
                    chosen[f]=avail[best]
                    R('Superintelligence-1',f"constrained {item['id']} attempt={attempts} field={f} value={json.dumps(chosen[f],sort_keys=True)} scores={[round(x,3) for x in scores]}")
                obj={'facts':chosen['facts'],'rules':chosen['rules'],'query':chosen['query'],'stance':chosen['stance']}
                ver=validate_translation(item,obj)
                R('DLM-verifier',f"constrained {item['id']} attempt={attempts} accepted={ver['accepted']} field={ver['field']} reason={ver['reason']}")
                if ver['accepted']:
                    accepted=True; first=(attempts==1); translated=obj
                    g=base.strip_tag(guide.cmd(':nlcheck constrained '+item['id']+' accepted')); R('DLM-guide',g)
                    verified.append({'item':item['id'],'json':obj})
                    break
                rejects.append(ver['field']+':'+ver['reason'])
                # mark chosen mismatched field option used so retry selects another
                if ver['field'] in rem:
                    for x in rem[ver['field']]:
                        if x['v']==chosen[ver['field']]: x['used']=True
                base.strip_tag(guide.cmd(':nlcheck constrained '+item['id']+' rejected'))
            trf=OUT/f"nl_constrained_{item['id']}_transcript.txt"; trf.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
            rec={'kind':'nl_translation_round','label':f"constrained_{item['id']}",'version':'dlm_v0.0854','timestamp':now(),
                 'metrics':{'arm':'constrained','item_id':item['id'],'attempts':attempts,'first_attempt_correct':first,'accepted':accepted,
                    'rejection_reasons':rejects,'translated_json':translated},'transcript':str(trf),'transcript_sha256':sha(trf)}
            ledger_append(rec); print('APPEND constrained',item['id'],'first',first,'accepted',accepted,'attempts',attempts,'rejects',rejects[:3])
        gr=base.strip_tag(guide.cmd(':nlreport')); R('DLM-guide',gr)
        (OUT/'nl_translation_0854_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        guide.close()
        freerows=[r for r in ledger_lines() if r.get('kind')=='nl_translation_round' and r.get('metrics',{}).get('arm')=='free']
        conrows=[r for r in ledger_lines() if r.get('kind')=='nl_translation_round' and r.get('metrics',{}).get('arm')=='constrained']
        ledger_append({'kind':'nl_translation_summary','label':'summary','version':'dlm_v0.0854','timestamp':now(),
            'metrics':{'free_parse_valid':sum(1 for r in freerows if r['metrics'].get('parse_valid')),
                       'free_first_correct':sum(1 for r in freerows if r['metrics'].get('first_attempt_correct')),
                       'free_accepted':sum(1 for r in freerows if r['metrics'].get('accepted')),
                       'constrained_first_correct':sum(1 for r in conrows if r['metrics'].get('first_attempt_correct')),
                       'constrained_accepted':sum(1 for r in conrows if r['metrics'].get('accepted')),
                       'verified_translations':verified,'guide_report':gr}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0854','gate':'G-DLM-NL-TRANSLATION-0854','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_nl_translation_0854.py'),'guide_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),'dialogue_sha256':sha(OUT/'nl_translation_0854_dialogue.txt') if (OUT/'nl_translation_0854_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'nl_translation_0854_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_nl_translation_0854.py'),manifest['guide_sha256']==sha(ROOT/'src/dlm/experiment_guide.l')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['base_grammar_untouched']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0854','gate':'G-DLM-NL-TRANSLATION-0854','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'nl_translation_0854_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('NL85 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('NL85 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-NL-TRANSLATION-0854','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
