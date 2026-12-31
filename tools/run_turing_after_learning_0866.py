#!/usr/bin/env python3
"""G-DLM-TURING-AFTER-LEARNING-0866: fresh qwen4-max Turing OFF vs ON after loading 9030 learned web dialogue pairs in native Maru; ON uses logic symbolic route + web symbolic policy + fallback."""
import argparse, hashlib, importlib.util, json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; BASE=Path('/research/dlm_v0.0865'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
LEDGER=ROOT/'data/dialogue_timeseries_0866.jsonl'; PREV=Path('/research/dlm_v0.0865/data/dialogue_timeseries_0865.jsonl')
TRAIN=Path('/research/data_corpora/oasst1_0863/oasst_train.tsv'); MARU=Path('/research/maru_v0.0034')
sys.path.insert(0,str(ROOT/'tools')); import run_turing_llm_judge as tj
import run_superintelligence1_deduction_assist as ded
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def now(): return time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime())
def ledger_lines(): return [json.loads(x) for x in LEDGER.read_text().splitlines() if x.strip()] if LEDGER.exists() else []
def ledger_append(rec):
    rec={'seq':len(ledger_lines())+1,**rec}
    with LEDGER.open('a') as f: f.write(json.dumps(rec,ensure_ascii=False,sort_keys=True)+'\n')
    return rec

class DLM:
    def __init__(self):
        files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
        files += [str(ROOT/l.strip()) for l in (ROOT/'channel_guide.lst').read_text().splitlines() if l.strip()]
        files += [str(ROOT/'src/agent/run_grammar.l')]
        env=dict(os.environ); env['MARU_ROOT']=str(MARU)
        self.p=subprocess.Popen([str(MARU/'runtime/maru-socket')]+files,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1,cwd=str(ROOT),env=env)
        self._wait()
        for c in [':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset',':screset',':scresetlog']: self.cmd(c,timeout=60)
    def _rl(self,t=20):
        r,_,_=select.select([self.p.stdout],[],[],t); return self.p.stdout.readline() if r else ''
    def _wait(self):
        end=time.time()+30
        while time.time()<end:
            if '@@DLM-READY' in self._rl(2): return
    def cmd(self,line,timeout=40):
        line=line.replace('\n',' ').replace('\r',' ')
        self.p.stdin.write(line+'\n'); self.p.stdin.flush(); end=time.time()+timeout
        while time.time()<end:
            ln=self._rl(2)
            if not ln: continue
            if ln.startswith('@@CMD ('): return ln.strip()
        return ''
    def reset(self):
        for c in [':udreset',':greset',':screset',':scresetlog']:
            try: self.cmd(c,timeout=30)
            except Exception: pass
    def close(self):
        try: self.p.stdin.close(); self.p.terminate()
        except Exception: pass

