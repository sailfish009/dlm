#!/usr/bin/env python3
"""Superintelligence-1 referenced dataset small adapter + license/split manifest (v0830)."""
import hashlib, json, re, sys, time, urllib.request
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; DATA=ROOT/'data'
OUT_JSONL=DATA/'superintelligence_adapter_0830.jsonl'
OUT_MANIFEST=DATA/'superintelligence_adapter_0830_manifest.json'
OUT_LIC=DATA/'superintelligence_license_manifest_0830.json'

SOURCES=[
 {'name':'gsm8k','dataset':'openai/gsm8k','config':'main','splits':['train','test'],'n':{'train':10,'test':5},
  'qkey':'question','akey':'answer','allowed':True},
 {'name':'math_algebra','dataset':'EleutherAI/hendrycks_math','config':'algebra','splits':['train','test'],'n':{'train':6,'test':4},
  'qkey':'problem','akey':'solution','allowed':True},
 {'name':'arc_challenge','dataset':'allenai/ai2_arc','config':'ARC-Challenge','splits':['train','test'],'n':{'train':8,'test':4},
  'qkey':'question','akey':'answerKey','choices':True,'allowed':True},
 {'name':'sciq','dataset':'allenai/sciq','config':'default','splits':['train'],'n':{'train':0},
  'qkey':'question','akey':'correct_answer','allowed':False,'reason':'CC-BY-NC-3.0 noncommercial; excluded from default local mix'},
 {'name':'smoltalk2','dataset':'HuggingFaceTB/smoltalk2','config':'SFT','splits':['train'],'n':{'train':0},
  'qkey':'messages','akey':'messages','allowed':False,'reason':'no license tag on HF card; review required before use'},
]

def fetch_json(url,timeout=30):
    req=urllib.request.Request(url,headers={'User-Agent':'maru-dlm-adapter-0830/1.0'})
    with urllib.request.urlopen(req,timeout=timeout) as r:
        return json.loads(r.read().decode())

def sha_obj(o): return hashlib.sha256(json.dumps(o,sort_keys=True,separators=(',',':'),ensure_ascii=False).encode()).hexdigest()
def sha_text(s): return hashlib.sha256(s.encode()).hexdigest()

