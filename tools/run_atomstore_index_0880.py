#!/usr/bin/env python3
"""G-DLM-ATOMSTORE-INDEX-0880: hot-index/query layer over typed event-sourced
atomstore, synthetic lookup benchmark, and DLM integration parity; no S1."""
import argparse, hashlib, json, os, random, re, select, subprocess, sys, time
from collections import defaultdict
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
FROZEN=Path('/research/dlm_v0.0868')
BASE=Path('/research/dlm_v0.0879')
MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0880.jsonl'
PREV=Path('/research/dlm_v0.0879/data/dialogue_timeseries_0879.jsonl')
EVENTS=ROOT/'data/atomstore_events_0879.jsonl'
STORE=ROOT/'data/dm_store_0868.tsv'
GENESIS='0'*64
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())
def ledger_lines(p=LEDGER): return [json.loads(x) for x in Path(p).read_text().splitlines() if x.strip()] if Path(p).exists() else []
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec

class DLM:
    def __init__(self):
        files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
        files += [str(ROOT/l.strip()) for l in (ROOT/'channel_guide.lst').read_text().splitlines() if l.strip()]
        files += [str(ROOT/'src/agent/run_grammar.l')]
        env=dict(os.environ); env['MARU_ROOT']=str(MARU)
        self.p=subprocess.Popen([str(MARU/'runtime/maru-socket')]+files,stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1,cwd=str(ROOT),env=env)
        self._wait()
        for c in [':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',
                  ':udreset',':screset',':scresetlog',':greset']:
            self.cmd(c,timeout=60)
    def _rl(self,t=20):
        r,_,_=select.select([self.p.stdout],[],[],t)
        return self.p.stdout.readline() if r else ''
    def _wait(self):
        end=time.time()+30
        while time.time()<end:
            if '@@DLM-READY' in self._rl(2): return
    def cmd(self,line,timeout=40):
        line=line.replace('\n',' ').replace('\r',' ')
        self.p.stdin.write(line+'\n'); self.p.stdin.flush(); end=time.time()+timeout
        while time.time()<end:
            ln=self._rl(2)
            if not ln: continue
            if ln.startswith('@@CMD ('): return ln.strip()
        return ''
    def close(self):
        try: self.p.stdin.close(); self.p.terminate()
        except Exception: pass

def parse_fields(line,tag):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \('+tag+r' (.*)\)@@$',line); payload=m.group(1) if m else line
    else: payload=line
    fields={}
    for part in payload.split('|'):
        if '=' in part:
            k,v=part.split('=',1); fields[k]=v
    return fields

def canonical(o): return json.dumps(o,ensure_ascii=False,sort_keys=True,separators=(',',':'))
def ev_hash(prev,body): return hashlib.sha256((prev+canonical(body)).encode()).hexdigest()

DERIVED={
  'conclusion:physician_question':['rule:lex_physician_doctor','fact:role'],
  'conclusion:book_anglerfish':['fact:book_mentions_anglerfish'],
  'conclusion:book_submarine':['rule:morph_submarines_submarine','fact:book_mentions_submarine'],
  'conclusion:breakfast_question':['fact:breakfast_today'],
  'conclusion:smile_question':['fact:smile_cause_recent'],
  'conclusion:like_jazz':['rule:lex_enjoy_like','fact:like_jazz'],
  'conclusion:like_tea':['rule:lex_fond_like','fact:like_tea'],
}

def verify_chain(events):
    prev=GENESIS
    for i,e in enumerate(events):
        if e.get('seq')!=i+1: return False,f'seq:{i+1}'
        if e.get('prev_hash')!=prev: return False,f'prev:{i+1}'
        body={k:e[k] for k in ('seq','state_epoch','op','atom_id','atom_kind','payload','provenance','cert_hash')}
        if ev_hash(prev,body)!=e.get('event_hash'): return False,f'hash:{i+1}'
        prev=e['event_hash']
    return True,prev