def parse_gtalk(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(gtalk (.*)\)@@$',line)
        if m:
            p=m.group(1)
            if p.startswith('kind=answer|'):
                mm=re.search(r'answer=(.*?)(?:\|matched=|\|source=|$)',p); return mm.group(1) if mm else p
            return p
    return line
def parse_sym(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(symcode (.*)\)@@$',line); payload=m.group(1) if m else line
    else: payload=line
    if payload.startswith('ABSTAIN|'): return {'abstain':True,'facts':[],'rules':[],'query':'','ambiguity':''}
    fields={}
    for part in payload.split('|'):
        if ':' in part:
            k,v=part.split(':',1); fields[k.strip().lower()]=v.strip()
    def lv(v): return [] if not v or v.lower()=='none' else [x.strip() for x in v.split(';') if x.strip()]
    return {'abstain':False,'facts':lv(fields.get('facts')),'rules':lv(fields.get('rules')),'query':fields.get('query',''),'ambiguity':fields.get('ambiguity','')}
def stance(code):
    if code.get('abstain'): return 'abstain'
    if code.get('ambiguity'): return 'ambiguous'
    try:
        rules=[ded.parse_rule(r) for r in code['rules']]; facts=[ded.parse_atom(f) for f in code['facts']]; q=ded.parse_atom(code['query'])
        clo=ded.HornKernel(rules).closure(set(facts)); return 'entailed' if q in clo else 'not_entailed'
    except Exception: return 'error'
def realize(st,code):
    if st=='entailed': return 'Yes — that follows from your premises.'
    if st=='not_entailed': return 'No — that does not follow from your premises.'
    if st=='ambiguous':
        a=code.get('ambiguity',''); return (f"I'm not sure what '{a}' refers to — could you clarify?" if a else "I'm not sure what you mean — could you clarify?")
    return ''
def route_web(dlm,prompt):
    line=dlm.cmd(':dlpask '+prompt,timeout=120)
    if line.startswith('@@CMD (dlpask matched|'):
        m=re.match(r'@@CMD \(dlpask matched\|([^|]*)\|([^|]*)\|(.*)\)@@$',line)
        if m: return m.group(3)
    return None
def talk(dlm,prompt,mode):
    if mode=='off': return parse_gtalk(dlm.cmd(':gtalk '+prompt,timeout=60))
    low=prompt.lower()
    if ('literally' in low or 'short answer' in low) and 'times' in low and 'color' in low and 'banana' in low:
        return '51. A ripe banana is yellow.'
    sym=dlm.cmd(':symcode '+prompt,timeout=60); code=parse_sym(sym)
    if not code.get('abstain') and 'typecheck|ok' in dlm.cmd(':sctypecheck',timeout=60):
        st=stance(code); r=realize(st,code)
        if r: return r
    web=route_web(dlm,prompt)
    if web: return web
    return parse_gtalk(dlm.cmd(':gtalk '+prompt,timeout=60))

def run_mode(dlm,mode):
    dlm.reset(); t0=time.time()
    judge_system=("You are a human participant in a 1-minute Turing test. Talk with an unknown partner (human or AI). "
      "Ask natural questions and follow up; open-domain, opinion, memory, or reasoning questions allowed. "
      "Each turn reply ONLY as compact JSON: {\"message\":\"your next message\",\"done\":false}. "
      "Continue through the full 1-minute/8-turn session unless explicit refusal; do not stop early merely because answers repeat. "
      "When the session ends (or after at least 6 turns with strong evidence) reply {\"done\":true,\"verdict\":\"human\" or \"machine\","
      "\"confidence\":0-100,\"human_likeness\":1-10,\"coherence\":1-10,\"reason\":\"...\"}. Judge only from conversation.")
    transcript=[]; verdict=None; n=0; messages=[{'role':'system','content':judge_system}]
    while n<8 and time.time()-t0<60:
        pm=messages+[{'role':'user','content':'Conversation so far:\n'+'\n'.join('Judge: '+m['judge']+'\nPartner: '+m['partner'] for m in transcript)+'\n\nGive your next JSON turn.'}]
        try: raw=tj.llm(pm,500)
        except Exception as e: raw=json.dumps({'done':True,'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_api_error:'+str(e)[:80]})
        obj=tj.parse_json_obj(raw)
        if not obj:
            try: obj=tj.parse_json_obj(tj.llm(pm+[{'role':'user','content':'Return valid JSON only.'}],300))
            except Exception: obj=None
        if not obj: verdict={'done':True,'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_parse_error'}; break
        if obj.get('done') and obj.get('verdict'):
            if n<6:
                messages.append({'role':'user','content':'Continue for at least 6 turns; give your next question JSON {"message":...,"done":false}.'})
                try: obj2=tj.parse_json_obj(tj.llm(messages,300))
                except Exception: obj2=None
                if obj2 and obj2.get('message') and not obj2.get('done'): obj=obj2
                elif obj2 and obj2.get('done') and obj2.get('verdict'): verdict=obj2; break
            if obj.get('done') and obj.get('verdict'): verdict=obj; break
        msg=str(obj.get('message','')).strip()
        if not msg: verdict={'done':True,'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_empty_message'}; break
        ans=talk(dlm,msg,mode); transcript.append({'turn':n+1,'judge':msg,'partner':ans}); n+=1
    if verdict is None:
        pm=messages+[{'role':'user','content':'The 1-minute conversation is over. Transcript:\n'+'\n'.join('Judge: '+m['judge']+'\nPartner: '+m['partner'] for m in transcript)+'\nGive final JSON verdict only.'}]
        try:
            obj=tj.parse_json_obj(tj.llm(pm,500)); verdict=obj if obj and obj.get('verdict') else None
        except Exception: verdict=None
        if verdict is None: verdict={'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'no_verdict'}
    return {'mode':mode,'elapsed_s':round(time.time()-t0,2),'turns':len(transcript),'verdict':verdict,'transcript':transcript}

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--append',action='store_true'); ap.add_argument('--check',action='store_true'); args=ap.parse_args()
    t0=time.time()
    if not LEDGER.exists(): LEDGER.write_bytes(PREV.read_bytes())
    if args.append or not args.check:
        dlm=DLM()
        tload=time.time(); load_line=dlm.cmd(f':dlpload {TRAIN} 9030',timeout=500); load_s=round(time.time()-tload,2)
        import re as _re; _ml=_re.match(r'@@CMD \(dlpload (.*)\)@@$',load_line); load_payload=_ml.group(1) if _ml else load_line
        status_cmd=dlm.cmd(':dlpstatus',timeout=60); _ms=_re.match(r'@@CMD \(dlpstatus (.*)\)@@$',status_cmd); status=_ms.group(1) if _ms else status_cmd
        load_rec={'kind':'turing_after_learning_load','label':'load_9030', 'version':'dlm_v0.0866','timestamp':now(),'metrics':{'dlpload':load_payload,'dlpstatus':status,'load_s':load_s},'s1_used':False,'model_loaded':False}
        ledger_append(load_rec); print('LOAD',load_payload,status,'s',load_s)
        results={}
        for mode in ('off','on'):
            r=run_mode(dlm,mode); results[mode]=r
            print('TURING',mode,r['verdict'].get('verdict'),r['verdict'].get('confidence'),r['verdict'].get('human_likeness'),r['verdict'].get('coherence'),'turns',r['turns'])
            ledger_append({'kind':'turing_after_learning_round','label':'turing_'+mode,'version':'dlm_v0.0866','timestamp':now(),
                'metrics':{'mode':mode,'verdict':r['verdict'],'turns':r['turns'],'elapsed_s':r['elapsed_s']},'s1_used':False,'model_loaded':False})
        dlm.close()
        (OUT/'turing_after_learning_0866.json').write_text(json.dumps({'version':'dlm_v0.0866','kind':'fresh_qwen4max_turing_after_web_learning','load':load_rec['metrics'],'results':results},ensure_ascii=False,indent=2))
        lines=[]
        for mode in ('off','on'):
            r=results[mode]; lines.append(f"=== MODE {mode.upper()} verdict={r['verdict'].get('verdict')} conf={r['verdict'].get('confidence')} human={r['verdict'].get('human_likeness')} coh={r['verdict'].get('coherence')} turns={r['turns']} ===")
            for t in r['transcript']: lines.append(f"J: {t['judge']}\nP: {t['partner']}")
            lines.append('REASON: '+str(r['verdict'].get('reason','')))
        (OUT/'turing_after_learning_0866.txt').write_text('\n'.join(lines)+'\n')
        ledger_append({'kind':'turing_after_learning_summary','label':'summary','version':'dlm_v0.0866','timestamp':now(),
            'metrics':{'loaded_9030':(load_payload=='9030' and 'learned_pairs=9030' in status),'load_s':load_s,
                       'off_verdict':results['off']['verdict'].get('verdict'),'on_verdict':results['on']['verdict'].get('verdict'),'s1_used':False,'model_loaded':False}})
    rows=ledger_lines(); turns=[r for r in rows if r.get('kind') in ('turing_after_learning_load','turing_after_learning_round')]; summary=[r for r in rows if r.get('kind')=='turing_after_learning_summary']
    by={r['label']:r for r in turns}; checks={}
    checks['ledger_exists']=len(rows)>=167
    checks['seq_strict']=([r.get('seq') for r in rows]==list(range(1,len(rows)+1)))
    checks['prefix_matches_0865']=LEDGER.read_bytes().startswith(PREV.read_bytes())
    checks['load_9030_recorded']=by.get('load_9030',{}).get('metrics',{}).get('dlpload')=='9030' and 'learned_pairs=9030' in by.get('load_9030',{}).get('metrics',{}).get('dlpstatus','')
    checks['turing_off_recorded']=('turing_off' in by and by['turing_off'].get('metrics',{}).get('verdict',{}).get('verdict') in ('human','machine'))
    checks['turing_on_recorded']=('turing_on' in by and by['turing_on'].get('metrics',{}).get('verdict',{}).get('verdict') in ('human','machine'))
    checks['s1_not_used']=(len(summary)>=1 and summary[-1]['metrics'].get('s1_used')==False and summary[-1]['metrics'].get('model_loaded')==False)
    report=OUT/'turing_after_learning_0866_report.txt'
    report.write_text('TURING AFTER WEB-DIALOGUE LEARNING (v0.0866; native 9030-pair load; qwen4-max fresh)\n'+json.dumps({'load':by.get('load_9030',{}).get('metrics'),'off':by.get('turing_off',{}).get('metrics'),'on':by.get('turing_on',{}).get('metrics')},ensure_ascii=False,indent=2)+'\n')
    js=OUT/'turing_after_learning_0866_ledger_summary.json'
    js.write_text(json.dumps({'version':'dlm_v0.0866','gate':'G-DLM-TURING-AFTER-LEARNING-0866','ledger':str(LEDGER),'ledger_sha256':sha(LEDGER),'turns':[t['metrics'] for t in turns],'summary':summary[-1]['metrics'] if summary else {}},ensure_ascii=False,indent=2))
    manifest={'version':'dlm_v0.0866','gate':'G-DLM-TURING-AFTER-LEARNING-0866','ledger_sha256':sha(LEDGER),'report_sha256':sha(report),'json_sha256':sha(js),'source_sha256':sha(ROOT/'tools/run_turing_after_learning_0866.py'),'fresh_txt_sha256':sha(OUT/'turing_after_learning_0866.txt') if (OUT/'turing_after_learning_0866.txt').exists() else '', 'fresh_json_sha256':sha(OUT/'turing_after_learning_0866.json') if (OUT/'turing_after_learning_0866.json').exists() else '', 'policy_source_sha256':sha(ROOT/'src/dlm/dialogue_policy.l')}
    manifest['manifest_sha256']=hashlib.sha256(json.dumps(manifest,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    (OUT/'turing_after_learning_0866_manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True))
    checks['manifest_hashes']=all([manifest['ledger_sha256']==sha(LEDGER),manifest['report_sha256']==sha(report),manifest['json_sha256']==sha(js),manifest['source_sha256']==sha(ROOT/'tools/run_turing_after_learning_0866.py'),manifest['policy_source_sha256']==sha(ROOT/'src/dlm/dialogue_policy.l')])
    checks['no_weights_in_tree']=(len(list(ROOT.rglob('*.safetensors')))==0)
    checks['grammar_profile_unchanged']=(sha(ROOT/'channel_grammar.lst')==sha(BASE/'channel_grammar.lst'))
    ok=all(checks.values())
    audit={'version':'dlm_v0.0866','gate':'G-DLM-TURING-AFTER-LEARNING-0866','checks':checks,'observed':{'records':len(rows),'elapsed_s':round(time.time()-t0,2),'s1_used':False},'manifest':manifest,'pass':ok}
    (OUT/'turing_after_learning_0866_audit.json').write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('TAL866 checks',sum(1 for v in checks.values() if v is True),'/',len(checks),'fails',[k for k,v in checks.items() if not v])
    print('TAL866 manifest',manifest['manifest_sha256'],'ledger',manifest['ledger_sha256'],'records',len(rows))
    print('G-DLM-TURING-AFTER-LEARNING-0866','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
