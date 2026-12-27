#!/usr/bin/env python3
"""G-DLM-CODE-GEN-0856: DLM itself generates symbolic Horn code from natural-language dialogue; S1 assists by choosing/verifying stance/disambiguation; DLM kernel validator checks and retains code."""
import argparse, hashlib, importlib.util, json, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0855'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0856.jsonl'; PREV=Path('/research/dlm_v0.0855/data/dialogue_timeseries_0855.jsonl')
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
  'facts':['cat(milo)'],'rules':['animal(?x) :- cat(?x)'],'query':'animal(milo)','unresolved':False},
 {'id':'dogs_absent','dialogue':'Every dog is an animal. Rex is a dog. Is Rex a cat?',
  'facts':['dog(rex)'],'rules':['animal(?x) :- dog(?x)'],'query':'cat(rex)','unresolved':False},
 {'id':'pronoun_ambiguous','dialogue':'Alice met Beth. She was tired. Was Beth tired?',
  'facts':['met(alice,beth)'],'rules':[],'query':'tired(beth)','unresolved':True},
 {'id':'time_binding','dialogue':'Yesterday I ate toast. Today I ate rice. What did I eat yesterday?',
  'facts':['ate(yesterday,toast)','ate(today,rice)'],'rules':[],'query':'ate(yesterday,toast)','unresolved':False},
 {'id':'ancestor_closure','dialogue':'Every parent is an ancestor. An ancestor of a parent is an ancestor. a is a parent of b, and b is a parent of c. Is a an ancestor of c?',
  'facts':['parent(a,b)','parent(b,c)'],
  'rules':['ancestor(?x,?z) :- parent(?x,?z)','ancestor(?x,?z) :- parent(?x,?y) & ancestor(?y,?z)'],
  'query':'ancestor(a,c)','unresolved':False},
 {'id':'closed_world_absent','dialogue':'Milo is a cat. Every cat is an animal. Is Milo a dog?',
  'facts':['cat(milo)'],'rules':['animal(?x) :- cat(?x)'],'query':'dog(milo)','unresolved':False},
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
def parse_symcode_payload(payload):
    # payload like symcode FACTS: ...|RULES: ...|QUERY: ...|STANCE: pending|AMBIGUITY: she
    fields={}
    for part in payload.split('|'):
        if ':' in part:
            k,v=part.split(':',1); fields[k.strip().lower()]=v.strip()
    def listval(v):
        if v is None or v=='' or v.lower()=='none': return []
        return [x.strip() for x in v.split(';') if x.strip()]
    return {'facts':listval(fields.get('facts')),'rules':listval(fields.get('rules')),'query':fields.get('query',''),'ambiguity':fields.get('ambiguity',''),'stance_field':fields.get('stance','')}
def validate_stance(item,code,stance):
    if stance not in ('entailed','not_entailed','ambiguous'): return {'accepted':False,'reason':'bad_stance'}
    amb=code.get('ambiguity','')
    if stance=='ambiguous':
        if amb: return {'accepted':True,'reason':'unresolved_slot_requires_clarification:'+amb}
        return {'accepted':False,'reason':'no_unresolved_slot'}
    if amb: return {'accepted':False,'reason':'ambiguous_slot_requires_clarification:'+amb}
    try:
        rules=[ded.parse_rule(r) for r in code['rules']]; facts=[ded.parse_atom(f) for f in code['facts']]; q=ded.parse_atom(code['query'])
        clo=ded.HornKernel(rules).closure(set(facts))
    except Exception as e:
        return {'accepted':False,'reason':'kernel_error'}
    if stance=='entailed':
        if q in clo: return {'accepted':True,'reason':'entailed_by_dlm_horn_closure'}
        return {'accepted':False,'reason':'missing_fact_not_derivable'}
    if q not in clo: return {'accepted':True,'reason':'not_entailed_by_dlm_horn_closure'}
    return {'accepted':False,'reason':'counterexample_query_derivable'}
