#!/usr/bin/env python3
"""G-DED-LANG-RETRACT: bridge fact/prohibition retraction + persistence."""
import json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import run_ded_lang_bench as D

def cmds(out, tag):
    return [m.group(1) for m in re.finditer(r'@@CMD \(' + re.escape(tag) + r' ([^\n]*?)\)@@', out)]

def main():
    train = [':dlmode 1',
      ':dlposn 3 give erin metal frank erin really gives metal to frank',
      ':dlposn 3 send erin metal frank erin really sends metal to frank',
      ':dlposn 3 give olga glass peter olga really gives glass to peter',
      ':dlposn 3 send olga glass peter olga really sends glass to peter',
      ':dlnotn 3 give erin metal frank erin really does not give metal to frank',
      ':dlnotn 3 send erin metal frank erin really does not send metal to frank',
      ':dlnotn 3 give olga glass peter olga really does not give glass to peter',
      ':dlnotn 3 send olga glass peter olga really does not send glass to peter']
    seq = train + [
      ':dlassert nina really gives steel to omar',          # fact A
      ':dlassert lina really gives wood to rudi',           # fact B
      ':dlprohibit erin really does not give metal to frank',# prohibition X
      ':dlholds give nina steel omar',                      # true
      ':dlretract nina really gives steel to omar',         # retract fact A
      ':dlholds give nina steel omar',                      # false
      ':dlassert nina really gives steel to omar',          # reassert A
      ':dlholds give nina steel omar',                      # true
      ':dlretract erin really does not give metal to frank',# retract prohibition X
      ':dlassert erin really gives metal to frank',         # now accepted
      ':dlholds give erin metal frank',                     # true
      ':dlprohibit erin really does not give metal to frank',# reject conflict-existing
      ':dlretract erin really gives metal to frank',        # retract erin fact
      ':dlprohibit erin really does not give metal to frank',# accepted prohibition
      ':dlassert erin really gives metal to frank',         # reject conflict
      ':dlretract lina really gives wood to rudi',          # retract fact B
      ':dlretract nothing here at all',                      # abstain
      ':dlretract nina really gives steel to omar',         # retract fact A again
      ':dlretract nina really gives steel to omar',         # absent
      ':save out/ded_lang_retract_state.l']
    r = D.run(seq)
    ret = cmds(r['out'], 'dlretract')
    hol = cmds(r['out'], 'dlholds')
    ass = cmds(r['out'], 'dlassert')
    pro = cmds(r['out'], 'dlprohibit')
    checks = {
      'rc0': r['rc'] == 0,
      'retract_fact': len(ret) >= 1 and ret[0].startswith('retracted fact (atom give (nina steel omar))'),
      'holds_false_after_retract': len(hol) >= 2 and hol[0].startswith('true') and hol[1].startswith('false'),
      'reassert_true': len(hol) >= 3 and hol[2].startswith('true'),
      'retract_prohibition': len(ret) >= 2 and ret[1].startswith('retracted prohibition (atom give (erin metal frank))'),
      'prohibition_cleared': len(hol) >= 4 and hol[3].startswith('true'),
      'reprohibit_reject_existing': len(pro) >= 2 and pro[1].startswith('reject conflict-existing'),
      'reprohibit_after_fact_retract': len(pro) >= 3 and pro[2].startswith('accepted'),
      'assert_conflict_after_prohibit': len(ass) >= 5 and ass[4].startswith('reject conflict'),
      'retract_abstain': len(ret) >= 5 and ret[4].startswith('abstain none'),
      'retract_absent_second': len(ret) >= 7 and ret[6].startswith('absent fact (atom give (nina steel omar))'),
    }
    rp = D.run([':load out/ded_lang_retract_state.l',
                ':dlholds give nina steel omar',      # false (retracted)
                ':dlholds give lina wood rudi',       # false (retracted)
                ':dlholds give erin metal frank',     # false (prohibited)
                ':dlassert erin really gives metal to frank', # reject conflict
                ':dlretract erin really does not give metal to frank', # retract persisted prohibition
                ':dlassert erin really gives metal to frank']) # accepted
    checks.update({
      'reload_rc0': rp['rc'] == 0,
      'reload_retracted_facts_false': ('@@CMD (dlholds false atom (atom give (nina steel omar)))@@' in rp['out'] and
                                        '@@CMD (dlholds false atom (atom give (lina wood rudi)))@@' in rp['out']),
      'reload_prohibition_conflict': ('@@CMD (dlholds false atom (atom give (erin metal frank)))@@' in rp['out'] and
                                       '@@CMD (dlassert reject conflict' in rp['out']),
      'reload_prohibition_retracted': '@@CMD (dlassert accepted (atom give (erin metal frank))' in rp['out'],
    })
    ok = all(checks.values())
    res = {'checks': checks, 'retract': ret, 'holds': hol, 'asserts': ass,
           'prohibits': pro, 'reload_out': rp['out'], 'pass': ok}
    (ROOT / 'out/ded_lang_retract_audit.json').write_text(json.dumps(res, indent=2))
    print('DEDLANG-RETRACT checks', checks)
    print('DEDLANG-RETRACT retract', ret)
    print('G-DED-LANG-RETRACT', 'PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__ == '__main__': main()
