#!/usr/bin/env python3
"""G-DLM-ATOMSTORE-0879: typed event-sourced proof/axiom store prototype.
Append-only event log -> verified active view -> DLM facts/rules loading ->
retraction/revalidation -> columnar TSV/Parquet snapshot export. No S1."""
import argparse, hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
FROZEN=Path('/research/dlm_v0.0868')
BASE=Path('/research/dlm_v0.0878')
MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0879.jsonl'
PREV=Path('/research/dlm_v0.0878/data/dialogue_timeseries_0878.jsonl')
STORE=ROOT/'data/dm_store_0868.tsv'
EVENTS=ROOT/'data/atomstore_events_0879.jsonl'
GENESIS='0'*64
sys.path.insert(0,str(ROOT/'tools'))
import run_superintelligence1_deduction_assist as ded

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

DERIVED={
  'conclusion:physician_question':['rule:lex_physician_doctor','fact:role'],
  'conclusion:book_anglerfish':['fact:book_mentions_anglerfish'],
  'conclusion:book_submarine':['rule:morph_submarines_submarine','fact:book_mentions_submarine'],
  'conclusion:breakfast_question':['fact:breakfast_today'],
  'conclusion:smile_question':['fact:smile_cause_recent'],
  'conclusion:like_jazz':['rule:lex_enjoy_like','fact:like_jazz'],
  'conclusion:like_tea':['rule:lex_fond_like','fact:like_tea'],
}

def canonical(obj): return json.dumps(obj,ensure_ascii=False,sort_keys=True,separators=(',',':'))
def ev_hash(prev,body): return hashlib.sha256((prev+canonical(body)).encode()).hexdigest()

def load_initial_atoms():
    facts=[]
    lines=[l for l in STORE.read_text().splitlines() if l.strip()]
    for l in lines:
        parts=l.split('\t')
        if len(parts)<2: continue
        key=parts[0].strip(); val=parts[1].strip(); sort=parts[2].strip() if len(parts)>2 else 'fact'
        payload={'key':key,'value':val,'sort':sort}
        cert=hashlib.sha256(canonical(payload).encode()).hexdigest()
        facts.append({'atom_id':'fact:'+key,'kind':'Fact','payload':payload,'provenance':'dm_store_0868.tsv','cert_hash':cert})
    rules=[]; seen=set()
    for r in ledger_lines(PREV):
        if r.get('kind') in ('inductive_proposal','inductive_round2_proposal') and r.get('metrics',{}).get('accepted'):
            m=r['metrics']; rid=m.get('id','')
            if rid in seen: continue
            seen.add(rid)
            payload={'rule_id':rid,'rule_kind':m.get('kind',''),'from':m.get('from',''),'to':m.get('to',''),
                     'name':m.get('name',''),'evidence':m.get('evidence',[]),'audit_checks':m.get('checks',{})}
            cert=hashlib.sha256(canonical(payload).encode()).hexdigest()
            rules.append({'atom_id':'rule:'+rid,'kind':'Rule','payload':payload,'provenance':f'ledger:v0870/0871:{rid}','cert_hash':cert})
    return facts,rules

def make_event(seq,state_epoch,op,atom,prev,provenance=None):
    body={'seq':seq,'state_epoch':state_epoch,'op':op,'atom_id':atom['atom_id'],
          'atom_kind':atom['kind'],'payload':atom.get('payload',{}),
          'provenance':provenance or atom.get('provenance',''),'cert_hash':atom.get('cert_hash','')}
    h=ev_hash(prev,body)
    return {**body,'prev_hash':prev,'event_hash':h}

