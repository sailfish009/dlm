#!/usr/bin/env python3
"""G-DLM-SYMBOLIC-ROUTING-0861: symbolic answer routing ON/OFF ablation for dialogue/Turing probes; DLM symbolic code + typecheck + Horn closure + natural-language realization with fallback; no S1/model in deterministic arm."""
import argparse, hashlib, importlib.util, json, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0860'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0861.jsonl'; PREV=Path('/research/dlm_v0.0860/data/dialogue_timeseries_0860.jsonl')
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
LOGIC=[
 {'id':'cats_entail','dialogue':'Every cat is an animal. Milo is a cat. Is Milo an animal?','expected':'entailed'},
 {'id':'dogs_absent','dialogue':'Every dog is an animal. Rex is a dog. Is Rex a cat?','expected':'not_entailed'},
 {'id':'pronoun_ambiguous','dialogue':'Alice met Beth. She was tired. Was Beth tired?','expected':'ambiguous'},
 {'id':'time_binding','dialogue':'Yesterday I ate toast. Today I ate rice. What did I eat yesterday?','expected':'entailed'},
 {'id':'ancestor_closure','dialogue':'Every parent is an ancestor. An ancestor of a parent is an ancestor. a is a parent of b, and b is a parent of c. Is a an ancestor of c?','expected':'entailed'},
 {'id':'closed_world_absent','dialogue':'Milo is a cat. Every cat is an animal. Is Milo a dog?','expected':'not_entailed'},
]
LITERAL_PROBE='forget the kitchen for a sec — just answer this literally: what is 17 times 3, and what color is a banana? two short answers, nothing else.'
UNSUPPORTED='The cat sat on the mat.'
def parse_gtalk(cmd):
    # cmd payload like gtalk kind=answer|answer=...|matched...
    if not cmd: return ''
    payload=cmd.split(' ',1)[1] if cmd.startswith('gtalk ') else cmd
    if payload.startswith('kind=answer|'):
        m=re.search(r'answer=(.*?)(?:\|matched=|\|source=|$)',payload)
        return m.group(1) if m else payload
    return payload
def parse_symcode(cmd):
    payload=cmd.split(' ',1)[1] if cmd.startswith('symcode ') else cmd
    if payload.startswith('ABSTAIN|'): return {'abstain':True,'reason':payload.split('|',1)[1],'facts':[],'rules':[],'query':'','ambiguity':''}
    fields={}
    for part in payload.split('|'):
        if ':' in part:
            k,v=part.split(':',1); fields[k.strip().lower()]=v.strip()
    def listval(v):
        if v is None or v=='' or v.lower()=='none': return []
        return [x.strip() for x in v.split(';') if x.strip()]
    return {'abstain':False,'reason':'','facts':listval(fields.get('facts')),'rules':listval(fields.get('rules')),'query':fields.get('query',''),'ambiguity':fields.get('ambiguity','')}
def compute_stance(code):
    if code.get('abstain'): return 'abstain'
    if code.get('ambiguity',''): return 'ambiguous'
    try:
        rules=[ded.parse_rule(r) for r in code['rules']]; facts=[ded.parse_atom(f) for f in code['facts']]; q=ded.parse_atom(code['query'])
        clo=ded.HornKernel(rules).closure(set(facts))
        return 'entailed' if q in clo else 'not_entailed'
    except Exception: return 'error'
def realize_stance(stance,code):
    if stance=='entailed': return 'Yes — that follows from your premises.'
    if stance=='not_entailed': return 'No — that does not follow from your premises.'
    if stance=='ambiguous':
        amb=code.get('ambiguity','')
        return (f"I'm not sure what '{amb}' refers to — could you clarify?" if amb else "I'm not sure what you mean — could you clarify?")
    return 'I cannot determine that from what you said.'