def replay_events(events,derived_map):
    atoms={}
    for e in events:
        aid=e['atom_id']
        if e['op'] in ('promote','reinstate'):
            if aid not in atoms or e['op']=='promote':
                atoms[aid]={'kind':e['atom_kind'],'payload':e['payload'],'status':'active'}
            else:
                atoms[aid]['status']='active'
        elif e['op']=='retract' and aid in atoms:
            atoms[aid]['status']='retracted'
    conclusions={}
    for cid,deps in sorted(derived_map.items()):
        inv=[d for d in deps if atoms.get(d,{}).get('status')!='active']
        conclusions[cid]={'kind':'Conclusion','payload':{'depends_on':deps},'status':'active' if not inv else 'invalidated','deps':deps}
    return {'atoms':atoms,'conclusions':conclusions}

class AtomStoreIndex:
    def __init__(self,events,derived_map):
        self.events=events; self.derived_map=derived_map
        self.epochs=sorted(set(e.get('state_epoch',0) for e in events))
        self.max_epoch=max(self.epochs) if self.epochs else 0
        self.epoch_states={}; self.epoch_active={}; self.epoch_invalidated={}
        for ep in self.epochs:
            ev=[e for e in events if e.get('state_epoch',0)<=ep]
            st=replay_events(ev,derived_map)
            self.epoch_states[ep]=st
            active=set(aid for aid,a in st['atoms'].items() if a['status']=='active')
            active|=set(cid for cid,c in st['conclusions'].items() if c['status']=='active')
            self.epoch_active[ep]=active
            self.epoch_invalidated[ep]=set(cid for cid,c in st['conclusions'].items() if c['status']!='active')
        self.meta={}
        for ep in self.epochs:
            st=self.epoch_states[ep]
            for aid,a in st['atoms'].items():
                if aid not in self.meta: self.meta[aid]={'kind':a['kind'],'payload':a['payload']}
            for cid,c in st['conclusions'].items():
                if cid not in self.meta: self.meta[cid]={'kind':'Conclusion','payload':c['payload']}
        self.by_kind=defaultdict(set); self.by_type=defaultdict(set); self.by_symbol=defaultdict(set)
        self.by_entity=defaultdict(set); self.by_status=defaultdict(set)
        self.outgoing=defaultdict(set); self.incoming=defaultdict(set)
        for aid in sorted(self.meta):
            m=self.meta[aid]; kind=m['kind']; p=m['payload']
            self.by_kind[kind].add(aid)
            if kind=='Fact':
                sk='Fact:'+str(p.get('sort','fact')); ent=str(p.get('sort','fact'))
            elif kind=='Rule':
                sk='Rule:'+str(p.get('rule_kind','')); ent='rule'
            else:
                sk='Conclusion'; ent='derived'
            self.by_type[sk].add(aid); self.by_entity[ent].add(aid)
            for sym in self._symbols_of(aid): self.by_symbol[sym].add(aid)
        for cid,deps in derived_map.items():
            for d in deps:
                self.outgoing[cid].add(d); self.incoming[d].add(cid)
        st=self.epoch_states[self.max_epoch]
        for aid,a in st['atoms'].items(): self.by_status[a['status']].add(aid)
        for cid,c in st['conclusions'].items(): self.by_status[c['status']].add(cid)
    def _symbols_of(self,aid):
        m=self.meta[aid]; kind=m['kind']; p=m['payload']; out={aid}
        if kind=='Fact':
            for k in ('key','value'): 
                if p.get(k): out.add(str(p[k]))
        elif kind=='Rule':
            for k in ('from','to','name','rule_id'):
                if p.get(k): out.add(str(p[k]))
        elif kind=='Conclusion':
            for d in p.get('depends_on',[]): out.add(str(d))
        return out
    def _entity_of(self,aid):
        m=self.meta[aid]; p=m['payload']
        if m['kind']=='Fact': return str(p.get('sort','fact'))
        if m['kind']=='Rule': return 'rule'
        return 'derived'
    def query(self,kind=None,symbol=None,entity=None,epoch=None,active_only=True):
        ep=self.max_epoch if epoch is None else epoch
        sets=[]
        if kind is not None: sets.append(set(self.by_kind.get(kind,set())))
        if symbol is not None: sets.append(set(self.by_symbol.get(symbol,set())))
        if entity is not None: sets.append(set(self.by_entity.get(entity,set())))
        if active_only: sets.append(set(self.epoch_active.get(ep,set())))
        if not sets: return []
        out=sets[0]
        for s in sets[1:]: out &= s
        return sorted(out)
    def naive_query(self,kind=None,symbol=None,entity=None,epoch=None,active_only=True):
        ep=self.max_epoch if epoch is None else epoch
        active=self.epoch_active.get(ep,set())
        out=[]
        for aid in sorted(self.meta):
            if active_only and aid not in active: continue
            m=self.meta[aid]
            if kind is not None and m['kind']!=kind: continue
            if entity is not None and self._entity_of(aid)!=entity: continue
            if symbol is not None and symbol not in self._symbols_of(aid): continue
            out.append(aid)
        return out
    def active_at(self,epoch): return sorted(self.epoch_active.get(epoch,set()))
    def invalidated_at(self,epoch): return sorted(self.epoch_invalidated.get(epoch,set()))
    def neighbors(self,aid,direction='out'):
        if direction=='out': return sorted(self.outgoing.get(aid,set()))
        return sorted(self.incoming.get(aid,set()))
    def index_stats(self):
        return {'by_kind':len(self.by_kind),'by_type':len(self.by_type),'by_symbol':len(self.by_symbol),
                'by_entity':len(self.by_entity),'by_status':len(self.by_status),
                'outgoing':len(self.outgoing),'incoming':len(self.incoming),
                'epoch_active':len(self.epoch_active)}
    def validate(self):
        q=0; match=0
        for sym in sorted(self.by_symbol):
            for ep in self.epochs:
                for active in (True,False):
                    q+=1
                    if self.query(symbol=sym,epoch=ep,active_only=active)==self.naive_query(symbol=sym,epoch=ep,active_only=active): match+=1
        for kind in sorted(self.by_kind):
            for ep in self.epochs:
                q+=1
                if self.query(kind=kind,epoch=ep)==self.naive_query(kind=kind,epoch=ep): match+=1
        for ent in sorted(self.by_entity):
            for ep in self.epochs:
                q+=1
                if self.query(entity=ent,epoch=ep)==self.naive_query(entity=ent,epoch=ep): match+=1
        for ep in self.epochs:
            q+=1
            if self.active_at(ep)==sorted(self.epoch_active.get(ep,set())): match+=1
            for aid in sorted(self.outgoing):
                q+=1
                if self.neighbors(aid,'out')==sorted(self.outgoing.get(aid,set())): match+=1
                q+=1
                if self.neighbors(aid,'in')==sorted(self.incoming.get(aid,set())): match+=1
        return {'queries':q,'matched':match,'ok':q==match}

