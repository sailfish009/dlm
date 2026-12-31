#!/usr/bin/env python3
"""G-DLM-VASTITAS-INGEST-0883: read-only ingestion of /research/Vastitas
docs/examples/status mentions into a typed event-sourced corpus atomstore."""
import argparse, hashlib, json, os, re, sys, time
from collections import defaultdict
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
FROZEN=Path('/research/dlm_v0.0868'); BASE=Path('/research/dlm_v0.0882')
VAST=Path('/research/Vastitas')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0883.jsonl'
PREV=Path('/research/dlm_v0.0882/data/dialogue_timeseries_0882.jsonl')
EVENTS=ROOT/'data/vastitas_atomstore_events_0883.jsonl'
STORE=ROOT/'data/dm_store_0868.tsv'
GENESIS='0'*64
def sha_bytes(b): return hashlib.sha256(b).hexdigest()
def sha(p): return sha_bytes(Path(p).read_bytes())
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())
def ledger_lines(p=LEDGER): return [json.loads(x) for x in Path(p).read_text().splitlines() if x.strip()] if Path(p).exists() else []
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
def canonical(o): return json.dumps(o,ensure_ascii=False,sort_keys=True,separators=(',',':'))
def ev_hash(prev,body): return sha_bytes((prev+canonical(body)).encode())
STOP=set('the a an is are am was were do does did you your i me my we us our to of in on at for and or it this that these those what where when who whom whose which why how can could will would have has had please really very just not no yes if so well oh ok okay with as but then too from'.split())
def tokenize(s):
    return [w for w in re.findall(r'[a-z0-9]+',s.lower()) if w not in STOP]

def extract_atoms():
    atoms=[]; links=[]
    docs=[]
    for rel in sorted([str(p.relative_to(VAST)) for p in (VAST/'docs/language').glob('*.md')] +
                      [str(p.relative_to(VAST)) for p in (VAST/'docs/spec').glob('*.md')] +
                      ['docs/verification.md']):
        p=VAST/rel; txt=p.read_text(); lines=txt.splitlines()
        title=''
        for l in lines:
            if l.startswith('# '): title=l[2:].strip(); break
        payload={'path':rel,'title':title,'lines':len(lines),'headings':sum(1 for l in lines if l.startswith('#')),
                 'sha256':sha(p)}
        atoms.append({'atom_id':'doc:'+rel,'atom_kind':'Doc','payload':payload,'provenance':rel,'cert_hash':payload['sha256']})
        docs.append(rel)
    examples=[]
    for p in sorted((VAST/'examples').rglob('*.vast')):
        rel=str(p.relative_to(VAST)); txt=p.read_text(); lines=txt.splitlines()
        parts=Path(rel).parts  # examples, ...
        category='/'.join(parts[1:3]) if len(parts)>=3 else (parts[1] if len(parts)>1 else '')
        payload={'path':rel,'category':category,'lines':len(lines),
                 'fn_count':len(re.findall(r'(?m)^\s*fn\s+',txt)),
                 'has_main':bool(re.search(r'(?m)^\s*fn\s+main\s*\(',txt)),
                 'use_count':len(re.findall(r'(?m)^\s*use\s+',txt)),
                 'content_tokens':sorted(set(tokenize(txt))),
                 'sha256':sha(p)}
        atoms.append({'atom_id':'example:'+rel,'atom_kind':'Example','payload':payload,'provenance':rel,'cert_hash':payload['sha256']})
        examples.append(rel)
    # status occurrences in docs/verification.md
    labels=['Proved (oracle)','Proved (bridge)','Tested','Planned']
    vpath=VAST/'docs/verification.md'; vtxt=vpath.read_text(); vlines=vtxt.splitlines()
    status_atoms=[]
    for li,line in enumerate(vlines,1):
        for label in labels:
            for m in re.finditer(re.escape(label),line):
                col=m.start()+1
                payload={'status':label,'file':'docs/verification.md','line':li,'col':col,
                         'excerpt':line.strip()[:240]}
                aid=f"status:docs/verification.md:{li}:{col}:{label.replace(' ','_').replace('(','').replace(')','')}"
                atoms.append({'atom_id':aid,'atom_kind':'StatusMention','payload':payload,
                              'provenance':'docs/verification.md','cert_hash':sha_bytes(canonical(payload).encode())})
                links.append((aid,'in_doc','doc:docs/verification.md'))
                status_atoms.append(aid)
    # map examples to language docs by category keywords
    docmap={
      'expressions':'docs/language/expressions.md','functions':'docs/language/functions.md',
      'function-values':'docs/language/functions.md','statements':'docs/language/statements.md',
      'geometric-types':'docs/language/geometric-types.md','geometry':'docs/language/geometric-types.md',
      'types':'docs/language/types.md','abstract-types':'docs/language/types.md',
      'lexical-structure':'docs/language/lexical-structure.md',
      'edit-authority':'docs/language/edit-authority.md','authority':'docs/language/edit-authority.md',
      'frames':'docs/language/frames.md','physical-dimensions':'docs/language/physical-dimensions.md',
      'gluing':'docs/language/gluing.md','smooth-geometry':'docs/language/smooth-declarations.md',
      'smooth':'docs/language/smooth-declarations.md','spectral':'docs/language/spectral-observations.md',
      'physical-models':'docs/language/physical-models.md','modules':'docs/language/modules.md',
      'programs':'docs/language/programs.md','limits':'docs/language/limits.md',
    }
    ex_links=0
    for ex in examples:
        cat_parts=Path(ex).parts
        segs=cat_parts[1:]
        target=None
        for seg in reversed(segs):
            if seg in docmap:
                t='doc:'+docmap[seg]
                if t in {a['atom_id'] for a in atoms}: target=t; break
        if target:
            links.append(('example:'+ex,'example_of',target)); ex_links+=1
    return atoms,links,docs,examples,status_atoms,ex_links

