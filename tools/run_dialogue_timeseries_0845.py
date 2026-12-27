#!/usr/bin/env python3
"""G-DLM-DIALOGUE-TIMESERIES-0845: append-only S1<->DLM dialogue time series journal; runs 3 structured Horn dialogue rounds with growing verified library and appends historical/live observations."""
import argparse, hashlib, importlib.util, json, os, random, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0844'); MARU=Path('/research/maru_v0.0034'); MODEL_DIR=Path('/research/models/Superintelligence-1')
LEDGER=ROOT/'data/dialogue_timeseries_0845.jsonl'; OUT=ROOT/'out'; OUT.mkdir(exist_ok=True); LEDGER.parent.mkdir(exist_ok=True)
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
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())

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
        r,_,_=select.select([self.p.stdout],[],[],timeout); return self.p.stdout.readline() if r else ''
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
    try:
        clo=ded.HornKernel(opt).closure(set(task['facts']))
    except Exception:
        return 'invalid_rule_or_unsafe'
    for p in task['pos']:
        if p not in clo: return 'missing_'+re.sub(r'[^A-Za-z0-9_]','_',p[0]+'_'+'_'.join(p[1]))
    for n in task['neg']:
        if n in clo: return 'forbidden_'+re.sub(r'[^A-Za-z0-9_]','_',n[0]+'_'+'_'.join(n[1]))
    return 'not_exact'
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec
def ledger_lines():
    if not LEDGER.exists(): return []
    return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()]
def seed_ledger():
    lines=ledger_lines()
    if lines: return
    p=Path('/research/dlm_v0.0844/out/dialogue_progress_0844.json')
    if not p.exists(): raise RuntimeError('v0844 dialogue progress json missing')
    d=json.loads(p.read_text())
    for t in d.get('turing_ledger',[]):
        ledger_append({'kind':'natural_turing','label':t['version'],'version':t['version'],'source':t['source'],'source_sha256':t['source_sha256'],
                       'metrics':{k:t.get(k) for k in ('verdict','confidence','human_likeness','coherence','turns','pass_human')}})
    for s in d.get('structured_ledger',[]):
        ledger_append({'kind':'structured_history','label':s['version']+':'+s['interaction'],'version':s['version'],'source':s['source'],'source_sha256':s['source_sha256'],
                       'metrics':{k:v for k,v in s.items() if k not in ('version','interaction','source','source_sha256')}})
    for b in d.get('battery',[]):
        ledger_append({'kind':'natural_battery','label':b['checkpoint'],'version':b['checkpoint'],'source':'/research/dlm_v0.0844/out/dialogue_progress_0844.json',
                       'metrics':{'score':b['score'],'max':b['max']}})

