#!/usr/bin/env python3
"""dlm 0.0613 — bridge negative/positive learned language to DLM kernel state."""
import json,re,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import run_ded_lang_bench as D
def main():
    lines=[':dlmode 1',
      ':dlposn 3 give alice book bob alice gives book to bob',
      ':dlposn 3 give carol paper dave carol really gives paper to dave',
      ':dlnotn 3 give erin metal frank erin does not give metal to frank',
      ':dlnotn 3 give olga glass peter olga really does not give glass to peter',
      ':dlassert alice gives book to bob',
      ':dlholds give alice book bob',
      ':dlprohibit erin does not give metal to frank',
      ':dlholds give erin metal frank',
      ':dlassert erin gives metal to frank',
      ':dlprohibit alice does not give book to bob',
      ':dlassert carol really gives paper to dave',
      ':dlholds give carol paper dave',
      ':save out/ded_lang_bridge_state.l']
    r=D.run(lines); out=r['out']
    def cmds(tag):
        return re.findall(r'@@CMD \('+tag+r' (.*?)\)@@',out)
    asserts=cmds('dlassert'); prohib=cmds('dlprohibit'); holds=cmds('dlholds')
    checks={
      'rc0':r['rc']==0,
      'assert1':len(asserts)>=1 and asserts[0].startswith('accepted (atom give (alice book bob))'),
      'holds1':len(holds)>=1 and holds[0].startswith('true'),
      'prohibit1':len(prohib)>=1 and prohib[0].startswith('accepted (atom give (erin metal frank))'),
      'holds2':len(holds)>=2 and holds[1].startswith('false'),
      'assert_conflict':len(asserts)>=2 and asserts[1].startswith('reject conflict'),
      'prohibit_conflict':len(prohib)>=2 and prohib[1].startswith('reject conflict-existing'),
      'assert2':len(asserts)>=3 and asserts[2].startswith('accepted (atom give (carol paper dave))'),
      'holds3':len(holds)>=3 and holds[2].startswith('true'),
    }
    p=D.run([':load out/ded_lang_bridge_state.l',
             ':dlholds give alice book bob',
             ':dlholds give erin metal frank',
             ':dlassert erin gives metal to frank'])
    pers_ok=('@@CMD (dlholds true' in p['out'] and
             '@@CMD (dlholds false' in p['out'] and
             '@@CMD (dlassert reject conflict' in p['out'])
    checks['persisted']=pers_ok
    if not pers_ok: print('PERSIST-OUT',p['out'][-500:])
    checks['persist_rc0']=p['rc']==0
    ok=all(checks.values())
    res={'asserts':asserts,'prohibits':prohib,'holds':holds,
         'persisted':pers_ok,'checks':checks,'pass':ok}
    (ROOT/'out/ded_lang_bridge_audit.json').write_text(json.dumps(res,indent=2))
    print('DEDLANG-BRIDGE asserts',asserts,'prohibits',prohib,'holds',holds,'persist',pers_ok)
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DED-LANG-BRIDGE','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
