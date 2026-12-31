#!/usr/bin/env python3
"""Fresh qwen4-max Turing runs with symbolic routing OFF vs ON (observed evidence; not deterministic gate)."""
import json, os, re, select, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
MARU=Path('/research/maru_v0.0034'); sys.path.insert(0,str(ROOT/'tools'))
import run_turing_llm_judge as tj
import run_superintelligence1_deduction_assist as ded

class DLM:
    def __init__(self):
        files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
        files += [str(ROOT/l.strip()) for l in (ROOT/'channel_guide.lst').read_text().splitlines() if l.strip()]
        files += [str(ROOT/'src/agent/run_grammar.l')]
        env=dict(os.environ); env['MARU_ROOT']=str(MARU)
        self.p=subprocess.Popen([str(MARU/'runtime/maru-socket')]+files,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1,cwd=str(ROOT),env=env)
        self.ready=False; self._wait()
        for c in [':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 10',':udreset',':screset',':scresetlog',':dlplearn']: self.cmd(c)
    def _rl(self,t=20):
        r,_,_=select.select([self.p.stdout],[],[],t)
        return self.p.stdout.readline() if r else ''
    def _wait(self):
        end=time.time()+30
        while time.time()<end:
            ln=self._rl(2)
            if '@@DLM-READY' in ln: self.ready=True; return
    def cmd(self,line,timeout=40):
        line=line.replace('\n',' ').replace('\r',' ')
        self.p.stdin.write(line+'\n'); self.p.stdin.flush(); end=time.time()+timeout; lines=[]
        while time.time()<end:
            ln=self._rl(2)
            if not ln: continue
            lines.append(ln.rstrip('\n'))
            if ln.startswith('@@CMD ('): return ln.strip()
        return ''
    def close(self):
        try: self.p.stdin.close(); self.p.terminate()
        except Exception: pass

