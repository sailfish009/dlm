#!/usr/bin/env python3
"""1-minute Turing-style LLM-judge pilot for dlm_v0.0818 (grammar profile default; state manifest)."""
import json, os, re, select, subprocess, sys, time, urllib.request
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MARU=Path('/research/maru_v0.0034')
sys.path.insert(0, str(ROOT/'tools'))
import turing_state_manifest as tsm
STATUS_CMDS=[':arstatus', ':webstatus', ':chunkstatus', ':agentstate']
def arg_value(flag, default):
    if flag in sys.argv:
        i=sys.argv.index(flag)
        if i+1<len(sys.argv): return sys.argv[i+1]
    return default
WEB_PAGES=int(arg_value('--web-pages', os.environ.get('TURING_WEB_PAGES','10')))
PROFILE=arg_value('--profile', os.environ.get('TURING_PROFILE','grammar'))
if PROFILE not in ('core','grammar'): PROFILE='core'
if PROFILE=='grammar':
    CHANNEL_LIST='channel_grammar.lst'; TRANSPORT=':gtalk'; RUNNER='src/agent/run_grammar.l'
else:
    CHANNEL_LIST='channel.lst'; TRANSPORT=':talk'; RUNNER='src/agent/run.l'
INIT_CMDS=[':numwords data/maru_number_words.tsv', ':arithload data/verified_axioms.tsv',
           ':webload '+str(WEB_PAGES), ':udreset']
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
MODELS=Path('/research/models.json')
PROVIDER=os.environ.get('TURING_PROVIDER','qwen-custom')
JUDGE_MODEL=os.environ.get('TURING_JUDGE_MODEL','qwen4-max')
MAX_TURNS=int(os.environ.get('TURING_MAX_TURNS','8'))
TIME_LIMIT=float(os.environ.get('TURING_TIME_LIMIT','60'))

class DLM:
    def __init__(self, profile=None):
        files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
        files += [str(ROOT/l.strip()) for l in (ROOT/CHANNEL_LIST).read_text().splitlines() if l.strip()]
        files += [str(ROOT/RUNNER)]
        env=dict(os.environ); env['MARU_ROOT']=str(MARU)
        self.p=subprocess.Popen([str(MARU/'runtime/maru-socket')]+files,
            stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,
            text=True,bufsize=1,cwd=str(ROOT),env=env)
        self.ready=False
        self._read_until_ready()
    def _readline(self,timeout=20):
        r,_,_=select.select([self.p.stdout],[],[],timeout)
        if not r: return ''
        return self.p.stdout.readline()
    def _read_until_ready(self):
        end=time.time()+30
        lines=[]
        while time.time()<end:
            ln=self._readline(2)
            if not ln: continue
            lines.append(ln.rstrip('\n'))
            if '@@DLM-READY' in ln:
                self.ready=True; break
        self.startup=lines
    def cmd(self,line,timeout=40):
        line=line.replace('\n',' ').replace('\r',' ')
        self.p.stdin.write(line+'\n'); self.p.stdin.flush()
        end=time.time()+timeout; lines=[]
        while time.time()<end:
            ln=self._readline(2)
            if not ln: continue
            lines.append(ln.rstrip('\n'))
            m=re.match(r'^@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@$',ln.strip())
            if m:
                return m.group(1),m.group(2),lines
        return None,None,lines
    def close(self):
        try: self.p.stdin.close(); self.p.terminate()
        except Exception: pass

def field_of(payload,key):
    for part in payload.split('|'):
        if part.startswith(key+'='): return part.split('=',1)[1]
    return ''

def talk_text(dlm,prompt):
    tag,payload,raw=dlm.cmd(TRANSPORT+' '+prompt)
    if payload is None:
        return f"(no response: {raw[-1] if raw else 'empty'})"
    if tag=='gtalk':
        if payload.startswith('kind=answer|'):
            ans=field_of(payload,'answer')
            return ans if ans else payload
        if payload.startswith('kind=remember|'):
            s=field_of(payload,'subject'); v=field_of(payload,'verb'); o=field_of(payload,'object')
            parts=[x for x in (s,v,('' if o=='none' else o)) if x and x!='none']
            return ("I will remember that: "+" ".join(parts)+".") if parts else "I will remember that."
        return payload
    if tag!='talk':
        return f"(no response: {payload if payload is not None else (raw[-1] if raw else 'empty')})"
    if payload.startswith('web|'):
        p=payload.split('|')
        if len(p)>5 and p[1]=='single': return p[5]
        if len(p)>3 and p[1]=='conflict': return p[3]
        return payload
    if payload.startswith('arithmetic|') or payload.startswith('dd|'):
        p=payload.split('|')
        return p[1] if len(p)>1 else payload
    return payload

def load_api():
    d=json.load(open(MODELS))['providers'][PROVIDER]
    return d['baseUrl'].rstrip('/')+'/chat/completions', d['apiKey']
