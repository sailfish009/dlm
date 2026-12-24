#!/usr/bin/env python3
"""Convert cached Template:Addition_table wikitext into add fact candidate TSV."""
import hashlib, json, pathlib, re
ROOT=pathlib.Path(__file__).resolve().parents[1]
CACHE=ROOT/'data/web_axioms_cache'; OUT=ROOT/'data/web_axiom_add_candidates.tsv'
def clean_quote(s): return re.sub(r'\s+',' ',s).strip().replace('\t',' ')
def main():
    meta=json.loads((CACHE/'sources.json').read_text())
    raw_path=ROOT/meta['add_table']['path']
    h=hashlib.sha256(raw_path.read_bytes()).hexdigest()
    if h!=meta['add_table']['sha256']: raise SystemExit('add_table hash mismatch')
    raw=json.loads(raw_path.read_text())['parse']['wikitext']
    toks=[]
    for line in raw.splitlines():
        s=line.strip()
        if not s.startswith('|'): continue
        if s.startswith(('|-','|+','|}','|{')): continue
        p=s[1:]
        if '|' in p: p=p.rsplit('|',1)[1]
        p=p.strip()
        if re.fullmatch(r'\d+',p): toks.append(int(p))
        elif p in ('+','='): toks.append(p)
    eqs=[]; i=0
    while i+4<len(toks):
        if isinstance(toks[i],int) and toks[i+1]=='+' and isinstance(toks[i+2],int) and toks[i+3]=='=' and isinstance(toks[i+4],int):
            eqs.append((toks[i],toks[i+2],toks[i+4])); i+=5
        else: i+=1
    if len(eqs)!=len(set(eqs)): raise SystemExit('duplicate addition equations')
    if any(a+b!=c for a,b,c in eqs): raise SystemExit('addition arithmetic mismatch')
    src=meta['add_table']; url='https://simple.wikipedia.org/wiki/Template:Addition_table'
    hdr=['id','kind','claim','quote','source_url','source_hash','lean_stmt','lean_proof','horn','group']
    lines=['\t'.join(hdr)]
    for a,b,c in eqs:
        row=[f'ax_add_{a}_{b}','fact',f'add {a} {b} {c}',f'table row {a} col {b} value {c}',
             url,src['sha256'],f'{a} + {b} = {c}','by decide',f'add {a} {b} {c}','add']
        lines.append('\t'.join(clean_quote(x) for x in row))
    OUT.write_text('\n'.join(lines)+'\n')
    print('add_candidates',len(eqs))
if __name__=='__main__': main()
