#!/usr/bin/env python3
"""G-DLM-TYPED-AUDIT-0860: Vastitas-inspired typed predicate/arity gate + proof-status audit lane for DLM symbolic code and self-expanded axioms; no S1/model."""
import argparse, hashlib, importlib.util, json, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0859'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0860.jsonl'; PREV=Path('/research/dlm_v0.0859/data/dialogue_timeseries_0859.jsonl')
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
ZORB={'label':'typed_unknown','dialogue':'Every zorblax is a widget. Zim is a zorblax. Is Zim a widget?','facts':['zorblax(zim)'],'rules':['widget(?x) :- zorblax(?x)'],'query':'widget(zim)'}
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
def parse_payload(payload):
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
    code=parse_payload(payload)
    tc=base.strip_tag(guide.cmd(':sctypecheck'))
    tc_val=tc.split(' ',1)[1] if tc.startswith('sctypecheck ') else tc
    return payload,code,tc_val
def base_check(guide):
    ok=0; typ=0; rows=[]
    for item in ITEMS:
        raw,code,tc=run_code(guide,item['dialogue']); ex=matches_gold(item,code); tok=(tc=='typecheck|ok')
        if ex: ok+=1
        if tok: typ+=1
        rows.append({'id':item['id'],'exact':ex,'typecheck':tc})
    return ok,typ,rows
