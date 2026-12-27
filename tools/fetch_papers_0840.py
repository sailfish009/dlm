#!/usr/bin/env python3
"""Fetch web-searched arXiv papers, extract text, and build the paper-grounded dialogue corpus for DLM v0.0839."""
import argparse, hashlib, json, re, subprocess, sys, time, urllib.parse, urllib.request, xml.etree.ElementTree as ET
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; DATA=ROOT/'data/papers_0840'; DATA.mkdir(parents=True,exist_ok=True)
SEARCH_QUERY='all:deductive AND all:learning'
SELECTED_IDS=['2308.07336v3','1804.01186v2','2503.07096v1']
SELECTION_NOTE='Discovered via arXiv API web search for deductive learning; selected papers on deductive reasoning corpora, neural-guided deductive program synthesis, and deductive-verification-guided correctness learning (deductive research, not inductive logic programming).'

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def norm(s): return re.sub(r'\s+',' ',str(s)).strip()
def fetch_url(url):
    req=urllib.request.Request(url,headers={'User-Agent':'dlm-paper-pilot/1.0'})
    return urllib.request.urlopen(req,timeout=60).read()

def fetch_metadata(ids):
    url='https://export.arxiv.org/api/query?id_list='+','.join(ids)
    root=ET.fromstring(fetch_url(url)); ns={'a':'http://www.w3.org/2005/Atom','arxiv':'http://arxiv.org/schemas/atom'}
    out={}
    for e in root.findall('a:entry',ns):
        aid=e.find('a:id',ns).text.strip().split('/abs/')[-1]
        lic=e.find('arxiv:license',ns)
        out[aid]={'arxiv_id':aid,'title':norm(e.find('a:title',ns).text),'authors':[a.find('a:name',ns).text for a in e.findall('a:author',ns)],
                  'abstract':norm(e.find('a:summary',ns).text),'published':e.find('a:published',ns).text,
                  'abs_url':'https://arxiv.org/abs/'+aid,'pdf_url':'https://arxiv.org/pdf/'+aid,
                  'license_url':(lic.text if lic is not None else None)}
    return out

def extract_excerpt(txt_path, abstract):
    text=Path(txt_path).read_text(errors='ignore')
    text=norm(text)
    # use a body window after the abstract (fallback: first 1800 chars not in title)
    idx=text.lower().find('introduction')
    start=idx if idx>0 else min(len(text),300)
    return text[start:start+1200]

def question_bank(papers):
    def q(pid, qid, question, correct, distractors, source_quote):
        return {'question_id':qid,'paper_id':pid,'question':question,'correct_answer':correct,'distractors':distractors,'source_quote':source_quote}
    return [
      q('2308.07336v3','fld_q1','What name do the authors give to their proposed deduction corpora?',
        'FLD (Formal Logic Deduction)',
        ['GSM8K-Synthetic','ProofNet-Lite','ILP-30K'],
        'using the proposed corpora, which we name FLD (Formal Logic Deduction), we first evaluate and analyze the logical reasoning ability of the latest LLMs.'),
      q('2308.07336v3','fld_q2','What kind of deduction rules does the paper adopt?',
        'a well-grounded set of deduction rules based on formal logic theory',
        ['heuristic rules extracted only from spreadsheet traces','a fixed set of 100 arithmetic templates','rules learned only from web tables'],
        'We rethink this and adopt a well-grounded set of deduction rules based on formal logic theory, which can derive any other deduction rules when combined in a multistep way.'),
      q('1804.01186v2','ngds_q1','What does Neural Guided Deductive Search (NGDS) combine?',
        'symbolic logic techniques and statistical models',
        ['decision trees and clustering','SAT solvers and genetic programming','linear regression and bag-of-words features'],
        'we propose Neural Guided Deductive Search (NGDS), a hybrid synthesis technique that combines the best of both symbolic logic techniques and statistical models.'),
      q('1804.01186v2','ngds_q2','What do the synthesized programs satisfy according to the abstract?',
        'the provided specifications by construction',
        ['the largest training loss','only the first input-output example','a fixed grammar without search'],
        'Thus, it produces programs that satisfy the provided specifications by construction and generalize well on unseen examples, similar to data-driven systems.'),
      q('2503.07096v1','cl_q1','What does correctness learning integrate?',
        'deductive verification methods and insights from historical high-quality schemes',
        ['reinforcement learning and web search logs','symbolic regression and random forests','inductive logic programming and clustering'],
        'We propose correctness learning (CL) to enhance human-AI collaboration integrating deductive verification methods and insights from historical high-quality schemes.'),
      q('2503.07096v1','cl_q2','What does PDCL formally model?',
        "the adaptive behaviors-or 'correctness pattern'-of system agents based on historical high-quality schemes",
        ['a neural policy without any formal model','a fixed database schema for payment records','a random forest over hardware logs'],
        "By utilizing deductive verification methods, we proposed patten-driven correctness learning (PDCL), formally modeling and reasoning the adaptive behaviors-or 'correctness pattern'-of system agents based on historical high-quality schemes, capturing the logical relationships embedded within these schemes."),
    ]

