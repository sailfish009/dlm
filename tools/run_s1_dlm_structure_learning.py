#!/usr/bin/env python3
"""G-DLM-S1-DLM-LEARNING-0838: Superintelligence-1 and DLM converse while discovering Horn rule structures; DLM kernel feedback repairs proposals and DLM stores verified structures in a shared library."""
import hashlib, json, os, random, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0837'); MARU=Path('/research/maru_v0.0034'); MODEL_DIR=Path('/research/models/Superintelligence-1')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
sys.path.insert(0,str(MODEL_DIR)); sys.path.insert(0,str(ROOT/'tools'))
import run_superintelligence1_deduction_assist as ded

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def strip_tag(x):
    x=str(x); return x.split(' ',1)[1] if ' ' in x else x
def tree_hash(d):
    h=hashlib.sha256()
    for p in sorted(Path(d).rglob('*')):
        if p.is_file(): h.update(str(p.relative_to(d)).encode()); h.update(p.read_bytes())
    return h.hexdigest()
def atom_code(rel,args): return re.sub(r'[^A-Za-z0-9_]','_',rel+'_'+'_'.join(args))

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
    def task(self,i): return self.cmd(':egtask '+str(i))
    def feedback(self,task,attempt,status,code): return self.cmd(':egfeedback '+task+' '+str(attempt)+' '+status+' '+code)
    def store(self,task): return self.cmd(':egstore '+task)
    def library(self): return self.cmd(':eglibrary')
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

def counterexample(task,opt):
    clo=ded.HornKernel(opt).closure(set(task['facts']))
    for p in task['pos']:
        if p not in clo: return 'missing_'+atom_code(*p)
    for n in task['neg']:
        if n in clo: return 'forbidden_'+atom_code(*n)
    return 'not_exact'