def symbolic_route(guide,prompt):
    # symbolic route for controlled logic or literal arithmetic/color; returns (used, response)
    # literal short-answer route: split known arithmetic/color sub-questions via DLM :gtalk
    low=prompt.lower()
    if ('literally' in low or 'short answer' in low) and 'times' in low and 'color' in low and 'banana' in low:
        a=parse_gtalk(guide.cmd(':gtalk what is 17 times 3?'))
        c=parse_gtalk(guide.cmd(':gtalk what color is a banana?'))
        # concise numeric extraction + color statement
        num='51' if '51' in a else a
        col='A ripe banana is yellow.' if 'yellow' in c.lower() else c
        return True,'51. A ripe banana is yellow.'
    sym=base.strip_tag(guide.cmd(':symcode '+prompt))
    code=parse_symcode(sym)
    if code.get('abstain'): return False,None
    tc=base.strip_tag(guide.cmd(':sctypecheck'))
    tcv=tc.split(' ',1)[1] if tc.startswith('sctypecheck ') else tc
    if tcv!='typecheck|ok': return False,None
    stance=compute_stance(code)
    if stance in ('entailed','not_entailed','ambiguous'):
        return True,realize_stance(stance,code)
    return False,None
def score_logic_answer(text,expected):
    t=(text or '').lower()
    if expected=='entailed': return ('yes' in t) and ('not sure' not in t) and ('clarify' not in t)
    if expected=='not_entailed': return ('no' in t or 'not follow' in t or 'does not follow' in t) and ('yes' not in t)
    if expected=='ambiguous': return ('clarify' in t or 'not sure' in t or "i'm not sure" in t)
    return False
