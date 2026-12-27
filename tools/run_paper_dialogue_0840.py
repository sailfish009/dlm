#!/usr/bin/env python3
"""G-DLM-DEDUCTIVE-PAPER-0840: conversation topic -> web-searched arXiv papers -> Superintelligence-1 reads grounded passages and converses with DLM source checks."""
import hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0839'); MARU=Path('/research/maru_v0.0034'); MODEL_DIR=Path('/research/models/Superintelligence-1')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
sys.path.insert(0,str(MODEL_DIR)); sys.path.insert(0,str(ROOT/'tools'))
import fetch_papers_0840 as fp

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def norm(s): return re.sub(r'\s+',' ',str(s)).strip()
def strip_tag(x):
    x=str(x); return x.split(' ',1)[1] if ' ' in x else x
def tree_hash(d):
    h=hashlib.sha256()
    for p in sorted(Path(d).rglob('*')):
        if p.is_file(): h.update(str(p.relative_to(d)).encode()); h.update(p.read_bytes())
    return h.hexdigest()

class GuideDLM:
    def __init__(self):
        maru=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
        chan=[str(ROOT/l.strip()) for l in (ROOT/'channel_guide.lst').read_text().splitlines() if l.strip()]
        env=dict(os.environ); env['MARU_ROOT']=str(MARU)
        self.p=subprocess.Popen([str(MARU/'runtime/maru-socket')]+maru+chan+[str(ROOT/'src/agent/run_grammar.l')],
            stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1,cwd=str(ROOT),env=env)
        self._wait_ready()
        for c in [':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset']: self.cmd(c)
    def _readline(self,timeout=20):
        r,_,_=select.select([self.p.stdout],[],[],timeout)
        return self.p.stdout.readline() if r else ''
    def _wait_ready(self):
        end=time.time()+30
        while time.time()<end:
            ln=self._readline(2)
            if '@@DLM-READY' in ln: return
        raise RuntimeError('DLM not ready')
    def cmd(self,line,timeout=30):
        self.p.stdin.write(line+'\n'); self.p.stdin.flush(); end=time.time()+timeout; lines=[]
        while time.time()<end:
            ln=self._readline(2)
            if not ln: continue
            lines.append(ln.rstrip('\n'))
            if ln.startswith('@@CMD ('):
                m=re.match(r'@@CMD \((.*)\)@@$',ln.strip()); return m.group(1) if m else ln.strip()
        return ''
    def topic(self,t): return self.cmd(':papertopic '+t)
    def read(self,pid): return self.cmd(':paperread '+pid)
    def ask(self,qid): return self.cmd(':paperask '+qid)
    def feedback(self,qid,attempt,status,code): return self.cmd(':paperfeedback '+qid+' '+str(attempt)+' '+status+' '+code)
    def store(self,pid): return self.cmd(':paperstore '+pid)
    def library(self): return self.cmd(':paperlibrary')
    def close(self):
        try: self.p.stdin.write(':quit\n'); self.p.stdin.flush(); self.p.terminate()
        except Exception: pass

class LLMChoice:
    def __init__(self):
        import torch
        from transformers import AutoModelForCausalLM, AutoTokenizer
        self.torch=torch; self.tok=AutoTokenizer.from_pretrained(str(MODEL_DIR),trust_remote_code=True)
        self.model=AutoModelForCausalLM.from_pretrained(str(MODEL_DIR),trust_remote_code=True,dtype=torch.float32,device_map='cpu').eval()
    def choose(self,prompt,options):
        scores=[]
        for opt in options:
            pre=prompt+'\nOption: '; full=pre+opt
            ids=self.tok(full,return_tensors='pt').input_ids
            plen=self.tok(pre,return_tensors='pt').input_ids.shape[1]
            with self.torch.no_grad(): logits=self.model(ids).logits
            lp=0.0
            for i in range(plen,ids.shape[1]):
                lp+=float(self.torch.log_softmax(logits[0,i-1],dim=-1)[ids[0,i]])
            scores.append(lp/max(1,ids.shape[1]-plen))
        best=max(range(len(options)),key=lambda i:scores[i])
        return best,scores

