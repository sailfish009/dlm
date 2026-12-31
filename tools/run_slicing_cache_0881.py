#!/usr/bin/env python3
"""G-DLM-SLICING-CACHE-0881: hot-index-driven dependency slicing + cached
plans with epoch/negative-evidence invalidation; no S1."""
import argparse, hashlib, importlib.util, json, os, re, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
FROZEN=Path('/research/dlm_v0.0868')
BASE=Path('/research/dlm_v0.0880')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0881.jsonl'
PREV=Path('/research/dlm_v0.0880/data/dialogue_timeseries_0880.jsonl')
EVENTS=ROOT/'data/atomstore_events_0879.jsonl'
STORE=ROOT/'data/dm_store_0868.tsv'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())
def ledger_lines(p=LEDGER): return [json.loads(x) for x in Path(p).read_text().splitlines() if x.strip()] if Path(p).exists() else []
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
def canonical(o): return json.dumps(o,ensure_ascii=False,sort_keys=True,separators=(',',':'))
def sha_text(s): return hashlib.sha256(s.encode()).hexdigest()

# load frozen v0.0880 index/DLM implementation (same source; ROOT rebound below)
spec=importlib.util.spec_from_file_location('idx880','/research/dlm_v0.0880/tools/run_atomstore_index_0880.py')
idxmod=importlib.util.module_from_spec(spec); spec.loader.exec_module(idxmod)
idxmod.ROOT=ROOT
DLM=idxmod.DLM; parse_fields=idxmod.parse_fields; AtomStoreIndex=idxmod.AtomStoreIndex; DERIVED=idxmod.DERIVED

STOP=set('the a an is are am was were do does did you your i me my we us our to of in on at for and or it this that these those what where when who whom whose which why how can could will would have has had please really very just not no yes if so well oh ok okay with as but then too from'.split())
CONTRACTIONS={'isn','aren','wasn','weren','doesn','didn','don','hasn','haven','couldn','wouldn','shouldn'}
ALIASES={
 'physician':['rule:lex_physician_doctor','fact:role'],
 'doctor':['fact:role','rule:lex_physician_doctor'],
 'human':['fact:is_human'],
 'breakfast':['fact:breakfast_today','fact:breakfast_drink'],
 'smile':['fact:smile_cause_recent','rule:morph_smiled_smile'],
 'smiled':['rule:morph_smiled_smile'],
 'laugh':['fact:laugh_cause_recent','rule:morph_laughed_laugh'],
 'laughed':['rule:morph_laughed_laugh'],
 'book':['fact:book_title','fact:book_author','fact:book_mentions_anglerfish','fact:book_mentions_submarine','fact:book_topic'],
 'anglerfish':['fact:book_mentions_anglerfish'],
 'submarines':['fact:book_mentions_submarine','rule:morph_submarines_submarine'],
 'submarine':['fact:book_mentions_submarine','rule:morph_submarines_submarine'],
 'jazz':['fact:like_jazz','rule:lex_enjoy_like'],
 'enjoy':['rule:lex_enjoy_like'],
 'tea':['fact:like_tea','rule:lex_fond_like'],
 'fond':['rule:lex_fond_like'],
 'coffee':['fact:like_coffee','rule:lex_taste_like'],
 'taste':['rule:lex_taste_like'],
 'quantum':['rule:guard_book_qualifier'],
 'gravity':['rule:guard_book_qualifier'],
 'about':['rule:guard_book_qualifier'],
}
def tokenize(s): return [w for w in re.findall(r'[a-z0-9]+',s.lower()) if w not in STOP]
def atom_tokens(aid,meta):
    p=meta[aid]['payload']; raw=[aid.split(':',1)[-1]]
    for k in ('key','value','from','to','name','rule_id'):
        if p.get(k): raw.append(str(p[k]))
    out=set()
    for s in raw:
        for t in re.findall(r'[a-z0-9]+',s.lower()):
            if t not in STOP: out.add(t)
    return out