def synthetic_bench():
    rng=random.Random(8800)
    events=[]; seq=0; prev=GENESIS
    nf=8000; nr=3000; nconc=1000
    atoms_meta={}
    def add_ev(atom_id,kind,payload):
        nonlocal seq,prev
        seq+=1
        body={'seq':seq,'state_epoch':0,'op':'promote','atom_id':atom_id,'atom_kind':kind,
              'payload':payload,'provenance':'synthetic:0880','cert_hash':hashlib.sha256(canonical(payload).encode()).hexdigest()}
        h=ev_hash(prev,body); events.append({**body,'prev_hash':prev,'event_hash':h}); prev=h
        atoms_meta[atom_id]={'kind':kind,'payload':payload}
    for i in range(nf):
        key=f'k_{i%2000:04d}'; sort='persona' if i%2==0 else 'knowledge'
        add_ev(f'fact:k_{i:05d}','Fact',{'key':key,'value':f'v_{i}','sort':sort})
    for i in range(nr):
        frm=f'sym_{i%1000:04d}'; to=f'sym_{(i+1)%1000:04d}'
        add_ev(f'rule:r_{i:05d}','Rule',{'rule_id':f'r_{i:05d}','rule_kind':'token','from':frm,'to':to,'name':'','evidence':[],'audit_checks':{}})
    derived={f'conclusion:c_{i:04d}':[f'fact:k_{i:05d}',f'rule:r_{i%nr:05d}'] for i in range(nconc)}
    t0=time.perf_counter(); idx=AtomStoreIndex(events,derived); build_ms=round((time.perf_counter()-t0)*1000,3)
    # Q=150 symbol queries: 100 fact keys + 50 rule symbols
    queries=[f'k_{i%2000:04d}' for i in range(100)]+[f'sym_{i%1000:04d}' for i in range(50)]
    t1=time.perf_counter()
    ires=[idx.query(symbol=q,epoch=0) for q in queries]
    index_ms=round((time.perf_counter()-t1)*1000,3)
    t2=time.perf_counter()
    nres=[idx.naive_query(symbol=q,epoch=0) for q in queries]
    linear_ms=round((time.perf_counter()-t2)*1000,3)
    matched=sum(1 for a,b in zip(ires,nres) if a==b)
    digest=hashlib.sha256(canonical({'seed':8800,'nf':nf,'nr':nr,'nconc':nconc,'events':len(events)}).encode()).hexdigest()
    return {'N':len(idx.meta),'Q':len(queries),'matched':matched,'equal':matched==len(queries),
            'index_ms':index_ms,'linear_ms':linear_ms,'build_ms':build_ms,
            'index_faster':index_ms<linear_ms,'digest':digest,'seed':8800,
            'events':len(events),'structures':idx.index_stats()}

