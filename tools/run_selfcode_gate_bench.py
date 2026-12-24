#!/usr/bin/env python3
"""G-SELFCODED-MARU-GATE: DLM synthesizes a Maru Lisp helper in the DLM REPL;
a fresh Maru process independently evaluates the generated .l on held-out
transcript lines; Python only drives the REPL and checks output parity.
"""
import json, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from maru_runtime import require_runtime, channel_files  # noqa: E402

GEN = ROOT / 'out/selfcode_sc_marker_val.l'
ORACLE = ROOT / 'src/agent/selfcode_marker_oracle_run.l'
CASES = [
    ('topic-acid', '@@WD-TOPIC acid@@', 'WD-TOPIC'),
    ('sources-two', '@@WD-SOURCES Water,France@@', 'WD-SOURCES'),
    ('cmd-value', '@@CMD (wdcollect mode 1 picks 4)@@', 'CMD'),
    ('answer-space', '@@WD-ANSWER water is in atoms.@@', 'WD-ANSWER'),
    ('leading-text', 'prefix @@WD-FACTS 2@@', 'WD-FACTS'),
    ('empty-value', '@@WD-SOURCES @@', 'WD-SOURCES'),
    ('absent-tag', '@@WD-FACTS 2@@', 'WD-TOPIC'),
    ('malformed-no-close', '@@WD-FACTS 2', 'WD-FACTS'),
    ('no-marker', 'WD-FACTS 2', 'WD-FACTS'),
    ('other-tag-prefix', '@@WD-FACTS 2@@', 'WD-FACTS-OTHER'),
]

def py_expected(line, tag):
    m = re.search(r'@@' + re.escape(tag) + r' (.*?)@@', line, re.S)
    return m.group(1) if m else ''

def run_synth():
    maru = require_runtime()
    cmd = [maru] + channel_files(root=ROOT) + [str(ROOT / 'src/agent/selfcode_gate_run.l')]
    lines = [":scsynth out/selfcode_sc_marker_val.l", ":scstatus"]
    p = subprocess.run(cmd, input='\n'.join(lines) + '\n', capture_output=True,
                       text=True, timeout=180, cwd=str(ROOT))
    return {'rc': p.returncode, 'out': (p.stdout or '') + (p.stderr or '')}

def run_oracle():
    maru = require_runtime()
    files = channel_files(root=ROOT)
    cmd = [maru] + files + [str(GEN), str(ORACLE)]
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=180, cwd=str(ROOT))
    return {'rc': p.returncode, 'out': (p.stdout or '') + (p.stderr or '')}

def parse_cases(out):
    vals = {}
    for line in out.splitlines():
        m = re.match(r'@@SC-CASE (.*?)@@\s*$', line)
        if not m: continue
        body = m.group(1)
        if '|' not in body: continue
        name, val = body.split('|', 1)
        vals[name] = val
    return vals

def main():
    OUT = ROOT / 'out'; OUT.mkdir(exist_ok=True)
    if GEN.exists(): GEN.unlink()
    syn = run_synth()
    (OUT / 'selfcode_synth_raw.txt').write_text(syn['out'])
    ms = re.search(r'@@CMD \(scsynth found (\w+) attempts (\d+).*?file ([^\n)]*)\)@@', syn['out'])
    found = ms.group(1) if ms else ''
    attempts = int(ms.group(2)) if ms else 0
    file_field = ms.group(3).strip() if ms else ''
    src_ok = GEN.exists() and '(define-function sc-marker-val (line tag)' in GEN.read_text()
    ora = run_oracle()
    (OUT / 'selfcode_oracle_raw.txt').write_text(ora['out'])
    vals = parse_cases(ora['out'])
    expected = {name: py_expected(line, tag) for name, line, tag in CASES}
    parity = {name: (vals.get(name) == expected[name]) for name, _, _ in CASES}
    neg_names = ['empty-value','absent-tag','malformed-no-close','no-marker','other-tag-prefix']
    checks = {
      'synth_rc0': syn['rc'] == 0,
      'found_yes': found == 'yes',
      'search_rejected_candidates': attempts > 1,
      'file_field_matches': file_field.endswith('selfcode_sc_marker_val.l'),
      'source_written': src_ok,
      'oracle_rc0': ora['rc'] == 0 and '@@SC-ORACLE-DONE true@@' in ora['out'],
      'all_holdout_parity': all(parity.values()),
      'negative_controls_empty': all(expected[n] == '' and vals.get(n) == '' for n in neg_names),
      'all_cases_present': all(n in vals for n, _, _ in CASES),
    }
    res = {'synth': {'found': found, 'attempts': attempts, 'file': file_field},
           'cases': [{'name': n, 'line': l, 'tag': t, 'expected': expected[n],
                      'observed': vals.get(n), 'parity': parity[n]} for n, l, t in CASES],
           'checks': checks, 'pass': all(checks.values())}
    (OUT / 'selfcode_gate_bench.json').write_text(json.dumps(res, indent=2))
    print(f"SC-GATE synth found={found} attempts={attempts} file={file_field}")
    print(f"SC-GATE oracle cases={len(vals)} parity={sum(parity.values())}/{len(CASES)}")
    for n,l,t in CASES:
        print(f"SC-CASE {n} expected={expected[n]!r} observed={vals.get(n)!r} ok={parity[n]}")
    if not all(checks.values()):
        print('PREREG-MISS', ','.join(k for k, v in checks.items() if not v))
    print('G-SELFCODED-MARU-GATE', 'PASS' if all(checks.values()) else 'FAIL')
    if not all(checks.values()): sys.exit(1)
if __name__ == '__main__': main()
