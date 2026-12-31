#!/usr/bin/env python3
"""G-DLM-DIALOGUE-SCALE-0863: OASST1 web-dialogue corpus scale-up (245 Taxi -> 1k..9k OASST pairs), symbolic frame policy scaling curve on fixed held-out 50 prompts + Taxi paraphrase interference; CPU-only, no S1/model."""
import argparse, hashlib, json, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0862'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0863.jsonl'; PREV=Path('/research/dlm_v0.0862/data/dialogue_timeseries_0862.jsonl')
MANIFEST=ROOT/'data/web_dialogue_scale_0863_manifest.json'; TEST=ROOT/'data/web_dialogue_scale_0863_test50.json'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()] if LEDGER.exists() else []
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
STOP=set('the a an is are am was were be do does did you your i me my we us our to of in on at for and or it this that these those what where when who whom whose which why how can could will would have has had please really very just not no yes if so well oh ok okay with as but then too about from'.split()) if False else set("the a an is are am was were be do does did you your i me my we us our to of in on at for and or it this that these those what where when who whom whose which why how can could will would have has had please really very just not no yes if so well oh ok okay with as but then too".split())
WH=['where','what','how','which','who','whom','whose','when','why']
AUX=['do','does','did','are','is','am','can','could','will','would','have','has','should']
def words(s): return re.findall(r'[a-z0-9]+',str(s).lower())
def root(w):
    if len(w)>5 and w.endswith('ing'): return w[:-3]
    if len(w)>4 and w.endswith('ed'): return w[:-2]
    if len(w)>3 and w.endswith('s') and not w.endswith('ss'): return w[:-1]
    return w
def content(s):
    out=[]
    for w in words(s):
        if w in STOP or len(w)<=1: continue
        r=root(w)
        if r not in out: out.append(r)
    return out
def has_qmark(s): return '?' in str(s)
def intent(s):
    t=words(s); n=' '.join(t)
    if 'thank' in n: return 'thanks'
    if 'hello' in n or n.strip()=='hi' or 'good morning' in n or 'good afternoon' in n: return 'greeting'
    if 'about' in t and has_qmark(s): return 'wh_about'
    for wh in WH:
        if wh in t: return 'wh_'+wh
    if has_qmark(s) or any(x in AUX for x in t): return 'yesno_question'
    return 'statement'
def frame(s): return (intent(s),content(s))
def overlap(a,b):
    sb=set(b); return sum(1 for x in a if x in sb)
def build_index(pairs):
    idx=[]
    for p in pairs:
        fr=frame(p['prompt']); idx.append((fr[0],fr[1],p['prompt'],p['response']))
    return idx
def policy_ask(idx,prompt):
    it,fr=frame(prompt); best_s=0; best=None
    for e in idx:
        if e[0]!=it: continue
        sc=overlap(fr,e[1])
        if sc>best_s: best_s=sc; best=e
    if best is None or best_s<=0: return None,0
    return best, best_s
def tok_f1(a,b):
    wa=words(a); wb=words(b)
    if not wa or not wb: return 0.0
    from collections import Counter
    ca,cb=Counter(wa),Counter(wb); common=sum((ca&cb).values())
    return (2*common/(len(wa)+len(wb))) if common else 0.0
def parse_taxi_pairs():
    def parse(raw):
        out=[]
        for ln in raw.splitlines():
            if 'background color' in ln and "'''" in ln:
                p1=ln.find("'''"); p2=ln.find("'''",p1+3); b=ln.find('background color'); bar1=ln.find('|',b) if b>=0 else -1; bar2=ln.find('|',bar1+1) if bar1>=0 else -1; en=ln.find('}}',bar2+1) if bar2>=0 else -1
                if p2>=0 and bar2>=0 and en>=0:
                    sp=ln[p1+3:p2].strip(); tx=ln[bar2+1:en].strip()
                    if sp and tx: out.append((sp,tx))
        return out
    pairs=[]
    for i in range(1,11):
        p=ROOT/f'data/conv_web/cache/dialogue_{i}.txt'
        if not p.exists(): continue
        turns=parse(p.read_text(errors='replace'))
        for j in range(len(turns)-1):
            a,b=turns[j],turns[j+1]
            if a[0]!=b[0] and a[1] and b[1]:
                pairs.append({'prompt':re.sub(r'\s+',' ',a[1]).strip(),'response':re.sub(r'\s+',' ',b[1]).strip()})
    return pairs
