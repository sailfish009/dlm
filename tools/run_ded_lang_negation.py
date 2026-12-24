#!/usr/bin/env python3
"""dlm 0.0612 — negative-surface arity commands (:dlnotn / :dlnsayn)."""
import json,re,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import run_ded_lang_bench as D
def main():
    lines=[':dlmode 1',
      ':dlnotn 3 give alice book bob alice does not give book to bob',
      ':dlnotn 3 give carol paper dave carol really does not give paper to dave',
      ':dlnotn 3 send olga glass peter olga does not send glass to peter',
      ':dlnotn 3 send nina steel omar nina really does not send steel to omar',
      ':dlparse alice does not give book to bob',
      ':dlparse erin really does not give metal to frank',
      ':dlparse olga does not send glass to peter',
      ':dlparse alice does not give book in bob',
      ':dlparse alice gives book to bob',
      ':dlnsayn 3 give erin metal frank',
      ':dlnsayn 3 send olga glass peter',
      ':save out/ded_lang_neg_state.l']
    r=D.run(lines); out=r['out']
    cmds=re.findall(r'@@CMD \((dlparse|dlsay) (.*?)\)@@',out)
    parse_cmds=[c[1] for c in cmds if c[0]=='dlparse']
    say_cmds=[c[1] for c in cmds if c[0]=='dlsay']
    # expected parses: neg learned, neg 4, neg 3, invalid abstain, positive absent abstain
    exp_parse=['learned not:give:alice:book:bob','learned not:give:erin:metal:frank',
               'learned not:send:olga:glass:peter','abstain none','abstain none']
    parse_ok=sum(1 for g,w in zip(parse_cmds,exp_parse) if g==w)
    say_ok=(len(say_cmds)==2 and 'does not give metal to frank' in say_cmds[0]
            and 'does not send glass to peter' in say_cmds[1])
    # persistence fresh process
    p=D.run([':load out/ded_lang_neg_state.l',
             ':dlparse erin really does not give metal to frank',
             ':dlnsayn 3 send olga glass peter'])
    pout=p['out']
    pers_ok=('@@CMD (dlparse learned not:give:erin:metal:frank)@@' in pout and
             'olga does not send glass to peter' in pout)
    checks={'rc0':r['rc']==0 and p['rc']==0,
            'parse_5':parse_ok==5,
            'say_2':say_ok,
            'persisted':pers_ok}
    ok=all(checks.values())
    res={'parse_cmds':parse_cmds,'say_cmds':say_cmds,'persisted':pers_ok,
         'checks':checks,'pass':ok}
    (ROOT/'out/ded_lang_neg_audit.json').write_text(json.dumps(res,indent=2))
    print('DEDLANG-NEG parse',parse_cmds,'say',say_cmds,'persist',pers_ok)
    if not ok: print('PREREG-MISS',','.join(k for k,v in checks.items() if not v))
    print('G-DED-LANG-NEG','PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__=='__main__': main()
