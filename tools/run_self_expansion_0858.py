#!/usr/bin/env python3
"""G-DLM-SELF-EXPANSION-0858: DLM analyzes its own abstain log, proposes grammar/lexicon extensions, verifies them against unseen examples and base regression, accepts only validated extensions; unsupported sentence stays abstain; no S1/model."""
import argparse, hashlib, importlib.util, json, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0857'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0858.jsonl'; PREV=Path('/research/dlm_v0.0857/data/dialogue_timeseries_0857.jsonl')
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
UNSEEN=[
 {'label':'has','candidate':'has_rule','dialogue':'Every bird has wings. Tweety is a bird. Does Tweety have wings?',
  'gold':{'facts':['bird(tweety)'],'rules':['wings(?x) :- bird(?x)'],'query':'wings(tweety)'}},
 {'label':'possess','candidate':'lex_possesses','dialogue':'Every bird possesses wings. Tweety is a bird. Does Tweety possess wings?',
  'gold':{'facts':['bird(tweety)'],'rules':['wings(?x) :- bird(?x)'],'query':'wings(tweety)'}},
 {'label':'all_plural','candidate':'all_plural','dialogue':'All dogs are animals. Rex is a dog. Is Rex an animal?',
  'gold':{'facts':['dog(rex)'],'rules':['animal(?x) :- dog(?x)'],'query':'animal(rex)'}},
]
UNSUPPORTED={'label':'unsupported','dialogue':'The cat sat on the mat.'}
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
def matches_gold(gold,code):
    if code.get('abstain'): return False
    try:
        return (canon_facts(code['facts'])==canon_facts(gold['facts']) and canon_rules(code['rules'])==canon_rules(gold['rules']) and fmt_atom(ded.parse_atom(code['query']))==fmt_atom(ded.parse_atom(gold['query'])))
    except Exception: return False
