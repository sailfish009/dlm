#!/usr/bin/env python3
"""Fetch and cache raw web sources for verified axiom candidates."""
import hashlib, json, pathlib, time, urllib.request
ROOT=pathlib.Path(__file__).resolve().parents[1]
CACHE=ROOT/'data/web_axioms_cache'; CACHE.mkdir(parents=True,exist_ok=True)
SOURCES=[
 ('mul_table','https://simple.wikipedia.org/w/api.php?action=parse&page=Multiplication_table&prop=wikitext&format=json&formatversion=2'),
 ('mul_page','https://simple.wikipedia.org/w/api.php?action=query&titles=Multiplication&prop=extracts&explaintext=1&format=json&redirects=1'),
 ('add_page','https://simple.wikipedia.org/w/api.php?action=query&titles=Addition&prop=extracts&explaintext=1&format=json&redirects=1'),
 ('add_table','https://simple.wikipedia.org/w/api.php?action=parse&page=Template:Addition_table&prop=wikitext&format=json&formatversion=2'),
 ('assoc_page','https://simple.wikipedia.org/w/api.php?action=query&titles=Associative_property&prop=extracts&explaintext=1&format=json&redirects=1'),
 ('distrib_page','https://simple.wikipedia.org/w/api.php?action=query&titles=Distributive_property&prop=extracts&explaintext=1&format=json&redirects=1'),
 ('comm_page','https://simple.wikipedia.org/w/api.php?action=query&titles=Commutative_property&prop=extracts&explaintext=1&format=json&redirects=1'),
]
def main():
    meta_path=CACHE/'sources.json'
    meta=json.loads(meta_path.read_text()) if meta_path.exists() else {}
    for name,url in SOURCES:
        raw_path=CACHE/f'{name}.json'
        if raw_path.exists():
            data=raw_path.read_bytes()
        else:
            req=urllib.request.Request(url,headers={'User-Agent':'DLM-research/1.0 (verified-web-axioms experiment)'})
            data=urllib.request.urlopen(req,timeout=30).read()
            raw_path.write_bytes(data)
        h=hashlib.sha256(data).hexdigest()
        if name in meta and meta[name].get('sha256')!=h:
            raise SystemExit(f'source hash changed for {name}: {meta[name].get("sha256")} -> {h}')
        meta.setdefault(name,{'url':url,'sha256':h,'bytes':len(data),
            'fetched_at':time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())})
        meta[name]['path']=str(raw_path.relative_to(ROOT))
    meta_path.write_text(json.dumps(meta,indent=2))
    print(json.dumps({k:{'sha256':v['sha256'],'bytes':v['bytes']} for k,v in meta.items()},indent=2))
if __name__=='__main__': main()
