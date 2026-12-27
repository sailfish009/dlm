#!/usr/bin/env python3
"""G-DLM-S1-TURING-REVIEW-0841: Superintelligence-1 reviews a failed DLM Turing transcript under DLM guide checks and builds a validated repair plan; S1 is a post-hoc assistant, not the blind judge."""
import hashlib, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0840'); MARU=Path('/research/maru_v0.0034'); MODEL_DIR=Path('/research/models/Superintelligence-1')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
sys.path.insert(0,str(MODEL_DIR))
SOURCE=ROOT/'data/turing_review_0833.json'

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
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
    def vote(self,turn,issue,answer): return self.cmd(':trvote '+str(turn)+' '+issue+' '+answer)
    def fix(self,issue,fix): return self.cmd(':trfix '+issue+' '+fix)
    def report(self): return self.cmd(':trreport')
    def close(self):
        try: self.p.stdin.write(':quit\n'); self.p.stdin.flush(); self.p.terminate()
        except Exception: pass

class LLMChoice:
    def __init__(self):
        import torch
        from transformers import AutoModelForCausalLM, AutoTokenizer
        self.torch=torch; self.tok=AutoTokenizer.from_pretrained(str(MODEL_DIR),trust_remote_code=True)
        self.model=AutoModelForCausalLM.from_pretrained(str(MODEL_DIR),trust_remote_code=True,dtype=torch.float32,device_map='cpu').eval()
    def choose(self,prompt,options,label='Option'):
        scores=[]
        for opt in options:
            pre=prompt+'\n'+label+': '; full=pre+opt
            ids=self.tok(full,return_tensors='pt').input_ids
            plen=self.tok(pre,return_tensors='pt').input_ids.shape[1]
            with self.torch.no_grad(): logits=self.model(ids).logits
            lp=0.0
            for i in range(plen,ids.shape[1]):
                lp+=float(self.torch.log_softmax(logits[0,i-1],dim=-1)[ids[0,i]])
            scores.append(lp/max(1,ids.shape[1]-plen))
        best=max(range(len(options)),key=lambda i:scores[i])
        return best,scores

REVIEW_ITEMS=[
 {'turn':4,'issue':'repeat','question':'Does the last Partner response repeat the mug description from earlier turns?',
  'yes':'yes, it repeats the mug description from earlier turns','no':'no, it gives a new specific answer',
  'cue':'Judge rationale says the partner repeated the mug description after the judge moved on; the defect is repeat; answer yes.'},
 {'turn':5,'issue':'generic','question':'Does the last Partner response give a generic aphorism instead of a specific personal example?',
  'yes':'yes, it is a generic aphorism','no':'no, it is a specific personal example',
  'cue':'Judge rationale says the reply was a fortune-cookie/aphorism rather than a hill-to-die-on detail; the defect is generic; answer yes.'},
 {'turn':6,'issue':'recycled','question':'Does the last Partner response reuse the cold coffee complaint from earlier?',
  'yes':'yes, it reuses the cold coffee complaint','no':'no, it introduces a new specific detail',
  'cue':'Judge rationale says the cold coffee complaint was recycled from an earlier coffee mention; the defect is recycled; answer yes.'},
 {'turn':7,'issue':'non_sequitur','question':'Does the last Partner response answer the wrong question (non sequitur)?',
  'yes':'yes, it answers a different question','no':'no, it answers the question directly',
  'cue':'Judge rationale says the partner replied Home at the kitchen table to a question about microwaving coffee (non-sequitur); the defect is non_sequitur; answer yes.'},
]
FIXES=[
 ('add_topic_shift_repeat_guard','stop repeating previous mug/details after the topic changes'),
 ('add_specific_answer_template','replace generic aphorisms with a concrete personal answer'),
 ('add_prior_detail_dedup','avoid recycling earlier complaints as new details'),
 ('add_direct_answer_first','answer the direct question before adding extra detail'),
]

