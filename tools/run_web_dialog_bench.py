#!/usr/bin/env python3
"""dlm 0.0617 — autonomous nondet live web learning -> multi-turn dialogue gate.
Python is only the REPL stdin driver and output gate parser; selection, fetch,
template learning, inference, context resolution and answering all run in DLM
Lisp through the actual Maru/DLM REPL (src/agent/web_dialog_run.l).
"""
import json, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from maru_runtime import require_runtime, channel_files  # noqa: E402

QS = [
    "what is water?",
    "where is it?",
    "what is france?",
    "where is it?",
    "what is ice?",
    "what is acid?",
    "what is zorblax?",
    "where is it?",
]
KEYS = ["mode","picks","branches","pages","live","cache","obs","templates"]
MKEYS = ["pages","live","cache","obs","templates","safe","covered","roundtrip","exact"]
SKEYS = ["pages","live","cache","obs","templates","branches","hidden","turns"]

def run(lines):
    maru = require_runtime()
    cmd = [maru] + channel_files(root=ROOT) + [str(ROOT / 'src/agent/web_dialog_run.l')]
    p = subprocess.run(cmd, input='\n'.join(lines) + '\n', capture_output=True,
                       text=True, timeout=180, cwd=str(ROOT))
    return {'rc': p.returncode, 'out': (p.stdout or '') + (p.stderr or '')}

def parse_turns(out):
    turns = []
    for m in re.finditer(r'@@WD-TURN (\d+)@@(.*?)(?=@@WD-TURN \d+@@|@@WD-OUT|$)', out, re.S):
        num = int(m.group(1)); block = m.group(2); d = {'turn': num}
        for key, tag in (('topic','WD-TOPIC'),('intent','WD-INTENT'),('facts','WD-FACTS'),
                         ('abstain','WD-ABSTAIN'),('sources','WD-SOURCES'),('answer','WD-ANSWER')):
            mm = re.search(r'@@' + tag + r' (.*?)@@', block, re.S)
            d[key] = mm.group(1).strip() if mm else ''
        try: d['facts'] = int(d['facts'])
        except ValueError: d['facts'] = -1
        turns.append(d)
    return turns

def parse_nums(out, tag, keys):
    res = []
    for m in re.finditer(r'@@CMD \(' + tag + r' ([^\n]*?)\)@@', out):
        body = m.group(1); d = {}
        for k in keys:
            mm = re.search(r'\b' + k + r' (-?\d+)', body)
            if mm: d[k] = int(mm.group(1))
        res.append(d)
    return res

def has_any(s, words):
    s = s.lower()
    return any(w in s for w in words)