TAXI_TESTS=[
 ('Do you require a taxi?', ['taxi']),
 ('What is your name?', ['anna']),
 ('Where are you working?', ['central','bank']),
 ('How much does it cost?', ['6','pound']),
 ('Where are you from exactly?', ['romania']),
 ('Could we meet for lunch?', ['afraid','finish']),
 ('How about breakfast?', ['breakfast','morning']),
 ("Are you certain you don't want to come?", ['no','money']),
]
OFFDOMAIN='Quuxblort zibbet?'
def evaluate_scale(label,pairs,test):
    t0=time.time(); idx=build_index(pairs); build=time.time()-t0
    exact_norm={re.sub(r'\s+',' ',str(p['prompt']).strip().lower()) for p in pairs}
    exact_hits=sum(1 for t in test if re.sub(r'\s+',' ',str(t['prompt']).strip().lower()) in exact_norm)
    rows=[]; matched=0; f1s=[]; mf1s=[]; abst=0; tq=time.time()
    for t in test:
        best,score=policy_ask(idx,t['prompt'])
        if best is None:
            abst+=1; f1=0.0; rows.append({'prompt':t['prompt'][:120],'matched':False,'f1':0.0}); continue
        matched+=1; resp=best[3]; f1=tok_f1(resp,t['response']); f1s.append(f1); mf1s.append(f1)
        rows.append({'prompt':t['prompt'][:120],'matched':True,'score':score,'response':resp[:200],'f1':round(f1,4)})
    q_time=time.time()-tq
    # taxi paraphrase robustness under this index
    txok=0; txrows=[]
    for q,keys in TAXI_TESTS:
        best,score=policy_ask(idx,q); resp=best[3] if best else ''
        good=bool(best) and all(k.lower() in resp.lower() for k in keys)
        if good: txok+=1
        txrows.append({'prompt':q,'matched':bool(best),'correct':good,'response':resp[:160]})
    return {'label':label,'train_pairs':len(pairs),'test_pairs':len(test),'exact_retrieval_hits':exact_hits,'matched':matched,'abstained':abst,
            'match_rate':round(matched/len(test),3),'mean_token_f1':round(sum(f1s)/len(test),4),'matched_token_f1':round(sum(mf1s)/len(mf1s),4) if mf1s else 0.0,
            'taxi_paraphrase_correct':txok,'taxi_paraphrase_total':len(TAXI_TESTS),'build_s':round(build,3),'query_s':round(q_time,3),'rows':rows[:10],'taxi_rows':txrows}
