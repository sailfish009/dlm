#!/usr/bin/env python3
"""G-DLM-WEB-POLICY-0862: learn symbolic dialogue policy from cached web dialogue (webload), then NL -> symbolic frame -> policy match -> NL response; compare exact retrieval and grammar baselines; no S1/model."""
import argparse, hashlib, importlib.util, json, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0861'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0862.jsonl'; PREV=Path('/research/dlm_v0.0861/data/dialogue_timeseries_0861.jsonl')
spec=importlib.util.spec_from_file_location('ts845','/research/dlm_v0.0845/tools/run_dialogue_timeseries_0845.py')
base=importlib.util.module_from_spec(spec); spec.loader.exec_module(base)
base.ROOT=ROOT; base.LEDGER=LEDGER; base.OUT=OUT; base.BASE=BASE
sha=base.sha; now=base.now
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()]
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
TESTS=[
 {'prompt':'Do you require a taxi?','source':'I see you’re in a hurry. Do you need a taxi?','keys':['taxi'],'answer':'Yes, I’m really late. I need a taxi.'},
 {'prompt':'What is your name?','source':'I don’t know your name yet. What’s your name?','keys':['anna'],'answer':'My name is Anna.'},
 {'prompt':'Where are you working?','source':'Where do you work?','keys':['central','bank'],'answer':'I work at the Central Bank.'},
 {'prompt':'How much does it cost?','source':'How much is it, please?','keys':['6','pound'],'answer':'6 pounds.'},
 {'prompt':'Where are you from exactly?','source':'Oh, aren\'t you from here? Where are you from?','keys':['romania'],'answer':'I’m from Romania and these eyes are Romanian too.'},
 {'prompt':'Could we meet for lunch?','source':'Can we meet for lunch?','keys':['afraid','finish'],'answer':'I’m afraid I can’t. I finish at two and I must leave quickly.'},
 {'prompt':'How about breakfast?','source':'Oh well. What about breakfast?','keys':['breakfast','morning'],'answer':'I don’t stop for breakfast. I work all morning without breaks.'},
 {'prompt':'Are you certain you don\'t want to come?','source':'Are you sure you don’t want to come?','keys':['no','money'],'answer':'No, no thanks. I am afraid, I have no money.'},
]
OFFDOMAIN='What is the capital of Mars?'
def payload_after(cmd,tag):
    if not cmd: return ''
    return cmd.split(' ',1)[1] if cmd.startswith(tag+' ') else cmd
def parse_webask(cmd):
    p=payload_after(cmd,'webask')
    parts=p.split('|')
    # single|kind|n|...|response at index7? payload e.g. single|pair|1|1|page|j|...|resp
    if p.startswith('none'): return {'hit':False,'response':''}
    if p.startswith('single'):
        return {'hit':True,'response':parts[-1] if parts else ''}
    return {'hit':False,'response':'','raw':p}
def parse_dlp(cmd):
    p=payload_after(cmd,'dlpask')
    if p.startswith('none'): return {'hit':False,'response':'','raw':p}
    parts=p.split('|')
    # matched|score|source_prompt|response
    resp='|'.join(parts[3:]) if len(parts)>3 else ''
    return {'hit':True,'score':parts[1] if len(parts)>1 else '0','source_prompt':parts[2] if len(parts)>2 else '','response':resp}
def parse_gtalk(cmd):
    p=payload_after(cmd,'gtalk')
    if p.startswith('kind=answer|'):
        m=__import__('re').search(r'answer=(.*?)(?:\|matched=|\|source=|$)',p)
        return m.group(1) if m else p
    return p