def main():
    OUT = ROOT / 'out'; OUT.mkdir(exist_ok=True)
    baseline = run(QS + [':wdmetrics', ':wdstatus'])
    web_lines = ([":wdcollect 4 1"] + QS +
                 [":wdmetrics", ":wdstatus", ":save out/wd_dialog_state.l",
                  ":wdretract water",
                  "what is water?", "what is france?",
                  ":save out/wd_dialog_retract_state.l", ":wdstatus"])
    web = run(web_lines)
    pload = run([":load out/wd_dialog_state.l",
                 "what is water?", "where is it?", "what is france?",
                 ":wdmetrics", ":wdstatus"])
    rload = run([":load out/wd_dialog_retract_state.l",
                 "what is water?", "what is france?", ":wdstatus"])
    (OUT / 'web_dialog_baseline_raw.txt').write_text(baseline['out'])
    (OUT / 'web_dialog_run_raw.txt').write_text(web['out'])
    (OUT / 'web_dialog_load_raw.txt').write_text(pload['out'])
    (OUT / 'web_dialog_retract_load_raw.txt').write_text(rload['out'])
    bt = parse_turns(baseline['out'])
    wt = parse_turns(web['out'])
    lt = parse_turns(pload['out'])
    rt = parse_turns(rload['out'])
    col = parse_nums(web['out'], 'wdcollect', KEYS)
    met = parse_nums(web['out'], 'wdmetrics', MKEYS)
    sta = parse_nums(web['out'], 'wdstatus', SKEYS)
    lmet = parse_nums(pload['out'], 'wdmetrics', MKEYS)
    lsta = parse_nums(pload['out'], 'wdstatus', SKEYS)
    rsta = parse_nums(rload['out'], 'wdstatus', SKEYS)
    if len(bt) < 8 or len(wt) < 10 or len(lt) < 3 or len(rt) < 2 or not col or not met or not sta:
        print('missing outputs', len(bt), len(wt), len(lt), len(rt), len(col), len(met))
        print(web['out'][-2000:]); sys.exit(1)
    def ok_ans(t, words, source, topic=None):
        return (t['abstain'] == 'no' and t['facts'] > 0 and
                has_any(t['answer'], words) and source in t['sources'] and
                (topic is None or t['topic'] == topic))
    checks = {
      'rc0_all': all(r['rc'] == 0 for r in (baseline, web, pload, rload)),
      'baseline_all_abstain': all(t['abstain'] == 'yes' and t['facts'] == 0 for t in bt[:8]),
      'collect_nondet_live': (col[0].get('mode') == 1 and col[0].get('picks', 0) == 4 and
                              col[0].get('branches', 0) >= col[0].get('picks', 0) and
                              col[0].get('pages', 0) == 4 and col[0].get('live', 0) >= 1 and
                              col[0].get('obs', 0) > 0 and col[0].get('templates', 0) > 0),
      'q1_water': ok_ans(wt[0], ["atoms", "compound"], "Water", "water"),
      'q2_followup_water': (wt[1]['topic'] == 'water' and wt[1]['intent'] == 'where' and
                            ok_ans(wt[1], ["water", "atoms"], "Water", "water")),
      'q3_france': ok_ans(wt[2], ["france", "europe"], "France", "france"),
      'q4_followup_france': (wt[3]['topic'] == 'france' and wt[3]['intent'] == 'where' and
                             ok_ans(wt[3], ["france", "europe"], "France", "france")),
      'q5_ice': ok_ans(wt[4], ["ice", "name", "cold"], "Ice", "ice"),
      'q6_acid': ok_ans(wt[5], ["acid", "compound", "type", "changed"], "Acid", "acid"),
      'q7_unknown_abstain': (wt[6]['abstain'] == 'yes' and wt[6]['facts'] == 0 and
                             'do not know' in wt[6]['answer'].lower() and wt[6]['sources'] == ''),
      'q8_followup_after_unknown': (wt[7]['topic'] == 'acid' and wt[7]['intent'] == 'where' and
                                    ok_ans(wt[7], ["acid", "compound"], "Acid", "acid")),
      'metrics_learned': (met[0].get('templates', 0) > 0 and met[0].get('covered', 0) > 0 and
                          met[0].get('roundtrip', 0) == met[0].get('covered', -1)),
      'retract_water_abstain': (wt[8]['abstain'] == 'yes' and wt[8]['facts'] == 0),
      'retract_france_preserved': ok_ans(wt[9], ["france", "europe"], "France", "france"),
      'retract_status_hidden': len(sta) >= 2 and sta[-1].get('hidden', 0) >= 1,
      'load_answers_and_context': (ok_ans(lt[0], ["water", "atoms", "compound"], "Water", "water") and
                                   lt[1]['topic'] == 'water' and lt[1]['intent'] == 'where' and
                                   ok_ans(lt[1], ["water", "atoms"], "Water", "water") and
                                   ok_ans(lt[2], ["france", "europe"], "France", "france")),
      'load_metrics_preserved': (lmet and met and all(lmet[0].get(k) == met[0].get(k)
                                  for k in ('pages','obs','templates','covered','roundtrip'))),
      'load_retract_persists': (rt[0]['abstain'] == 'yes' and rt[0]['facts'] == 0 and
                                ok_ans(rt[1], ["france", "europe"], "France", "france") and
                                rsta and rsta[0].get('hidden', 0) >= 1),
    }
    result = {
      'baseline_turns': bt[:8], 'web_turns': wt, 'load_turns': lt, 'retract_load_turns': rt,
      'collect': col[0] if col else {}, 'metrics': met[0] if met else {},
      'status': sta[0] if sta else {}, 'retract_status_before_load': sta[-1] if sta else {}, 'load_metrics': lmet[0] if lmet else {},
      'load_status': lsta[0] if lsta else {}, 'retract_status': rsta[0] if rsta else {},
      'checks': checks, 'pass': all(checks.values())
    }
    (OUT / 'web_dialog_bench.json').write_text(json.dumps(result, indent=2))
    print('WEBDLG collect', col[0] if col else None)
    print('WEBDLG metrics', met[0] if met else None)
    print('WEBDLG web answers:', [(t['turn'], t['topic'], t['facts'], t['abstain'], t['sources'], t['answer'][:55]) for t in wt])
    print('WEBDLG load answers:', [(t['turn'], t['topic'], t['facts'], t['abstain'], t['sources'], t['answer'][:50]) for t in lt])
    print('WEBDLG retract-load:', [(t['turn'], t['topic'], t['facts'], t['abstain'], t['answer'][:50]) for t in rt])
    if not all(checks.values()):
        print('PREREG-MISS', ','.join(k for k, v in checks.items() if not v))
    print('G-WEB-DIALOG-CONV', 'PASS' if all(checks.values()) else 'FAIL')
    if not all(checks.values()): sys.exit(1)
if __name__ == '__main__': main()