def write_events(atoms):
    events=[]; prev=GENESIS; seq=0
    for a in atoms:
        seq+=1
        body={'seq':seq,'state_epoch':0,'op':'promote','atom_id':a['atom_id'],'atom_kind':a['atom_kind'],
              'payload':a['payload'],'provenance':a['provenance'],'cert_hash':a['cert_hash']}
        h=ev_hash(prev,body); events.append({**body,'prev_hash':prev,'event_hash':h}); prev=h
    EVENTS.write_text('\n'.join(json.dumps(e,ensure_ascii=False,sort_keys=True) for e in events)+'\n')
    return events,prev

def verify_events(events):
    prev=GENESIS
    for i,e in enumerate(events):
        if e.get('seq')!=i+1: return False,f'seq:{i+1}'
        if e.get('prev_hash')!=prev: return False,f'prev:{i+1}'
        body={k:e[k] for k in ('seq','state_epoch','op','atom_id','atom_kind','payload','provenance','cert_hash')}
        if ev_hash(prev,body)!=e.get('event_hash'): return False,f'hash:{i+1}'
        prev=e['event_hash']
    return True,prev

class CorpusIndex:
    def __init__(self,atoms,links):
        self.atoms={a['atom_id']:a for a in atoms}; self.links=list(links)
        self.by_kind=defaultdict(set); self.by_category=defaultdict(set); self.by_status=defaultdict(set)
        self.by_doc=defaultdict(set); self.by_token=defaultdict(set)
        self.outgoing=defaultdict(set); self.incoming=defaultdict(set)
        for aid,a in self.atoms.items():
            p=a['payload']; self.by_kind[a['atom_kind']].add(aid)
            if a['atom_kind']=='Example' and p.get('category'): self.by_category[p['category']].add(aid)
            if a['atom_kind']=='StatusMention': self.by_status[p['status']].add(aid)
            for t in self._tokens(aid): self.by_token[t].add(aid)
        for s,rel,t in self.links:
            self.outgoing[s].add((rel,t)); self.incoming[t].add((rel,s))
            if t.startswith('doc:'): self.by_doc[t].add(s)
    def _tokens(self,aid):
        a=self.atoms[aid]; p=a['payload']; raw=[aid,a['atom_kind'],p.get('path',''),p.get('title',''),p.get('category',''),
            p.get('status',''),p.get('excerpt','')]
        toks=set()
        for s in raw:
            for t in tokenize(str(s)): toks.add(t)
        for t in p.get('content_tokens',[]): toks.add(str(t))
        return toks
    def query(self,kind=None,category=None,status=None,token=None,doc=None):
        sets=[]
        if kind is not None: sets.append(set(self.by_kind.get(kind,set())))
        if category is not None: sets.append(set(self.by_category.get(category,set())))
        if status is not None: sets.append(set(self.by_status.get(status,set())))
        if token is not None: sets.append(set(self.by_token.get(token,set())))
        if doc is not None: sets.append(set(self.by_doc.get(doc,set())))
        if not sets: return []
        out=sets[0]
        for s in sets[1:]: out &= s
        return sorted(out)
    def naive_query(self,kind=None,category=None,status=None,token=None,doc=None):
        out=[]
        doc_sources=self.by_doc.get(doc,set()) if doc is not None else None
        for aid in sorted(self.atoms):
            a=self.atoms[aid]; p=a['payload']
            if kind is not None and a['atom_kind']!=kind: continue
            if category is not None and p.get('category')!=category: continue
            if status is not None and p.get('status')!=status: continue
            if token is not None and token not in self._tokens(aid): continue
            if doc_sources is not None and aid not in doc_sources: continue
            out.append(aid)
        return out
    def validate(self):
        q=m=0
        for tok in sorted(self.by_token):
            q+=1
            if self.query(token=tok)==self.naive_query(token=tok): m+=1
        for kind in sorted(self.by_kind):
            q+=1
            if self.query(kind=kind)==self.naive_query(kind=kind): m+=1
        for cat in sorted(self.by_category):
            q+=1
            if self.query(category=cat)==self.naive_query(category=cat): m+=1
        for st in sorted(self.by_status):
            q+=1
            if self.query(status=st)==self.naive_query(status=st): m+=1
        for doc in sorted(self.by_doc):
            q+=1
            if self.query(doc=doc)==self.naive_query(doc=doc): m+=1
        return {'queries':q,'matched':m,'ok':q==m}