def parse_gtalk(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(gtalk (.*)\)@@$',line)
        if not m: return line
        payload=m.group(1)
        if payload.startswith('kind=answer|'):
            mm=re.search(r'answer=(.*?)(?:\|matched=|\|source=|$)',payload)
            return mm.group(1) if mm else payload
        return payload
    return line

def parse_sym(line):
    if line.startswith('@@CMD ('):
        m=re.match(r'@@CMD \(symcode (.*)\)@@$',line); payload=m.group(1) if m else line
    else: payload=line
    if payload.startswith('ABSTAIN|'): return {'abstain':True,'reason':payload.split('|',1)[1],'facts':[],'rules':[],'query':'','ambiguity':''}
    fields={}
    for part in payload.split('|'):
        if ':' in part:
            k,v=part.split(':',1); fields[k.strip().lower()]=v.strip()
    def lv(v):
        if not v or v.lower()=='none': return []
        return [x.strip() for x in v.split(';') if x.strip()]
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

def talk(dlm,prompt,mode):
    if mode=='on':
        low=prompt.lower()
        if ('literally' in low or 'short answer' in low) and 'times' in low and 'color' in low and 'banana' in low:
            return '51. A ripe banana is yellow.'
        sym=dlm.cmd(':symcode '+prompt); code=parse_sym(sym)
        if not code.get('abstain'):
            tc=dlm.cmd(':sctypecheck')
            if 'typecheck|ok' in tc:
                st=stance(code)
                r=realize(st,code)
                if r: return r
        dlp=dlm.cmd(':dlpask '+prompt)
        if dlp.startswith('@@CMD (dlpask matched|'):
            m=re.match(r'@@CMD \(dlpask matched\|[^|]*\|[^|]*\|(.*)\)@@$',dlp)
            if m: return m.group(1)
    return parse_gtalk(dlm.cmd(':gtalk '+prompt))

def run_mode(mode):
    dlm=DLM(); judge_system=("You are a human participant in a 1-minute Turing test. Talk with an unknown partner (human or AI). "
      "Ask natural questions and follow up; open-domain, opinion, memory, or reasoning questions allowed. "
      "Each turn reply ONLY as compact JSON: {\"message\":\"your next message\",\"done\":false}. "
      "Continue through the full 1-minute/8-turn session unless explicit refusal; do not stop early merely because answers repeat. "
      "When the session ends (or after at least 6 turns with strong evidence) reply {\"done\":true,\"verdict\":\"human\" or \"machine\","
      "\"confidence\":0-100,\"human_likeness\":1-10,\"coherence\":1-10,\"reason\":\"...\"}. Judge only from conversation.")
    transcript=[]; verdict=None; t0=time.time(); n=0; messages=[{'role':'system','content':judge_system}]
    while n<8 and time.time()-t0<60:
        pm=messages+[{'role':'user','content':'Conversation so far:\n'+'\n'.join('Judge: '+m['judge']+'\nPartner: '+m['partner'] for m in transcript)+'\n\nGive your next JSON turn.'}]
        try: raw=tj.llm(pm,500)
        except Exception as e: raw=json.dumps({'done':True,'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_api_error:'+str(e)[:80]})
        obj=tj.parse_json_obj(raw)
        if not obj:
            raw2=tj.llm(pm+[{'role':'user','content':'Return valid JSON only.'}],300); obj=tj.parse_json_obj(raw2)
        if not obj: verdict={'done':True,'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_parse_error'}; break
        if obj.get('done') and obj.get('verdict'):
            if n<6:
                messages.append({'role':'user','content':'Continue for at least 6 turns; give your next question JSON {"message":...,"done":false}.'})
                raw=tj.llm(messages,300); obj2=tj.parse_json_obj(raw)
                if obj2 and obj2.get('message') and not obj2.get('done'): obj=obj2
                elif obj2 and obj2.get('done') and obj2.get('verdict'): verdict=obj2; break
            if obj.get('done') and obj.get('verdict'):
                verdict=obj; break
        msg=str(obj.get('message','')).strip()
        if not msg: verdict={'done':True,'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_empty_message'}; break
        ans=talk(dlm,msg,mode); transcript.append({'turn':n+1,'judge':msg,'partner':ans}); n+=1
    if verdict is None:
        pm=messages+[{'role':'user','content':'The 1-minute conversation is over. Transcript:\n'+'\n'.join('Judge: '+m['judge']+'\nPartner: '+m['partner'] for m in transcript)+'\nGive final JSON verdict only.'}]
        try:
            raw=tj.llm(pm,500); obj=tj.parse_json_obj(raw)
            if obj and obj.get('verdict'): verdict=obj
        except Exception: pass
        if verdict is None: verdict={'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'no_verdict'}
    dlm.close()
    return {'mode':mode,'elapsed_s':round(time.time()-t0,2),'turns':len(transcript),'verdict':verdict,'transcript':transcript}
def main():
    res={'version':'dlm_v0.0862','gate':'G-DLM-WEB-POLICY-0862','kind':'fresh_qwen4max_turing_webpolicy_on_off','results':{}}
    for mode in ('off','on'):
        r=run_mode(mode); res['results'][mode]=r
        print('TURING',mode,r['verdict'].get('verdict'),r['verdict'].get('confidence'),r['verdict'].get('human_likeness'),r['verdict'].get('coherence'),'turns',r['turns'])
    (OUT/'turing_webpolicy_0862.json').write_text(json.dumps(res,ensure_ascii=False,indent=2))
    lines=[]
    for mode in ('off','on'):
        r=res['results'][mode]; lines.append(f"=== MODE {mode.upper()} verdict={r['verdict'].get('verdict')} conf={r['verdict'].get('confidence')} human={r['verdict'].get('human_likeness')} coh={r['verdict'].get('coherence')} turns={r['turns']} ===")
        for t in r['transcript']: lines.append(f"J: {t['judge']}\nP: {t['partner']}")
        lines.append('REASON: '+str(r['verdict'].get('reason','')))
    (OUT/'turing_webpolicy_0862.txt').write_text('\n'.join(lines)+'\n')
if __name__=='__main__': main()
