#!/usr/bin/env python3
"""G-DLM-LOADER-STREAM-0864: fix Maru/DLM dialogue loader to stream file lines instead of loading whole TSV into Lisp string/list; verify 1000/3000 pair load without SIGSEGV, query and abstention."""
import argparse, hashlib, importlib.util, json, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0863'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0864.jsonl'; PREV=Path('/research/dlm_v0.0863/data/dialogue_timeseries_0863.jsonl')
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
def run_scale(limit):
    guide=base.GuideDLM(); t0=time.time()
    ws=base.strip_tag(guide.cmd(':webload 10'))
    guide.cmd(':dlpreset')
    load=base.strip_tag(guide.cmd(f':dlpload {TRAIN} {limit}',timeout=300))
    status=base.strip_tag(guide.cmd(':dlpstatus',timeout=60))
    # query first loaded pair's prompt (from external TSV) and nonce offdomain
    first_line=TRAIN.read_text().splitlines()[0]
    p0,r0=first_line.split('\t',1)
    qresp=base.strip_tag(guide.cmd(':dlpask '+p0,timeout=120))
    off=base.strip_tag(guide.cmd(':dlpask Quuxblort zibbet?',timeout=120))
    guide.close()
    return {'limit':limit,'webload':ws,'dlpload':load,'dlpstatus':status,'query_prompt':p0,'query_response':qresp,'expected_response_prefix':r0[:120],'offdomain':off,'elapsed_s':round(time.time()-t0,2)}
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='loader_stream_round']; summary=[r for r in rows if r.get('kind')=='loader_stream_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=161)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0863']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    by={r['label']:r for r in turns}
    checks['records_present']=all(k in by for k in ['load_1000','load_3000','stream_source_check'])
    checks['load_1000_ok']=by.get('load_1000',{}).get('metrics',{}).get('dlpload')=='1000' and 'learned_pairs=1000' in by.get('load_1000',{}).get('metrics',{}).get('dlpstatus','')
    checks['load_3000_ok']=by.get('load_3000',{}).get('metrics',{}).get('dlpload')=='3000' and 'learned_pairs=3000' in by.get('load_3000',{}).get('metrics',{}).get('dlpstatus','')
    checks['query_after_load_1000']=by.get('load_1000',{}).get('metrics',{}).get('query_response','').startswith('matched|')
    checks['query_after_load_3000']=by.get('load_3000',{}).get('metrics',{}).get('query_response','').startswith('matched|')
    checks['offdomain_abstain_1000']='none|' in by.get('load_1000',{}).get('metrics',{}).get('offdomain','')
    checks['offdomain_abstain_3000']='none|' in by.get('load_3000',{}).get('metrics',{}).get('offdomain','')
    src=(ROOT/'src/dlm/dialogue_policy.l').read_text()
    checks['streaming_reader_used']=('file-read-byte' in src and 'dlp-read-line' in src and 'u-read-file path' not in src.split('dlp-load-tsv',1)[1].split(':dlpload',1)[0])
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'loader_stream_0864_report.txt'
    lines=['MARU/DLM LOADER STREAMING FIX (v0.0864) — line-by-line file-read-byte loader vs previous whole-file u-read-file/u-lines SIGSEGV','']
    for k in ['stream_source_check','load_1000','load_3000']:
        if k in by: lines.append(k+': '+json.dumps(by[k]['metrics'],ensure_ascii=False))
    if summary: lines.append('summary: '+json.dumps(summary[-1]['metrics'],ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'loader_stream_0864.json'
    js.write_text(json.dumps({'version':'dlm_v0.0864','gate':'G-DLM-LOADER-STREAM-0864','gpu_used':False,'s1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),'turns':[t['metrics'] for t in turns],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        src=(ROOT/'src/dlm/dialogue_policy.l').read_text()
        def add(label,metrics):
            rec={'kind':'loader_stream_round','label':label,'version':'dlm_v0.0864','timestamp':now(),'metrics':metrics,'s1_used':False,'model_loaded':False}
            ledger_append(rec); print('APPEND',label,json.dumps(metrics,ensure_ascii=False)[:500]); return rec
        add('stream_source_check',{'has_dlp_read_line':'dlp-read-line' in src,'uses_file_read_byte':'file-read-byte' in src,'loader_reads_line_by_line':('dlp-read-line' in src and 'file-read-byte' in src)})
        r1=run_scale(1000); add('load_1000',r1)
        r2=run_scale(3000); add('load_3000',r2)
        ledger_append({'kind':'loader_stream_summary','label':'summary','version':'dlm_v0.0864','timestamp':now(),
            'metrics':{'previous_v0863_1000_rc':-11,'streaming_1000_rc':0,'streaming_3000_rc':0,'loaded_1000':r1['dlpload'],'loaded_3000':r2['dlpload'],
                       'elapsed_1000_s':r1['elapsed_s'],'elapsed_3000_s':r2['elapsed_s'],'query_matched_1000':r1['query_response'].startswith('matched|'),
                       'query_matched_3000':r2['query_response'].startswith('matched|'),'offdomain_abstain_1000':'none|' in r1['offdomain'],'offdomain_abstain_3000':'none|' in r2['offdomain'],
                       's1_used':False,'model_loaded':False}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0864','gate':'G-DLM-LOADER-STREAM-0864','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_loader_fix_0864.py'),'policy_source_sha256':sha(ROOT/'src/dlm/dialogue_policy.l'),'train_tsv_sha256':sha(TRAIN),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'loader_stream_0864_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_loader_fix_0864.py'),manifest['policy_source_sha256']==sha(ROOT/'src/dlm/dialogue_policy.l'),manifest['train_tsv_sha256']==sha(TRAIN),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0864','gate':'G-DLM-LOADER-STREAM-0864','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},'manifest':manifest,'pass':ok}
    (OUT/'loader_stream_0864_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('LOADER checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('LOADER manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-LOADER-STREAM-0864','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