def qa_queries(idx):
    checks=[]
    def add(name,got,expected): checks.append({'id':name,'got':got,'expected':expected,'ok':got==expected})
    add('doc_language_count',len([d for d in idx.by_kind['Doc'] if d.startswith('doc:docs/language/')]),21)
    add('doc_spec_count',len([d for d in idx.by_kind['Doc'] if d.startswith('doc:docs/spec/')]),11)
    add('example_count',len(idx.by_kind['Example']),258)
    add('status_proved_oracle',len(idx.by_status['Proved (oracle)']),8)
    add('status_proved_bridge',len(idx.by_status['Proved (bridge)']),9)
    add('status_tested',len(idx.by_status['Tested']),9)
    add('status_planned',len(idx.by_status['Planned']),6)
    doc=idx.atoms['doc:docs/language/expressions.md']['payload']
    add('doc_expressions_title',doc.get('title'),'Expressions')
    add('examples_book_expressions',len(idx.query(kind='Example',category='book/expressions')),5)
    add('examples_has_main',sum(1 for aid in idx.by_kind['Example'] if idx.atoms[aid]['payload'].get('has_main')),172)
    add('examples_affine_token',len(idx.query(kind='Example',token='affine')),101)
    add('status_links_verification',len(idx.query(doc='doc:docs/verification.md',kind='StatusMention')),32)
    return checks

def export_tables(atoms,links):
    rows=[]
    for a in atoms:
        p=a['payload']
        rows.append({'atom_id':a['atom_id'],'atom_kind':a['atom_kind'],'category':p.get('category',''),
                     'status_label':p.get('status',''),'path':p.get('path',p.get('file','')),
                     'lines':p.get('lines',0),'cert_hash':a['cert_hash'],'payload_json':canonical(p)})
    links_rows=[{'source_id':s,'relation':r,'target_id':t} for s,r,t in links]
    def write_tsv(path,rs):
        if not rs: Path(path).write_text(''); return
        cols=list(rs[0].keys()); out=['\t'.join(cols)]
        for r in rs: out.append('\t'.join(str(r[c]).replace('\t',' ').replace('\n',' ') for c in cols))
        Path(path).write_text('\n'.join(out)+'\n')
    write_tsv(OUT/'vastitas_0883_atoms.tsv',rows); write_tsv(OUT/'vastitas_0883_links.tsv',links_rows)
    ok=False; ex_count=doc_count=0
    try:
        import pyarrow as pa, pyarrow.parquet as pq, pyarrow.compute as pc
        at=pa.Table.from_pylist(rows); lt=pa.Table.from_pylist(links_rows)
        ap=OUT/'vastitas_0883_atoms.parquet'; lp=OUT/'vastitas_0883_links.parquet'
        pq.write_table(at,ap); pq.write_table(lt,lp)
        back=pq.read_table(ap)
        ex=back.filter(pc.equal(back['atom_kind'],'Example')); dc=back.filter(pc.equal(back['atom_kind'],'Doc'))
        ex_count=ex.num_rows; doc_count=dc.num_rows
        ok=(back.num_rows==len(rows) and ex_count==258 and doc_count==33 and pq.read_table(lp).num_rows==len(links_rows))
    except Exception:
        ok=False
    return {'tsv_atoms':len(rows),'tsv_links':len(links_rows),'parquet_ok':ok,
            'parquet_example_count':ex_count,'parquet_doc_count':doc_count}

