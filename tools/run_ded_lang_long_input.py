#!/usr/bin/env python3
"""G-DED-REPL-ITER: long input + 4 facts/4 prohibitions/negative parses."""
import json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import run_ded_lang_bench as D

def parse_cmd(out, tag):
    return [m.group(1) for m in re.finditer(r'@@CMD \(' + re.escape(tag) + r' ([^\n]*?)\)@@', out)]

def main():
    checks = {}
    # 1) long line / many empty lines
    r1 = D.run([' ' * 9000 + ':dlstatus'])
    checks['long_line_rc0'] = r1['rc'] == 0 and '@@CMD (dlstatus' in r1['out']
    r2 = D.run([''] * 1500 + [':dlstatus'])
    checks['empty_lines_rc0'] = r2['rc'] == 0 and '@@CMD (dlstatus' in r2['out']
    # 2) full 4 facts + 4 prohibitions + repeated negative parses
    lines = [':dlmode 1',
      ':dlposn 3 give erin metal frank erin really gives metal to frank',
      ':dlposn 3 send erin metal frank erin really sends metal to frank',
      ':dlposn 3 give olga glass peter olga really gives glass to peter',
      ':dlposn 3 send olga glass peter olga really sends glass to peter',
      ':dlnotn 3 give erin metal frank erin really does not give metal to frank',
      ':dlnotn 3 send erin metal frank erin really does not send metal to frank',
      ':dlnotn 3 give olga glass peter olga really does not give glass to peter',
      ':dlnotn 3 send olga glass peter olga really does not send glass to peter',
      ':dlassert nina really gives steel to omar',
      ':dlassert nina really sends steel to omar',
      ':dlassert lina really gives wood to rudi',
      ':dlassert lina really sends wood to rudi',
      ':dlprohibit erin really does not give metal to frank',
      ':dlprohibit erin really does not send metal to frank',
      ':dlprohibit olga really does not give glass to peter',
      ':dlprohibit olga really does not send glass to peter',
      ':dlparse erin really does not send metal to frank',
      ':dlparse erin really does not send metal to frank',
      ':dlholds give nina steel omar',
      ':dlholds give erin metal frank',
      ':dlassert erin really gives metal to frank',
      ':save out/ded_lang_long_state.l']
    rr = D.run(lines)
    ass = parse_cmd(rr['out'], 'dlassert')
    pro = parse_cmd(rr['out'], 'dlprohibit')
    hol = parse_cmd(rr['out'], 'dlholds')
    par = parse_cmd(rr['out'], 'dlparse')
    checks['full_seq_rc0'] = rr['rc'] == 0
    checks['facts_4'] = sum(x.startswith('accepted') for x in ass[:4]) == 4
    checks['prohibits_4'] = sum(x.startswith('accepted') for x in pro[:4]) == 4
    checks['conflict_reject'] = len(ass) >= 5 and ass[4].startswith('reject conflict')
    checks['neg_parse_twice'] = len(par) >= 2 and all('learned not:send:erin:metal:frank' in x for x in par[:2])
    checks['holds_true_false'] = (len(hol) >= 2 and hol[0].startswith('true') and hol[1].startswith('false'))
    # 3) reload preserves facts/prohibitions
    rp = D.run([':load out/ded_lang_long_state.l',
                ':dlholds give nina steel omar',
                ':dlholds give erin metal frank',
                ':dlassert erin really gives metal to frank'])
    checks['reload_rc0'] = rp['rc'] == 0
    checks['reload_holds'] = ('@@CMD (dlholds true' in rp['out'] and
                              '@@CMD (dlholds false' in rp['out'])
    checks['reload_conflict'] = '@@CMD (dlassert reject conflict' in rp['out']
    ok = all(checks.values())
    res = {'checks': checks, 'asserts': ass, 'prohibits': pro, 'holds': hol,
           'parses': par, 'pass': ok}
    (ROOT / 'out/ded_lang_long_input_audit.json').write_text(json.dumps(res, indent=2))
    print('DED-REPL-ITER checks', checks)
    print('G-DED-REPL-ITER', 'PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__ == '__main__': main()