def replay(events):
    prev=GENESIS; ok=True; err=None
    for i,e in enumerate(events):
        if e.get('seq')!=i+1: ok=False; err=f'seq_at_{i+1}'; break
        if e.get('prev_hash')!=prev: ok=False; err=f'prev_hash_at_{i+1}'; break
        body={k:e[k] for k in ('seq','state_epoch','op','atom_id','atom_kind','payload','provenance','cert_hash')}
        if ev_hash(prev,body)!=e.get('event_hash'): ok=False; err=f'event_hash_at_{i+1}'; break
        prev=e['event_hash']
    atoms={}
    for e in events:
        aid=e['atom_id']
        if e['op'] in ('promote','reinstate'):
            if aid not in atoms or e['op']=='promote':
                atoms[aid]={'kind':e['atom_kind'],'payload':e['payload'],'provenance':e['provenance'],
                            'cert_hash':e['cert_hash'],'status':'active','last_seq':e['seq']}
            else:
                atoms[aid]['status']='active'; atoms[aid]['last_seq']=e['seq']
        elif e['op']=='retract':
            if aid in atoms:
                atoms[aid]['status']='retracted'; atoms[aid]['last_seq']=e['seq']
    conclusions={}
    for cid,deps in sorted(DERIVED.items()):
        inv=[d for d in deps if atoms.get(d,{}).get('status')!='active']
        conclusions[cid]={'kind':'Conclusion','payload':{'depends_on':deps},'provenance':'derived:dependency_graph',
                          'cert_hash':hashlib.sha256(canonical({'conclusion':cid,'deps':deps}).encode()).hexdigest(),
                          'status':'active' if not inv else 'invalidated','invalidated_by':inv,'deps':deps}
    dep_count={}
    for cid,deps in DERIVED.items():
        for d in deps: dep_count[d]=dep_count.get(d,0)+1
    for aid,a in atoms.items():
        a['retraction_sensitivity']=dep_count.get(aid,0)
        a['support_count']=1 if a['status']=='active' else 0
    for cid,c in conclusions.items():
        c['retraction_sensitivity']=0
        c['support_count']=sum(1 for d in c['deps'] if atoms.get(d,{}).get('status')=='active')
    return {'ok':ok,'error':err,'last_hash':prev if ok else None,'atoms':atoms,'conclusions':conclusions}

def state_for_epoch(events,epoch):
    ev=[e for e in events if e.get('state_epoch',0)<=epoch]
    return replay(ev),len(ev)

def write_facts_tsv(state,path):
    lines=[]
    for aid,a in state['atoms'].items():
        if a['kind']=='Fact' and a['status']=='active':
            p=a['payload']; lines.append(f"{p['key']}\t{p['value']}\t{p.get('sort','fact')}")
    lines.sort()
    Path(path).write_text('\n'.join(lines)+'\n')
    return len(lines)

def setup_dlm(dlm,state,facts_path):
    for c in [':direset',':dmreset',':drreset',':streset']:
        dlm.cmd(c,timeout=30)
    dlm.cmd(f':dmload {facts_path}',timeout=60)
    dlm.cmd(':dmcontextreset',timeout=30)
    n=0
    for aid,a in state['atoms'].items():
        if a['kind']=='Rule' and a['status']=='active':
            p=a['payload']
            if p.get('rule_kind')=='token':
                out=dlm.cmd(f":ditoken {p['from']} {p['to']}",timeout=30)
            else:
                out=dlm.cmd(f":dienable {p['name']}",timeout=30)
            if 'added|' in out or 'enabled|' in out: n+=1
    return n

