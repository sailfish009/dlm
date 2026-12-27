#!/usr/bin/env python3
"""G-DLM-GRAMMAR-ABSTAIN-0857: DLM-only NL->symbolic code with grammar/lexicon expansion and explicit abstention on unseen/unsupported sentences; no S1/model calls."""
import argparse, hashlib, importlib.util, json, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0856'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0857.jsonl'; PREV=Path('/research/dlm_v0.0856/data/dialogue_timeseries_0856.jsonl')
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
 {'id':'cats_entail','dialogue':'Every cat is an animal. Milo is a cat. Is Milo an animal?','facts':['cat(milo)'],'rules':['animal(?x) :- cat(?x)'],'query':'animal(milo)'},
 {'id':'dogs_absent','dialogue':'Every dog is an animal. Rex is a dog. Is Rex a cat?','facts':['dog(rex)'],'rules':['animal(?x) :- dog(?x)'],'query':'cat(rex)'},
 {'id':'pronoun_ambiguous','dialogue':'Alice met Beth. She was tired. Was Beth tired?','facts':['met(alice,beth)'],'rules':[],'query':'tired(beth)'},
 {'id':'time_binding','dialogue':'Yesterday I ate toast. Today I ate rice. What did I eat yesterday?','facts':['ate(yesterday,toast)','ate(today,rice)'],'rules':[],'query':'ate(yesterday,toast)'},
 {'id':'ancestor_closure','dialogue':'Every parent is an ancestor. An ancestor of a parent is an ancestor. a is a parent of b, and b is a parent of c. Is a an ancestor of c?','facts':['parent(a,b)','parent(b,c)'],'rules':['ancestor(?x,?z) :- parent(?x,?z)','ancestor(?x,?z) :- parent(?x,?y) & ancestor(?y,?z)'],'query':'ancestor(a,c)'},
 {'id':'closed_world_absent','dialogue':'Milo is a cat. Every cat is an animal. Is Milo a dog?','facts':['cat(milo)'],'rules':['animal(?x) :- cat(?x)'],'query':'dog(milo)'},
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
    if payload.startswith('ABSTAIN|'):
        return {'abstain':True,'reason':payload.split('|',1)[1],'facts':[],'rules':[],'query':'','ambiguity':''}
    fields={}
    for part in payload.split('|'):
        if ':' in part:
            k,v=part.split(':',1); fields[k.strip().lower()]=v.strip()
    def listval(v):
        if v is None or v=='' or v.lower()=='none': return []
        return [x.strip() for x in v.split(';') if x.strip()]
    return {'abstain':False,'reason':'','facts':listval(fields.get('facts')),'rules':listval(fields.get('rules')),'query':fields.get('query',''),'ambiguity':fields.get('ambiguity','')}
def gen_matches(gold,code):
    if code.get('abstain'): return False
    try:
        return (canon_facts(code['facts'])==canon_facts(gold['facts']) and canon_rules(code['rules'])==canon_rules(gold['rules']) and fmt_atom(ded.parse_atom(code['query']))==fmt_atom(ded.parse_atom(gold['query'])))
    except Exception: return False