def run_horn_round(guide,llm,tasks,row_order,round_i,library_rules):
    history=[]; R=lambda s,v: history.append({'speaker':s,'text':str(v)})
    initial_correct=0; recovered=0; attempts_total=0; final_sound=0; rows=[]; lib_start=len(library_rules)
    rng=random.Random(8380)
    for ti,task in enumerate(tasks,1):
        opts=list(task['options']); order=list(range(len(opts))); random.Random(8380+ti).shuffle(order)
        opts=[opts[i] for i in order]
        g=strip_tag(guide.task(ti)); R('DLM-guide',g)
        remaining=list(range(len(opts))); attempts=0; accepted=False; fb=''
        while remaining and attempts<len(opts):
            attempts+=1; attempts_total+=1
            libtext=('Verified rule structures from earlier dialogue rounds:\n'+'\n'.join(library_rules)) if library_rules else 'Shared verified rule library is empty.'
            prompt=ded.task_prompt(task)+'\n'+libtext+'\nDLM guide: '+g
            if attempts>1: prompt+='\nDLM kernel feedback: '+fb
            best,scores=llm.choose(prompt,[ded.canon_ruleset(opts[i]) for i in remaining])
            pick=remaining.pop(best); opt=opts[pick]
            R('Superintelligence-1',f"round={round_i} task={task['name']} attempt={attempts} candidate_{pick+1} scores={[round(x,3) for x in scores]}")
            ok=ded.HornKernel(opt).satisfies(opt,task['facts'],task['pos'],task['neg'])
            if ok:
                fbt=strip_tag(guide.feedback(task['name'],attempts,'verified','none')); R('DLM-guide',fbt)
                sm=strip_tag(guide.store(f"r{round_i}_{task['name']}")); R('DLM-guide',sm)
                final_sound+=1; accepted=True
                if attempts==1: initial_correct+=1
                else: recovered+=1
                ruletext=ded.canon_ruleset(opt)
                if ruletext not in library_rules: library_rules.append(ruletext)
                break
            code=counterexample(task,opt); fb=strip_tag(guide.feedback(task['name'],attempts,'rejected',code)); R('DLM-guide',fb); R('DLM-kernel',f"round={round_i} task={task['name']} rejected counterexample={code}")
        rows.append({'task':task['name'],'attempts':attempts,'accepted':accepted,'first_attempt_correct':(attempts==1)})
    tr=OUT/f'timeseries_horn_round{round_i}_transcript.txt'; js=OUT/f'timeseries_horn_round{round_i}_transcript.json'
    tr.write_text('\n'.join(f"{h['speaker']}: {h['text']}" for h in history)+'\n')
    js.write_text(json.dumps({'round':round_i,'initial_correct':initial_correct,'recovered':recovered,'final_sound':final_sound,'attempts_total':attempts_total,
        'mean_checks':round(attempts_total/len(tasks),3),'library_start':lib_start,'library_end':len(library_rules),'rows':rows,'history':history},ensure_ascii=False,indent=2))
    rec={'kind':'structured_horn_round','label':f'round{round_i}','version':'dlm_v0.0845','timestamp':now(),
         'metrics':{'initial_correct':initial_correct,'recovered':recovered,'final_sound':final_sound,'attempts_total':attempts_total,
                    'mean_checks':round(attempts_total/len(tasks),3),'library_start':lib_start,'library_end':len(library_rules),'tasks':len(tasks)},
         'transcript':str(tr),'transcript_sha256':sha(tr),'json_sha256':sha(js)}
    ledger_append(rec); return rec

def run_natural_battery_v0845():
    spec=importlib.util.spec_from_file_location('ap844','/research/dlm_v0.0844/tools/audit_dialogue_progress_0844.py')
    ap=importlib.util.module_from_spec(spec); spec.loader.exec_module(ap)
    lines=ap.INIT+[':gtalk '+q for _,q in ap.PROBES]
    rc,out=ap.run_dlm(ROOT,lines,timeout=120)
    A=dict(zip([k for k,_ in ap.PROBES],ap.answers(out,len(ap.PROBES))))
    sc=ap.score_probes(A); total=sum(1 for v in sc.values() if v)
    rec={'kind':'natural_battery','label':'v0.0845','version':'dlm_v0.0845','timestamp':now(),
         'metrics':{'score':total,'max':len(ap.PROBES),'checks':sc,'rc':rc}}
    ledger_append(rec); return rec

def ensure_seed():
    if not LEDGER.exists(): LEDGER.write_text('')
    seed_ledger()