def build():
    license_manifest={'version':'dlm_v0.0830','generated':'2026-12-27','sources':[]}
    records=[]; sources_meta=[]
    for src in SOURCES:
        meta=fetch_json('https://huggingface.co/api/datasets/'+src['dataset'])
        lic=[t.split(':',1)[1] for t in meta.get('tags',[]) if t.startswith('license:')]
        lic=lic[0] if lic else None
        gated=bool(meta.get('gated')); private=bool(meta.get('private')); rev=meta.get('sha','')
        allowed=src['allowed'] and (lic in ('mit','cc-by-sa-4.0','cc-by-4.0','odc-by')) and not gated and not private
        entry={'name':src['name'],'dataset':src['dataset'],'config':src['config'],
               'license':lic,'gated':gated,'private':private,'revision':rev,
               'allowed_for_default_local_mix':bool(allowed),
               'reason':src.get('reason','') if not allowed else 'permissive license + open access'}
        license_manifest['sources'].append(entry)
        if not allowed:
            continue
        for split in src['splits']:
            n=src['n'].get(split,0)
            if n<=0: continue
            url=('https://datasets-server.huggingface.co/rows?dataset='+urllib.parse.quote(src['dataset'],safe='')+
                 '&config='+urllib.parse.quote(src['config'],safe='')+'&split='+split+'&offset=0&length='+str(n))
            d=fetch_json(url)
            rows=d.get('rows',[])
            if len(rows)<n:
                raise SystemExit(f'not enough rows for {src["name"]} {split}: {len(rows)}<{n}')
            for idx,item in enumerate(rows[:n]):
                row=item.get('row',{})
                prompt=str(row.get(src['qkey'],row.get('question',row.get('problem',''))))
                ans=str(row.get(src['akey'],''))
                rec={'id':f'{src["name"]}:{split}:{idx}','source':src['name'],'dataset':src['dataset'],
                     'config':src['config'],'split':split,'license':lic,'revision':rev,
                     'prompt':prompt[:4000],'answer':ans[:4000]}
                if src.get('choices'):
                    ch=row.get('choices')
                    if isinstance(ch,dict):
                        rec['choices']={'labels':ch.get('label',[]),'text':ch.get('text',[])}
                rec['sample_sha256']=sha_text(rec['prompt']+'\x00'+rec['answer'])
                records.append(rec)
        sources_meta.append({'name':src['name'],'license':lic,'revision':rev,'included_rows':sum(1 for r in records if r['source']==src['name'])})
    OUT_JSONL.write_text('\n'.join(json.dumps(r,ensure_ascii=False,sort_keys=True) for r in records)+'\n')
    lic_path_sha=sha_obj(license_manifest)
    (DATA/'superintelligence_license_manifest_0830.json').write_text(json.dumps(license_manifest,indent=2,ensure_ascii=False,sort_keys=True))
    manifest={'version':'dlm_v0.0830','source_manifest':'data/superintelligence_license_manifest_0830.json',
      'license_manifest_sha256':lic_path_sha,'adapter_file':'data/superintelligence_adapter_0830.jsonl',
      'adapter_sha256':hashlib.sha256(OUT_JSONL.read_bytes()).hexdigest(),
      'counts':{s:sum(1 for r in records if r['source']==s) for s in sorted(set(r['source'] for r in records))},
      'splits':{sp:sum(1 for r in records if r['split']==sp) for sp in sorted(set(r['split'] for r in records))},
      'records':len(records),'sources_meta':sources_meta,
      'provenance':'Hugging Face datasets-server rows; exact HF API metadata licenses/revisions; offline check available'}
    (DATA/'superintelligence_adapter_0830_manifest.json').write_text(json.dumps(manifest,indent=2,ensure_ascii=False,sort_keys=True))
    return manifest

def check():
    m=json.load(open(OUT_MANIFEST)); lic=json.load(open(OUT_LIC)); recs=[json.loads(l) for l in OUT_JSONL.read_text().splitlines() if l.strip()]
    checks={}
    checks['files_exist']=OUT_JSONL.exists() and OUT_MANIFEST.exists() and OUT_LIC.exists()
    checks['adapter_hash']=hashlib.sha256(OUT_JSONL.read_bytes()).hexdigest()==m['adapter_sha256']
    checks['license_hash']=sha_obj(lic)==m['license_manifest_sha256']
    checks['record_count']=len(recs)==m['records'] and len(recs)>0
    checks['license_permissive']=all(r['license'] in ('mit','cc-by-sa-4.0','cc-by-4.0','odc-by') for r in recs)
    checks['no_gated']=all(not e['gated'] and not e['private'] for e in lic['sources'] if e['allowed_for_default_local_mix'])
    excluded=[e for e in lic['sources'] if not e['allowed_for_default_local_mix']]
    checks['excluded_disclosed']=any(e['name']=='sciq' for e in excluded) and any(e['name']=='smoltalk2' for e in excluded)
    # train/test prompt isolation + sample hash consistency
    train={r['prompt'] for r in recs if r['split']=='train'}
    test={r['prompt'] for r in recs if r['split']=='test'}
    checks['split_isolation']=len(train & test)==0
    checks['sample_hashes']=all(sha_text(r['prompt']+'\x00'+r['answer'])==r['sample_sha256'] for r in recs)
    checks['split_counts']=(m['splits'].get('train',0)>0 and m['splits'].get('test',0)>0)
    checks['required_sources']=all(x in m['counts'] and m['counts'][x]>0 for x in ('gsm8k','math_algebra','arc_challenge'))
    ok=all(checks.values())
    print('ADAPTER checks',sum(1 for v in checks.values() if v),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('ADAPTER records',len(recs),'splits',m['splits'],'counts',m['counts'])
    print('G-DLM-DATASET-ADAPTER-0830','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__':
    if '--check' in sys.argv: check()
    else:
        m=build(); print('BUILT',m['records'],m['counts'],m['splits'])