def llm(messages,max_tokens=500):
    url,key=load_api()
    buf=json.dumps({'model':JUDGE_MODEL,'messages':messages,'max_tokens':max_tokens,'temperature':0.2}).encode()
    req=urllib.request.Request(url,data=buf,headers={'Content-Type':'application/json','Authorization':'Bearer '+key})
    with urllib.request.urlopen(req,timeout=90) as r:
        out=json.loads(r.read())
    return out['choices'][0]['message'].get('content','')

def parse_json_obj(s):
    s=s.strip()
    # strip code fences
    s=re.sub(r'^```[a-zA-Z]*\s*','',s)
    s=re.sub(r'\s*```$','',s)
    try: return json.loads(s)
    except Exception:
        m=re.search(r'\{.*\}',s,re.S)
        if not m: return None
        try: return json.loads(m.group(0))
        except Exception: return None

def main():
    if not (ROOT/'data/verified_axioms.tsv').exists():
        print('missing verified axioms'); sys.exit(1)
    dlm=DLM(PROFILE)
    init_records=[]; status_records=[]
    for line in INIT_CMDS:
        tag,payload,raw=dlm.cmd(line)
        if tag is None: raise RuntimeError('init failed: '+line+' '+str(raw[-1] if raw else ''))
        init_records.append({'command':line,'tag':tag,'payload':payload})
    for line in STATUS_CMDS:
        tag,payload,raw=dlm.cmd(line)
        if tag is None: raise RuntimeError('status failed: '+line)
        status_records.append({'command':line,'tag':tag,'payload':payload})
    manifest=tsm.build_manifest(ROOT, MARU, init_records, status_records, profile=PROFILE, channel_list=CHANNEL_LIST, transport=TRANSPORT)
    manifest_path=Path(arg_value('--manifest-out', str(OUT/'turing_state_manifest.json')))
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(json.dumps(manifest, indent=2, sort_keys=True, ensure_ascii=False))
    if '--manifest-only' in sys.argv:
        preflight={'version':'dlm_v0.0818','mode':'manifest-only','profile':PROFILE,
          'channel_list':CHANNEL_LIST,'dialogue_transport':TRANSPORT,
          'init_records':init_records,
          'status_records':status_records,'state_manifest_file':str(manifest_path),
          'state_manifest_sha256':manifest['manifest_sha256'],'state_manifest':manifest,'pass':True}
        preflight_path=Path(arg_value('--preflight-out', str(OUT/'turing_state_preflight_audit.json')))
        preflight_path.parent.mkdir(parents=True, exist_ok=True)
        preflight_path.write_text(json.dumps(preflight,indent=2,ensure_ascii=False))
        print('TURING-STATE-PREFLIGHT PASS',manifest['manifest_sha256'],PROFILE,TRANSPORT)
        dlm.close(); return
    if '--probe' in sys.argv:
        remember=arg_value('--remember','')
        if remember and PROFILE=='grammar':
            dlm.cmd(':gremember '+remember)
        pr=arg_value('--probe','')
        answer=talk_text(dlm,pr)
        probe={'version':'dlm_v0.0818','profile':PROFILE,'channel_list':CHANNEL_LIST,
          'dialogue_transport':TRANSPORT,'transport_command':TRANSPORT,
          'remember':remember,'probe_prompt':pr,'probe_answer':answer,
          'state_manifest_file':str(manifest_path),'state_manifest_sha256':manifest['manifest_sha256'],'pass':True}
        probe_path=Path(arg_value('--probe-out', str(OUT/'turing_profile_probe.json')))
        probe_path.parent.mkdir(parents=True, exist_ok=True)
        probe_path.write_text(json.dumps(probe,indent=2,ensure_ascii=False))
        print('TURING-PROBE PASS',PROFILE,TRANSPORT,answer)
        dlm.close(); return
    loaded_pages=manifest['loaded_state']['loaded_web_pages']
    available_pages=manifest['data']['web_cache']['available']['available_pages']
    judge_system=(
      "You are a human participant in a 1-minute Turing test. You are talking with an unknown partner who is either a human or an AI system. "
      "Ask natural questions and follow up conversationally; you may ask open-domain, opinion, memory, or reasoning questions. "
      "Each turn reply ONLY as compact JSON: {\"message\":\"your next message\",\"done\":false}. "
      "Keep the conversation going through the full 1-minute/8-turn session unless the partner gives an explicit refusal; do not stop early merely because answers repeat. "
      "When the session ends (or after at least 6 turns with strong evidence) reply {\"done\":true,\"verdict\":\"human\" or \"machine\","
      "\"confidence\":0-100,\"human_likeness\":1-10,\"coherence\":1-10,\"reason\":\"...\"}. "
      "Do not assume AI; judge only from the conversation."
    )
    transcript=[]; verdict=None; t0=time.time(); n_turns=0
    messages=[{'role':'system','content':judge_system}]
    while n_turns<MAX_TURNS and time.time()-t0<TIME_LIMIT:
        prompt_msgs=messages+[{'role':'user','content':
          'Conversation so far:\n'+'\n'.join([('Judge: '+m['judge']+'\nPartner: '+m['partner']) for m in transcript])+
          '\n\nGive your next JSON turn.'}]
        try:
            raw=llm(prompt_msgs,500)
        except Exception as e:
            raw=json.dumps({'done':True,'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_api_error:'+str(e)[:100]})
        obj=parse_json_obj(raw)
        if not obj:
            raw2=llm(prompt_msgs+[{'role':'user','content':'Return valid JSON only.'}],300)
            obj=parse_json_obj(raw2)
        if not obj:
            verdict={'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_parse_error','raw':raw[:500]}
            break
        if obj.get('done') and obj.get('verdict'):
            if n_turns<6:
                messages.append({'role':'user','content':'Continue the conversation for at least 6 turns; give your next question JSON {"message":...,"done":false}.'})
                raw=llm(messages,300); obj=parse_json_obj(raw)
                if obj and obj.get('message') and not obj.get('done'):
                    pass
                elif obj and obj.get('done') and obj.get('verdict'):
                    verdict=obj; break
            if obj.get('done') and obj.get('verdict'):
                verdict=obj; break
        msg=str(obj.get('message','')).strip()
        if not msg:
            verdict={'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'judge_empty_message'}
            break
        answer=talk_text(dlm,msg)
        cov=tsm.coverage_for_prompt(msg, ROOT, loaded_pages, available_pages)
        transcript.append({'turn':n_turns+1,'judge':msg,'partner':answer,
          'coverage_loaded_exact':cov['loaded_exact'],'coverage_available_exact':cov['available_exact'],
          'coverage_loaded_matches':cov['loaded_matches'],'coverage_available_matches':cov['available_matches']})
        n_turns+=1
        if time.time()-t0>=TIME_LIMIT and n_turns<MAX_TURNS:
            break
    if verdict is None:
        prompt_msgs=messages+[{'role':'user','content':
          'The 1-minute conversation is over. Transcript:\n'+'\n'.join([('Judge: '+m['judge']+'\nPartner: '+m['partner']) for m in transcript])+
          '\nReturn ONLY the final JSON verdict with verdict human or machine, confidence, human_likeness, coherence, reason.'}]
        verdict=None
        for attempt in range(3):
            try:
                raw=llm(prompt_msgs+([{'role':'user','content':'Return ONLY valid JSON for the verdict.'}] if attempt>0 else []),600)
                verdict=parse_json_obj(raw)
                if verdict and verdict.get('verdict') in ('human','machine'):
                    break
            except Exception as e:
                raw='api_error:'+str(e)[:100]
        if not verdict or verdict.get('verdict') not in ('human','machine'):
            verdict={'verdict':'machine','confidence':50,'human_likeness':1,'coherence':1,'reason':'parse_error','raw':str(raw)[:500]}
    dlm.close()
    loaded_hits=[m['turn'] for m in transcript if m.get('coverage_loaded_exact')]
    avail_hits=[m['turn'] for m in transcript if m.get('coverage_available_exact')]
    cov_summary={'turns':len(transcript),'loaded_exact_hits':len(loaded_hits),
      'available_exact_hits':len(avail_hits),'loaded_hit_turns':loaded_hits,
      'available_hit_turns':avail_hits,
      'out_of_loaded_coverage':len(transcript)-len(loaded_hits),
      'loaded_pages':loaded_pages,'available_pages':available_pages}
    audit={'version':'dlm_v0.0818','protocol':'1-minute/8-turn LLM-judge Turing pilot',
      'profile':PROFILE,'channel_list':CHANNEL_LIST,'dialogue_transport':TRANSPORT,
      'judge_provider':PROVIDER,'judge_model':JUDGE_MODEL,'elapsed_s':round(time.time()-t0,2),
      'turns':n_turns,'transcript':transcript,'verdict':verdict,'pass_human':verdict.get('verdict')=='human',
      'state_manifest_file':str(manifest_path),'state_manifest_sha256':manifest['manifest_sha256'],
      'state_manifest':manifest,'coverage_summary':cov_summary}
    audit_path=Path(arg_value('--audit-out', str(OUT/'turing_llm_judge_audit.json')))
    audit_path.parent.mkdir(parents=True, exist_ok=True)
    audit_path.write_text(json.dumps(audit,indent=2,ensure_ascii=False))
    print('TURING turns',n_turns,'elapsed',audit['elapsed_s'],'model',JUDGE_MODEL,'profile',PROFILE,'transport',TRANSPORT)
    print('STATE_MANIFEST',manifest['manifest_sha256'],'coverage',json.dumps(cov_summary,ensure_ascii=False))
    for m in transcript:
        print('J:',m['judge'])
        print('P:',m['partner'])
    print('JUDGE:',json.dumps(verdict,ensure_ascii=False))
if __name__=='__main__': main()
