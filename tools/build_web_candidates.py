#!/usr/bin/env python3
"""Convert cached Wikipedia raw response into candidate axiom TSV (no truth filtering)."""
import hashlib, json, pathlib, re
ROOT=pathlib.Path(__file__).resolve().parents[1]
CACHE=ROOT/'data/web_axioms_cache'
OUTPATH=ROOT/'data/web_axiom_candidates.tsv'
def clean_quote(s):
    return re.sub(r'\s+',' ',s).strip().replace('\t',' ')
def parse_table(raw):
    lines=raw.splitlines()
    start=next(i for i,l in enumerate(lines) if l.strip().startswith('{|'))
    end=next(i for i in range(start,len(lines)) if lines[i].strip()=='|}')
    header=[]; rows={}; cur_row=None; cells=[]; seen_sep=False
    for l in lines[start+1:end]:
        s=l.strip()
        if s.startswith('|-'):
            if cur_row is not None and cells: rows[cur_row]=cells
            cur_row=None; cells=[]; seen_sep=True
        elif s.startswith('!'):
            for p in s[1:].split('||'):
                if '|' in p: p=p.rsplit('|',1)[1]
                p=p.replace("'",'').strip()
                m=re.search(r'\d+',p)
                if not seen_sep:
                    if m: header.append(int(m.group()))
                else:
                    if m and cur_row is None: cur_row=int(m.group())
        elif s.startswith('|') and not s.startswith('|}'):
            if cur_row is None: continue
            for p in s[1:].split('||'):
                if '|' in p: p=p.rsplit('|',1)[1]
                p=p.replace("'",'').strip()
                m=re.search(r'-?\d+',p)
                if m: cells.append(int(m.group()))
    if cur_row is not None and cells: rows[cur_row]=cells
    return header,rows
def find_sentence(text, must_all):
    sents=[clean_quote(x) for x in re.split(r'(?<=[.!?])\s+',text) if x.strip()]
    for s in sents:
        low=s.lower()
        if all(k in low for k in must_all): return s
    return ''
def main():
    meta=json.loads((CACHE/'sources.json').read_text())
    for k,v in meta.items():
        p=ROOT/v['path']; h=hashlib.sha256(p.read_bytes()).hexdigest()
        if h!=v['sha256']: raise SystemExit(f'hash mismatch {k}')
    raw=json.loads((CACHE/'mul_table.json').read_text())['parse']['wikitext']
    header,rows=parse_table(raw)
    if header!=list(range(0,21)) or len(rows)!=21:
        raise SystemExit(f'table shape unexpected header={header} rows={len(rows)}')
    src_tbl=meta['mul_table']; url_tbl='https://simple.wikipedia.org/wiki/Multiplication_table'
    lines=['\t'.join(['id','kind','claim','quote','source_url','source_hash','lean_stmt','lean_proof','horn','group'])]
    n=0
    for r in header:
        vals=rows[r]
        if len(vals)!=len(header): raise SystemExit(f'row {r} len {len(vals)}')
        for j,c in enumerate(header):
            v=vals[j]
            if r*c!=v: raise SystemExit(f'web table arithmetic mismatch {r}*{c}!={v}')
            aid=f'ax_mul_{r}_{c}'
            row=[aid,'fact',f'mul {r} {c} {v}',f'table row {r} col {c} value {v}',
                 url_tbl,src_tbl['sha256'],f'{r} * {c} = {v}','by decide',
                 f'mul {r} {c} {v}','r1' if r<=5 else 'r2']
            lines.append('\t'.join(clean_quote(x) for x in row)); n+=1
    mul_txt=json.loads((CACHE/'mul_page.json').read_text())['query']['pages']
    mul_text=list(mul_txt.values())[0].get('extract','')
    add_txt=json.loads((CACHE/'add_page.json').read_text())['query']['pages']
    add_text=list(add_txt.values())[0].get('extract','')
    q_mul=find_sentence(mul_text,['multiplication','commutative'])
    q_add_c=find_sentence(add_text,['addition is commutative'])
    q_add_a=find_sentence(add_text,['addition is also associative'])
    if not (q_mul and q_add_c and q_add_a):
        raise SystemExit(f'property quotes missing {q_mul!r} {q_add_c!r} {q_add_a!r}')
    props=[
      ('ax_mul_comm','property','forall a b : Nat, a * b = b * a',q_mul,
       'https://simple.wikipedia.org/wiki/Multiplication',meta['mul_page']['sha256'],
       'forall a b : Nat, a * b = b * a','Nat.mul_comm','mul ?x ?y ?z <- mul ?y ?x ?z','r1'),
      ('ax_add_comm','property','forall a b : Nat, a + b = b + a',q_add_c,
       'https://simple.wikipedia.org/wiki/Addition',meta['add_page']['sha256'],
       'forall a b : Nat, a + b = b + a','Nat.add_comm','','r1'),
      ('ax_add_assoc','property','forall a b c : Nat, (a + b) + c = a + (b + c)',q_add_a,
       'https://simple.wikipedia.org/wiki/Addition',meta['add_page']['sha256'],
       'forall a b c : Nat, (a + b) + c = a + (b + c)','Nat.add_assoc','','r1'),
    ]
    for p in props:
        lines.append('\t'.join(clean_quote(x) for x in p)); n+=1
    OUTPATH.write_text('\n'.join(lines)+'\n')
    print('candidates',n,'facts',n-len(props),'properties',len(props))
    print('quotes',q_mul[:80],'|',q_add_c[:80],'|',q_add_a[:80])
if __name__=='__main__': main()