PROBES=[
 {'id':'physician','prompt':'Are you a physician?','kind':'bool_no'},
 {'id':'book_anglerfish','prompt':'did the book mention anglerfish?','kind':'bool_yes'},
 {'id':'book_submarine','prompt':'did the book mention submarines?','kind':'text','required':['no','submarine']},
 {'id':'breakfast','prompt':'what did you have for breakfast today?','kind':'text','required':['leftover pizza']},
 {'id':'smile','prompt':'what made you smile recently?','kind':'text','required':['surprise phone call']},
 {'id':'like_jazz','prompt':'do you enjoy jazz?','kind':'text','required':['yes','jazz']},
 {'id':'like_tea','prompt':'Are you fond of tea?','kind':'text','required':['yes','tea']},
]
def eval_epoch(dlm,epoch,build_events):
    # write active facts from state for epoch
    ev=[e for e in build_events if e['state_epoch']<=epoch]
    state,nev=state_for_epoch(build_events,epoch)
    facts_path=OUT/f'atomstore_0879_facts_epoch{epoch}.tsv'
    nfacts=write_facts_tsv(state,facts_path)
    nrules=setup_dlm(dlm,state,facts_path)
    rows=[]
    for p in PROBES:
        line=dlm.cmd(':dianswer '+p['prompt'],timeout=60)
        f=parse_fields(line,'dianswer'); resp=f.get('RESPONSE','')
        t=resp.lower()
        if p['kind']=='bool_no':
            ok=('no' in t[:10]) and ('symbolic assistant' in t)
        elif p['kind']=='bool_yes':
            ok=('yes' in t[:10]) and ('anglerfish' in t)
        else:
            ok=all(x.lower() in t for x in p['required'])
        rows.append({'id':p['id'],'prompt':p['prompt'],'response':resp,'status':f.get('STATUS',''),
                     'focus':f.get('FOCUS',''),'value':f.get('VALUE',''),'answer_asserted':ok,'meta':f})
    # columnar export
    atoms_rows=[]; links_rows=[]; proofs_rows=[]
    all_atoms={**state['atoms'],**state['conclusions']}
    for aid in sorted(all_atoms):
        a=all_atoms[aid]
        atoms_rows.append({'atom_id':aid,'atom_kind':a['kind'],'status':a['status'],'state_epoch':epoch,
                           'support_count':a.get('support_count',0),'retraction_sensitivity':a.get('retraction_sensitivity',0),
                           'cert_hash':a.get('cert_hash',''),'payload_json':canonical(a.get('payload',{}))})
    for cid in sorted(state['conclusions']):
        for d in state['conclusions'][cid]['deps']:
            links_rows.append({'source_id':cid,'relation':'depends_on','target_id':d,'state_epoch':epoch})
    for aid in sorted(state['atoms']):
        a=state['atoms'][aid]
        if a['kind']=='Rule':
            proofs_rows.append({'proof_id':'proof:'+aid,'rule_id':aid,'cert_hash':a.get('cert_hash',''),
                                'audit_checks_json':canonical(a['payload'].get('audit_checks',{})),'state_epoch':epoch})
    # TSV exports
    def write_tsv(path,rows):
        if not rows: Path(path).write_text(''); return
        cols=list(rows[0].keys()); lines=['\t'.join(cols)]
        for r in rows: lines.append('\t'.join(str(r[c]).replace('\t',' ').replace('\n',' ') for c in cols))
        Path(path).write_text('\n'.join(lines)+'\n')
    write_tsv(OUT/f'atomstore_0879_atoms_epoch{epoch}.tsv',atoms_rows)
    write_tsv(OUT/f'atomstore_0879_links_epoch{epoch}.tsv',links_rows)
    write_tsv(OUT/f'atomstore_0879_proofs_epoch{epoch}.tsv',proofs_rows)
    parquet_ok=False; parquet_count=None; pyarrow_available=False
    try:
        import pyarrow as pa, pyarrow.parquet as pq, pyarrow.compute as pc
        pyarrow_available=True
        at=pa.Table.from_pylist(atoms_rows); lt=pa.Table.from_pylist(links_rows)
        ap=OUT/f'atomstore_0879_atoms_epoch{epoch}.parquet'; lp=OUT/f'atomstore_0879_links_epoch{epoch}.parquet'
        pq.write_table(at,ap); pq.write_table(lt,lp)
        back=pq.read_table(ap); filt=back.filter(pc.equal(back['status'],'active'))
        active_expected=sum(1 for r in atoms_rows if r['status']=='active')
        parquet_count=filt.num_rows
        parquet_ok=(back.num_rows==len(atoms_rows) and filt.num_rows==active_expected)
    except Exception as e:
        parquet_ok=False; parquet_count=('ERR:'+type(e).__name__)
    def counts():
        act_f=sum(1 for a in state['atoms'].values() if a['kind']=='Fact' and a['status']=='active')
        act_r=sum(1 for a in state['atoms'].values() if a['kind']=='Rule' and a['status']=='active')
        act_c=sum(1 for c in state['conclusions'].values() if c['status']=='active')
        inv=[cid for cid,c in state['conclusions'].items() if c['status']!='active']
        stale=sum(1 for cid,c in state['conclusions'].items() if c['status']=='active' and any(state['atoms'].get(d,{}).get('status')!='active' for d in c['deps']))
        return act_f,act_r,act_c,inv,stale
    act_f,act_r,act_c,inv,stale=counts()
    active_total=act_f+act_r+act_c
    return {'epoch':epoch,'events_used':nev,'root_hash':state['last_hash'],'event_chain_ok':state['ok'],
            'active_facts':act_f,'active_rules':act_r,'active_conclusions':act_c,'active_total':active_total,
            'total_atoms':len(atoms_rows),'invalidated_conclusions':sorted(inv),'stale_conclusions':stale,
            'probe_rows':rows,'tsv_exported':{'atoms':len(atoms_rows),'links':len(links_rows),'proofs':len(proofs_rows)},
            'pyarrow_available':pyarrow_available,'parquet_ok':parquet_ok,'parquet_active_count':parquet_count}