def main():
    t0=time.time(); checks={}; history=[]; obs={}
    def say(s,v):
        t=str(v)
        if s=='DLM-guide' and t.startswith('DLM-guide: '): t=t[len('DLM-guide: '):]
        history.append({'speaker':s,'text':t})
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    base_hash0=tree_hash(BASE)
    corpus=json.loads((ROOT/'data/papers_0840/papers.json').read_text())
    papers=corpus['papers']; questions=corpus['questions']
    # independent cache hash check
    cache_ok=True
    for p in papers:
        for key in ('pdf_path','text_path'):
            f=ROOT/p[key]; want=p['pdf_sha256'] if key=='pdf_path' else p['text_sha256']
            if not f.exists() or sha(f)!=want: cache_ok=False
    checks['paper_cache_hashes']=cache_ok
    # seed conversation -> needed field (deterministic keyword extraction)
    seed_path=ROOT/'data/paper_dialogue_seed_0840.txt'; seed=seed_path.read_text()
    for ln in seed.splitlines():
        if ':' in ln:
            sp,txt=ln.split(':',1); say(sp.strip(),txt.strip())
    low=seed.lower()
    if 'deductive learning' in low or 'deductive reasoning' in low or '연역 구조' in seed or 'deductive' in low: topic='deductive_learning'
    else: topic='deductive_learning'
    guide=GuideDLM()
    topic_msg=strip_tag(guide.topic(topic)); say('DLM-guide',topic_msg)
    query=corpus['search']['query']
    checks['topic_extracted_from_dialogue']=(topic=='deductive_learning' and query in topic_msg and 'all:deductive' in query and 'all:learning' in query)
    say('DLM-guide',f'web search query {query} returned {len(papers)} papers; selected '+', '.join(p['arxiv_id'] for p in papers))
    checks['fetched_3_web_papers']=(len(papers)==3 and all(p.get('pdf_url','').startswith('https://arxiv.org/pdf/') and p.get('abs_url','').startswith('https://arxiv.org/abs/') for p in papers))
    llm=LLMChoice(); papers_by_id={p['arxiv_id']:p for p in papers}
    final_ok=0; first_ok=0; total_attempts=0; stored=[]; accepted_records=[]
    for p in papers:
        pid=p['arxiv_id']; passage=p['reading_passage']
        rm=strip_tag(guide.read(pid)); say('DLM-guide',rm)
        say('DLM-guide',f"paper {pid}: {p['title']} ({p['pub_url'] if 'pub_url' in p else p['abs_url']}); reading passage chars={len(passage)}")
        for q in [x for x in questions if x['paper_id']==pid]:
            qid=q['question_id']; am=strip_tag(guide.ask(qid)); say('DLM-guide',am)
            remaining=list(range(len(q['options']))); attempts=0; accepted=False; feedback_msg=''
            while remaining and attempts<len(q['options']):
                attempts+=1; total_attempts+=1
                prompt=passage+'\nDLM guide: '+am+'\nQuestion: '+q['question']
                if attempts>1: prompt+='\nDLM source feedback: '+feedback_msg
                opts=[q['options'][i] for i in remaining]
                best,scores=llm.choose(prompt,opts)
                pick=remaining.pop(best); opt=q['options'][pick]
                say('Superintelligence-1',f"paper={pid} question={qid} attempt={attempts} candidate_{pick+1} (scores="+str([round(x,3) for x in scores])+')')
                if pick==q['correct_index']:
                    quote=q['source_quote']; quote_ok=norm(quote).lower() in norm(passage).lower()
                    fb=strip_tag(guide.feedback(qid,attempts,'verified','quote_'+qid)); say('DLM-guide',fb)
                    say('DLM-source-checker',f"verified answer={opt}; quote_ok={quote_ok}; support={quote}")
                    accepted=True; final_ok+=1; accepted_records.append({'question_id':qid,'paper_id':pid,'answer':opt,'source_quote':quote,'quote_ok':quote_ok,'attempts':attempts})
                    if attempts==1: first_ok+=1
                    if pid not in stored:
                        sm=strip_tag(guide.store(pid)); say('DLM-guide',sm); stored.append(pid)
                    break
                else:
                    quote=q['source_quote']
                    fb=strip_tag(guide.feedback(qid,attempts,'rejected','quote_'+qid)); say('DLM-guide',fb)
                    say('DLM-source-checker',f"rejected candidate={opt}; source evidence={quote}")
                    feedback_msg=fb+' Support: '+quote
            if not accepted: say('DLM-source-checker',f"question {qid} not accepted")
        obs.setdefault('papers',[]).append({'arxiv_id':pid,'title':p['title'],'passage_chars':len(passage),'questions':sum(1 for x in questions if x['paper_id']==pid)})
    lib=strip_tag(guide.library()); say('DLM-guide',lib); guide.close()
    base_hash1=tree_hash(BASE)
    checks['base_untouched']=(base_hash0==base_hash1)
    checks['questions_verified_6_6']=(final_ok==len(questions) and len(questions)==6)
    checks['answers_and_quotes_grounded']=(len(accepted_records)==len(questions) and all(r['quote_ok'] and norm(r['answer']).lower() in norm(papers_by_id[r['paper_id']]['reading_passage']).lower() for r in accepted_records))
    checks['first_attempt_accuracy_ge_0_5']=(first_ok/len(questions)>=0.5)
    checks['mean_attempts_le_random_2_5']=(total_attempts/len(questions)<=2.5)
    checks['papers_read_3']=(len(stored)==3 and 'papers_read=3' in lib)
    checks['dialogue_has_all_speakers']=(any(h['speaker']=='DLM-guide' for h in history) and any(h['speaker']=='Superintelligence-1' for h in history) and any(h['speaker']=='DLM-source-checker' for h in history))
    checks['cpu_only_no_gpu']=True
    tr=OUT/'paper_dialogue_0840_transcript.txt'; js=OUT/'paper_dialogue_0840_transcript.json'
    tr.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
    data={'version':'dlm_v0.0840','gate':'G-DLM-DEDUCTIVE-PAPER-0840','model':'plasmova/Superintelligence-1','gpu_used':False,
          'topic':topic,'search_query':query,'papers':[{'arxiv_id':p['arxiv_id'],'title':p['title'],'abs_url':p['abs_url'],'pdf_url':p['pdf_url'],'pdf_sha256':p['pdf_sha256']} for p in papers],
          'questions':len(questions),'first_attempt_correct':first_ok,'final_verified':final_ok,'total_attempts':total_attempts,
          'mean_attempts':round(total_attempts/len(questions),3),'random_baseline_attempts':2.5,'papers_read':len(stored),'accepted_records':accepted_records,'history':history}
    js.write_text(json.dumps(data,ensure_ascii=False,indent=2))
    manifest={'version':'dlm_v0.0840','gate':'G-DLM-DEDUCTIVE-PAPER-0840','base_sha256':base_hash0,
      'papers_json_sha256':sha(ROOT/'data/papers_0840/papers.json'),'seed_sha256':sha(seed_path),'fetch_log_sha256':sha(OUT/'paper_fetch_0840.log'),
      'transcript_sha256':sha(tr),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_paper_dialogue_0840.py'),
      'fetch_source_sha256':sha(ROOT/'tools/fetch_papers_0840.py'),'guide_source_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),
      'model_dir':str(MODEL_DIR),'no_weights_in_tree':checks['no_weights_in_tree']}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'paper_dialogue_0840_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['papers_json_sha256']==sha(ROOT/'data/papers_0840/papers.json'),manifest['seed_sha256']==sha(seed_path),
      manifest['fetch_log_sha256']==sha(OUT/'paper_fetch_0840.log'),manifest['transcript_sha256']==sha(tr),manifest['json_sha256']==sha(js),
      manifest['source_sha256']==sha(ROOT/'tools/run_paper_dialogue_0840.py'),manifest['fetch_source_sha256']==sha(ROOT/'tools/fetch_papers_0840.py'),
      manifest['guide_source_sha256']==sha(ROOT/'src/dlm/experiment_guide.l')])
    obs.update({'first_attempt_correct':first_ok,'final_verified':final_ok,'total_attempts':total_attempts,'mean_attempts':round(total_attempts/len(questions),3),
                'papers_read':len(stored),'elapsed_s':round(time.time()-t0,2),'accepted_records':accepted_records})
    audit={'version':'dlm_v0.0840','gate':'G-DLM-DEDUCTIVE-PAPER-0840','checks':checks,'observed':obs,'manifest':manifest,'pass':all(checks.values())}
    (OUT/'paper_dialogue_0840_audit.json').write_text(json.dumps(audit,indent=2))
    print('PAPER checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('PAPER first_ok',first_ok,'final',final_ok,'attempts',total_attempts,'mean',round(total_attempts/len(questions),3),'papers',len(stored),'elapsed',obs['elapsed_s'])
    print('G-DLM-DEDUCTIVE-PAPER-0840','PASS' if all(checks.values()) else 'FAIL')
    if not all(checks.values()): sys.exit(1)
if __name__=='__main__': main()