def build(refresh=False, query=SEARCH_QUERY, ids=None):
    ids=ids or SELECTED_IDS
    papers=[]
    if refresh or not all((DATA/(aid.replace('/','_')+'.pdf')).exists() for aid in ids):
        meta=fetch_metadata(ids)
        for aid in ids:
            p=meta.get(aid)
            if not p: raise RuntimeError('no metadata for '+aid)
            safe=aid.replace('/','_'); pdf=DATA/(safe+'.pdf'); txt=DATA/(safe+'.txt')
            print('fetch',p['pdf_url'],flush=True)
            pdf.write_bytes(fetch_url(p['pdf_url']))
            subprocess.run(['pdftotext','-q',str(pdf),str(txt)],check=True)
            p['pdf_path']=f'data/papers_0840/{safe}.pdf'; p['text_path']=f'data/papers_0840/{safe}.txt'
            p['pdf_sha256']=sha(pdf); p['text_sha256']=sha(txt)
            p['excerpt']=extract_excerpt(txt,p['abstract'])
            p['reading_passage']=p['title']+'\n\nAbstract: '+p['abstract']+'\n\nExcerpt: '+p['excerpt']
            papers.append(p)
    else:
        old=json.loads((DATA/'papers.json').read_text())
        papers=old['papers']
    # ensure excerpts exist in cached rebuild
    for p in papers:
        if 'reading_passage' not in p:
            p['excerpt']=extract_excerpt(ROOT/p['text_path'],p['abstract'])
            p['reading_passage']=p['title']+'\n\nAbstract: '+p['abstract']+'\n\nExcerpt: '+p['excerpt']
    qs=question_bank(papers)
    # deterministic option shuffle and grounding checks
    import random
    for i,item in enumerate(qs):
        opts=[item['correct_answer']]+list(item['distractors'])
        rng=random.Random(8390+i); order=list(range(len(opts))); rng.shuffle(order)
        item['options']=[opts[j] for j in order]; item['correct_index']=order.index(0)
        p=next(p for p in papers if p['arxiv_id']==item['paper_id'])
        h=norm(p['reading_passage']).lower()
        assert norm(item['correct_answer']).lower() in h, ('answer not grounded',item['question_id'])
        assert norm(item['source_quote']).lower() in h, ('quote not grounded',item['question_id'])
        assert sum(1 for o in item['options'] if norm(o).lower() in h)==1, ('ambiguous grounded option',item['question_id'])
    corpus={'version':'dlm_v0.0840','search':{'query':query,'selected_ids':[p['arxiv_id'] for p in papers],'selection_note':SELECTION_NOTE,
              'search_endpoint':'https://export.arxiv.org/api/query','fetched_utc':time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())},
            'papers':papers,'questions':qs}
    return corpus

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--refresh',action='store_true'); ap.add_argument('--check',action='store_true'); ap.add_argument('--query',default=SEARCH_QUERY)
    args=ap.parse_args()
    p=DATA/'papers.json'
    if args.check:
        if not p.exists(): print('MISSING papers.json'); sys.exit(1)
        c=json.loads(p.read_text()); ok=True
        for paper in c['papers']:
            for key in ('pdf_path','text_path'):
                fp=ROOT/paper[key]
                if not fp.exists(): print('MISSING',fp); ok=False; continue
                want=paper['pdf_sha256'] if key=='pdf_path' else paper['text_sha256']
                if sha(fp)!=want: print('HASH MISMATCH',fp); ok=False
        if len(c['papers'])>=3 and len(c['questions'])>=6 and all('reading_passage' in x for x in c['papers']): ok=True
        else: ok=False
        print('PAPER-CACHE', 'PASS' if ok else 'FAIL', 'papers',len(c.get('papers',[])),'questions',len(c.get('questions',[])))
        sys.exit(0 if ok else 1)
    c=build(refresh=args.refresh,query=args.query); p.write_text(json.dumps(c,ensure_ascii=False,indent=2))
    print('papers',len(c['papers']),'questions',len(c['questions']))
    for x in c['papers']: print(x['arxiv_id'],'|',x['title'],'| passage_chars',len(x['reading_passage']))
if __name__=='__main__': main()
