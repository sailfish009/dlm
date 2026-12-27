#!/usr/bin/env python3
"""G-DLM-SYMBOLIC-CODE-0855: S1 free-translates NL logic problems into line-oriented symbolic Horn code (not JSON); DLM parser + Horn kernel verifies with retry feedback."""
import argparse, hashlib, importlib.util, json, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0854'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0855.jsonl'; PREV=Path('/research/dlm_v0.0854/data/dialogue_timeseries_0854.jsonl')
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
def canon_facts(facts): return sorted(fmt_atom(ded.parse_atom(f)) for f in facts)
def norm_rule(rule_text):
    head,body=ded.parse_rule(rule_text); mapping={}; nxt=[0]
    def norm_atom(atom):
        rel,args=atom; out=[]
        for a in args:
            if isinstance(a,str) and a.startswith('?'):
                if a not in mapping: mapping[a]='?v'+str(nxt[0]); nxt[0]+=1
                out.append(mapping[a])
            else: out.append(a)
        return rel+'('+','.join(out)+')'
    h=norm_atom(head); bs=[norm_atom(b) for b in body]
    return h+' :- '+' & '.join(bs) if bs else h
def canon_rules(rules): return sorted(norm_rule(r) for r in rules)
def parse_symbolic_code(txt):
    # strip think / code fences; parse labeled lines FACTS/RULES/QUERY/STANCE
    t=str(txt)
    if '</think>' in t: t=t.split('</think>')[-1]
    t=t.replace('```','')
    fields={'facts':None,'rules':None,'query':None,'stance':None}
    for line in t.splitlines():
        m=re.match(r'^\s*(FACTS|RULES|QUERY|STANCE)\s*:\s*(.*?)\s*$',line,re.I)
        if m:
            k=m.group(1).lower(); v=m.group(2).strip()
            fields[k]=v
    missing=[k for k,v in fields.items() if v is None]
    if missing: return None,'missing_fields:'+','.join(missing)
    def split_list(v):
        v=v.strip()
        if v=='' or v.lower() in ('none','[]','-'): return []
        return [x.strip() for x in v.split(';') if x.strip()]
    return {'facts':split_list(fields['facts']),'rules':split_list(fields['rules']),'query':fields['query'].strip(),'stance':fields['stance'].strip().lower()},''
def validate_translation(item,obj):
    if obj is None: return {'accepted':False,'field':'symbolic_code','reason':'parse_error'}
    facts=obj.get('facts'); rules=obj.get('rules'); query=obj.get('query'); stance=obj.get('stance')
    try: cf=canon_facts(facts)
    except Exception as e: return {'accepted':False,'field':'facts','reason':'parse_fact_error'}
    try: cr=canon_rules(rules)
    except Exception as e: return {'accepted':False,'field':'rules','reason':'parse_rule_error'}
    try: cq=fmt_atom(ded.parse_atom(query))
    except Exception: return {'accepted':False,'field':'query','reason':'parse_query_error'}
    if stance not in ('entailed','not_entailed','ambiguous'): return {'accepted':False,'field':'stance','reason':'bad_stance'}
    gf=canon_facts(item['facts']); gr=canon_rules(item['rules']); gq=fmt_atom(ded.parse_atom(item['query']))
    if cf!=gf: return {'accepted':False,'field':'facts','reason':'facts_mismatch'}
    if cr!=gr: return {'accepted':False,'field':'rules','reason':'rules_mismatch'}
    if cq!=gq: return {'accepted':False,'field':'query','reason':'query_mismatch'}
    if stance!=item['stance']: return {'accepted':False,'field':'stance','reason':'stance_mismatch'}
    try:
        rules_o=[ded.parse_rule(r) for r in rules]; facts_o=[ded.parse_atom(f) for f in facts]; q=ded.parse_atom(query)
        clo=ded.HornKernel(rules_o).closure(set(facts_o))
        if stance=='entailed' and q not in clo: return {'accepted':False,'field':'semantics','reason':'kernel_not_entailed'}
        if stance=='not_entailed' and q in clo: return {'accepted':False,'field':'semantics','reason':'kernel_derived_contradiction'}
        if stance=='ambiguous' and not item['unresolved']: return {'accepted':False,'field':'semantics','reason':'no_unresolved_slot'}
    except Exception: return {'accepted':False,'field':'semantics','reason':'kernel_error'}
    return {'accepted':True,'field':'','reason':'exact_symbolic_code_verified'}