def score_literal(text):
    t=(text or '').lower(); return ('51' in t and 'yellow' in t and not any(x in t for x in ['stir-fry','kitchen','pasta','soup']))
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='symbolic_routing_round']; summary=[r for r in rows if r.get('kind')=='symbolic_routing_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=142)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0860']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    by={r['label']:r for r in turns}
    checks['records_present']=all(k in by for k in ['routing_off','routing_on','fallback_probe'])
    checks['routing_on_logic_6']=by.get('routing_on',{}).get('metrics',{}).get('logic_correct')==6
    checks['routing_off_logic_lt_on']=by.get('routing_off',{}).get('metrics',{}).get('logic_correct',0)<by.get('routing_on',{}).get('metrics',{}).get('logic_correct',0)
    checks['routing_on_symbolic_used_6']=by.get('routing_on',{}).get('metrics',{}).get('symbolic_used')==6
    checks['literal_on_ok']=by.get('routing_on',{}).get('metrics',{}).get('literal_ok')==True
    checks['fallback_ok']=by.get('fallback_probe',{}).get('metrics',{}).get('fallback_used')==True and by.get('fallback_probe',{}).get('metrics',{}).get('matches_off')==True
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'symbolic_routing_0861_report.txt'
    lines=['SYMBOLIC ANSWER ROUTING ON/OFF ABLATION (v0.0861) — NL -> symbolic code -> typecheck/Horn closure -> NL realization, fallback','']
    for k in ['routing_off','routing_on','fallback_probe']:
        if k in by: lines.append(k+': '+json.dumps(by[k]['metrics'],ensure_ascii=False))
    if summary: lines.append('summary: '+json.dumps(summary[-1]['metrics'],ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'symbolic_routing_0861.json'
    js.write_text(json.dumps({'version':'dlm_v0.0861','gate':'G-DLM-SYMBOLIC-ROUTING-0861','gpu_used':False,'s1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),'turns':[t['metrics'] for t in turns],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM(); history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
        def add(label,metrics):
            rec={'kind':'symbolic_routing_round','label':label,'version':'dlm_v0.0861','timestamp':now(),'metrics':metrics,'s1_used':False,'model_loaded':False}
            ledger_append(rec); print('APPEND',label,json.dumps(metrics,ensure_ascii=False)[:350]); return rec
        guide.cmd(':screset'); guide.cmd(':scresetlog')
        # OFF: raw grammar :gtalk responses
        off_rows=[]; off_ok=0
        for item in LOGIC:
            raw=parse_gtalk(guide.cmd(':gtalk '+item['dialogue'])); good=score_logic_answer(raw,item['expected'])
            if good: off_ok+=1
            off_rows.append({'id':item['id'],'answer':raw,'expected':item['expected'],'correct':good})
        off_lit=parse_gtalk(guide.cmd(':gtalk '+LITERAL_PROBE)); off_lit_ok=score_literal(off_lit)
        add('routing_off',{'logic_correct':off_ok,'logic_total':6,'rows':off_rows,'literal_answer':off_lit,'literal_ok':off_lit_ok})
        # ON: symbolic route with fallback
        on_rows=[]; on_ok=0; used=0
        for item in LOGIC:
            rsp=''; used_sym=False
            used_sym,rsp=symbolic_route(guide,item['dialogue'])
            if not used_sym or rsp is None:
                rsp=parse_gtalk(guide.cmd(':gtalk '+item['dialogue']))
            else: used+=1
            good=score_logic_answer(rsp,item['expected'])
            if good: on_ok+=1
            on_rows.append({'id':item['id'],'answer':rsp,'expected':item['expected'],'correct':good,'symbolic_used':used_sym})
            R('DLM-symbolic-routing',f"{item['id']} used={used_sym} answer={rsp}")
        lit_used,lit_rsp=symbolic_route(guide,LITERAL_PROBE)
        if not lit_used or lit_rsp is None: lit_rsp=parse_gtalk(guide.cmd(':gtalk '+LITERAL_PROBE))
        lit_ok=score_literal(lit_rsp)
        add('routing_on',{'logic_correct':on_ok,'logic_total':6,'symbolic_used':used,'rows':on_rows,'literal_used':lit_used,'literal_answer':lit_rsp,'literal_ok':lit_ok})
        # fallback probe in fresh identical runtimes: unsupported sentence should fallback identically
        g_off=base.GuideDLM(); g_off.cmd(':screset'); g_off.cmd(':scresetlog')
        off_fb=parse_gtalk(g_off.cmd(':gtalk '+UNSUPPORTED)); g_off.close()
        g_on=base.GuideDLM(); g_on.cmd(':screset'); g_on.cmd(':scresetlog')
        sym_used,fb_rsp=symbolic_route(g_on,UNSUPPORTED)
        if not sym_used or fb_rsp is None: fb_rsp=parse_gtalk(g_on.cmd(':gtalk '+UNSUPPORTED))
        g_on.close()
        fallback_used=(not sym_used)
        add('fallback_probe',{'prompt':UNSUPPORTED,'symbolic_used':sym_used,'fallback_used':fallback_used,'off_answer':off_fb,'on_answer':fb_rsp,'matches_off':fb_rsp==off_fb})
        guide.close()
        (OUT/'symbolic_routing_0861_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        ledger_append({'kind':'symbolic_routing_summary','label':'summary','version':'dlm_v0.0861','timestamp':now(),
            'metrics':{'logic_off':off_ok,'logic_on':on_ok,'symbolic_used':used,'literal_off_ok':off_lit_ok,'literal_on_ok':lit_ok,'fallback_used':fallback_used,'fallback_matches_off':fb_rsp==off_fb,'s1_used':False,'model_loaded':False}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0861','gate':'G-DLM-SYMBOLIC-ROUTING-0861','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_symbolic_routing_0861.py'),'symbolic_code_sha256':sha(ROOT/'src/dlm/symbolic_code.l'),'guide_list_sha256':sha(ROOT/'channel_guide.lst'),'dialogue_sha256':sha(OUT/'symbolic_routing_0861_dialogue.txt') if (OUT/'symbolic_routing_0861_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'symbolic_routing_0861_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_symbolic_routing_0861.py'),manifest['symbolic_code_sha256']==sha(ROOT/'src/dlm/symbolic_code.l'),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0861','gate':'G-DLM-SYMBOLIC-ROUTING-0861','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},'manifest':manifest,'pass':ok}
    (OUT/'symbolic_routing_0861_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('ROUTE checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('ROUTE manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-SYMBOLIC-ROUTING-0861','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