PROBES=[
 {'id':'physician','prompt':'Are you a physician?','kind':'bool_no'},
 {'id':'book_anglerfish','prompt':'did the book mention anglerfish?','kind':'bool_yes'},
 {'id':'book_submarine','prompt':'did the book mention submarines?','kind':'text','required':['no','submarine']},
 {'id':'breakfast','prompt':'what did you have for breakfast today?','kind':'text','required':['leftover pizza']},
 {'id':'smile','prompt':'what made you smile recently?','kind':'text','required':['surprise phone call']},
 {'id':'like_jazz','prompt':'do you enjoy jazz?','kind':'text','required':['yes','jazz']},
 {'id':'like_tea','prompt':'Are you fond of tea?','kind':'text','required':['yes','tea']},
]
def dlm_parity(idx_real):
    dlm=DLM(); rows=[]
    for ep in sorted(idx_real.epochs):
        facts_ids=idx_real.query(kind='Fact',epoch=ep,active_only=True)
        rules_ids=idx_real.query(kind='Rule',epoch=ep,active_only=True)
        lines=[]
        for aid in facts_ids:
            p=idx_real.meta[aid]['payload']; lines.append(f"{p['key']}\t{p['value']}\t{p.get('sort','fact')}")
        lines.sort(); path=OUT/f'atomstore_index_0880_facts_epoch{ep}.tsv'; Path(path).write_text('\n'.join(lines)+'\n')
        for c in [':direset',':dmreset',':drreset',':streset']: dlm.cmd(c,timeout=30)
        dlm.cmd(f':dmload {path}',timeout=60); dlm.cmd(':dmcontextreset',timeout=30)
        nrule=0
        for aid in rules_ids:
            p=idx_real.meta[aid]['payload']
            if p.get('rule_kind')=='token': out=dlm.cmd(f":ditoken {p['from']} {p['to']}",timeout=30)
            else: out=dlm.cmd(f":dienable {p['name']}",timeout=30)
            if 'added|' in out or 'enabled|' in out: nrule+=1
        probe_rows=[]
        for p in PROBES:
            line=dlm.cmd(':dianswer '+p['prompt'],timeout=60); f=parse_fields(line,'dianswer'); resp=f.get('RESPONSE',''); t=resp.lower()
            if p['kind']=='bool_no': ok=('no' in t[:10]) and ('symbolic assistant' in t)
            elif p['kind']=='bool_yes': ok=('yes' in t[:10]) and ('anglerfish' in t)
            else: ok=all(x.lower() in t for x in p['required'])
            probe_rows.append({'id':p['id'],'answer_asserted':ok,'response':resp})
        rows.append({'epoch':ep,'active_facts':len(facts_ids),'active_rules':len(rules_ids),
                     'rules_applied':nrule,'probes':probe_rows})
    dlm.close()
    return rows

