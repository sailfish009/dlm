#!/usr/bin/env python3
"""Build candidate law axioms from cached Associative/Distributive pages."""
import hashlib, json, pathlib, re
ROOT=pathlib.Path(__file__).resolve().parents[1]
CACHE=ROOT/'data/web_axioms_cache'; OUT=ROOT/'data/web_axiom_law_candidates.tsv'
def clean(s): return re.sub(r'\s+',' ',s).strip().replace('\t',' ')
def main():
    meta=json.loads((CACHE/'sources.json').read_text())
    for k in ['assoc_page','distrib_page']:
        p=ROOT/meta[k]['path']; h=hashlib.sha256(p.read_bytes()).hexdigest()
        if h!=meta[k]['sha256']: raise SystemExit(f'hash mismatch {k}')
    assoc=json.loads((CACHE/'assoc_page.json').read_text())['query']['pages']
    assoc_text=list(assoc.values())[0].get('extract','')
    dist=json.loads((CACHE/'distrib_page.json').read_text())['query']['pages']
    dist_text=list(dist.values())[0].get('extract','')
    q_assoc="Associative property is a property of mathematical operations (like addition and multiplication)."
    if q_assoc not in clean(assoc_text):
        # fallback find sentence
        m=re.search(r'Associative property is a property[^.]*\.',clean(assoc_text))
        if not m: raise SystemExit('assoc quote missing')
        q_assoc=m.group(0)
    q_left = 'x∗(y+z)=(x∗y)+(x∗z)'
    q_right = '(y+z)∗x=(y∗x)+(z∗x)'
    if q_left not in clean(dist_text) or q_right not in clean(dist_text):
        # try ASCII variants
        if 'x*(y+z)=(x*y)+(x*z)' in clean(dist_text):
            q_left='x*(y+z)=(x*y)+(x*z)'
        if '(y+z)*x=(y*x)+(z*x)' in clean(dist_text):
            q_right='(y+z)*x=(y*x)+(z*x)'
    if q_left not in clean(dist_text) or q_right not in clean(dist_text):
        raise SystemExit('distrib quotes missing')
    rows=[]
    rows.append(('ax_mul_assoc','property','forall a b c : Nat, (a * b) * c = a * (b * c)',q_assoc,
      'https://simple.wikipedia.org/wiki/Associative_property',meta['assoc_page']['sha256'],
      'forall a b c : Nat, (a * b) * c = a * (b * c)','Nat.mul_assoc','','law'))
    rows.append(('ax_mul_distrib_left','property','forall a b c : Nat, a * (b + c) = a * b + a * c',q_left,
      'https://simple.wikipedia.org/wiki/Distributive_property',meta['distrib_page']['sha256'],
      'forall a b c : Nat, a * (b + c) = a * b + a * c','Nat.left_distrib','','law'))
    rows.append(('ax_mul_distrib_right','property','forall a b c : Nat, (a + b) * c = a * c + b * c',q_right,
      'https://simple.wikipedia.org/wiki/Distributive_property',meta['distrib_page']['sha256'],
      'forall a b c : Nat, (a + b) * c = a * c + b * c','Nat.right_distrib','','law'))
    hdr=['id','kind','claim','quote','source_url','source_hash','lean_stmt','lean_proof','horn','group']
    lines=['\t'.join(hdr)]+['\t'.join(clean(x) for x in r) for r in rows]
    OUT.write_text('\n'.join(lines)+'\n')
    print('law candidates',len(rows));print('quotes',q_assoc[:60],'|',q_left,'|',q_right)
if __name__=='__main__': main()
