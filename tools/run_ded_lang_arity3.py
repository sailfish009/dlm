#!/usr/bin/env python3
"""dlm 0.0611 — variable-arity/lang_deduce REPL benchmark (arity-3 constructions)."""
import json, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import run_ded_lang_bench as D

def main():
    lines = [':dlmode 1',
      ':dlposn 3 give alice book bob alice gives book to bob',
      ':dlposn 3 give carol paper dave carol gives paper to dave',
      ':dlposn 3 give erin metal frank erin really gives metal to frank',
      ':dlposn 3 send olga glass peter olga sends glass to peter',
      ':dlposn 3 send nina steel omar nina really sends steel to omar',
      ':dlneg alice gives book in bob',
      ':dlneg olga sends glass with peter',
      ':dlparse erin gives metal to frank',
      ':dlparse erin really gives metal to frank',
      ':dlparse olga sends glass to peter',
      ':dlparse alice gives book in bob',
      ':dlparse olga sends glass with peter',
      ':dlsayn 3 give erin metal frank',
      ':dlsayn 3 send olga glass peter',
      ':dlstatus', ':save out/ded_lang_arity3_state.l']
    r = D.run(lines)
    out = r['out']
    cmds = re.findall(r'@@CMD \((dlparse|dlsay) (.*?)\)@@', out)
    want = [
      ('dlparse','learned give:erin:metal:frank'),
      ('dlparse','learned give:erin:metal:frank'),
      ('dlparse','learned send:olga:glass:peter'),
      ('dlparse','mechanical give:alice:book:bob'), # negative not learned (mechanical or abstain)
      ('dlparse','mechanical send:olga:glass:peter'),
      ('dlsay','give:erin gives metal to frank.') if False else None,
    ]
    # parse specific outputs by query position
    parse_cmds = [c for c in cmds if c[0]=='dlparse']
    say_cmds = [c for c in cmds if c[0]=='dlsay']
    ok_parse = (len(parse_cmds)>=5 and parse_cmds[0][1]=='learned give:erin:metal:frank'
                and parse_cmds[1][1]=='learned give:erin:metal:frank'
                and parse_cmds[2][1]=='learned send:olga:glass:peter')
    neg_ok = (len(parse_cmds)>=5 and not parse_cmds[3][1].startswith('learned ')
              and not parse_cmds[4][1].startswith('learned '))
    say_ok = (len(say_cmds)>=2 and say_cmds[0][1]=='erin gives metal to frank.'
              and say_cmds[1][1]=='olga sends glass to peter.')
    m = re.search(r'@@LDL-STATUS \(dlstatus rules (\d+) pos (\d+) neg (\d+) rev (\d+) mode (\d+)\)@@', out)
    status = tuple(int(m.group(i)) for i in range(1,6)) if m else None
    # persistence fresh process
    p = D.run([':load out/ded_lang_arity3_state.l',
               ':dlparse erin gives metal to frank',
               ':dlsayn 3 send olga glass peter', ':dlstatus'])
    pout = p['out']
    pers_ok = ('@@CMD (dlparse learned give:erin:metal:frank)@@' in pout and
               '@@CMD (dlsay olga sends glass to peter.)@@' in pout)
    checks = {'rc0': r['rc']==0 and p['rc']==0, 'parse_ok': ok_parse,
              'neg_not_learned': neg_ok, 'say_ok': say_ok,
              'status_rules2_pos5_neg2_rev0': status==(2,5,2,0,1),
              'persisted': pers_ok}
    ok = all(checks.values())
    res = {'parse_cmds':parse_cmds,'say_cmds':say_cmds,'status':status,
           'persisted':pers_ok,'checks':checks,'pass':ok}
    (ROOT/'out/ded_lang_arity3_audit.json').write_text(json.dumps(res,indent=2))
    print('DEDLANG-ARITY3 parse',parse_cmds,'say',say_cmds,'status',status,'persist',pers_ok)
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DED-LANG-ARITY3','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