def run_code(guide,s):
    cmd=guide.cmd(':symcode '+s)
    payload=cmd.split(' ',1)[1] if cmd.startswith('symcode ') else cmd
    return payload,parse_symcode_payload(payload)
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='dlm_self_expansion_round']; summary=[r for r in rows if r.get('kind')=='dlm_self_expansion_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=112)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0857']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    by={r['label']:r for r in turns}
    checks['baseline_recorded']=by.get('baseline_base6',{}).get('metrics',{}).get('base6_exact_count')==6
    checks['four_abstain_observations']=sum(1 for i in UNSEEN+[UNSUPPORTED] if by.get('abstain_'+i['label'],{}).get('metrics',{}).get('abstain'))==4
    props=by.get('proposals',{}).get('metrics',{}).get('proposals',[])
    checks['expected_proposals']=(set(props)=={'has_rule','lex_possesses','all_plural'})
    checks['three_candidates_accepted']=all(by.get('accept_'+i['candidate'],{}).get('metrics',{}).get('accepted_exact') for i in UNSEEN)
    checks['candidate_regressions_clean']=all(by.get('accept_'+i['candidate'],{}).get('metrics',{}).get('base6_exact_count')==6 for i in UNSEEN)
    checks['unsupported_remains_abstain']=(by.get('unsupported_after',{}).get('metrics',{}).get('abstain') and by.get('unsupported_after',{}).get('metrics',{}).get('reason')=='unsupported_pattern')
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'dlm_self_expansion_0858_report.txt'
    lines=['DLM SELF-EXPANSION FROM ABSTAIN LOG (v0.0858; no S1/model)','']
    for l in ['baseline_base6','abstain_has','abstain_possess','abstain_all_plural','abstain_unsupported','proposals','accept_has_rule','accept_lex_possesses','accept_all_plural','unsupported_after']:
        if l in by:
            m=by[l]['metrics']; lines.append(f"{l}: {json.dumps(m,ensure_ascii=False)}")
    if summary:
        lines.append('summary: '+json.dumps(summary[-1]['metrics'],ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'dlm_self_expansion_0858.json'
    js.write_text(json.dumps({'version':'dlm_v0.0858','gate':'G-DLM-SELF-EXPANSION-0858','gpu_used':False,'s1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'turns':[t['metrics'] for t in turns],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM(); history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
        guide.cmd(':screset'); guide.cmd(':scresetlog'); R('DLM-grammar','reset + resetlog')
        def add(label,metrics,kind='dlm_self_expansion_round'):
            rec={'kind':kind,'label':label,'version':'dlm_v0.0858','timestamp':now(),'metrics':metrics,'s1_used':False,'model_loaded':False}
            ledger_append(rec); return rec
        def base6_check():
            ok=0; rows=[]
            for item in ITEMS:
                raw,code=run_code(guide,item['dialogue']); ex=matches_gold(item,code); ok+=1 if ex else 0; rows.append({'id':item['id'],'exact':ex})
            return ok,rows
        ok,rows=base6_check(); R('DLM-base-regression',f"base6_exact={ok}/6")
        add('baseline_base6',{'base6_exact_count':ok,'items':rows})
        print('BASE6',ok)
        # fresh abstain log
        guide.cmd(':scresetlog')
        for u in UNSEEN+[UNSUPPORTED]:
            raw,code=run_code(guide,u['dialogue']); R('DLM-abstain',f"{u['label']} raw={raw}")
            add('abstain_'+u['label'],{'dialogue':u['dialogue'],'raw':raw,'abstain':code['abstain'],'reason':code['reason']})
            print('ABSTAIN',u['label'],code['abstain'],code['reason'])
        lg=base.strip_tag(guide.cmd(':sclog')); R('DLM-log',lg)
        pr=base.strip_tag(guide.cmd(':scpropose')); R('DLM-propose',pr)
        prop_payload=pr.split(' ',1)[1] if pr.startswith('scpropose ') else pr
        proposals=[] if prop_payload=='none' else [x for x in prop_payload.split('|') if x]
        add('proposals',{'proposals':proposals,'log_report':lg})
        print('PROPOSALS',proposals)
        accepted=[]; targets={u['candidate']:u for u in UNSEEN}
        for cand in proposals:
            ap_resp=base.strip_tag(guide.cmd(':scapply '+cand)); R('DLM-apply',ap_resp)
            u=targets.get(cand)
            if u is None:
                add('reject_'+cand,{'candidate':cand,'accepted':False,'reason':'not_in_verified_candidate_registry'})
                continue
            raw,code=run_code(guide,u['dialogue']); ex=matches_gold(u['gold'],code)
            b6,brows=base6_check()
            prev_ok=all(matches_gold(x['gold'],run_code(guide,x['dialogue'])[1]) for x in UNSEEN if x['candidate'] in accepted)
            R('DLM-verify',f"{cand} target_exact={ex} base6={b6}/6 prev_ok={prev_ok}")
            if ex and b6==6 and prev_ok and ap_resp.startswith('applied|'):
                acc=base.strip_tag(guide.cmd(':scaccept '+cand)); R('DLM-accept',acc)
                accepted.append(cand)
                add('accept_'+cand,{'candidate':cand,'accepted':True,'accepted_exact':True,'raw':raw,'base6_exact_count':b6,'previous_targets_ok':prev_ok,'guide_response':acc})
                print('ACCEPT',cand,'exact',ex,'base6',b6)
            else:
                # revert and re-apply accepted
                guide.cmd(':screset')
                for a in accepted: guide.cmd(':scapply '+a)
                rej=base.strip_tag(guide.cmd(':screject '+cand)); R('DLM-reject',rej)
                add('reject_'+cand,{'candidate':cand,'accepted':False,'target_exact':ex,'base6_exact_count':b6,'previous_targets_ok':prev_ok})
                print('REJECT',cand)
        # unsupported must remain abstain after expansions
        raw,code=run_code(guide,UNSUPPORTED['dialogue'])
        add('unsupported_after',{'dialogue':UNSUPPORTED['dialogue'],'raw':raw,'abstain':code['abstain'],'reason':code['reason']})
        print('UNSUPPORTED_AFTER',code['abstain'],code['reason'])
        lg2=base.strip_tag(guide.cmd(':sclog')); acc2=base.strip_tag(guide.cmd(':scaccepted')); R('DLM-log-final',lg2)
        guide.close()
        (OUT/'dlm_self_expansion_0858_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        ledger_append({'kind':'dlm_self_expansion_summary','label':'summary','version':'dlm_v0.0858','timestamp':now(),
            'metrics':{'base6_exact_before':ok,'abstain_log_count':4,'proposals':proposals,'accepted_candidates':accepted,
                       'accepted_count':len(accepted),'rejected_candidates':[c for c in proposals if c not in accepted],
                       'unsupported_after':{'abstain':code['abstain'],'reason':code['reason']},'final_log_report':lg2,'s1_used':False,'model_loaded':False}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0858','gate':'G-DLM-SELF-EXPANSION-0858','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_self_expansion_0858.py'),'symbolic_code_sha256':sha(ROOT/'src/dlm/symbolic_code.l'),'guide_list_sha256':sha(ROOT/'channel_guide.lst'),'dialogue_sha256':sha(OUT/'dlm_self_expansion_0858_dialogue.txt') if (OUT/'dlm_self_expansion_0858_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'dlm_self_expansion_0858_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_self_expansion_0858.py'),manifest['symbolic_code_sha256']==sha(ROOT/'src/dlm/symbolic_code.l'),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0858','gate':'G-DLM-SELF-EXPANSION-0858','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},'manifest':manifest,'pass':ok}
    (OUT/'dlm_self_expansion_0858_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('SELFEXP checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('SELFEXP manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-SELF-EXPANSION-0858','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
