#!/usr/bin/env python3
"""G-DLM-SYMBOLIC-ABLATION-0859: compare DLM NL-only event QA vs NL->symbolic Horn verification vs symbolic + kernel/self-expansion feedback on base answers, transfer, retraction, abstention; no S1/model."""
import argparse, hashlib, importlib.util, json, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0858'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0859.jsonl'; PREV=Path('/research/dlm_v0.0858/data/dialogue_timeseries_0858.jsonl')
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
  'premises':['Every cat is an animal','Milo is a cat'],'question':'Is Milo an animal?',
  'facts':['cat(milo)'],'rules':['animal(?x) :- cat(?x)'],'query':'animal(milo)','unresolved':False,'stance':'entailed','answer':'yes'},
 {'id':'dogs_absent','dialogue':'Every dog is an animal. Rex is a dog. Is Rex a cat?',
  'premises':['Every dog is an animal','Rex is a dog'],'question':'Is Rex a cat?',
  'facts':['dog(rex)'],'rules':['animal(?x) :- dog(?x)'],'query':'cat(rex)','unresolved':False,'stance':'not_entailed','answer':'no'},
 {'id':'pronoun_ambiguous','dialogue':'Alice met Beth. She was tired. Was Beth tired?',
  'premises':['Alice met Beth','She was tired'],'question':'Was Beth tired?',
  'facts':['met(alice,beth)'],'rules':[],'query':'tired(beth)','unresolved':True,'stance':'ambiguous','answer':'clarify'},
 {'id':'time_binding','dialogue':'Yesterday I ate toast. Today I ate rice. What did I eat yesterday?',
  'premises':['Yesterday I ate toast','Today I ate rice'],'question':'What did I eat yesterday?',
  'facts':['ate(yesterday,toast)','ate(today,rice)'],'rules':[],'query':'ate(yesterday,toast)','unresolved':False,'stance':'entailed','answer':'yes'},
 {'id':'ancestor_closure','dialogue':'Every parent is an ancestor. An ancestor of a parent is an ancestor. a is a parent of b, and b is a parent of c. Is a an ancestor of c?',
  'premises':['Every parent is an ancestor','An ancestor of a parent is an ancestor','a is a parent of b, and b is a parent of c'],'question':'Is a an ancestor of c?',
  'facts':['parent(a,b)','parent(b,c)'],'rules':['ancestor(?x,?z) :- parent(?x,?z)','ancestor(?x,?z) :- parent(?x,?y) & ancestor(?y,?z)'],'query':'ancestor(a,c)','unresolved':False,'stance':'entailed','answer':'yes'},
 {'id':'closed_world_absent','dialogue':'Milo is a cat. Every cat is an animal. Is Milo a dog?',
  'premises':['Milo is a cat','Every cat is an animal'],'question':'Is Milo a dog?',
  'facts':['cat(milo)'],'rules':['animal(?x) :- cat(?x)'],'query':'dog(milo)','unresolved':False,'stance':'not_entailed','answer':'no'},
]
UNSEEN=[
 {'label':'has','candidate':'has_rule','dialogue':'Every bird has wings. Tweety is a bird. Does Tweety have wings?',
  'gold':{'facts':['bird(tweety)'],'rules':['wings(?x) :- bird(?x)'],'query':'wings(tweety)'},'answer':'yes'},
 {'label':'possess','candidate':'lex_possesses','dialogue':'Every bird possesses wings. Tweety is a bird. Does Tweety possess wings?',
  'gold':{'facts':['bird(tweety)'],'rules':['wings(?x) :- bird(?x)'],'query':'wings(tweety)'},'answer':'yes'},
 {'label':'all_plural','candidate':'all_plural','dialogue':'All dogs are animals. Rex is a dog. Is Rex an animal?',
  'gold':{'facts':['dog(rex)'],'rules':['animal(?x) :- dog(?x)'],'query':'animal(rex)'},'answer':'yes'},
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
def stance_for(item,code):
    if code.get('abstain'): return 'abstain','code_abstain'
    if code.get('ambiguity'): return 'ambiguous','unresolved_slot:'+code['ambiguity']
    try:
        rules=[ded.parse_rule(r) for r in code['rules']]; facts=[ded.parse_atom(f) for f in code['facts']]; q=ded.parse_atom(code['query'])
        clo=ded.HornKernel(rules).closure(set(facts))
    except Exception: return 'error','kernel_error'
    if q in clo: return 'entailed','derived'
    return 'not_entailed','not_derivable'
def answer_from_stance(st):
    return {'entailed':'yes','not_entailed':'no','ambiguous':'clarify','abstain':'abstain'}.get(st,'error')
def run_code(guide,s):
    cmd=guide.cmd(':symcode '+s)
    payload=cmd.split(' ',1)[1] if cmd.startswith('symcode ') else cmd
    return payload,parse_symcode_payload(payload)
def base_symbolic(guide):
    rows=[]; ok=0
    for item in ITEMS:
        raw,code=run_code(guide,item['dialogue']); exact=matches_gold(item,code)
        st,why=stance_for(item,code); ans=answer_from_stance(st); good=(st==item['stance'] and ans==item['answer'])
        if good: ok+=1
        rows.append({'id':item['id'],'exact_code':exact,'stance':st,'answer':ans,'expected_stance':item['stance'],'expected_answer':item['answer'],'correct':good,'reason':why})
    return ok,rows
def retraction_checks(guide):
    cases=[]
    # cats: remove fact cat(milo) => query no longer entailed
    item=next(i for i in ITEMS if i['id']=='cats_entail'); raw,code=run_code(guide,item['dialogue'])
    st_before,_=stance_for(item,code)
    c2=dict(code); c2['facts']=[f for f in code['facts'] if f!='cat(milo)']
    st_after,_=stance_for(item,c2)
    cases.append({'case':'cats_remove_fact_cat_milo','before':st_before,'after':st_after,'effect':st_before=='entailed' and st_after=='not_entailed'})
    # ancestor: remove recursive rule => ancestor(a,c) no longer entailed
    item=next(i for i in ITEMS if i['id']=='ancestor_closure'); raw,code=run_code(guide,item['dialogue'])
    st_before,_=stance_for(item,code)
    c2=dict(code); c2['rules']=[r for r in code['rules'] if '&' not in r]
    st_after,_=stance_for(item,c2)
    cases.append({'case':'ancestor_remove_recursive_rule','before':st_before,'after':st_after,'effect':st_before=='entailed' and st_after=='not_entailed'})
    return sum(1 for c in cases if c['effect']),cases
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='symbolicization_ablation_round']; summary=[r for r in rows if r.get('kind')=='symbolicization_ablation_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=123)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0858']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    by={r['label']:r for r in turns}
    checks['records_present']=all(k in by for k in ['nl_only_base','symbolic_base','symbolic_transfer_before','symbolic_retraction','kernel_base','kernel_transfer_after','kernel_retraction','kernel_unsupported_abstain'])
    nl=by.get('nl_only_base',{}).get('metrics',{}).get('base_answer_correct',0)
    sym=by.get('symbolic_base',{}).get('metrics',{}).get('base_answer_correct',0)
    checks['symbolic_base_6']=(sym==6)
    checks['symbolic_gt_nl_only']=(sym>nl)
    checks['transfer_before_abstain_3']=by.get('symbolic_transfer_before',{}).get('metrics',{}).get('resolved',0)==0 and by.get('symbolic_transfer_before',{}).get('metrics',{}).get('abstained',0)==3
    checks['transfer_after_resolved_3']=by.get('kernel_transfer_after',{}).get('metrics',{}).get('resolved',0)==3
    checks['retraction_both_2']=(by.get('symbolic_retraction',{}).get('metrics',{}).get('effects',0)==2 and by.get('kernel_retraction',{}).get('metrics',{}).get('effects',0)==2)
    checks['unsupported_abstain']=by.get('kernel_unsupported_abstain',{}).get('metrics',{}).get('abstain',False)
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'symbolicization_ablation_0859_report.txt'
    lines=['SYMBOLICIZATION ABLATION (v0.0859; DLM-only, no S1/model) — NL-only vs NL->symbolic vs symbolic+kernel/self-expansion feedback','']
    for k in ['nl_only_base','symbolic_base','symbolic_transfer_before','symbolic_retraction','kernel_base','kernel_transfer_after','kernel_retraction','kernel_unsupported_abstain']:
        if k in by:
            lines.append(k+': '+json.dumps(by[k]['metrics'],ensure_ascii=False))
    if summary:
        lines.append('summary: '+json.dumps(summary[-1]['metrics'],ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'symbolicization_ablation_0859.json'
    js.write_text(json.dumps({'version':'dlm_v0.0859','gate':'G-DLM-SYMBOLIC-ABLATION-0859','gpu_used':False,'s1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),'turns':[t['metrics'] for t in turns],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM(); history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
        def add(label,metrics):
            rec={'kind':'symbolicization_ablation_round','label':label,'version':'dlm_v0.0859','timestamp':now(),'metrics':metrics,'s1_used':False,'model_loaded':False}
            ledger_append(rec); print('APPEND',label,json.dumps(metrics,ensure_ascii=False)[:400]); return rec
        # 1) NL-only event QA baseline
        guide.cmd(':greset'); nl_rows=[]; nl_ok=0
        for item in ITEMS:
            guide.cmd(':greset')
            for p in item['premises']:
                guide.cmd(':gremember '+p)
            q=guide.cmd(':gquery '+item['question'])
            # extract answer= field
            ans=''
            if 'answer=' in q:
                seg=q.split('answer=',1)[1]; ans=seg.split('|',1)[0]
            good=(ans==item['answer'])
            if good: nl_ok+=1
            nl_rows.append({'id':item['id'],'query_response':q,'predicted':ans,'expected':item['answer'],'correct':good})
        add('nl_only_base',{'base_answer_correct':nl_ok,'base_answer_total':6,'rows':nl_rows})
        # 2) NL->symbolic verification
        guide.cmd(':screset')
        sym_ok,sym_rows=base_symbolic(guide)
        add('symbolic_base',{'base_answer_correct':sym_ok,'base_answer_total':6,'rows':sym_rows})
        # transfer before expansion
        before_rows=[]; resolved=0; abstained=0
        for u in UNSEEN:
            raw,code=run_code(guide,u['dialogue']); ex=matches_gold(u['gold'],code)
            st,why=stance_for(u['gold'],code)
            if code.get('abstain'): abstained+=1
            elif matches_gold(u['gold'],code): resolved+=1
            before_rows.append({'label':u['label'],'raw':raw,'abstain':code.get('abstain'),'exact':ex,'stance':st})
        add('symbolic_transfer_before',{'resolved':resolved,'abstained':abstained,'rows':before_rows})
        ret_ok,ret_cases=retraction_checks(guide)
        add('symbolic_retraction',{'effects':ret_ok,'cases':ret_cases})
        # 3) symbolic + kernel/self-expansion feedback
        guide.cmd(':screset'); guide.cmd(':scresetlog')
        kern_ok,kern_rows=base_symbolic(guide)
        add('kernel_base',{'base_answer_correct':kern_ok,'base_answer_total':6,'rows':kern_rows})
        # feed unseen+unsupported into abstain log
        for u in UNSEEN+[UNSUPPORTED]:
            raw,code=run_code(guide,u['dialogue'])
        pr=base.strip_tag(guide.cmd(':scpropose')); R('DLM-propose',pr)
        prop_payload=pr.split(' ',1)[1] if pr.startswith('scpropose ') else pr
        proposals=[] if prop_payload=='none' else [x for x in prop_payload.split('|') if x]
        # apply/verify/accept expansions
        accepted=[]; targets={u['candidate']:u for u in UNSEEN}
        for cand in proposals:
            ap_resp=base.strip_tag(guide.cmd(':scapply '+cand))
            u=targets.get(cand)
            if u is None: continue
            raw,code=run_code(guide,u['dialogue']); target_exact=matches_gold(u['gold'],code)
            # base regression
            b6,brows=base_symbolic(guide)
            prev_ok=all(matches_gold(x['gold'],run_code(guide,x['dialogue'])[1]) for x in UNSEEN if x['candidate'] in accepted)
            if ap_resp.startswith('applied|') and target_exact and b6==6 and prev_ok:
                guide.cmd(':scaccept '+cand); accepted.append(cand)
            else:
                guide.cmd(':screset')
                for a in accepted: guide.cmd(':scapply '+a)
        # re-run transfer after expansion
        after_rows=[]; resolved2=0; abstained2=0
        for u in UNSEEN+[UNSUPPORTED]:
            raw,code=run_code(guide,u['dialogue'])
            ex=(matches_gold(u['gold'],code) if 'gold' in u else False)
            if code.get('abstain'): abstained2+=1
            elif ex: resolved2+=1
            after_rows.append({'label':u['label'],'raw':raw,'abstain':code.get('abstain'),'exact':ex})
        add('kernel_transfer_after',{'resolved':resolved2,'abstained':abstained2,'proposals':proposals,'accepted_expansions':accepted,'rows':after_rows})
        ret2_ok,ret2_cases=retraction_checks(guide)
        add('kernel_retraction',{'effects':ret2_ok,'cases':ret2_cases})
        raw_u,code_u=run_code(guide,UNSUPPORTED['dialogue'])
        add('kernel_unsupported_abstain',{'abstain':code_u.get('abstain'),'reason':code_u.get('reason'),'raw':raw_u})
        lg=base.strip_tag(guide.cmd(':sclog')); R('DLM-log',lg)
        guide.close()
        (OUT/'symbolicization_ablation_0859_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        ledger_append({'kind':'symbolicization_ablation_summary','label':'summary','version':'dlm_v0.0859','timestamp':now(),
            'metrics':{'nl_only_accuracy':f'{nl_ok}/6','symbolic_base_accuracy':f'{sym_ok}/6','kernel_base_accuracy':f'{kern_ok}/6',
                       'symbolic_transfer_before':f'{resolved}/3 resolved, {abstained} abstain','kernel_transfer_after':f'{resolved2}/3 resolved, {abstained2} abstain',
                       'symbolic_retraction_effects':f'{ret_ok}/2','kernel_retraction_effects':f'{ret2_ok}/2',
                       'expansions_accepted':len(accepted),'unsupported_abstain':code_u.get('abstain'),'s1_used':False,'model_loaded':False}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0859','gate':'G-DLM-SYMBOLIC-ABLATION-0859','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_symbolicization_ablation_0859.py'),'symbolic_code_sha256':sha(ROOT/'src/dlm/symbolic_code.l'),'guide_list_sha256':sha(ROOT/'channel_guide.lst'),'dialogue_sha256':sha(OUT/'symbolicization_ablation_0859_dialogue.txt') if (OUT/'symbolicization_ablation_0859_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'symbolicization_ablation_0859_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_symbolicization_ablation_0859.py'),manifest['symbolic_code_sha256']==sha(ROOT/'src/dlm/symbolic_code.l'),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0859','gate':'G-DLM-SYMBOLIC-ABLATION-0859','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},'manifest':manifest,'pass':ok}
    (OUT/'symbolicization_ablation_0859_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('ABLA checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('ABLA manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-SYMBOLIC-ABLATION-0859','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