def run_symcode(guide,dialogue):
    cmd=guide.cmd(':symcode '+dialogue)
    payload=cmd.split(' ',1)[1] if cmd.startswith('symcode ') else cmd
    return payload,parse_symcode_payload(payload)
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='dlm_grammar_expansion_round']; summary=[r for r in rows if r.get('kind')=='dlm_grammar_expansion_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=96)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0856']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    labels=[f'gen_{i["id"]}' for i in ITEMS]+['gen_unseen_generic','gen_has_before','gen_has_after','gen_possess_before','gen_possess_after','gen_all_before','gen_all_after','gen_unsupported_abstain','gen_after_reset_abstain']
    by={r['label']:r for r in turns}
    checks['all_cases_recorded']=all(l in by for l in labels)
    checks['base6_exact']=sum(1 for i in ITEMS if f'gen_{i["id"]}' in by and by[f'gen_{i["id"]}']['metrics'].get('exact'))==6
    checks['unseen_generic_exact']=by.get('gen_unseen_generic',{}).get('metrics',{}).get('exact',False)
    for l in ['gen_has_before','gen_possess_before','gen_all_before','gen_unsupported_abstain','gen_after_reset_abstain']:
        checks['abstain_'+l]=(by.get(l,{}).get('metrics',{}).get('abstain') and by.get(l,{}).get('metrics',{}).get('reason')=='unsupported_pattern')
    for l in ['gen_has_after','gen_possess_after','gen_all_after']:
        checks['post_exact_'+l]=by.get(l,{}).get('metrics',{}).get('exact',False)
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'dlm_grammar_abstain_0857_report.txt'
    lines=['DLM-ONLY NL -> SYMBOLIC CODE: GRAMMAR/LEXICON EXPANSION + UNSEEN-SENTENCE ABSTAIN (v0.0857; S1/model not used)','']
    for l in labels:
        if l in by:
            m=by[l]['metrics']; lines.append(f"{l}: raw={m.get('raw')} exact={m.get('exact')} abstain={m.get('abstain')} reason={m.get('reason')} generated={m.get('generated')}")
    if summary:
        m=summary[-1]['metrics']; lines.append(f"summary: base6_exact={m.get('base6_exact_count')}/6 unseen_generic={m.get('unseen_generic_exact')} abstains={m.get('abstain_count')} post_expansion_exact={m.get('post_expansion_exact_count')} s1_used={m.get('s1_used')} model_loaded={m.get('model_loaded')}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'dlm_grammar_abstain_0857.json'
    js.write_text(json.dumps({'version':'dlm_v0.0857','gate':'G-DLM-GRAMMAR-ABSTAIN-0857','gpu_used':False,'s1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),'turns':[by[l]['metrics'] for l in labels if l in by],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM(); history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
        guide.cmd(':screset')
        rows=[]
        def record(label,phase,expected,dialogue,gold=None):
            raw,code=run_symcode(guide,dialogue)
            exact=gen_matches(gold,code) if gold is not None else False
            abstain=bool(code.get('abstain'))
            reason=code.get('reason','')
            R('DLM-symbolic-code-generator',f"{label} raw={raw}")
            rec={'kind':'dlm_grammar_expansion_round','label':label,'version':'dlm_v0.0857','timestamp':now(),
                 'metrics':{'label':label,'phase':phase,'expected':expected,'dialogue':dialogue,'raw':raw,'exact':exact,'abstain':abstain,'reason':reason,'generated':code},
                 's1_used':False,'model_loaded':False}
            ledger_append(rec); rows.append(rec)
            print('APPEND',label,'expected',expected,'exact',exact,'abstain',abstain,'reason',reason,'raw',raw[:100])
        # base 6
        for item in ITEMS:
            record(f"gen_{item['id']}",'base6','exact',item['dialogue'],item)
        # generalized unseen concept (base grammar)
        gbird={'facts':['bird(tweety)'],'rules':['animal(?x) :- bird(?x)'],'query':'animal(tweety)'}
        record('gen_unseen_generic','unseen_generic','exact','Every bird is an animal. Tweety is a bird. Is Tweety an animal?',gbird)
        # has_rule before/after
        has1='Every bird has wings. Tweety is a bird. Does Tweety have wings?'
        ghas={'facts':['bird(tweety)'],'rules':['wings(?x) :- bird(?x)'],'query':'wings(tweety)'}
        record('gen_has_before','before_expansion','abstain',has1,ghas)
        R('DLM-grammar',base.strip_tag(guide.cmd(':scenable has_rule')))
        record('gen_has_after','after_grammar_expansion','exact',has1,ghas)
        # possess lexicon expansion before/after
        poss='Every bird possesses wings. Tweety is a bird. Does Tweety possess wings?'
        record('gen_possess_before','before_lexicon_expansion','abstain',poss,ghas)
        R('DLM-lexicon',base.strip_tag(guide.cmd(':sclexadd possesses has')))
        R('DLM-lexicon',base.strip_tag(guide.cmd(':sclexadd possess have')))
        record('gen_possess_after','after_lexicon_expansion','exact',poss,ghas)
        # all_plural before/after
        all1='All dogs are animals. Rex is a dog. Is Rex an animal?'
        gall={'facts':['dog(rex)'],'rules':['animal(?x) :- dog(?x)'],'query':'animal(rex)'}
        record('gen_all_before','before_grammar_expansion','abstain',all1,gall)
        R('DLM-grammar',base.strip_tag(guide.cmd(':scenable all_plural')))
        record('gen_all_after','after_grammar_expansion','exact',all1,gall)
        # unsupported sentence abstain
        record('gen_unsupported_abstain','unsupported','abstain','The cat sat on the mat.')
        # reset drops expansion and abstains again
        R('DLM-grammar-reset',base.strip_tag(guide.cmd(':screset')))
        record('gen_after_reset_abstain','after_reset','abstain',has1,ghas)
        R('DLM-status',base.strip_tag(guide.cmd(':scstatus')))
        guide.close()
        (OUT/'dlm_grammar_abstain_0857_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        turns=[r for r in rows]
        ledger_append({'kind':'dlm_grammar_expansion_summary','label':'summary','version':'dlm_v0.0857','timestamp':now(),
            'metrics':{'base6_exact_count':sum(1 for r in turns if r['label'].startswith('gen_') and r['label'][4:] in [i['id'] for i in ITEMS] and r['metrics']['exact']),
                       'unseen_generic_exact':next((r['metrics']['exact'] for r in turns if r['label']=='gen_unseen_generic'),False),
                       'abstain_count':sum(1 for r in turns if r['metrics']['abstain']),
                       'pre_expansion_abstains':sum(1 for r in turns if r['label'] in ('gen_has_before','gen_possess_before','gen_all_before') and r['metrics']['abstain']),
                       'post_expansion_exact_count':sum(1 for r in turns if r['label'] in ('gen_has_after','gen_possess_after','gen_all_after') and r['metrics']['exact']),
                       'unsupported_abstain':next((r['metrics']['abstain'] for r in turns if r['label']=='gen_unsupported_abstain'),False),
                       'reset_abstain':next((r['metrics']['abstain'] for r in turns if r['label']=='gen_after_reset_abstain'),False),
                       's1_used':False,'model_loaded':False}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0857','gate':'G-DLM-GRAMMAR-ABSTAIN-0857','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_dlm_grammar_abstain_0857.py'),'symbolic_code_sha256':sha(ROOT/'src/dlm/symbolic_code.l'),'guide_list_sha256':sha(ROOT/'channel_guide.lst'),'dialogue_sha256':sha(OUT/'dlm_grammar_abstain_0857_dialogue.txt') if (OUT/'dlm_grammar_abstain_0857_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'dlm_grammar_abstain_0857_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_dlm_grammar_abstain_0857.py'),manifest['symbolic_code_sha256']==sha(ROOT/'src/dlm/symbolic_code.l'),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0857','gate':'G-DLM-GRAMMAR-ABSTAIN-0857','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},'manifest':manifest,'pass':ok}
    (OUT/'dlm_grammar_abstain_0857_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('GRAM checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('GRAM manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-GRAMMAR-ABSTAIN-0857','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