def check_and_report():
    rows=ledger_lines(); checks={}; obs={}
    checks['ledger_exists']=(LEDGER.exists() and len(rows)>=1)
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['valid_json_lines']=all(isinstance(r,dict) and 'kind' in r and 'metrics' in r for r in rows)
    horn=[r for r in rows if r.get('kind')=='structured_horn_round']
    checks['three_horn_rounds']=(len(horn)>=3 and [r['label'] for r in horn[-3:]]==['round1','round2','round3'])
    checks['horn_rounds_sound_12']=(len(horn)>=3 and all(r['metrics'].get('final_sound')==12 and r['metrics'].get('tasks')==12 for r in horn[-3:]))
    checks['library_grows_11_unique_rules']=(len(horn)>=3 and horn[-1]['metrics'].get('library_end')>=11 and horn[-1]['metrics'].get('final_sound')==12)
    checks['battery_history_ge_5']=(len([r for r in rows if r.get('kind')=='natural_battery'])>=5)
    checks['turing_history_ge_8']=(len([r for r in rows if r.get('kind')=='natural_turing'])>=8)
    checks['structured_history_present']=(len([r for r in rows if r.get('kind')=='structured_history'])>=4)
    # report
    lines=['S1<->DLM DIALOGUE TIME SERIES JOURNAL (v0.0845)','',f'ledger: {LEDGER} ({len(rows)} records)','']
    lines.append('A. Natural Turing observations (append-only history):')
    for r in [x for x in rows if x.get('kind')=='natural_turing']:
        m=r['metrics']; lines.append(f"  {r['label']}: {m.get('verdict')} conf={m.get('confidence')} human={m.get('human_likeness')} coh={m.get('coherence')} pass={m.get('pass_human')}")
    lines.append('')
    lines.append('B. Structured S1<->DLM interaction history:')
    for r in [x for x in rows if x.get('kind')=='structured_history']:
        lines.append(f"  {r['label']}: {json.dumps(r['metrics'],sort_keys=True)}")
    lines.append('')
    lines.append('C. Natural dialogue battery time series:')
    for r in [x for x in rows if x.get('kind')=='natural_battery']:
        m=r['metrics']; lines.append(f"  {r['label']}: {m.get('score')}/{m.get('max')}")
    lines.append('')
    lines.append('D. New S1<->DLM Horn dialogue rounds (same 12 tasks, growing verified library):')
    for r in horn:
        m=r['metrics']; lines.append(f"  {r['label']}: first_attempt={m.get('initial_correct')}/12 recovered={m.get('recovered')} final={m.get('final_sound')}/12 mean_checks={m.get('mean_checks')} library={m.get('library_start')}->{m.get('library_end')}")
    lines.append('')
    lines.append('Interpretation: the journal appends each dialogue round/version observation; compare first_attempt/mean_checks/library across rounds and battery across versions.')
    report=OUT/'dialogue_timeseries_0845_report.txt'; report.write_text('\n'.join(lines)+'\n')
    js=OUT/'dialogue_timeseries_0845.json'
    js.write_text(json.dumps({'version':'dlm_v0.0845','gate':'G-DLM-DIALOGUE-TIMESERIES-0845','gpu_used':False,'ledger':str(LEDGER),
        'ledger_sha256':sha(LEDGER),'records':rows,'summary':{'structured_rounds':[{'label':r['label'],**r['metrics']} for r in horn],
        'battery':[{'label':r['label'],**r['metrics']} for r in rows if r.get('kind')=='natural_battery'],
        'turing':[{'label':r['label'],**r['metrics']} for r in rows if r.get('kind')=='natural_turing']}},ensure_ascii=False,indent=2))
    return rows,checks,report,js

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time(); ensure_seed()
    if args.append or not args.check:
        guide=GuideDLM(); llm=LLMChoice(); tasks=ded.mk_tasks(); library=[]
        for r in (1,2,3):
            rec=run_horn_round(guide,llm,tasks,None,r,library)
            print('APPEND round',r,'first',rec['metrics']['initial_correct'],'recovered',rec['metrics']['recovered'],'mean_checks',rec['metrics']['mean_checks'],'lib',rec['metrics']['library_start'],'->',rec['metrics']['library_end'])
        guide.close()
        nat=run_natural_battery_v0845(); print('APPEND natural_battery',nat['metrics']['score'],'/',nat['metrics']['max'])
    rows,checks,report,js=check_and_report()
    # manifest + audit
    manifest={'version':'dlm_v0.0845','gate':'G-DLM-DIALOGUE-TIMESERIES-0845','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),
              'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_dialogue_timeseries_0845.py')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'dialogue_timeseries_0845_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_dialogue_timeseries_0845.py')])
    # base untouched/no weights
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['base_untouched']=(sha(ROOT/'src/dlm/neurosym_chat.l')==sha(BASE/'src/dlm/neurosym_chat.l'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0845','gate':'G-DLM-DIALOGUE-TIMESERIES-0845','checks':checks,'observed':{'records':len(rows),'ledger_sha256':manifest['ledger_sha256'],'elapsed_s':round(time.time()-t0,2)},'manifest':manifest,'pass':ok}
    (OUT/'dialogue_timeseries_0845_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('TIMESERIES checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('TIMESERIES ledger_sha256',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-DIALOGUE-TIMESERIES-0845','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
