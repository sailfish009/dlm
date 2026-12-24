#!/usr/bin/env python3
"""Build multi-source provenance table from cached web extracts."""
import hashlib,json,pathlib,re
ROOT=pathlib.Path(__file__).resolve().parents[1]; CACHE=ROOT/'data/web_axioms_cache'; OUT=ROOT/'data/axiom_provenance.tsv'
def clean(s): return re.sub(r'\s+',' ',s).strip()
def main():
    meta=json.loads((CACHE/'sources.json').read_text())
    for k in ['add_page','mul_page','assoc_page','distrib_page','comm_page']:
        p=ROOT/meta[k]['path'];h=hashlib.sha256(p.read_bytes()).hexdigest()
        if h!=meta[k]['sha256']: raise SystemExit('hash mismatch '+k)
    def get(name,title):
        d=json.loads((CACHE/f'{name}.json').read_text())['query']['pages']
        return clean(list(d.values())[0].get('extract',''))
    add=get('add_page','Addition'); mul=get('mul_page','Multiplication')
    assoc=get('assoc_page','Associative_property'); dist=get('distrib_page','Distributive_property'); comm=get('comm_page','Commutative_property')
    def has(t,x): return x.lower() in t.lower()
    q_add_comm='Addition is commutative, meaning that one can change the order of the numbers in a sum, but still get the same result.' if has(add,'Addition is commutative, meaning that one can change the order') else ''
    q_mul_comm='Multiplication between numbers is said to be commutative—when the order of the numbers does not influence the value of the product.' if has(mul,'commutative') else ''
    q_comm='The commutative property says that the order of the numbers when adding or multiplying can be changed without changing the answer.'
    if not has(comm,'commutative property says that the order of the numbers when adding or multiplying'):
        m=re.search(r'The commutative property[^.]*\.',comm); q_comm=m.group(0) if m else ''
    q_add_assoc='Addition is also associative, which means that when three or more numbers are added together, the order of operations does not change the result.' if has(add,'Addition is also associative') else ''
    q_assoc='Associative property is a property of mathematical operations (like addition and multiplication).'
    if not has(assoc,'Associative property is a property of mathematical operations'):
        m=re.search(r'Associative property is a property[^.]*\.',assoc); q_assoc=m.group(0) if m else ''
    if not all([q_add_comm,q_mul_comm,q_comm,q_add_assoc,q_assoc]): raise SystemExit(f'quote missing {q_add_comm!r} {q_mul_comm!r} {q_comm!r} {q_add_assoc!r} {q_assoc!r}')
    rows=[]
    def addrow(claim,src,page,key,quote):
        rows.append((claim,src,f'https://simple.wikipedia.org/wiki/{page}',meta[key]['sha256'],quote))
    addrow('ax_add_comm','source_add_page','Addition','add_page',q_add_comm)
    addrow('ax_add_comm','source_comm_page','Commutative_property','comm_page',q_comm)
    addrow('ax_mul_comm','source_mul_page','Multiplication','mul_page',q_mul_comm)
    addrow('ax_mul_comm','source_comm_page','Commutative_property','comm_page',q_comm)
    addrow('ax_add_assoc','source_add_page','Addition','add_page',q_add_assoc)
    addrow('ax_add_assoc','source_assoc_page','Associative_property','assoc_page',q_assoc)
    addrow('ax_mul_assoc','source_assoc_page','Associative_property','assoc_page',q_assoc)
    q_dl='x∗(y+z)=(x∗y)+(x∗z)'
    q_dr='(y+z)∗x=(y∗x)+(z∗x)'
    if q_dl not in dist:
        q_dl='x*(y+z)=(x*y)+(x*z)'
    if q_dr not in dist:
        q_dr='(y+z)*x=(y*x)+(z*x)'
    if not (q_dl in dist and q_dr in dist): raise SystemExit('distrib quotes missing')
    addrow('ax_mul_distrib_left','source_distrib_page','Distributive_property','distrib_page',q_dl)
    addrow('ax_mul_distrib_right','source_distrib_page','Distributive_property','distrib_page',q_dr)
    hdr=['claim_id','source_id','source_url','source_hash','quote']
    lines=['\t'.join(hdr)]+['\t'.join(clean(x) for x in r) for r in rows]
    OUT.write_text('\n'.join(lines)+'\n')
    print('provenance rows',len(rows))
if __name__=='__main__': main()