def build_by_token(idx):
    bt={}
    for aid in idx.meta:
        for t in atom_tokens(aid,idx.meta): bt.setdefault(t,set()).add(aid)
    return bt
BY_TOKEN=None
def plan(idx,prompt,epoch):
    toks=tokenize(prompt); ids=set()
    for t in toks:
        ids |= set(BY_TOKEN.get(t,set()))
        for aid in ALIASES.get(t,[]): ids.add(aid)
    # grammar/guard feature triggers
    raw=set(re.findall(r'[a-z0-9]+',prompt.lower()))
    if raw & CONTRACTIONS: ids.add('rule:grammar_contraction_neg')
    if 'when' in raw or 'because' in raw: ids.add('rule:grammar_statement_when')
    if 'mention' in raw or 'mentioned' in raw:
        ids.add('rule:grammar_recall_mention')
        if 'mentioned' in raw: ids.add('rule:morph_mentioned_say')
    if 'taste' in raw: ids.add('rule:lex_taste_like')
    ids.add('rule:guard_empty_response')
    active=set(idx.active_at(epoch))
    facts=sorted(a for a in ids if a in active and idx.meta.get(a,{}).get('kind')=='Fact')
    rules=sorted(a for a in ids if a in active and idx.meta.get(a,{}).get('kind')=='Rule')
    return {'facts':facts,'rules':rules}

PROBES=[
 {'id':'physician','prompt':'Are you a physician?','kind':'bool_no'},
 {'id':'book_anglerfish','prompt':'did the book mention anglerfish?','kind':'bool_yes'},
 {'id':'book_submarine','prompt':'did the book mention submarines?','kind':'text','required':['no','submarine']},
 {'id':'human','prompt':'Are you a human?','kind':'text','required':['no','symbolic assistant program']},
 {'id':'breakfast','prompt':'what did you have for breakfast today?','kind':'text','required':['leftover pizza']},
 {'id':'smile','prompt':'what made you smile recently?','kind':'text','required':['surprise phone call']},
 {'id':'jazz','prompt':'do you enjoy jazz?','kind':'text','required':['yes','jazz']},
 {'id':'tea','prompt':'Are you fond of tea?','kind':'text','required':['yes','tea']},
 {'id':'quantum','prompt':'who wrote a book about quantum gravity?','kind':'abstain'},
 {'id':'jupiter','prompt':'what is the weather on Jupiter?','kind':'abstain'},
]