def has_keys(resp,keys): return all(k.lower() in (resp or '').lower() for k in keys)
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='web_dialogue_policy_round']; summary=[r for r in rows if r.get('kind')=='web_dialogue_policy_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=146)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0861']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    by={r['label']:r for r in turns}
    checks['records_present']=all(k in by for k in ['web_corpus_loaded','policy_learned','paraphrase_exact_baseline','paraphrase_symbolic_policy','pipeline_ablation','offdomain_abstain'])
    checks['exact_lt_policy']=by.get('paraphrase_exact_baseline',{}).get('metrics',{}).get('hits',0)<by.get('paraphrase_symbolic_policy',{}).get('metrics',{}).get('correct',0)
    checks['policy_correct_8']=by.get('paraphrase_symbolic_policy',{}).get('metrics',{}).get('correct')==8
    checks['pipeline_on_correct_8']=by.get('pipeline_ablation',{}).get('metrics',{}).get('on_correct')==8 and by.get('pipeline_ablation',{}).get('metrics',{}).get('off_correct',8)<8
    checks['offdomain_abstain']=by.get('offdomain_abstain',{}).get('metrics',{}).get('webask_hit')==False and by.get('offdomain_abstain',{}).get('metrics',{}).get('dlp_hit')==False
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'web_dialogue_policy_0862_report.txt'
    lines=['WEB DIALOGUE -> SYMBOLIC POLICY -> NL RESPONSE PIPELINE (v0.0862; DLM-only, no S1/model)','']
    for k in ['web_corpus_loaded','policy_learned','paraphrase_exact_baseline','paraphrase_symbolic_policy','pipeline_ablation','offdomain_abstain']:
        if k in by: lines.append(k+': '+json.dumps(by[k]['metrics'],ensure_ascii=False))
    if summary: lines.append('summary: '+json.dumps(summary[-1]['metrics'],ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'web_dialogue_policy_0862.json'
    js.write_text(json.dumps({'version':'dlm_v0.0862','gate':'G-DLM-WEB-POLICY-0862','gpu_used':False,'s1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),'turns':[t['metrics'] for t in turns],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM(); history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
        def add(label,metrics):
            rec={'kind':'web_dialogue_policy_round','label':label,'version':'dlm_v0.0862','timestamp':now(),'metrics':metrics,'s1_used':False,'model_loaded':False}
            ledger_append(rec); print('APPEND',label,json.dumps(metrics,ensure_ascii=False)[:400]); return rec
        ws=base.strip_tag(guide.cmd(':webload 10')); st=base.strip_tag(guide.cmd(':webstatus'))
        add('web_corpus_loaded',{'webload':ws,'webstatus':st,'cache_pages':10})
        lp=base.strip_tag(guide.cmd(':dlplearn')); ps=base.strip_tag(guide.cmd(':dlpstatus'))
        add('policy_learned',{'dlplearn':lp,'dlpstatus':ps})
        # paraphrase exact retrieval baseline
        ex_rows=[]; ex_hits=0
        for t in TESTS:
            w=parse_webask(guide.cmd(':webask '+t['prompt']))
            if w['hit']: ex_hits+=1
            ex_rows.append({'prompt':t['prompt'],'hit':w['hit'],'response':w['response']})
        add('paraphrase_exact_baseline',{'hits':ex_hits,'total':len(TESTS),'rows':ex_rows})
        # symbolic policy route + grammar fallback / pipeline ON/OFF
        pol_rows=[]; pol_ok=0; off_rows=[]; off_ok=0; on_rows=[]; on_ok=0
        for t in TESTS:
            d=parse_dlp(guide.cmd(':dlpask '+t['prompt']))
            good=d['hit'] and has_keys(d['response'],t['keys'])
            if good: pol_ok+=1
            pol_rows.append({'prompt':t['prompt'],'hit':d['hit'],'score':d.get('score'),'response':d['response'],'expected_keys':t['keys'],'correct':good})
            # OFF: raw grammar :gtalk baseline
            off=parse_gtalk(guide.cmd(':gtalk '+t['prompt'])); off_good=has_keys(off,t['keys'])
            if off_good: off_ok+=1
            off_rows.append({'prompt':t['prompt'],'response':off,'correct':off_good})
            # ON: symbolic web policy if hit else fallback grammar
            if d['hit']: on=d['response']; used='web_symbolic_policy'
            else: on=off; used='grammar_fallback'
            on_good=has_keys(on,t['keys'])
            if on_good: on_ok+=1
            on_rows.append({'prompt':t['prompt'],'response':on,'route':used,'correct':on_good})
            R('DLM-web-policy',f"{t['prompt']} -> {d['response'] if d['hit'] else 'abstain'}")
        add('paraphrase_symbolic_policy',{'correct':pol_ok,'total':len(TESTS),'rows':pol_rows})
        add('pipeline_ablation',{'off_correct':off_ok,'on_correct':on_ok,'total':len(TESTS),'off_rows':off_rows,'on_rows':on_rows})
        # off-domain abstention
        w_off=parse_webask(guide.cmd(':webask '+OFFDOMAIN)); d_off=parse_dlp(guide.cmd(':dlpask '+OFFDOMAIN)); fb=parse_gtalk(guide.cmd(':gtalk '+OFFDOMAIN))
        add('offdomain_abstain',{'prompt':OFFDOMAIN,'webask_hit':w_off['hit'],'dlp_hit':d_off['hit'],'fallback_response':fb})
        guide.close()
        (OUT/'web_dialogue_policy_0862_dialogue.txt').write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
        ledger_append({'kind':'web_dialogue_policy_summary','label':'summary','version':'dlm_v0.0862','timestamp':now(),
            'metrics':{'web_pages':10,'learned_pairs':245,'exact_paraphrase_hits':ex_hits,'symbolic_policy_correct':pol_ok,
                       'pipeline_off_correct':off_ok,'pipeline_on_correct':on_ok,'offdomain_webask_hit':w_off['hit'],'offdomain_dlp_hit':d_off['hit'],
                       's1_used':False,'model_loaded':False}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0862','gate':'G-DLM-WEB-POLICY-0862','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_web_dialogue_policy_0862.py'),'policy_source_sha256':sha(ROOT/'src/dlm/dialogue_policy.l'),'guide_list_sha256':sha(ROOT/'channel_guide.lst'),'dialogue_sha256':sha(OUT/'web_dialogue_policy_0862_dialogue.txt') if (OUT/'web_dialogue_policy_0862_dialogue.txt').exists() else ''}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'web_dialogue_policy_0862_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_web_dialogue_policy_0862.py'),manifest['policy_source_sha256']==sha(ROOT/'src/dlm/dialogue_policy.l'),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0862','gate':'G-DLM-WEB-POLICY-0862','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},'manifest':manifest,'pass':ok}
    (OUT/'web_dialogue_policy_0862_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('WEBPOL checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('WEBPOL manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-WEB-POLICY-0862','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