STANCE_OPTS={
 'entailed':'entailed - the query is derived from the facts and rules by Horn closure',
 'not_entailed':'not_entailed - the query is not derivable from the facts and rules',
 'ambiguous':'ambiguous - an unresolved pronoun or slot requires clarification',
}
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='dlm_symbolic_code_round']; summary=[r for r in rows if r.get('kind')=='dlm_symbolic_code_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=89)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0855']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    labels=[f"dlmcode_{i['id']}" for i in ITEMS]; by={r['label']:r for r in turns}
    checks['six_dlm_code_turns']=all(l in by for l in labels)
    def gen_exact(item):
        m=by[f"dlmcode_{item['id']}"]['metrics']
        try:
            return canon_facts(m['generated']['facts'])==canon_facts(item['facts']) and canon_rules(m['generated']['rules'])==canon_rules(item['rules']) and fmt_atom(ded.parse_atom(m['generated']['query']))==fmt_atom(ded.parse_atom(item['query']))
        except Exception: return False
    checks['dlm_generation_exact_6']=all(gen_exact(i) for i in ITEMS if f"dlmcode_{i['id']}" in by)
    checks['all_final_stance_accepted']=all(by[l]['metrics'].get('accepted') for l in labels if l in by)
    def independent(item):
        m=by[f"dlmcode_{item['id']}"]['metrics']
        return validate_stance(item,m.get('generated',{}),m.get('final_stance','')).get('accepted',False)
    checks['stance_independently_valid']=all(independent(i) for i in ITEMS if f"dlmcode_{i['id']}" in by)
    checks['guide_report']=(len(summary)>=1 and 'symbolic_code_accepted=6' in summary[-1]['metrics'].get('guide_report',''))
    report=OUT/'dlm_symbolic_code_0856_report.txt'
    lines=['DLM-PRIMARY NL -> SYMBOLIC CODE GENERATION WITH S1 STANCE ASSIST (v0.0856)','']
    for i in ITEMS:
        l=f"dlmcode_{i['id']}"
        if l in by:
            m=by[l]['metrics']; lines.append(f"{i['id']}: generated={m.get('generated')} generation_exact={m.get('generation_exact')} stance_first_correct={m.get('stance_first_attempt_correct')} stance_attempts={m.get('stance_attempts')} final_stance={m.get('final_stance')} accepted={m.get('accepted')} rejects={m.get('rejection_reasons')}")
    lines.append('')
    if summary:
        m=summary[-1]['metrics']; lines.append(f"summary: generation_exact={m.get('generation_exact_count')}/6 s1_stance_first={m.get('s1_stance_first_correct')}/6 s1_stance_final={m.get('s1_stance_final_accepted')}/6 guide={m.get('guide_report')}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'dlm_symbolic_code_0856.json'
    js.write_text(json.dumps({'version':'dlm_v0.0856','gate':'G-DLM-CODE-GEN-0856','gpu_used':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'turns':[by[l]['metrics'] for l in labels if l in by],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM(); llm=base.LLMChoice(); history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)}); retained=[]; turns=[]
        for item in ITEMS:
            cmd=guide.cmd(':symcode '+item['dialogue'])
            payload=cmd.split(' ',1)[1] if cmd.startswith('symcode ') else cmd
            code=parse_symcode_payload(payload)
            R('DLM-symbolic-code-generator',f"item={item['id']} code={code}")
            gen_exact=(canon_facts(code['facts'])==canon_facts(item['facts']) and canon_rules(code['rules'])==canon_rules(item['rules']) and fmt_atom(ded.parse_atom(code['query']))==fmt_atom(ded.parse_atom(item['query'])))
            # S1 assists by choosing stance/disambiguation from DLM-generated code
            rem=['entailed','not_entailed','ambiguous']; attempts=0; first=False; accepted=False; selected=None; rejects=[]
            while rem and attempts<3:
                attempts+=1
                prompt=('DLM generated symbolic Horn code from the dialogue:\n'+item['dialogue']+
                        '\nDLM code: FACTS='+str(code['facts'])+'; RULES='+str(code['rules'])+'; QUERY='+code['query']+
                        ('; AMBIGUITY='+code['ambiguity'] if code['ambiguity'] else '')+
                        '\nAs Superintelligence-1 assistant, choose the stance that matches the generated symbolic code and dialogue.')
                opts=[STANCE_OPTS[s] for s in rem]
                best,scores=llm.choose(prompt+('\nDLM-verifier feedback: '+';'.join(rejects) if rejects else ''),opts)
                stance=rem.pop(best)
                R('Superintelligence-1',f"stance {item['id']} attempt={attempts} choice={stance} scores={[round(x,3) for x in scores]}")
                ver=validate_stance(item,code,stance)
                R('DLM-verifier',f"stance {item['id']} choice={stance} accepted={ver['accepted']} reason={ver['reason']}")
                if ver['accepted']:
                    accepted=True; first=(attempts==1); selected=stance
                    g=base.strip_tag(guide.cmd(':scodecheck '+item['id']+' accepted')); R('DLM-guide',g)
                    retained.append({'item':item['id'],'facts':code['facts'],'rules':code['rules'],'query':code['query'],'ambiguity':code['ambiguity'],'stance':stance})
                    break
                rejects.append(stance+':'+ver['reason'])
                base.strip_tag(guide.cmd(':scodecheck '+item['id']+' rejected'))
            trf=OUT/f"dlmcode_{item['id']}_transcript.txt"; trf.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
            rec={'kind':'dlm_symbolic_code_round','label':f"dlmcode_{item['id']}",'version':'dlm_v0.0856','timestamp':now(),
                 'metrics':{'item_id':item['id'],'generated':code,'generation_exact':gen_exact,'stance_attempts':attempts,
                            'stance_first_attempt_correct':first,'accepted':accepted,'final_stance':selected,'rejection_reasons':rejects,
                            'retained_code':{'facts':code['facts'],'rules':code['rules'],'query':code['query'],'ambiguity':code['ambiguity'],'stance':selected}},
                 'transcript':str(trf),'transcript_sha256':sha(trf)}
            ledger_append(rec); turns.append(rec)
            print('APPEND',item['id'],'gen_exact',gen_exact,'stance_first',first,'attempts',attempts,'accepted',accepted,'stance',selected,'rejects',rejects)
        gr=base.strip_tag(guide.cmd(':scodereport')); R('DLM-guide',gr)
        (OUT/'dlm_symbolic_code_0856_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        guide.close()
        ledger_append({'kind':'dlm_symbolic_code_summary','label':'summary','version':'dlm_v0.0856','timestamp':now(),
            'metrics':{'generation_exact_count':sum(1 for r in turns if r['metrics']['generation_exact']),
                       's1_stance_first_correct':sum(1 for r in turns if r['metrics']['stance_first_attempt_correct']),
                       's1_stance_final_accepted':sum(1 for r in turns if r['metrics']['accepted']),
                       'retained_symbolic_codes':retained,'guide_report':gr}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0856','gate':'G-DLM-CODE-GEN-0856','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_dlm_symbolic_code_0856.py'),'guide_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),'symbolic_code_sha256':sha(ROOT/'src/dlm/symbolic_code.l'),'dialogue_sha256':sha(OUT/'dlm_symbolic_code_0856_dialogue.txt') if (OUT/'dlm_symbolic_code_0856_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'dlm_symbolic_code_0856_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_dlm_symbolic_code_0856.py'),manifest['guide_sha256']==sha(ROOT/'src/dlm/experiment_guide.l'),manifest['symbolic_code_sha256']==sha(ROOT/'src/dlm/symbolic_code.l')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0856','gate':'G-DLM-CODE-GEN-0856','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'dlm_symbolic_code_0856_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('CODEGEN checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('CODEGEN manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-CODE-GEN-0856','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