def write_setup(dlm,idx,epoch,facts,rules,tag):
    lines=[]
    for aid in facts:
        p=idx.meta[aid]['payload']; lines.append(f"{p['key']}\t{p['value']}\t{p.get('sort','fact')}")
    lines.sort(); fp=OUT/f'slice0881_{tag}_facts.tsv'; fp.write_text('\n'.join(lines)+'\n')
    for c in [':direset',':dmreset',':drreset',':streset']: dlm.cmd(c,timeout=30)
    dlm.cmd(f':dmload {fp}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)
    ok=0
    for aid in rules:
        p=idx.meta[aid]['payload']
        if p.get('rule_kind')=='token': out=dlm.cmd(f":ditoken {p['from']} {p['to']}",timeout=30)
        else: out=dlm.cmd(f":dienable {p['name']}",timeout=30)
        if 'added|' in out or 'enabled|' in out: ok+=1
    return ok

def answer_dlm(dlm,prompt):
    line=dlm.cmd(':dianswer '+prompt,timeout=60); f=parse_fields(line,'dianswer')
    return (f.get('STATUS',''),f.get('FOCUS',''),f.get('VALUE',''),f.get('EVIDENCE',''),f.get('RESPONSE','')), f.get('RESPONSE','')

def slicing_experiment(idx):
    dlm=DLM(); rows=[]
    sets=[(0,PROBES)]
    sets.append((2,[p for p in PROBES if p['id'] in ('physician','book_anglerfish','book_submarine','breakfast')]))
    for ep,probes in sets:
        full_f=idx.query(kind='Fact',epoch=ep,active_only=True); full_r=idx.query(kind='Rule',epoch=ep,active_only=True)
        for p in probes:
            pl=plan(idx,p['prompt'],ep)
            write_setup(dlm,idx,ep,full_f,full_r,'full')
            full_sig,full_resp=answer_dlm(dlm,p['prompt'])
            write_setup(dlm,idx,ep,pl['facts'],pl['rules'],'slice')
            slice_sig,slice_resp=answer_dlm(dlm,p['prompt'])
            parity=(full_sig==slice_sig)
            rows.append({'epoch':ep,'id':p['id'],'prompt':p['prompt'],'parity':parity,
                         'full_sig':list(full_sig),'slice_sig':list(slice_sig),
                         'full_facts':len(full_f),'full_rules':len(full_r),
                         'slice_facts':len(pl['facts']),'slice_rules':len(pl['rules']),
                         'slice_fact_ids':pl['facts'],'slice_rule_ids':pl['rules']})
    dlm.close()
    e0=[r for r in rows if r['epoch']==0]
    def avg(vals): return round(sum(vals)/len(vals),3) if vals else 0
    m={'rows':rows,'total':len(rows),'parity_matched':sum(1 for r in rows if r['parity']),
       'parity_total':len(rows),
       'epoch0_total':len(e0),'epoch0_parity':sum(1 for r in e0 if r['parity']),
       'epoch0_full_facts':15,'epoch0_full_rules':13,
       'epoch0_avg_slice_facts':avg([r['slice_facts'] for r in e0]),
       'epoch0_avg_slice_rules':avg([r['slice_rules'] for r in e0]),
       'epoch0_total_slice_facts':sum(r['slice_facts'] for r in e0),
       'epoch0_total_slice_rules':sum(r['slice_rules'] for r in e0),
       'epoch2_total':sum(1 for r in rows if r['epoch']==2),
       'epoch2_parity':sum(1 for r in rows if r['epoch']==2 and r['parity'])}
    return m

class PlanCache:
    def __init__(self,idx):
        self.idx=idx; self.data={}; self.hits=0; self.misses=0
        self.context_hashes={}
    def ctx_hash(self,epoch):
        if epoch not in self.context_hashes:
            self.context_hashes[epoch]=sha_text(canonical({'epoch':epoch,'active':self.idx.active_at(epoch)}))
        return self.context_hashes[epoch]
    def get(self,prompt,epoch):
        ch=self.ctx_hash(epoch); key=(prompt,epoch,ch)
        if key in self.data:
            self.hits+=1; return self.data[key]
        self.misses+=1; val=plan(self.idx,prompt,epoch); self.data[key]=val; return val

def cache_experiment(idx):
    cache=PlanCache(idx)
    fresh={}
    for p in PROBES:
        fresh[p['id']]=plan(idx,p['prompt'],0)
    equal=0; requests=0
    t0=time.perf_counter()
    for rep in range(100):
        for p in PROBES:
            val=cache.get(p['prompt'],0); requests+=1
            if val==fresh[p['id']]: equal+=1
    cached_epoch0_ms=round((time.perf_counter()-t0)*1000,3)
    e0_hits=cache.hits; e0_misses=cache.misses
    # fresh recompute timing baseline
    t1=time.perf_counter()
    for rep in range(100):
        for p in PROBES: plan(idx,p['prompt'],0)
    fresh_ms=round((time.perf_counter()-t1)*1000,3)
    # epoch transitions 1..3: first access each prompt misses and matches fresh
    trans_miss=0; trans_equal=0; trans_total=0
    epoch_plans={}
    for ep in (1,2,3):
        epoch_plans[ep]={}
        for p in PROBES:
            val=cache.get(p['prompt'],ep)
            fresh_ep=plan(idx,p['prompt'],ep)
            trans_total+=1
            if val==fresh_ep: trans_equal+=1
            epoch_plans[ep][p['id']]=val
        trans_miss += cache.misses - e0_misses if ep==1 else 0
    # misses added for epoch1..3 = cache.misses - total epoch0 misses
    trans_misses_total=cache.misses-e0_misses
    # stale check: every cached plan only contains active atoms at its epoch
    stale=0
    for (prompt,ep,ch),pl in cache.data.items():
        active=set(idx.active_at(ep))
        if any(a not in active for a in pl['facts']+pl['rules']): stale+=1
    # negative/retraction invalidation criteria
    e0_phys=fresh['physician']
    p1=epoch_plans[1]['physician']; p2=epoch_plans[2]['book_anglerfish']; p3=epoch_plans[3]['book_anglerfish']
    invalidation_ok=(('rule:lex_physician_doctor' in e0_phys['rules']) and ('rule:lex_physician_doctor' not in p1['rules'])
                     and ('fact:book_mentions_anglerfish' in fresh['book_anglerfish']['facts'])
                     and ('fact:book_mentions_anglerfish' not in p2['facts'])
                     and ('fact:book_mentions_anglerfish' in p3['facts']))
    m={'requests_epoch0':requests,'hits_epoch0':e0_hits,'misses_epoch0':e0_misses,
       'cached_equal_count':equal,'cached_equal_ok':equal==requests,
       'cache_hits_total':cache.hits,'cache_misses_total':cache.misses,
       'epoch_transition_requests':trans_total,'epoch_transition_equal':trans_equal,
       'epoch_transition_misses':trans_misses_total,
       'epoch_context_hashes':{str(k):v for k,v in cache.context_hashes.items()},
       'distinct_context_hashes':len(set(cache.context_hashes.values())),
       'stale_cache':stale,'invalidation_ok':invalidation_ok,
       'cached_epoch0_ms':cached_epoch0_ms,'fresh_plan_ms':fresh_ms,
       'cached_faster':cached_epoch0_ms<fresh_ms,
       'positive_retract_check':{'epoch0_physician_rules':e0_phys['rules'],'epoch1_physician_rules':p1['rules']},
       'negative_cache_check':{'epoch0_book_facts':fresh['book_anglerfish']['facts'],
                               'epoch2_book_facts':p2['facts'],'epoch3_book_facts':p3['facts']}}
    return m

def check_and_report():
    rows=ledger_lines()
    sl=[r for r in rows if r.get('kind')=='slicing_arm']
    ca=[r for r in rows if r.get('kind')=='cache_arm']
    sm=[r for r in rows if r.get('kind')=='slicing_cache_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=259
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0880']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=len(sl)>=1 and len(ca)>=1 and len(sm)>=1
    s=sl[-1]['metrics'] if sl else {}; c=ca[-1]['metrics'] if ca else {}
    checks['slicing_parity_14']=s.get('parity_matched')==14 and s.get('parity_total')==14
    checks['epoch0_parity_10']=s.get('epoch0_parity')==10
    checks['epoch2_parity_4']=s.get('epoch2_parity')==4
    checks['slice_facts_reduced']=s.get('epoch0_avg_slice_facts',15)<15 and s.get('epoch0_avg_slice_facts',0)>0
    checks['slice_rules_reduced']=s.get('epoch0_avg_slice_rules',13)<13 and s.get('epoch0_avg_slice_rules',0)>0
    checks['cache_epoch0_counts']=c.get('requests_epoch0')==1000 and c.get('hits_epoch0')==990 and c.get('misses_epoch0')==10
    checks['cache_equal']=c.get('cached_equal_ok')==True and c.get('cached_equal_count')==1000
    checks['epoch_transition_misses_30']=c.get('epoch_transition_misses')==30
    checks['epoch_transition_equal_30']=c.get('epoch_transition_equal')==30
    checks['distinct_context_hashes_4']=c.get('distinct_context_hashes')==4
    checks['stale_cache_0']=c.get('stale_cache')==0
    checks['invalidation_ok']=c.get('invalidation_ok')==True
    checks['cached_faster']=c.get('cached_faster')==True
    checks['frozen_dialogue_meaning']=sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l')
    checks['frozen_store']=sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv')
    checks['frozen_event_log']=sha(EVENTS)==sha(BASE/'data/atomstore_events_0879.jsonl')
    for mod in ['dialogue_induction.l','dialogue_realization.l','dialogue_staged.l','dialogue_merge.l']:
        checks['frozen_'+mod]=(sha(ROOT/'src/dlm'/mod)==sha(BASE/'src/dlm'/mod))
    checks['frozen_index_script']=sha(ROOT/'tools/run_atomstore_index_0880.py')==sha(BASE/'tools/run_atomstore_index_0880.py')
    checks['grammar_profile_unchanged']=sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst')
    checks['s1_not_used']=(len(sm)>=1 and sm[-1]['metrics'].get('s1_used')==False and sm[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'slicing_cache_0881_report.txt'
    lines=['HOT-INDEX DEPENDENCY SLICING + CACHED PLANS WITH EPOCH INVALIDATION (v0.0881)','']
    lines.append('slicing: '+json.dumps({k:v for k,v in s.items() if k!='rows'},ensure_ascii=False))
    lines.append('cache: '+json.dumps(c,ensure_ascii=False))
    lines.append('summary: '+json.dumps(sm[-1]['metrics'] if sm else {},ensure_ascii=False))
    lines.append('')
    lines.append('epoch | id | parity | full_facts | slice_facts | full_rules | slice_rules | prompt')
    for r in s.get('rows',[]):
        lines.append(f"{r['epoch']} | {r['id']} | {r['parity']} | {r['full_facts']} | {r['slice_facts']} | {r['full_rules']} | {r['slice_rules']} | {r['prompt']}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'slicing_cache_0881.json'
    js.write_text(json.dumps({'version':'dlm_v0.0881','gate':'G-DLM-SLICING-CACHE-0881','gpu_used':False,
        's1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'slicing':s,'cache':c,'summary':sm[-1]['metrics'] if sm else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,sl,ca,sm

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        global BY_TOKEN
        events=[json.loads(x) for x in EVENTS.read_text().splitlines() if x.strip()]
        idx=AtomStoreIndex(events,DERIVED); BY_TOKEN=build_by_token(idx)
        s=slicing_experiment(idx)
        ledger_append({'kind':'slicing_arm','label':'real_slicing','version':'dlm_v0.0881','timestamp':now(),
                       'metrics':s,'s1_used':False,'model_loaded':False})
        print('SLICING',{k:v for k,v in s.items() if k!='rows'},flush=True)
        c=cache_experiment(idx)
        ledger_append({'kind':'cache_arm','label':'plan_cache','version':'dlm_v0.0881','timestamp':now(),
                       'metrics':c,'s1_used':False,'model_loaded':False})
        print('CACHE',{k:v for k,v in c.items() if k not in ('epoch_context_hashes',)},flush=True)
        ledger_append({'kind':'slicing_cache_summary','label':'summary','version':'dlm_v0.0881','timestamp':now(),
            'metrics':{'slicing_parity':s['parity_matched'],'slicing_total':s['parity_total'],
                       'avg_slice_facts':s['epoch0_avg_slice_facts'],'avg_slice_rules':s['epoch0_avg_slice_rules'],
                       'cache_hits':c['hits_epoch0'],'cache_misses':c['misses_epoch0'],
                       'stale_cache':c['stale_cache'],'invalidation_ok':c['invalidation_ok'],
                       'cached_faster':c['cached_faster'],'s1_used':False,'model_loaded':False}})
    rows,checks,report,js,sl,ca,sm=check_and_report()
    manifest={'version':'dlm_v0.0881','gate':'G-DLM-SLICING-CACHE-0881',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_slicing_cache_0881.py'),
        'event_log_sha256':sha(EVENTS),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'slicing_cache_0881_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_slicing_cache_0881.py'),
        manifest['event_log_sha256']==sha(EVENTS),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0881','gate':'G-DLM-SLICING-CACHE-0881','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'slicing_cache_0881_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('SLICE0881 checks',sum(1 for vv in checks.values() if vv is True),'/',len(checks),'fails',[k for k,vv in checks.items() if not vv])
    print('SLICE0881 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-SLICING-CACHE-0881','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