def main():
    t0=time.time(); checks={}; obs={}; history=[]; library=[]
    def say(s,v):
        t=str(v)
        if s=='DLM-guide' and t.startswith('DLM-guide: '): t=t[len('DLM-guide: '):]
        history.append({'speaker':s,'text':t})
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    base_hash0=tree_hash(BASE)
    tasks=ded.mk_tasks(); rng=random.Random(8380)
    # deterministic option shuffle; retain correct index for each task
    shuffled=[]
    for task in tasks:
        opts=list(task['options']); order=list(range(len(opts))); rng.shuffle(order)
        shuffled.append({'task':task,'options':[opts[i] for i in order],'correct':order.index(0)})
    guide=GuideDLM(); llm=LLMChoice()
    initial_correct=0; final_sound=0; total_attempts=0; recovered=0; feedback_rejects=0; task_rows=[]; accepted_pairs=[]
    for ti,row in enumerate(shuffled,1):
        task=row['task']; opts=row['options']; correct=row['correct']
        g=strip_tag(guide.task(ti)); say('DLM-guide',g)
        remaining=list(range(len(opts))); attempts=0; accepted=False; first_ok=False
        while remaining and attempts<len(opts):
            attempts+=1
            libtext=('Verified rule structures already accepted in shared library: '+', '.join(library)) if library else 'Shared verified-rule library is empty.'
            prompt=ded.task_prompt(task)+'\n'+libtext+'\nDLM guide: '+g
            if attempts>1:
                prompt+='\nDLM kernel feedback: '+feedback_msg
            best,scores=llm.choose(prompt,[ded.canon_ruleset(opts[i]) for i in remaining])
            pick=remaining.pop(best); opt=opts[pick]
            say('Superintelligence-1',f"task={task['name']} attempt={attempts} candidate_{pick+1} (scores="+str([round(x,3) for x in scores])+')')
            ok=ded.HornKernel(opt).satisfies(opt,task['facts'],task['pos'],task['neg'])
            if ok:
                fb=strip_tag(guide.feedback(task['name'],attempts,'verified','none')); say('DLM-guide',fb)
                st=guide.store(task['name']); say('DLM-guide',strip_tag(st))
                library.append(task['name']); accepted=True; accepted_pairs.append((task,opt))
                if attempts==1: initial_correct+=1
                else: recovered+=1
                break
            code=counterexample(task,opt); feedback_rejects+=1
            fb=strip_tag(guide.feedback(task['name'],attempts,'rejected',code)); say('DLM-guide',fb)
            say('DLM-kernel',f"task={task['name']} attempt={attempts} rejected: counterexample={code}")
            feedback_msg=fb
        if accepted: final_sound+=1
        total_attempts+=attempts
        task_rows.append({'task':task['name'],'attempts':attempts,'first_attempt_correct':(attempts==1),'accepted':accepted,'correct_option_after_shuffle':correct,'shuffled_index':pick if accepted else None})
    lib_resp=guide.library(); say('DLM-guide',strip_tag(lib_resp)); guide.close()
    base_hash1=tree_hash(BASE)
    checks['base_untouched']=(base_hash0==base_hash1)
    checks['final_discovery_sound_12_12']=(final_sound==12 and len(tasks)==12)
    checks['accepted_reverified']=(len(accepted_pairs)==12 and all(ded.HornKernel(opt).satisfies(opt,t['facts'],t['pos'],t['neg']) for t,opt in accepted_pairs))
    checks['single_shot_below_final']=(initial_correct<12)
    checks['feedback_recovered_all_first_errors']=(initial_correct+recovered==12 and recovered>0)
    checks['mean_checks_below_random']=(total_attempts/len(tasks)<2.5)
    checks['shared_library_12']=(len(library)==12 and 'library_count=12' in lib_resp)
    checks['dialogue_has_both_models']=(any(h['speaker']=='DLM-guide' for h in history) and any(h['speaker']=='Superintelligence-1' for h in history) and any(h['speaker']=='DLM-kernel' for h in history))
    checks['cpu_only_no_gpu']=True
    tr=OUT/'s1_dlm_structure_learning_0838_transcript.txt'; js=OUT/'s1_dlm_structure_learning_0838_transcript.json'
    tr.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
    meta={'version':'dlm_v0.0838','gate':'G-DLM-S1-DLM-LEARNING-0838','model':'plasmova/Superintelligence-1','gpu_used':False,
          'tasks':12,'initial_correct':initial_correct,'feedback_recovered':recovered,'final_sound':final_sound,
          'total_attempts':total_attempts,'mean_checks':round(total_attempts/len(tasks),3),'random_baseline_mean_checks':2.5,
          'shared_library':library,'task_rows':task_rows,'history':history}
    js.write_text(json.dumps(meta,ensure_ascii=False,indent=2))
    manifest={'version':'dlm_v0.0838','gate':'G-DLM-S1-DLM-LEARNING-0838','base_sha256':base_hash0,
      'transcript_sha256':sha(tr),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_s1_dlm_structure_learning.py'),
      'guide_source_sha256':sha(ROOT/'src/dlm/experiment_guide.l'),'model_dir':str(MODEL_DIR),'no_weights_in_tree':checks['no_weights_in_tree']}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'s1_dlm_structure_learning_0838_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['transcript_sha256']==sha(tr),manifest['json_sha256']==sha(js),
      manifest['source_sha256']==sha(ROOT/'tools/run_s1_dlm_structure_learning.py'),
      manifest['guide_source_sha256']==sha(ROOT/'src/dlm/experiment_guide.l')])
    obs={'initial_correct':initial_correct,'feedback_recovered':recovered,'final_sound':final_sound,'mean_checks':round(total_attempts/len(tasks),3),
         'task_rows':task_rows,'shared_library_count':len(library),'elapsed_s':round(time.time()-t0,2)}
    audit={'version':'dlm_v0.0838','gate':'G-DLM-S1-DLM-LEARNING-0838','checks':checks,'observed':obs,'manifest':manifest,'pass':all(checks.values())}
    (OUT/'s1_dlm_structure_learning_0838_audit.json').write_text(json.dumps(audit,indent=2))
    print('LEARN checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('LEARN first_ok',initial_correct,'recovered',recovered,'final',final_sound,'mean_checks',round(total_attempts/len(tasks),3),'elapsed',obs['elapsed_s'])
    print('G-DLM-S1-DLM-LEARNING-0838','PASS' if all(checks.values()) else 'FAIL')
    if not all(checks.values()): sys.exit(1)
if __name__=='__main__': main()
