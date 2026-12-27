#!/usr/bin/env python3
"""G-DLM-TURING-PREP-0805: typed intent slots, memory, fallbacks."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MARU=Path('/research/maru_v0.0034')
OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def run(lines,timeout=90):
    files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/'src/agent/run.l')]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    t=time.time(); p=subprocess.run([str(MARU/'runtime/maru-socket')]+files,
      input='\n'.join(lines)+'\n',capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-t,2)
def parse_cmds(out):
    return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def answer_of(talk_payload):
    # talk payload is route|answer|...
    p=talk_payload.split('|')
    if p[0] in ('dd','arithmetic') and len(p)>1: return p[1]
    if p[0]=='web':
        if len(p)>5 and p[1]=='single': return p[5]
        if len(p)>3 and p[1]=='conflict': return p[3]
    return talk_payload
def main():
    checks={}; obs={}
    old_abstain='I cannot prove that yet. I only answer arithmetic that I can check against the verified axioms.'
    lines=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 8',':udreset',':agentreset',
      ':talk hello',':talk good morning',':talk are you a morning person?',
      ':talk my name is Alex',':talk do you remember my name?',':talk what did I just ask?',
      ':talk how are you',':talk who are you',':talk what can you do',
      ':talk tell me a joke',':talk what is the capital of France?',':talk what should I eat for lunch?',
      ':talk thanks',':talk goodbye',':agentstate',
      ':talk 3 plus 4',':talk how much is it please',':talk good morning anna',
      ':udreset',':agentreset',':talk how much is it please',':state',':talk thanks',':state',
      ':talk 3 plus 4',':state',':talk what is the capital of France?',':state']
    rc,out,el=run(lines); c=parse_cmds(out); obs['session']=c
    by={}
    for t,p in c: by.setdefault(t,[]).append(p)
    talks=[answer_of(p) for t,p in c if t=='talk']
    # indices: 0 hello,1 good morning,2 morning person,3 intro,4 askname,5 recall,
    # 6 howareyou,7 who,8 capabilities,9 joke,10 capital,11 lunch,12 thanks,13 goodbye,
    # 14 math,15 web,16 conflict,17 web(clear),18 thanks(clear),19 math,20 capital,21...
    checks['rc0']=rc==0 and 'FATAL' not in out and 'ERROR' not in out
    checks['greetings']=('Hello' in talks[0] and 'Hello' in talks[1])
    checks['morning_question_not_greeting']=('Good morning.' not in talks[2] and old_abstain not in talks[2]
       and 'morning' in talks[2].lower() or 'proof' in talks[2].lower())
    checks['name_intro_and_recall']=('Alex' in talks[3] and 'Alex' in talks[4] and 'do you remember my name' in talks[5].lower())
    checks['social_intents']=('proof-first' in talks[6] or 'reasoning loop' in talks[6]) and 'DLM' in talks[7] and ('arithmetic' in talks[8].lower())
    checks['open_fallbacks_not_repeated']=(all(old_abstain not in x for x in talks[9:12])
       and len(set(talks[9:12]))==3 and all('proof' in x.lower() or 'prove' in x.lower() or 'verified' in x.lower() for x in talks[9:12]))
    checks['name_aware_thanks']=('welcome' in talks[12].lower() and 'Alex' in talks[12])
    checks['goodbye']=('Goodbye' in talks[13] and 'Alex' in talks[13])
    checks['math_web_preserved']=(talks[14].startswith('3 plus 4 is 7.') or '3 plus 4 is 7' in talks[14])
    states=[p for t,p in c if t=='state']
    # states after clear-web, thanks, math, capital
    checks['state_clear_on_agent_thanks']=states[0]=='6|4|15|0' and states[1]=='0|0|0|0' and 'welcome' in talks[18].lower()
    checks['web_conflict_preserved']=any(t=='talk' and p.startswith('web|conflict|3|') for t,p in c)
    checks['math_after_agent']=('3 plus 4 is 7' in talks[19] and states[2].startswith('7|') and states[3]=='0|0|0|0')
    # agentstate shows name Alex before reset
    ast=[p for t,p in c if t=='agentstate']
    checks['agentstate']=bool(ast) and 'name=Alex' in ast[0]
    # core regression
    rp=subprocess.run([sys.executable,str(ROOT/'tools/run_core3_bench.py')],cwd=str(ROOT),
      capture_output=True,text=True,timeout=180)
    (OUT/'regress_v0800_verify.txt').write_text((rp.stdout or '')+(rp.stderr or ''))
    checks['core_regression']=rp.returncode==0 and 'G-DLM-CLEAN-CORE-0800 PASS' in (rp.stdout or '')+(rp.stderr or '')
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0805','runtime':'maru_v0.0029','timing':el,'checks':checks,
      'observed':{'talks':talks,'states':states,'agentstate':ast},'pass':ok}
    (OUT/'turing_prep_0805_audit.json').write_text(json.dumps(audit,indent=2))
    print('VTP checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok:
        print('FAILS',','.join(k for k,v in checks.items() if v is not True))
        for i,x in enumerate(talks): print(i,x)
    print('G-DLM-TURING-PREP-0805','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