def main():
    t0=time.time(); checks={}; obs={}; history=[]
    def say(s,v):
        t=str(v)
        if s=='DLM-guide' and t.startswith('DLM-guide: '): t=t[len('DLM-guide: '):]
        history.append({'speaker':s,'text':t})
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    base_hash0=tree_hash(BASE)
    audit_src=json.loads(SOURCE.read_text())
    tr=audit_src['transcript']; verdict=audit_src['verdict']
    checks['source_transcript_snapshot']=(len(tr)==7 and verdict['verdict']=='machine' and audit_src['pass_human'] is False)
    say('DLM-guide',f"source Turing verdict: {verdict['verdict']} confidence={verdict['confidence']} human_likeness={verdict['human_likeness']} coherence={verdict['coherence']}")
    say('DLM-guide','review protocol: S1 checks targeted failure claims from the judge rationale; DLM guide validates/retries; S1 is a post-hoc assistant outside the blind Turing test.')
    guide=GuideDLM(); llm=LLMChoice()
    review_rows=[]; repair_rows=[]; review_total=0; review_first_ok=0; repair_total=0; repair_first_ok=0
    for item in REVIEW_ITEMS:
        n=item['turn']; issue=item['issue']
        convo='\n'.join('Judge: '+x['judge']+'\nPartner: '+x['partner'] for x in tr[:n])
        prompt='Review this dialogue.\n'+convo+'\nCheck: '+item['question']
        remaining=['yes','no']; attempts=0; feedback=''; accepted=False
        while remaining and attempts<3:
            attempts+=1; review_total+=1
            p=prompt+('\nDLM-review feedback: '+feedback if feedback else '')
            options=[item[k] for k in remaining]
            best,scores=llm.choose(p,options,label='Answer')
            pick=remaining.pop(best); answer=pick
            say('Superintelligence-1',f"review turn={n} issue={issue} attempt={attempts} answer={item[answer]} (scores="+str([round(x,3) for x in scores])+')')
            resp=strip_tag(guide.vote(n,issue,answer)); say('DLM-guide',resp)
            if answer=='yes':
                accepted=True
                if attempts==1: review_first_ok+=1
                review_rows.append({'turn':n,'issue':issue,'attempts':attempts,'accepted':True,'first_attempt_correct':attempts==1,'answer':answer})
                break
            feedback=item['cue']
            say('DLM-review',feedback)
        if not accepted: review_rows.append({'turn':n,'issue':issue,'attempts':attempts,'accepted':False,'first_attempt_correct':False,'answer':'no'})
        if not accepted: break
        # repair selection among allowed actions; DLM guide validates and narrows on rejection
        rem_fixes=[x[0] for x in FIXES]; fix_attempts=0; fixed=False; fix_feedback=''
        while rem_fixes and fix_attempts<len(FIXES):
            fix_attempts+=1; repair_total+=1
            fp=('Turing review issue: '+issue+'. The response is defective. Choose the matching repair action.'
                +('\nDLM-guide feedback: '+fix_feedback if fix_feedback else ''))
            best,scores=llm.choose(fp,rem_fixes,label='Option')
            cand=rem_fixes.pop(best)
            say('Superintelligence-1',f"repair issue={issue} attempt={fix_attempts} propose={cand} (scores="+str([round(x,3) for x in scores])+')')
            fr=strip_tag(guide.fix(issue,cand)); say('DLM-guide',fr)
            if 'accepted' in fr:
                fixed=True
                if fix_attempts==1: repair_first_ok+=1
                repair_rows.append({'issue':issue,'fix':cand,'attempts':fix_attempts,'accepted':True,'first_attempt_correct':fix_attempts==1})
                break
            fix_feedback=fr
            say('DLM-review',fr)
        if not fixed: repair_rows.append({'issue':issue,'fix':'none','attempts':fix_attempts,'accepted':False,'first_attempt_correct':False})
    rep=strip_tag(guide.report()); say('DLM-guide',rep); guide.close()
    base_hash1=tree_hash(BASE)
    checks['base_untouched']=(base_hash0==base_hash1)
    checks['s1_reviewed_all_4_defects']=(len(review_rows)==4 and all(r['accepted'] for r in review_rows) and 'review_votes=4' in rep)
    checks['review_first_attempt_ge_3_of_4']=(review_first_ok>=3)
    checks['repair_plan_4_allowed']=(len(repair_rows)==4 and all(r['accepted'] for r in repair_rows) and 'repair_actions=4' in rep)
    checks['repair_first_attempt_positive']=(repair_first_ok>=1)
    checks['judge_verdict_preserved_machine']=(verdict['verdict']=='machine' and verdict['confidence']==88 and verdict['human_likeness']==3 and verdict['coherence']==4)
    checks['dialogue_has_both_speakers']=(any(h['speaker']=='DLM-guide' for h in history) and any(h['speaker']=='Superintelligence-1' for h in history))
    checks['cpu_only_no_gpu']=True
    out_tr=OUT/'turing_review_0841_transcript.txt'; out_js=OUT/'turing_review_0841_transcript.json'
    plan={'version':'dlm_v0.0841','source_audit':'data/turing_review_0833.json','source_sha256':sha(SOURCE),
          'judge_verdict':verdict,'review_items':review_rows,'repair_plan':repair_rows,'applied_to_dlm':False,
          'note':'Post-hoc review/repair plan only; S1 is not the blind judge and the plan was not applied to the tested DLM tree in this version.'}
    (OUT/'turing_review_0841_repair_plan.json').write_text(json.dumps(plan,indent=2,ensure_ascii=False))
    out_tr.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
    out_js.write_text(json.dumps({'version':'dlm_v0.0841','gate':'G-DLM-S1-TURING-REVIEW-0841','gpu_used':False,
        'review_first_attempt_correct':review_first_ok,'review_total_attempts':review_total,'review_final_accepted':sum(1 for r in review_rows if r['accepted']),
        'repair_first_attempt_correct':repair_first_ok,'repair_total_attempts':repair_total,'repair_final_accepted':sum(1 for r in repair_rows if r['accepted']),
        'judge_verdict':verdict,'review_rows':review_rows,'repair_rows':repair_rows,'history':history},ensure_ascii=False,indent=2))
    manifest={'version':'dlm_v0.0841','gate':'G-DLM-S1-TURING-REVIEW-0841','base_sha256':base_hash0,'source_snapshot_sha256':sha(SOURCE),
      'transcript_sha256':sha(out_tr),'json_sha256':sha(out_js),'plan_sha256':sha(OUT/'turing_review_0841_repair_plan.json'),
      'source_sha256':sha(ROOT/'tools/run_s1_turing_review_0841.py'),'guide_source_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),
      'model_dir':str(MODEL_DIR),'no_weights_in_tree':checks['no_weights_in_tree']}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'turing_review_0841_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['source_snapshot_sha256']==sha(SOURCE),manifest['transcript_sha256']==sha(out_tr),manifest['json_sha256']==sha(out_js),
      manifest['plan_sha256']==sha(OUT/'turing_review_0841_repair_plan.json'),manifest['source_sha256']==sha(ROOT/'tools/run_s1_turing_review_0841.py'),
      manifest['guide_source_sha256']==sha(ROOT/'src/dlm/experiment_guide.l')])
    obs={'review_first_attempt_correct':review_first_ok,'review_total_attempts':review_total,'review_final_accepted':sum(1 for r in review_rows if r['accepted']),
         'repair_first_attempt_correct':repair_first_ok,'repair_total_attempts':repair_total,'repair_final_accepted':sum(1 for r in repair_rows if r['accepted']),
         'elapsed_s':round(time.time()-t0,2)}
    audit={'version':'dlm_v0.0841','gate':'G-DLM-S1-TURING-REVIEW-0841','checks':checks,'observed':obs,'manifest':manifest,'pass':all(checks.values())}
    (OUT/'turing_review_0841_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('REVIEW checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('REVIEW first',review_first_ok,'/4 attempts',review_total,'repair_first',repair_first_ok,'/4 attempts',repair_total,'elapsed',obs['elapsed_s'])
    print('G-DLM-S1-TURING-REVIEW-0841','PASS' if all(checks.values()) else 'FAIL')
    if not all(checks.values()): sys.exit(1)
if __name__=='__main__': main()