def check_and_report():
    rows=ledger_lines()
    ing=[r for r in rows if r.get('kind')=='vastitas_ingest']
    qa=[r for r in rows if r.get('kind')=='vastitas_qa']
    sm=[r for r in rows if r.get('kind')=='vastitas_summary']
    checks={}
    checks['ledger_exists']=LEDGER.exists() and len(rows)>=269
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0882']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['records_present']=len(ing)>=1 and len(qa)>=1 and len(sm)>=1
    i=ing[-1]['metrics'] if ing else {}; q=qa[-1]['metrics'] if qa else {}
    events=[json.loads(x) for x in EVENTS.read_text().splitlines() if x.strip()] if EVENTS.exists() else []
    ok,last=verify_events(events)
    checks['event_chain_ok']=ok and last==i.get('root_hash')
    checks['events_323']=len(events)==323 and i.get('total_atoms')==323
    checks['counts_33_258_32']=(i.get('doc_atoms')==33 and i.get('example_atoms')==258 and i.get('status_atoms')==32)
    checks['status_counts']=(i.get('status_counts')=={'Proved (oracle)':8,'Proved (bridge)':9,'Tested':9,'Planned':6})
    checks['cert_hashes_ok']=i.get('cert_hashes_ok')==True
    checks['parquet_ok']=i.get('parquet_ok')==True and i.get('parquet_example_count')==258 and i.get('parquet_doc_count')==33
    checks['qa_12']=q.get('matched')==12 and q.get('total')==12
    checks['index_validation_ok']=q.get('index_validate',{}).get('ok')==True
    checks['status_links_32']=i.get('status_links')==32
    checks['example_doc_links']=i.get('example_doc_links',0)>0
    checks['frozen_dialogue_meaning']=sha(ROOT/'src/dlm/dialogue_meaning.l')==sha(FROZEN/'src/dlm/dialogue_meaning.l')
    checks['frozen_store']=sha(STORE)==sha(FROZEN/'data/dm_store_0868.tsv')
    checks['frozen_event_log']=sha(ROOT/'data/atomstore_events_0879.jsonl')==sha(BASE/'data/atomstore_events_0879.jsonl')
    for mod in ['dialogue_induction.l','dialogue_realization.l','dialogue_staged.l','dialogue_merge.l']:
        checks['frozen_'+mod]=(sha(ROOT/'src/dlm'/mod)==sha(BASE/'src/dlm'/mod))
    checks['frozen_index_script']=sha(ROOT/'tools/run_atomstore_index_0880.py')==sha(BASE/'tools/run_atomstore_index_0880.py')
    checks['frozen_slicing_script']=sha(ROOT/'tools/run_slicing_cache_0881.py')==sha(BASE/'tools/run_slicing_cache_0881.py')
    checks['frozen_frames_script']=sha(ROOT/'tools/run_frames_0882.py')==sha(BASE/'tools/run_frames_0882.py')
    checks['grammar_profile_unchanged']=sha(ROOT/'channel_grammar.lst')==sha(FROZEN/'channel_grammar.lst')
    checks['s1_not_used']=(len(sm)>=1 and sm[-1]['metrics'].get('s1_used')==False and sm[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'vastitas_ingest_0883_report.txt'
    lines=['VASTITAS CORPUS/STATUS ATOMSTORE INGESTION (v0.0883; read-only)','']
    lines.append('ingest: '+json.dumps(i,ensure_ascii=False))
    lines.append('qa: '+json.dumps(q,ensure_ascii=False))
    lines.append('summary: '+json.dumps(sm[-1]['metrics'] if sm else {},ensure_ascii=False))
    lines.append('')
    for r in q.get('rows',[]): lines.append(f"{r['id']} got={r['got']} expected={r['expected']} ok={r['ok']}")
    report.write_text('\n'.join(lines)+'\n')
    js=OUT/'vastitas_ingest_0883.json'
    js.write_text(json.dumps({'version':'dlm_v0.0883','gate':'G-DLM-VASTITAS-INGEST-0883','gpu_used':False,
        's1_used':False,'model_loaded':False,'vst_repo':str(VAST),'ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),
        'ingest':i,'qa':q,'summary':sm[-1]['metrics'] if sm else {}},ensure_ascii=False,indent=2))
    return rows,checks,report,js,ing,qa,sm

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true')
    args=ap.parse_args(); t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        atoms,links,docs,examples,status_atoms,ex_links=extract_atoms()
        events,root=write_events(atoms)
        idx=CorpusIndex(atoms,links)
        val=idx.validate(); qa=qa_queries(idx)
        # cert hash checks
        cert_ok=True
        for a in atoms:
            if a['atom_kind'] in ('Doc','Example'):
                p=VAST/a['provenance']
                if not p.exists() or sha(p)!=a['cert_hash']: cert_ok=False
        status_counts={k:len(v) for k,v in sorted(idx.by_status.items())}
        exp=export_tables(atoms,links)
        ingest_m={'doc_atoms':len(docs),'example_atoms':len(examples),'status_atoms':len(status_atoms),
                  'total_atoms':len(atoms),'events':len(events),'root_hash':root,'event_log_sha256':sha(EVENTS),
                  'status_counts':status_counts,'status_links':len([l for l in links if l[1]=='in_doc']),
                  'example_doc_links':ex_links,'total_links':len(links),'cert_hashes_ok':cert_ok,
                  'parquet_ok':exp['parquet_ok'],'parquet_example_count':exp['parquet_example_count'],
                  'parquet_doc_count':exp['parquet_doc_count'],'tsv_atoms':exp['tsv_atoms'],'tsv_links':exp['tsv_links']}
        ledger_append({'kind':'vastitas_ingest','label':'corpus','version':'dlm_v0.0883','timestamp':now(),
                       'metrics':ingest_m,'s1_used':False,'model_loaded':False})
        qa_m={'queries':len(qa),'total':len(qa),'matched':sum(1 for x in qa if x['ok']),'rows':qa,'index_validate':val}
        ledger_append({'kind':'vastitas_qa','label':'queries','version':'dlm_v0.0883','timestamp':now(),
                       'metrics':qa_m,'s1_used':False,'model_loaded':False})
        print('INGEST',{k:v for k,v in ingest_m.items() if k not in ('status_counts',)},'status',status_counts,flush=True)
        print('QA',qa_m['matched'],'/',qa_m['queries'],'validate',val,flush=True)
        ledger_append({'kind':'vastitas_summary','label':'summary','version':'dlm_v0.0883','timestamp':now(),
            'metrics':{'total_atoms':len(atoms),'docs':len(docs),'examples':len(examples),'status_atoms':len(status_atoms),
                       'status_counts':status_counts,'qa_matched':qa_m['matched'],'qa_total':qa_m['queries'],
                       'cert_hashes_ok':cert_ok,'parquet_ok':exp['parquet_ok'],'s1_used':False,'model_loaded':False}})
    rows,checks,report,js,ing,qa,sm=check_and_report()
    manifest={'version':'dlm_v0.0883','gate':'G-DLM-VASTITAS-INGEST-0883',
        'ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),
        'source_sha256':sha(ROOT/'tools/ingest_vastitas_0883.py'),
        'event_log_sha256':sha(EVENTS),
        'vastitas_head':os.popen('git -C '+str(VAST)+' rev-parse HEAD').read().strip(),
        'vastitas_verification_sha256':sha(VAST/'docs/verification.md'),
        'dialogue_meaning_sha256':sha(ROOT/'src/dlm/dialogue_meaning.l'),
        'store_sha256':sha(STORE),'guide_list_sha256':sha(ROOT/'channel_guide.lst')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'vastitas_ingest_0883_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([
        manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),
        manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/ingest_vastitas_0883.py'),
        manifest['event_log_sha256']==sha(EVENTS),
        manifest['vastitas_verification_sha256']==sha(VAST/'docs/verification.md'),
        manifest['dialogue_meaning_sha256']==sha(ROOT/'src/dlm/dialogue_meaning.l'),
        manifest['store_sha256']==sha(STORE),manifest['guide_list_sha256']==sha(ROOT/'channel_guide.lst')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    ok=all(checks.values())
    audit={'version':'dlm_v0.0883','gate':'G-DLM-VASTITAS-INGEST-0883','checks':checks,
           'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},
           'manifest':manifest,'pass':ok}
    (OUT/'vastitas_ingest_0883_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('VAST0883 checks',sum(1 for vv in checks.values() if vv is True),'/',len(checks),'fails',[k for k,vv in checks.items() if not vv])
    print('VAST0883 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-VASTITAS-INGEST-0883','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__=='__main__': main()