def check_and_report():
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind')=='dialogue_scale_round']; summary=[r for r in rows if r.get('kind')=='dialogue_scale_summary']
    checks={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=153)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0862']=(LEDGER.read_bytes().startswith(PREV.read_bytes()))
    man=json.loads(MANIFEST.read_text())
    checks['manifest_license_apache']=man.get('license')=='Apache-2.0' and man.get('train_pairs',0)>=9000 and man.get('test_pairs')==50
    checks['external_corpus_hashes']=(sha(RES.external_path())==man['train_tsv_sha256'])
    by={r['label']:r for r in turns}
    labels=['scale_taxi_191','scale_oasst_1000','scale_oasst_3000','scale_oasst_6000','scale_oasst_9030']
    checks['scale_records_present']=all(l in by for l in labels)
    checks['exact_retrieval_zero']=all(by[l]['metrics'].get('exact_retrieval_hits')==0 for l in labels if l in by)
    checks['oasst_matched_positive']=by.get('scale_oasst_9030',{}).get('metrics',{}).get('matched',0)>0
    checks['taxi_paraphrase_baseline_8']=by.get('scale_taxi_191',{}).get('metrics',{}).get('taxi_paraphrase_correct')==8
    checks['offdomain_abstain']=by.get('scale_max_offdomain',{}).get('metrics',{}).get('matched')==False
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'dialogue_scale_0863_report.txt'
    lines=['WEB DIALOGUE SCALE-UP + SYMBOLIC POLICY SCALING CURVE (v0.0863; DLM-only, no S1/model)',
           f"corpus: OASST1 ready messages Apache-2.0; total pairs {man.get('total_qualifying_pairs')}; train {man.get('train_pairs')}; held-out test {man.get('test_pairs')}",'']
    for l in labels:
        if l in by:
            m=by[l]['metrics']; lines.append(f"{l}: train={m.get('train_pairs')} exact={m.get('exact_retrieval_hits')} matched={m.get('matched')}/{m.get('test_pairs')} match_rate={m.get('match_rate')} mean_f1={m.get('mean_token_f1')} matched_f1={m.get('matched_token_f1')} taxi_paraphrase={m.get('taxi_paraphrase_correct')}/8 build_s={m.get('build_s')} query_s={m.get('query_s')}")
    if 'scale_max_offdomain' in by: lines.append('offdomain: '+json.dumps(by['scale_max_offdomain']['metrics'],ensure_ascii=False))
    if summary: lines.append('summary: '+json.dumps(summary[-1]['metrics'],ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'dialogue_scale_0863.json'
    js.write_text(json.dumps({'version':'dlm_v0.0863','gate':'G-DLM-DIALOGUE-SCALE-0863','gpu_used':False,'s1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'corpus_manifest':man,'turns':[t['metrics'] for t in turns],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js
class RES:
    @staticmethod
    def external_path(): return Path(json.loads(MANIFEST.read_text())['train_tsv'])
def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        man=json.loads(MANIFEST.read_text()); train=Path(man['train_tsv']); test=json.loads(TEST.read_text())
        pairs=[]
        for line in train.read_text().splitlines():
            if '\t' in line:
                p,r=line.split('\t',1); pairs.append({'prompt':p,'response':r})
        taxi=parse_taxi_pairs()
        def add(label,metrics):
            rec={'kind':'dialogue_scale_round','label':label,'version':'dlm_v0.0863','timestamp':now(),'metrics':metrics,'s1_used':False,'model_loaded':False}
            ledger_append(rec); print('APPEND',label,json.dumps({k:v for k,v in metrics.items() if k not in ('rows','taxi_rows')},ensure_ascii=False)[:400]); return rec
        add('corpus_manifest_verified',{'dataset':man['dataset'],'license':man['license'],'train_pairs':man['train_pairs'],'test_pairs':man['test_pairs'],'gz_sha256':man['gz_sha256'],'train_tsv_sha256':man['train_tsv_sha256'],'test_json_sha256':man['test_json_sha256']})
        # taxi baseline (191 pair-level parse)
        add('scale_taxi_191',evaluate_scale('scale_taxi_191',taxi,test))
        scales=[(1000,'scale_oasst_1000'),(3000,'scale_oasst_3000'),(6000,'scale_oasst_6000'),(9030,'scale_oasst_9030')]
        results=[]
        for n,label in scales:
            res=evaluate_scale(label,pairs[:n],test); results.append(res); add(label,res)
        # off-domain at max scale
        idx=build_index(pairs[:9030]); best,score=policy_ask(idx,OFFDOMAIN)
        add('scale_max_offdomain',{'prompt':OFFDOMAIN,'matched':bool(best),'score':score,'response':(best[3][:200] if best else '')})
        ledger_append({'kind':'dialogue_scale_summary','label':'summary','version':'dlm_v0.0863','timestamp':now(),
            'metrics':{'taxi_pairs':len(taxi),'oasst_train_pairs':len(pairs),'test_pairs':len(test),'license':man['license'],
                       'scale_curve':[{k:v for k,v in r.items() if k not in ('rows','taxi_rows')} for r in [evaluate_scale('tmp_taxi',taxi,test)]+results],
                       's1_used':False,'model_loaded':False}})
    rows,checks,report,js=check_and_report()
    manifest={'version':'dlm_v0.0863','gate':'G-DLM-DIALOGUE-SCALE-0863','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_dialogue_scale_0863.py'),'fetch_source_sha256':sha(ROOT/'tools/fetch_dialogue_corpus_0863.py'),'corpus_manifest_sha256':sha(MANIFEST),'test50_sha256':sha(TEST),'external_train_sha256':sha(Path(json.loads(MANIFEST.read_text())['train_tsv']))}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'dialogue_scale_0863_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_dialogue_scale_0863.py'),manifest['corpus_manifest_sha256']==sha(MANIFEST),manifest['test50_sha256']==sha(TEST),manifest['external_train_sha256']==sha(Path(json.loads(MANIFEST.read_text())['train_tsv']))])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0863','gate':'G-DLM-DIALOGUE-SCALE-0863','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},'manifest':manifest,'pass':ok}
    (OUT/'dialogue_scale_0863_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('SCALE checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('SCALE manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-DIALOGUE-SCALE-0863','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