def retraction_effect(guide,u):
    raw,code,tc=run_code(guide,u['dialogue']); gold=u['gold']
    # remove first fact => query no longer entailed in target theory
    if code.get('abstain'): return False
    c2={k:list(v) if isinstance(v,list) else v for k,v in code.items()}
    c2['facts']=c2['facts'][1:] if len(c2['facts'])>0 else c2['facts']
    try:
        rules=[ded.parse_rule(r) for r in c2['rules']]; facts=[ded.parse_atom(f) for f in c2['facts']]; q=ded.parse_atom(c2['query'])
        clo=ded.HornKernel(rules).closure(set(facts))
        return q not in clo
    except Exception: return False
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='typed_audit_round']; summary=[r for r in rows if r.get('kind')=='typed_audit_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=132)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0859']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    by={r['label']:r for r in turns}
    checks['records_present']=all(k in by for k in ['base_typed6','type_reject_unknown','type_accept_after_add','pre_audit_promote_rejected','promoted_has_rule','promoted_lex_possesses','promoted_all_plural','typed_transfer_after'])
    checks['base6_exact_typecheck']=by.get('base_typed6',{}).get('metrics',{}).get('exact_count')==6 and by.get('base_typed6',{}).get('metrics',{}).get('typecheck_ok_count')==6
    checks['unknown_type_rejected']=by.get('type_reject_unknown',{}).get('metrics',{}).get('typecheck','').startswith('typecheck|error:unknown_predicate:')
    checks['type_accept_after_add']=by.get('type_accept_after_add',{}).get('metrics',{}).get('typecheck')=='typecheck|ok'
    checks['pre_audit_promotion_rejected']=by.get('pre_audit_promote_rejected',{}).get('metrics',{}).get('response','').startswith('rejected|missing_checks:')
    checks['three_promoted_verified']=all(by.get('promoted_'+u['candidate'],{}).get('metrics',{}).get('promoted') for u in UNSEEN)
    checks['three_all_audit_checks']=all(by.get('promoted_'+u['candidate'],{}).get('metrics',{}).get('audit_checks_ok') for u in UNSEEN)
    checks['transfer_after_typed_3']=by.get('typed_transfer_after',{}).get('metrics',{}).get('resolved_exact')==3 and by.get('typed_transfer_after',{}).get('metrics',{}).get('typecheck_ok')==3
    checks['unsupported_abstain']=by.get('typed_transfer_after',{}).get('metrics',{}).get('unsupported_abstain')==True
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'typed_audit_0860_report.txt'
    lines=['VASTITAS-INSPIRED TYPED SYMBOLIC CODE + PROOF-STATUS AUDIT LANE (v0.0860; DLM-only, no S1/model)','']
    for l in ['base_typed6','type_reject_unknown','type_accept_after_add','pre_audit_promote_rejected','promoted_has_rule','promoted_lex_possesses','promoted_all_plural','typed_transfer_after','final_report']:
        if l in by: lines.append(l+': '+json.dumps(by[l]['metrics'],ensure_ascii=False))
    if summary: lines.append('summary: '+json.dumps(summary[-1]['metrics'],ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'typed_audit_0860.json'
    js.write_text(json.dumps({'version':'dlm_v0.0860','gate':'G-DLM-TYPED-AUDIT-0860','gpu_used':False,'s1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),'turns':[t['metrics'] for t in turns],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM(); history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
        def add(label,metrics):
            rec={'kind':'typed_audit_round','label':label,'version':'dlm_v0.0860','timestamp':now(),'metrics':metrics,'s1_used':False,'model_loaded':False}
            ledger_append(rec); print('APPEND',label,json.dumps(metrics,ensure_ascii=False)[:400]); return rec
        guide.cmd(':screset'); guide.cmd(':scresetlog')
        # 1 base typed check
        ok,typ,brows=base_check(guide)
        add('base_typed6',{'exact_count':ok,'typecheck_ok_count':typ,'rows':brows})
        # 2 typed gate on unknown predicates
        raw,code,tc=run_code(guide,ZORB['dialogue'])
        add('type_reject_unknown',{'dialogue':ZORB['dialogue'],'code':code,'raw':raw,'typecheck':tc})
        guide.cmd(':sctypeadd zorblax 1 entity'); guide.cmd(':sctypeadd widget 1 entity')
        tc2=base.strip_tag(guide.cmd(':sctypecheck'))
        tc2v=tc2.split(' ',1)[1] if tc2.startswith('sctypecheck ') else tc2
        add('type_accept_after_add',{'typecheck':tc2v,'added_types':['zorblax/1/entity','widget/1/entity']})
        # 3 abstain log/unseen/proposals + pre-audit promotion rejection
        for u in UNSEEN+[UNSUPPORTED]: run_code(guide,u['dialogue'])
        pr=base.strip_tag(guide.cmd(':scpropose'))
        prop_payload=pr.split(' ',1)[1] if pr.startswith('scpropose ') else pr
        proposals=[] if prop_payload=='none' else [x for x in prop_payload.split('|') if x]
        pre=base.strip_tag(guide.cmd(':scpromote has_rule'))
        prev=pre.split(' ',1)[1] if pre.startswith('scpromote ') else pre
        add('pre_audit_promote_rejected',{'candidate':'has_rule','response':prev,'proposals':proposals})
        # 4 candidate promotion with all audit checks
        accepted=[]
        for u in UNSEEN:
            cand=u['candidate']
            if cand not in proposals:
                add('promoted_'+cand,{'candidate':cand,'promoted':False,'reason':'not_proposed'}); continue
            ap_resp=base.strip_tag(guide.cmd(':scapply '+cand))
            raw,code,tc=run_code(guide,u['dialogue'])
            target_exact=matches_gold(u['gold'],code); tc_ok=(tc=='typecheck|ok')
            b6,btyp,_=base_check(guide)
            ret_ok=retraction_effect(guide,u)
            rawu,codeu,tcu=run_code(guide,UNSUPPORTED['dialogue'])
            abst_ok=bool(codeu.get('abstain'))
            checks_ok=(ap_resp.startswith('applied|') and target_exact and tc_ok and b6==6 and btyp==6 and ret_ok and abst_ok)
            if checks_ok:
                for ch in ('base_regression','transfer','retraction','abstain_preserved'):
                    guide.cmd(':scaudit '+cand+' '+ch)
                prom=base.strip_tag(guide.cmd(':scpromote '+cand))
                promv=prom.split(' ',1)[1] if prom.startswith('scpromote ') else prom
                promoted=promv.startswith('verified|')
            else:
                promoted=False; promv='rejected|checks_failed'
            if promoted: accepted.append(cand)
            add('promoted_'+cand,{'candidate':cand,'promoted':promoted,'promote_response':promv,'target_exact':target_exact,'typecheck':tc,'base6_exact':b6,'base6_typecheck':btyp,'retraction_ok':ret_ok,'abstain_ok':abst_ok,'audit_checks_ok':checks_ok,'raw':raw})
        # 5 transfer after typed promotion
        rows=[]; res=0; tok=0
        for u in UNSEEN:
            raw,code,tc=run_code(guide,u['dialogue']); ex=matches_gold(u['gold'],code); ok=(tc=='typecheck|ok')
            if ex: res+=1
            if ok: tok+=1
            rows.append({'label':u['label'],'exact':ex,'typecheck':tc,'raw':raw})
        rawu,codeu,tcu=run_code(guide,UNSUPPORTED['dialogue'])
        add('typed_transfer_after',{'resolved_exact':res,'typecheck_ok':tok,'rows':rows,'unsupported_abstain':bool(codeu.get('abstain')),'unsupported_reason':codeu.get('reason')})
        rep=base.strip_tag(guide.cmd(':screport')); types=base.strip_tag(guide.cmd(':sctypes')); log=base.strip_tag(guide.cmd(':sclog'))
        add('final_report',{'report':rep,'types':types,'log':log,'accepted_candidates':accepted})
        guide.close()
        (OUT/'typed_audit_0860_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        ledger_append({'kind':'typed_audit_summary','label':'summary','version':'dlm_v0.0860','timestamp':now(),
            'metrics':{'base_exact':ok,'base_typecheck':typ,'typed_gate_rejected':tc.startswith('typecheck|error:unknown_predicate:'),'typed_gate_accepted_after_add':tc2v=='typecheck|ok',
                       'pre_audit_promotion_rejected':prev.startswith('rejected|missing_checks:'),'promoted_candidates':accepted,'promoted_count':len(accepted),
                       'transfer_after_exact':res,'transfer_after_typecheck':tok,'unsupported_abstain':bool(codeu.get('abstain')),
                       'final_report':rep,'types':types,'s1_used':False,'model_loaded':False}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0860','gate':'G-DLM-TYPED-AUDIT-0860','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_typed_audit_0860.py'),'symbolic_code_sha256':sha(ROOT/'src/dlm/symbolic_code.l'),'guide_list_sha256':sha(ROOT/'channel_guide.lst'),'dialogue_sha256':sha(OUT/'typed_audit_0860_dialogue.txt') if (OUT/'typed_audit_0860_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'typed_audit_0860_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_typed_audit_0860.py'),manifest['symbolic_code_sha256']==sha(ROOT/'src/dlm/symbolic_code.l'),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0860','gate':'G-DLM-TYPED-AUDIT-0860','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},'manifest':manifest,'pass':ok}
    (OUT/'typed_audit_0860_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('AUDIT checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('AUDIT manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-TYPED-AUDIT-0860','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