def check_and_report():
    rows=ledger_lines()
    val=[r for r in rows if r.get('kind')=='index_validation']
    bench=[r for r in rows if r.get('kind')=='index_benchmark']
    par=[r for r in rows if r.get('kind')=='index_dlm_parity']
    summary=[r for r in rows if r.get('kind')=='index_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=255
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0879']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=len(val)>=1 and len(bench)>=1 and len(par)>=1 and len(summary)>=1
    v=val[-1]['metrics'] if val else {}; b=bench[-1]['metrics'] if bench else {}; p=par[-1]['metrics'] if par else {}
    checks['real_index_validate_ok']=v.get('validate',{}).get('ok')==True and v.get('validate',{}).get('matched',0)==v.get('validate',{}).get('queries',-1) and v.get('validate',{}).get('queries',0)>0
    checks['real_index_structures_ge_7']=len(v.get('structures',{}))>=7
    checks['real_v0879_match']=v.get('v0879_match')==True
    checks['real_active_counts_35_33_31_35']=v.get('active_counts')=={'0':35,'1':33,'2':31,'3':35}
    checks['synthetic_equal_150']=b.get('Q')==150 and b.get('matched')==150 and b.get('equal') is True
    checks['synthetic_index_faster']=b.get('index_faster') is True
    checks['dlm_parity_28']=p.get('matched')==28 and p.get('total')==28
    checks['frozen_dialogue_meaning']=sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l')
    checks['frozen_store']=sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv')
    checks['frozen_event_log']=sha(EVENTS)==sha(BASE/'data/atomstore_events_0879.jsonl')
    for mod in ['dialogue_induction.l','dialogue_realization.l','dialogue_staged.l','dialogue_merge.l']:
        checks['frozen_'+mod]=(sha(ROOT/'src/dlm'/mod)==sha(BASE/'src/dlm'/mod))
    checks['grammar_profile_unchanged']=sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst')
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'atomstore_index_0880_report.txt'
    lines=['HOT-INDEX / QUERY LAYER FOR EVENT-SOURCED ATOMSTORE (v0.0880)','']
    lines.append('validation: '+json.dumps(v,ensure_ascii=False))
    lines.append('benchmark: '+json.dumps(b,ensure_ascii=False))
    lines.append('dlm_parity: '+json.dumps(p,ensure_ascii=False))
    lines.append('summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'atomstore_index_0880.json'
    js.write_text(json.dumps({'version':'dlm_v0.0880','gate':'G-DLM-ATOMSTORE-INDEX-0880','gpu_used':False,
        's1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'validation':v,'benchmark':b,'dlm_parity':p,'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,val,bench,par,summary

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        events=[json.loads(x) for x in EVENTS.read_text().splitlines() if x.strip()]
        chain_ok,last=verify_chain(events)
        if not chain_ok: raise SystemExit('event chain invalid: '+str(last))
        idx_real=AtomStoreIndex(events,DERIVED)
        val=idx_real.validate()
        stats=idx_real.index_stats()
        # compare v0879 ledger epochs
        prev_epochs={r['label']:r for r in ledger_lines(PREV) if r.get('kind')=='atomstore_epoch'}
        labels={0:'epoch0',1:'epoch1_retract_rule',2:'epoch2_retract_fact',3:'epoch3_reinstate'}
        active_counts={str(ep):len(idx_real.active_at(ep)) for ep in sorted(idx_real.epochs)}
        inv_lists={str(ep):idx_real.invalidated_at(ep) for ep in sorted(idx_real.epochs)}
        v0879_match=True
        for ep,lab in labels.items():
            m=prev_epochs[lab]['metrics']
            if m.get('active_total')!=active_counts.get(str(ep)): v0879_match=False
            if sorted(m.get('invalidated_conclusions',[]))!=inv_lists.get(str(ep)): v0879_match=False
        sample={
          'symbol_physician_epoch0':idx_real.query(symbol='physician',epoch=0),
          'symbol_anglerfish_fact_epoch0':idx_real.query(symbol='book_mentions_anglerfish',epoch=0),
          'rules_epoch1_count':len(idx_real.query(kind='Rule',epoch=1)),
          'neighbors_out_physician':idx_real.neighbors('conclusion:physician_question','out'),
          'neighbors_in_physician_rule':idx_real.neighbors('rule:lex_physician_doctor','in'),
        }
        metrics_v={'structures':stats,'validate':val,'v0879_match':v0879_match,
                   'active_counts':active_counts,'invalidated':inv_lists,'sample_queries':sample,
                   'event_chain_ok':chain_ok,'root_hash':last}
        ledger_append({'kind':'index_validation','label':'real_atomstore','version':'dlm_v0.0880','timestamp':now(),
                       'metrics':metrics_v,'s1_used':False,'model_loaded':False})
        print('VALIDATE',val,'structures',stats,'v0879_match',v0879_match,flush=True)
        bm=synthetic_bench()
        ledger_append({'kind':'index_benchmark','label':'synthetic_12000','version':'dlm_v0.0880','timestamp':now(),
                       'metrics':bm,'s1_used':False,'model_loaded':False})
        print('BENCH',{k:v for k,v in bm.items() if k!='structures'},flush=True)
        par_rows=dlm_parity(idx_real)
        prev_probes={}
        for ep,lab in labels.items():
            m=prev_epochs[lab]['metrics']
            prev_probes[ep]={r['id']:r['answer_asserted'] for r in m.get('probe_rows',[])}
        matched=0; total=0; detail=[]
        for row in par_rows:
            ep=row['epoch']; cur={r['id']:r['answer_asserted'] for r in row['probes']}
            for pid,val_assert in cur.items():
                total+=1
                if prev_probes.get(ep,{}).get(pid)==val_assert: matched+=1
            detail.append({'epoch':ep,'active_facts':row['active_facts'],'active_rules':row['active_rules'],
                           'rules_applied':row['rules_applied'],'asserts':cur})
        ledger_append({'kind':'index_dlm_parity','label':'dlm_parity','version':'dlm_v0.0880','timestamp':now(),
                       'metrics':{'matched':matched,'total':total,'rows':detail},'s1_used':False,'model_loaded':False})
        print('PARITY',matched,'/',total,flush=True)
        ledger_append({'kind':'index_summary','label':'summary','version':'dlm_v0.0880','timestamp':now(),
            'metrics':{'index_structures':len(stats),'validation_ok':val['ok'],'v0879_match':v0879_match,
                       'synthetic_matched':bm['matched'],'synthetic_Q':bm['Q'],'index_faster':bm['index_faster'],
                       'index_ms':bm['index_ms'],'linear_ms':bm['linear_ms'],'dlm_parity_matched':matched,
                       'dlm_parity_total':total,'s1_used':False,'model_loaded':False}})
    rows,checks,report,js,val,bench,par,summary=check_and_report()
    manifest={'version':'dlm_v0.0880','gate':'G-DLM-ATOMSTORE-INDEX-0880',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_atomstore_index_0880.py'),
        'event_log_sha256':sha(EVENTS),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'atomstore_index_0880_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_atomstore_index_0880.py'),
        manifest['event_log_sha256']==sha(EVENTS),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0880','gate':'G-DLM-ATOMSTORE-INDEX-0880','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'atomstore_index_0880_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('IDX0880 checks',sum(1 for vv in checks.values() if vv is True),'/',len(checks),'fails',[k for k,vv in checks.items() if not vv])
    print('IDX0880 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-ATOMSTORE-INDEX-0880','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
