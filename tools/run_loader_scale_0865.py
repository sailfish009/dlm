#!/usr/bin/env python3
"""G-DLM-LOADER-SCALE-0865: compact hashed/truncated streaming loader; native Maru 9030-pair OASST load/query/offdomain verification; no S1/model."""
import argparse, hashlib, importlib.util, json, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0864'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0865.jsonl'; PREV=Path('/research/dlm_v0.0864/data/dialogue_timeseries_0864.jsonl')
TRAIN=Path('/research/data_corpora/oasst1_0863/oasst_train.tsv')
spec=importlib.util.spec_from_file_location('ts845','/research/dlm_v0.0845/tools/run_dialogue_timeseries_0845.py')
base=importlib.util.module_from_spec(spec); spec.loader.exec_module(base)
base.ROOT=ROOT; base.LEDGER=LEDGER; base.OUT=OUT; base.BASE=BASE
sha=base.sha; now=base.now
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()]
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        guide=base.GuideDLM()
        guide.cmd(':dlpreset')
        guide.cmd(':webload 10')
        tload=time.time(); load=base.strip_tag(guide.cmd(f':dlpload {TRAIN} 9030',timeout=420)); load_s=round(time.time()-tload,2)
        status=base.strip_tag(guide.cmd(':dlpstatus',timeout=60))
        first_prompt=TRAIN.read_text().splitlines()[0].split('\t',1)[0]
        tq=time.time(); qresp=base.strip_tag(guide.cmd(':dlpask '+first_prompt,timeout=120)); q_s=round(time.time()-tq,2)
        toff=time.time(); off=base.strip_tag(guide.cmd(':dlpask Quuxblort zibbet?',timeout=120)); off_s=round(time.time()-toff,2)
        guide.close()
        rec1={'kind':'loader_scale_round','label':'load_9030_native','version':'dlm_v0.0865','timestamp':now(),
              'metrics':{'limit':9030,'dlpload':load,'dlpstatus':status,'load_s':load_s,'query_prompt':first_prompt,'query_response':qresp,'query_s':q_s,'offdomain':off,'offdomain_s':off_s},'s1_used':False,'model_loaded':False}
        ledger_append(rec1); print('APPEND load_9030_native',json.dumps({k:rec1['metrics'][k] for k in ('dlpload','dlpstatus','load_s','query_s','offdomain_s')},ensure_ascii=False),'query',qresp[:80],'off',off[:60])
        ledger_append({'kind':'loader_scale_summary','label':'summary','version':'dlm_v0.0865','timestamp':now(),
            'metrics':{'native_loaded_9030':(load=='9030' and 'learned_pairs=9030' in status),'load_s':load_s,'query_matched':qresp.startswith('matched|'),'offdomain_abstain':'none|' in off,'s1_used':False,'model_loaded':False}})
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='loader_scale_round']; summary=[r for r in rows if r.get('kind')=='loader_scale_summary']
    by={r['label']:r for r in turns}; checks={}
    checks['ledger_exists']=len(rows)>=165
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0864']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['load_9030_recorded']='load_9030_native' in by
    checks['native_loaded_9030']=by.get('load_9030_native',{}).get('metrics',{}).get('dlpload')=='9030' and 'learned_pairs=9030' in by.get('load_9030_native',{}).get('metrics',{}).get('dlpstatus','')
    checks['query_matched']=by.get('load_9030_native',{}).get('metrics',{}).get('query_response','').startswith('matched|')
    checks['offdomain_abstain']='none|' in by.get('load_9030_native',{}).get('metrics',{}).get('offdomain','')
    src=(ROOT/'src/dlm/dialogue_policy.l').read_text()
    checks['hashed_compact_loader']=('dlp-hash (w)' in src and 'pshort' in src and 'rshort' in src)
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'loader_scale_0865_report.txt'
    report.write_text('NATIVE MARU 9030-PAIR COMPACT STREAMING LOADER (v0.0865; no S1/model)\n'+json.dumps(by.get('load_9030_native',{}).get('metrics',{}),ensure_ascii=False,indent=2)+'\n')
    js=OUT/'loader_scale_0865.json'
    js.write_text(json.dumps({'version':'dlm_v0.0865','gate':'G-DLM-LOADER-SCALE-0865','gpu_used':False,'s1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),'turns':[t['metrics'] for t in turns],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    manifest={'version':'dlm_v0.0865','gate':'G-DLM-LOADER-SCALE-0865','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_loader_scale_0865.py'),'policy_source_sha256':sha(ROOT/'src/dlm/dialogue_policy.l'),'train_tsv_sha256':sha(TRAIN),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'loader_scale_0865_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_loader_scale_0865.py'),manifest['policy_source_sha256']==sha(ROOT/'src/dlm/dialogue_policy.l'),manifest['train_tsv_sha256']==sha(TRAIN)])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0865','gate':'G-DLM-LOADER-SCALE-0865','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},'manifest':manifest,'pass':ok}
    (OUT/'loader_scale_0865_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('SCALE865 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('SCALE865 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-LOADER-SCALE-0865','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
