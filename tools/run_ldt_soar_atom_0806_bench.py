#!/usr/bin/env python3
"""G-DLM-LDT-SOAR-ATOM-0806: LDT elimination + Soar impasse + AtomSpace memory."""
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
def answer_of(p):
    if p.startswith('arithmetic|') or p.startswith('dd|'):
        return p.split('|')[1] if '|' in p else p
    if p.startswith('web|'):
        q=p.split('|')
        if len(q)>5 and q[1]=='single': return q[5]
        if len(q)>3 and q[1]=='conflict': return q[3]
    return p
def main():
    checks={}; obs={}
    lines=[':dualnumlearn data/maru_number_words.tsv' if False else ':numwords data/maru_number_words.tsv',
      ':arithload data/verified_axioms.tsv',':webload 8',':udreset',':agentreset',
      ':talk 2 + 2 = ?',':talk what\'s 17 times 3?',':talk 17*3',
      ':talk my name is Alex',':talk 2+2? and what is my name?',
      ':talk I had coffee and emails this morning',':talk what did I say about coffee?',
      ':talk hello thanks',':agentdecision',
      ':talk are you a morning person?',':agentdecision',
      ':aquery (Entity user-name Alex)',':aquery (Turn ?n ?k)',
      ':avalues name (AgentState current)',':avalues impasse (AgentState current)',
      ':talk how much is it please',':talk good morning anna',':agentstate']
    rc,out,el=run(lines); c=parse_cmds(out); obs['session']=c
    by={}
    for t,p in c: by.setdefault(t,[]).append(p)
    talks=[answer_of(p) for t,p in c if t=='talk']
    # talk indices: 0 2+2, 1 17*3, 2 17*3, 3 intro, 4 multi(2+2+name), 5 coffee statement,
    # 6 recall coffee, 7 hello thanks, 8 morning person, 9 web, 10 conflict
    checks['rc0']=rc==0 and 'FATAL' not in out and 'ERROR' not in out
    checks['arith_symbols']=('2 plus 2 is 4' in talks[0] and '17 times 3 is 51' in talks[1] and '17 times 3 is 51' in talks[2])
    checks['multi_intent']=('2 plus 2 is 4' in talks[4] and 'Alex' in talks[4])
    checks['episodic_recall']=('coffee' in talks[6].lower() and 'emails' in talks[6].lower())
    checks['soar_impasse_tie']=any(t=='agentdecision' and p.startswith('thanks|tie|') for t,p in c)
    checks['morning_not_greeting']=('Good morning.' not in talks[8] and 'morning' in talks[8].lower())
    checks['open_decision']=any(t=='agentdecision' and p.startswith('open|none|') for t,p in c)
    checks['atoms_entity']=by.get('aquery',[])[0:1]==['1|bind(none);atoms((Entity user-name Alex))']
    checks['atoms_turns']=bool(by.get('aquery',[])[1:2]) and by['aquery'][1].startswith('6|')
    checks['atoms_state_values']=(by.get('avalues',[])[0:1]==['name|1|Alex']
       and by.get('avalues',[])[1:2]==['impasse|1|none'])
    checks['web_conflict_preserved']=any(t=='talk' and p.startswith('web|conflict|3|') for t,p in c)
    checks['web_single_preserved']=any(t=='talk' and p.startswith('web|single|4|15|1|6 pounds.') for t,p in c)
    checks['agentstate']=any(t=='agentstate' and p.startswith('name=Alex|') and 'impasse=' in p for t,p in c)
    rp=subprocess.run([sys.executable,str(ROOT/'tools/run_core3_bench.py')],cwd=str(ROOT),
      capture_output=True,text=True,timeout=180)
    (OUT/'regress_v0800_verify.txt').write_text((rp.stdout or '')+(rp.stderr or ''))
    checks['core_regression']=rp.returncode==0 and 'G-DLM-CLEAN-CORE-0800 PASS' in (rp.stdout or '')+(rp.stderr or '')
    ok=all(v is True for v in checks.values())
    audit={'version':'dlm_v0.0806','runtime':'maru_v0.0029','timing':el,'checks':checks,
      'observed':{'talks':talks,'decisions':by.get('agentdecision',[]),'aquery':by.get('aquery',[]),
                  'avalues':by.get('avalues',[]),'agentstate':by.get('agentstate',[])},'pass':ok}
    (OUT/'ldt_soar_atom_0806_audit.json').write_text(json.dumps(audit,indent=2))
    print('VLSAC checks',sum(1 for v in checks.values() if v is True),'/',len(checks))
    if not ok:
        print('FAILS',','.join(k for k,v in checks.items() if v is not True))
        for i,x in enumerate(talks): print(i,x)
        print('dec',by.get('agentdecision')); print('aq',by.get('aquery')); print('av',by.get('avalues'))
    print('G-DLM-LDT-SOAR-ATOM-0806','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