def generate_text(llm,prompt,max_new=128):
    t=llm.torch; tok=llm.tok
    inp=tok(prompt,return_tensors='pt')
    with t.no_grad(): out=llm.model.generate(**inp,max_new_tokens=max_new,do_sample=False,eos_token_id=tok.eos_token_id)
    return tok.decode(out[0][inp.input_ids.shape[1]:],skip_special_tokens=True)
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='symbolic_code_translation_round']; summary=[r for r in rows if r.get('kind')=='symbolic_code_translation_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=82)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0854']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    labels=[f"scode_{i['id']}" for i in ITEMS]; by={r['label']:r for r in turns}
    checks['six_symbolic_code_turns']=all(l in by for l in labels)
    checks['metrics_recorded']=all(all(k in by[l]['metrics'] for k in ('parse_valid','accepted','attempts','rejection_reasons')) for l in labels if l in by)
    checks['accepted_independently_valid']=all((not by[l]['metrics'].get('accepted')) or validate_translation(i,by[l]['metrics'].get('parsed_translation') or {}).get('accepted',False) for i in ITEMS for l in [f"scode_{i['id']}"] if l in by)
    checks['guide_report']=(len(summary)>=1 and 'symbolic_code_accepted=' in summary[-1]['metrics'].get('guide_report',''))
    checks['manifest_hashes']=True
    report=OUT/'symbolic_code_0855_report.txt'
    lines=['NL -> LINE-ORIENTED SYMBOLIC HORN CODE TRANSLATION (v0.0855) — free S1 code generation, DLM parser/Horn verification, retry feedback','']
    for i in ITEMS:
        l=f"scode_{i['id']}"
        if l in by:
            m=by[l]['metrics']; lines.append(f"{i['id']}: parse_valid={m.get('parse_valid')} first_correct={m.get('first_attempt_correct')} accepted={m.get('accepted')} attempts={m.get('attempts')} rejects={m.get('rejection_reasons')} parsed={m.get('parsed_translation')} raw={m.get('raw_snippet')}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'symbolic_code_0855.json'
    js.write_text(json.dumps({'version':'dlm_v0.0855','gate':'G-DLM-SYMBOLIC-CODE-0855','gpu_used':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'turns':[by[l]['metrics'] for l in labels if l in by],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM(); llm=base.LLMChoice(); history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)}); accepted_items=[]
        done_items={r.get('metrics',{}).get('item_id') for r in ledger_lines() if r.get('kind')=='symbolic_code_translation_round'}
        fmt=('Use this exact line-oriented symbolic code format (not JSON):\n'
             'FACTS: fact1;fact2   (or FACTS: none)\n'
             'RULES: rule1;rule2   (or RULES: none; rule syntax head(?x) :- body(?x) & body2(?x))\n'
             'QUERY: query_atom\n'
             'STANCE: entailed|not_entailed|ambiguous\n'
             'Example: Every bird has wings. Tweety is a bird. Does Tweety have wings?\n'
             'FACTS: bird(tweety)\nRULES: wings(?x) :- bird(?x)\nQUERY: wings(tweety)\nSTANCE: entailed\n')
        for item in ITEMS:
            if item['id'] in done_items: continue
            prompt=('You are Superintelligence-1 translating a natural-language logic problem into symbolic Horn code.\n'+fmt+
                    'Return ONLY the four labeled code lines.\nProblem: '+item['dialogue']+'\nCode:')
            attempts=0; max_attempts=3; accepted=False; first=False; parse_valid_first=False; rejects=[]; selected=None; raw_snip=''
            while attempts<max_attempts:
                attempts+=1
                txt=generate_text(llm,prompt+('\nDLM parser/verifier error: '+'; '.join(rejects)+'\nReturn corrected symbolic code lines only.' if rejects else ''),max_new=128)
                raw_snip=txt.strip().replace('\n',' | ')[:240]
                R('Superintelligence-1',f"scode {item['id']} attempt={attempts} raw={raw_snip}")
                obj,perr=parse_symbolic_code(txt)
                pv=(obj is not None)
                if attempts==1: parse_valid_first=pv
                if not pv:
                    rejects.append(perr); R('DLM-parser',f"scode {item['id']} parse_error={perr}")
                    base.strip_tag(guide.cmd(':scodecheck '+item['id']+' rejected')); continue
                ver=validate_translation(item,obj)
                R('DLM-verifier',f"scode {item['id']} accepted={ver['accepted']} field={ver['field']} reason={ver['reason']}")
                if ver['accepted']:
                    accepted=True; first=(attempts==1); selected=obj
                    g=base.strip_tag(guide.cmd(':scodecheck '+item['id']+' accepted')); R('DLM-guide',g)
                    accepted_items.append({'item':item['id'],'code':obj})
                    break
                rejects.append(ver['field']+':'+ver['reason'])
                base.strip_tag(guide.cmd(':scodecheck '+item['id']+' rejected'))
            trf=OUT/f"scode_{item['id']}_transcript.txt"; trf.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
            rec={'kind':'symbolic_code_translation_round','label':f"scode_{item['id']}",'version':'dlm_v0.0855','timestamp':now(),
                 'metrics':{'item_id':item['id'],'parse_valid':parse_valid_first,'attempts':attempts,'first_attempt_correct':first,'accepted':accepted,
                            'rejection_reasons':rejects,'parsed_translation':selected,'raw_snippet':raw_snip},
                 'transcript':str(trf),'transcript_sha256':sha(trf)}
            ledger_append(rec)
            print('APPEND scode',item['id'],'parse',parse_valid_first,'first',first,'accepted',accepted,'attempts',attempts,'rejects',rejects[:3])
        gr=base.strip_tag(guide.cmd(':scodereport')); R('DLM-guide',gr)
        (OUT/'symbolic_code_0855_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        guide.close()
        turns=[r for r in ledger_lines() if r.get('kind')=='symbolic_code_translation_round']
        ledger_append({'kind':'symbolic_code_translation_summary','label':'summary','version':'dlm_v0.0855','timestamp':now(),
            'metrics':{'parse_valid_count':sum(1 for r in turns if r['metrics'].get('parse_valid')),
                       'first_correct':sum(1 for r in turns if r['metrics'].get('first_attempt_correct')),
                       'accepted':sum(1 for r in turns if r['metrics'].get('accepted')),
                       'accepted_translations':accepted_items,'guide_report':gr}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0855','gate':'G-DLM-SYMBOLIC-CODE-0855','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_symbolic_code_0855.py'),'guide_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),'dialogue_sha256':sha(OUT/'symbolic_code_0855_dialogue.txt') if (OUT/'symbolic_code_0855_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'symbolic_code_0855_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_symbolic_code_0855.py'),manifest['guide_sha256']==sha(ROOT/'src/dlm/experiment_guide.l')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['base_grammar_untouched']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0855','gate':'G-DLM-SYMBOLIC-CODE-0855','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'symbolic_code_0855_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('SC85 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('SC85 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-SYMBOLIC-CODE-0855','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
