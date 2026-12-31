#!/usr/bin/env python3
"""Fetch OASST1 ready messages subset (Apache-2.0) for web-dialogue scale-up experiment; build external TSV train corpus and cached test50."""
import gzip, hashlib, json, re, sys, urllib.request
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; EXT=Path('/research/data_corpora/oasst1_0863'); EXT.mkdir(parents=True,exist_ok=True)
URL='https://huggingface.co/datasets/OpenAssistant/oasst1/resolve/main/2023-04-12_oasst_ready.messages.jsonl.gz'
LICENSE_URL='https://huggingface.co/datasets/OpenAssistant/oasst1/resolve/main/LICENSE'
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def norm(s): return re.sub(r'\s+',' ',str(s)).strip()
def main():
    gz=EXT/'oasst_ready.messages.jsonl.gz'
    if not gz.exists():
        print('downloading',URL); req=urllib.request.Request(URL,headers={'User-Agent':'dlm-scale-0863/1.0'}); gz.write_bytes(urllib.request.urlopen(req,timeout=120).read())
    lic=EXT/'LICENSE'
    if not lic.exists():
        lic.write_bytes(urllib.request.urlopen(LICENSE_URL,timeout=30).read())
    msgs={}
    with gzip.open(gz,'rt') as f:
        for line in f:
            o=json.loads(line)
            if o.get('deleted') or o.get('lang')!='en': continue
            msgs[o['message_id']]=o
    children={}
    for cid,c in msgs.items():
        if c.get('role')=='assistant' and c.get('parent_id'):
            children.setdefault(c['parent_id'],[]).append(c)
    pairs=[]; seen=set()
    for mid,o in msgs.items():
        if o.get('role')!='prompter': continue
        prompt=norm(o.get('text',''))
        if len(prompt)<5 or len(prompt)>600: continue
        key=prompt.lower()
        if key in seen: continue
        for c in children.get(mid,[]):
            resp=norm(c.get('text',''))
            if len(resp)<10 or len(resp)>3000: continue
            seen.add(key); pairs.append({'prompt':prompt,'response':resp,'message_id':mid}); break
    # deterministic order by message_id
    pairs.sort(key=lambda x:x['message_id'])
    total=len(pairs); test=pairs[-50:] if total>=50 else []; train=pairs[:-50] if total>=50 else pairs
    train_path=EXT/'oasst_train.tsv'
    with train_path.open('w') as f:
        for p in train: f.write(p['prompt'].replace('\t',' ')+'\t'+p['response'].replace('\t',' ')+'\n')
    test_path=ROOT/'data/web_dialogue_scale_0863_test50.json'; test_path.write_text(json.dumps(test,ensure_ascii=False,indent=2))
    manifest={'version':'dlm_v0.0863','dataset':'OpenAssistant/oasst1 ready messages (English prompter->assistant pairs)','source_url':URL,'license':'Apache-2.0','license_url':LICENSE_URL,
              'external_gz':str(gz),'gz_sha256':sha(gz),'license_sha256':sha(lic),'total_qualifying_pairs':total,'train_pairs':len(train),'test_pairs':len(test),
              'train_tsv':str(train_path),'train_tsv_sha256':sha(train_path),'test_json':'data/web_dialogue_scale_0863_test50.json','test_json_sha256':sha(test_path),
              'selection':'English, non-deleted, prompt 5..600 chars, response 10..3000 chars, dedup by normalized prompt, sorted by message_id; last 50 test, preceding pairs train; TSV sanitized whitespace.'}
    mf=ROOT/'data/web_dialogue_scale_0863_manifest.json'; mf.write_text(json.dumps(manifest,indent=2,sort_keys=True))
    print('total',total,'train',len(train),'test',len(test),'train_sha',manifest['train_tsv_sha256'][:16],'test_sha',manifest['test_json_sha256'][:16])
if __name__=='__main__': main()