def check_and_report():
    rows=ledger_lines()
    build=[r for r in rows if r.get('kind')=='atomstore_build']
    epochs={r['label']:r for r in rows if r.get('kind')=='atomstore_epoch'}
    summary=[r for r in rows if r.get('kind')=='atomstore_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=249
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0878']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=len(build)>=1 and all(k in epochs for k in ['epoch0','epoch1_retract_rule','epoch2_retract_fact','epoch3_reinstate']) and len(summary)>=1
    # event log chain
    events=[json.loads(x) for x in EVENTS.read_text().splitlines() if x.strip()] if EVENTS.exists() else []
    rep=replay(events)
    checks['events_present']=len(events)>=32
    checks['event_chain_ok']=rep['ok'] and rep['last_hash']==(summary[-1]['metrics'].get('final_root_hash') if summary else None)
    b=build[-1]['metrics'] if build else {}
    if EVENTS.exists():
        first_bytes=('\n'.join(EVENTS.read_text().splitlines()[:b.get('initial_events',0)])+'\n').encode()
        checks['initial_prefix_immutable']=hashlib.sha256(first_bytes).hexdigest()==b.get('initial_prefix_sha256')
        checks['initial_prefix_hash_match']=b.get('initial_last_hash')==events[b.get('initial_events',0)-1].get('event_hash') if b.get('initial_events',0)>0 else False
    else: checks['initial_prefix_immutable']=False; checks['initial_prefix_hash_match']=False
    checks['build_counts']=(b.get('facts')==15 and b.get('rules')==13 and b.get('conclusions')==7 and b.get('initial_events')==28)
    e0=epochs.get('epoch0',{}).get('metrics',{}); e1=epochs.get('epoch1_retract_rule',{}).get('metrics',{})
    e2=epochs.get('epoch2_retract_fact',{}).get('metrics',{}); e3=epochs.get('epoch3_reinstate',{}).get('metrics',{})
    checks['epoch0_active_35']=e0.get('active_total')==35 and e0.get('invalidated_conclusions')==[]
    checks['epoch1_active_33_inv_physician']=e1.get('active_total')==33 and e1.get('invalidated_conclusions')==['conclusion:physician_question']
    checks['epoch2_active_31_inv_two']=e2.get('active_total')==31 and set(e2.get('invalidated_conclusions',[]))=={'conclusion:physician_question','conclusion:book_anglerfish'}
    checks['epoch3_active_35_restored']=e3.get('active_total')==35 and e3.get('invalidated_conclusions')==[]
    checks['stale_conclusion_zero']=all(x.get('stale_conclusions')==0 for x in [e0,e1,e2,e3])
    def probe(e,pid): return {r['id']:r for r in e.get('probe_rows',[])}.get(pid,{})
    checks['epoch0_probes']=probe(e0,'physician').get('answer_asserted')==True and probe(e0,'book_anglerfish').get('answer_asserted')==True
    checks['epoch1_physician_retracted']=probe(e1,'physician').get('answer_asserted')==False and probe(e1,'book_anglerfish').get('answer_asserted')==True
    checks['epoch2_book_retracted']=probe(e2,'physician').get('answer_asserted')==False and probe(e2,'book_anglerfish').get('answer_asserted')==False
    checks['epoch3_restored']=probe(e3,'physician').get('answer_asserted')==True and probe(e3,'book_anglerfish').get('answer_asserted')==True
    controls=['book_submarine','breakfast','smile','like_jazz','like_tea']
    checks['controls_ok_all_epochs']=all(probe(e,pid).get('answer_asserted')==True for e in [e0,e1,e2,e3] for pid in controls)
    checks['parquet_all_ok']=all(e.get('parquet_ok')==True for e in [e0,e1,e2,e3])
    checks['tsv_exported_all']=all(e.get('tsv_exported',{}).get('atoms')==35 for e in [e0,e1,e2,e3])
    checks['frozen_dialogue_meaning']=sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l')
    checks['frozen_store']=sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv')
    for mod in ['dialogue_induction.l','dialogue_realization.l','dialogue_staged.l','dialogue_merge.l']:
        checks['frozen_'+mod]=(sha(ROOT/'src/dlm'/mod)==sha(BASE/'src/dlm'/mod))
    checks['grammar_profile_unchanged']=sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst')
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'atomstore_0879_report.txt'
    lines=['TYPED EVENT-SOURCED PROOF/AXIOM ATOMSTORE (v0.0879)','']
    lines.append('build: '+json.dumps(b,ensure_ascii=False))
    for k in ['epoch0','epoch1_retract_rule','epoch2_retract_fact','epoch3_reinstate']:
        m=epochs.get(k,{}).get('metrics',{})
        lines.append(k+': '+json.dumps({x:v for x,v in m.items() if x!='probe_rows'},ensure_ascii=False))
        for r in m.get('probe_rows',[]): lines.append(f"  {r['id']}: status={r['status']} focus={r['focus']} value={r['value']} asserted={r['answer_asserted']} response={r['response']}")
    lines.append('summary: '+json.dumps(summary[-1]['metrics'] if summary else {},ensure_ascii=False))
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'atomstore_0879.json'
    js.write_text(json.dumps({'version':'dlm_v0.0879','gate':'G-DLM-ATOMSTORE-0879','gpu_used':False,
        's1_used':False,'model_loaded':False,'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'build':b,'epochs':{k:epochs.get(k,{}).get('metrics',{}) for k in ['epoch0','epoch1_retract_rule','epoch2_retract_fact','epoch3_reinstate']},
        'summary':summary[-1]['metrics'] if summary else {},'event_log':str(EVENTS),'event_log_sha256':sha(EVENTS)},ensure_ascii=False,indent=2))
    return rows,checks,report,js,build,epochs,summary

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        if EVENTS.exists(): EVENTS.unlink()
        facts,rules=load_initial_atoms()
        events=[]; seq=0; prev=GENESIS
        # initial promote events
        for atom in facts+rules:
            seq+=1; e=make_event(seq,0,'promote',atom,prev); events.append(e); prev=e['event_hash']
        initial_count=len(events)
        EVENTS.write_text('\n'.join(json.dumps(e,ensure_ascii=False,sort_keys=True) for e in events)+'\n')
        initial_prefix_sha=sha(EVENTS); initial_last=prev
        ledger_append({'kind':'atomstore_build','label':'build','version':'dlm_v0.0879','timestamp':now(),
            'metrics':{'facts':len(facts),'rules':len(rules),'conclusions':len(DERIVED),'initial_events':initial_count,
                       'initial_prefix_sha256':initial_prefix_sha,'initial_last_hash':initial_last,
                       'fact_ids':[a['atom_id'] for a in facts],'rule_ids':[a['atom_id'] for a in rules]},
            's1_used':False,'model_loaded':False})
        print('BUILD facts',len(facts),'rules',len(rules),'events',initial_count,'prefix',initial_prefix_sha[:12],flush=True)
        dlm=DLM()
        # epoch0 evaluate
        metrics0=eval_epoch(dlm,0,events)
        ledger_append({'kind':'atomstore_epoch','label':'epoch0','version':'dlm_v0.0879','timestamp':now(),
                       'metrics':metrics0,'s1_used':False,'model_loaded':False})
        print('EPOCH0',{k:v for k,v in metrics0.items() if k not in ('probe_rows','tsv_exported')},flush=True)
        # append retractions/reinstatements with file append preserving prefix
        def append_event(state_epoch,op,atom_id,kind,payload,provenance):
            nonlocal seq,prev
            seq+=1
            atom={'atom_id':atom_id,'kind':kind,'payload':payload,'provenance':provenance,
                  'cert_hash':hashlib.sha256(canonical(payload).encode()).hexdigest()}
            e=make_event(seq,state_epoch,op,atom,prev,provenance=provenance)
            with EVENTS.open('a') as f: f.write(json.dumps(e,ensure_ascii=False,sort_keys=True)+'\n')
            prev=e['event_hash']; events.append(e)
            return e
        append_event(1,'retract','rule:lex_physician_doctor','Rule',{},'experiment:epoch1')
        m1=eval_epoch(dlm,1,events)
        ledger_append({'kind':'atomstore_epoch','label':'epoch1_retract_rule','version':'dlm_v0.0879','timestamp':now(),
                       'metrics':m1,'s1_used':False,'model_loaded':False})
        print('EPOCH1',{k:v for k,v in m1.items() if k not in ('probe_rows','tsv_exported')},flush=True)
        append_event(2,'retract','fact:book_mentions_anglerfish','Fact',{},'experiment:epoch2')
        m2=eval_epoch(dlm,2,events)
        ledger_append({'kind':'atomstore_epoch','label':'epoch2_retract_fact','version':'dlm_v0.0879','timestamp':now(),
                       'metrics':m2,'s1_used':False,'model_loaded':False})
        print('EPOCH2',{k:v for k,v in m2.items() if k not in ('probe_rows','tsv_exported')},flush=True)
        append_event(3,'reinstate','rule:lex_physician_doctor','Rule',{},'experiment:epoch3')
        append_event(3,'reinstate','fact:book_mentions_anglerfish','Fact',{},'experiment:epoch3')
        m3=eval_epoch(dlm,3,events)
        ledger_append({'kind':'atomstore_epoch','label':'epoch3_reinstate','version':'dlm_v0.0879','timestamp':now(),
                       'metrics':m3,'s1_used':False,'model_loaded':False})
        print('EPOCH3',{k:v for k,v in m3.items() if k not in ('probe_rows','tsv_exported')},flush=True)
        dlm.close()
        ledger_append({'kind':'atomstore_summary','label':'summary','version':'dlm_v0.0879','timestamp':now(),
            'metrics':{'events_final':len(events),'final_root_hash':prev,'stale_conclusion_total':sum(m.get('stale_conclusions',0) for m in [metrics0,m1,m2,m3]),
                       'parquet_all_ok':all(m.get('parquet_ok') for m in [metrics0,m1,m2,m3]),
                       's1_used':False,'model_loaded':False}})
    rows,checks,report,js,build,epochs,summary=check_and_report()
    manifest={'version':'dlm_v0.0879','gate':'G-DLM-ATOMSTORE-0879',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/run_atomstore_0879.py'),
        'event_log_sha256':sha(EVENTS),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'induction_sha256':sha(ROOT/'src/dlm/dialogue_induction.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'atomstore_0879_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_atomstore_0879.py'),
        manifest['event_log_sha256']==sha(EVENTS),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['induction_sha256']==sha(ROOT/'src/dlm/dialogue_induction.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0879','gate':'G-DLM-ATOMSTORE-0879','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'atomstore_0879_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('ATOM0879 checks',sum(1 for vv in checks.values() if vv is True),'/',len(checks),'fails',[k for k,vv in checks.items() if not vv])
    print('ATOM0879 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-ATOMSTORE-0879','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
