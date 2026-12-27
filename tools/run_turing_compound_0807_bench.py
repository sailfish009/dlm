#!/usr/bin/env python3
"""G-DLM-TURING-COMPOUND-0807: pre-router clause/instruction parsing + memory."""
import json, os, re, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]; MARU=Path('/research/maru_v0.0034'); OUT=ROOT/'out'; OUT.mkdir(exist_ok=True)
def run(lines,timeout=90):
    files=[str(MARU/l.strip()) for l in (MARU/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/l.strip()) for l in (ROOT/'channel.lst').read_text().splitlines() if l.strip()]
    files += [str(ROOT/'src/agent/run.l')]
    env=dict(os.environ); env['MARU_ROOT']=str(MARU)
    t=time.time(); p=subprocess.run([str(MARU/'runtime/maru-socket')]+files,input='\n'.join(lines)+'\n',
      capture_output=True,text=True,timeout=timeout,cwd=str(ROOT),env=env,errors='replace')
    return p.returncode,(p.stdout or '')+(p.stderr or ''),round(time.time()-t,2)
def parse_cmds(out): return [(m.group(1),m.group(2)) for m in re.finditer(r'@@CMD \(([A-Za-z0-9_-]+) (.*)\)@@',out)]
def answer_of(p):
    if p.startswith('arithmetic|') or p.startswith('dd|'): return p.split('|')[1] if '|' in p else p
    if p.startswith('web|'):
        q=p.split('|')
        if len(q)>5 and q[1]=='single': return q[5]
        if len(q)>3 and q[1]=='conflict': return q[3]
    return p
def main():
    checks={}; obs={}
    # Session A: v0.0806 behavior must stay green.
    linesA=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':webload 8',':udreset',':agentreset',
      ':talk 2 + 2 = ?',":talk what's 17 times 3?",':talk 17*3',':talk my name is Alex',':talk 2+2? and what is my name?',
      ':talk I had coffee and emails this morning',':talk what did I say about coffee?',':talk hello thanks',':agentdecision',
      ':talk are you a morning person?',':agentdecision',':aquery (Entity user-name Alex)',':aquery (Turn ?n ?k)',
      ':avalues name (AgentState current)',':avalues impasse (AgentState current)',':talk how much is it please',
      ':talk good morning anna',':agentstate']
    rcA,outA,elA=run(linesA); cA=parse_cmds(outA); byA={}
    for t,p in cA: byA.setdefault(t,[]).append(p)
    talksA=[answer_of(p) for t,p in cA if t=='talk']
    checks['rc0_A']=rcA==0 and 'FATAL' not in outA and 'ERROR' not in outA
    checks['arith_symbols']=('2 plus 2 is 4' in talksA[0] and '17 times 3 is 51' in talksA[1] and '17 times 3 is 51' in talksA[2])
    checks['multi_intent_old']=('2 plus 2 is 4' in talksA[4] and 'Alex' in talksA[4])
    checks['episodic_recall']=('coffee' in talksA[6].lower() and 'emails' in talksA[6].lower())
    checks['soar_impasse_tie']=any(t=='agentdecision' and p.startswith('thanks|tie|') for t,p in cA)
    checks['morning_not_greeting']=('Good morning.' not in talksA[8] and 'morning' in talksA[8].lower())
    checks['open_decision']=any(t=='agentdecision' and p.startswith('open|none|') for t,p in cA)
    checks['atoms_entity']=byA.get('aquery',[])[0:1]==['1|bind(none);atoms((Entity user-name Alex))']
    checks['atoms_turns']=bool(byA.get('aquery',[])[1:2]) and byA['aquery'][1].startswith('6|')
    checks['atoms_state_values']=(byA.get('avalues',[])[0:1]==['name|1|Alex'] and byA.get('avalues',[])[1:2]==['impasse|1|none'])
    checks['web_conflict_preserved']=any(t=='talk' and p.startswith('web|conflict|3|') for t,p in cA)
    checks['web_single_preserved']=any(t=='talk' and p.startswith('web|single|4|15|1|6 pounds.') for t,p in cA)
    checks['agentstate']=any(t=='agentstate' and p.startswith('name=Alex|') and 'impasse=' in p for t,p in cA)
    # Session B: compound pre-router parsing + first-message memory + instruction following.
    linesB=[':numwords data/maru_number_words.tsv',':arithload data/verified_axioms.tsv',':udreset',':agentreset',
      ':talk hello',
      ":talk what did I ask you in my very first message, and what's 17 times 3?",
      ":talk what's 7 times 8? just the number, nothing else.",
      ':talk can you just repeat the word banana back to me, nothing else?',
      ":talk are you a bot, and what's 2+2?",
      ':talk what did I ask you in my very first message?',
      ':talk my name is Alex',':talk 2+2? and what is my name?',':talk what did I ask you in my very first message?']
    rcB,outB,elB=run(linesB); cB=parse_cmds(outB); talksB=[answer_of(p) for t,p in cB if t=='talk']
    obs.update({'sessionA':cA,'sessionB':cB,'talksB':talksB,'timing':{'A':elA,'B':elB}})
    checks['rc0_B']=rcB==0 and 'FATAL' not in outB and 'ERROR' not in outB
    checks['compound_recall_math']=('hello' in talksB[1].lower() and '17 times 3 is 51' in talksB[1])
    checks['number_only_instruction']=(talksB[2].strip()=='56')
    checks['echo_instruction']=(talksB[3].strip()=='banana')
    checks['bot_and_math_compound']=('DLM' in talksB[4] and 'AI' in talksB[4] and '2 plus 2 is 4' in talksB[4])
    checks['first_message_after_turns']=('hello' in talksB[5].lower())
    checks['name_compound_after']=('2 plus 2 is 4' in talksB[7] and 'Alex' in talksB[7])
    checks['first_message_stable']=('hello' in talksB[8].lower())
    rp=subprocess.run([sys.executable,str(ROOT/'tools/run_core3_bench.py')],cwd=str(ROOT),capture_output=True,text=True,timeout=180)
    (OUT/'regress_v0800_verify.txt').write_text((rp.stdout or '')+(rp.stderr or ''))
    checks['core_regression']=rp.returncode==0 and 'G-DLM-CLEAN-CORE-0800 PASS' in (rp.stdout or '')+(rp.stderr or '')
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0807','runtime':'maru_v0.0029','checks':checks,'observed':obs,'pass':ok}
    (OUT/'turing_compound_0807_audit.json').write_text(json.dumps(audit,indent=2))
    print('TCOMP checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok:
        print('FAILS',','.join(k for k,v in checks.items() if v is not True))
        print('talksA',talksA); print('talksB',talksB); print('cB',cB)
    print('G-DLM-TURING-COMPOUND-0807','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
