#!/usr/bin/env python3
"""G-WEB-PY2MARU: DLM REPL searches/fetches web Python/Lisp references,
learns translation rules, emits Maru Lisp from held-out Python fixtures; a
fresh Maru process executes generated code and Python only checks parity."""
import json, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from maru_runtime import require_runtime, channel_files  # noqa: E402

REFS = ROOT / 'out/wpm_refs'
GEN = ROOT / 'out/wpm_generated'

def run_dlm(lines):
    maru = require_runtime()
    cmd = [maru] + channel_files(root=ROOT) + [str(ROOT / 'src/agent/web_py2maru_run.l')]
    p = subprocess.run(cmd, input='\n'.join(lines) + '\n', capture_output=True,
                       text=True, timeout=180, cwd=str(ROOT))
    return {'rc': p.returncode, 'out': (p.stdout or '') + (p.stderr or '')}

def run_generated(path, oracle):
    maru = require_runtime()
    cmd = [maru] + channel_files(root=ROOT) + [str(path), str(ROOT / 'src/agent' / oracle)]
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=120, cwd=str(ROOT))
    return {'rc': p.returncode, 'out': (p.stdout or '') + (p.stderr or '')}

def parse_py2m(out):
    return [m.group(1) for m in re.finditer(r'@@CMD \(py2m (.*?)\)@@', out)]
def parse_cmd(out, tag):
    return [m.group(1) for m in re.finditer(r'@@CMD \(' + re.escape(tag) + r' ([^\n]*?)\)@@', out)]
def parse_result(out, name):
    for m in re.finditer(r'@@WPM-RESULT \((.*?)\)@@', out):
        parts = m.group(1).split()
        if parts and parts[0] == name:
            return parts[1:]
    return None
def parse_outs(out):
    return [m.group(1).strip() for m in re.finditer(r'@@OUT (.*?)@@', out)]

def py_expected(fixture, kind):
    if kind == 'is_even':
        ns = {}; exec((ROOT/'tests/py2m/is_even.py').read_text(), ns)
        f = ns['is_even']
        return [f(4), f(5)]
    if kind == 'triple':
        ns = {}; exec((ROOT/'tests/py2m/triple.py').read_text(), ns)
        f = ns['triple']
        return [f(5), f(0)]
    if kind == 'fizzbuzz':
        p = subprocess.run([sys.executable, str(ROOT/'tests/py2m/fizzbuzz_small.py')],
                           capture_output=True, text=True, timeout=30)
        return p.stdout.strip().splitlines()
    return []

def main():
    REFS.mkdir(parents=True, exist_ok=True)
    GEN.mkdir(parents=True, exist_ok=True)
    for p in GEN.glob('*.l'):
        p.unlink()
    baseline = run_dlm([
        ":wpmreset",
        ":py2m tests/py2m/is_even.py out/wpm_generated/base_is_even.l",
        ":py2m tests/py2m/fizzbuzz_small.py out/wpm_generated/base_fizzbuzz.l",
        ":wpmstatus"])
    learned = run_dlm([
        ":wpmreset",
        ":wsearch fizzbuzz",
        ":wref FizzBuzz 2",
        ":wsearch factorial",
        ":wref Factorial 2",
        ":wpmrules",
        ":py2m tests/py2m/is_even.py out/wpm_generated/is_even.l",
        ":py2m tests/py2m/triple.py out/wpm_generated/triple.l",
        ":py2m tests/py2m/fizzbuzz_small.py out/wpm_generated/fizzbuzz_small.l",
        ":py2m tests/py2m/unknown.py out/wpm_generated/unknown.l",
        ":wpmstatus"])
    (ROOT/'out/web_py2maru_baseline_raw.txt').write_text(baseline['out'])
    (ROOT/'out/web_py2maru_run_raw.txt').write_text(learned['out'])
    b_py = parse_py2m(baseline['out'])
    l_py = parse_py2m(learned['out'])
    searches = parse_cmd(learned['out'], 'wsearch')
    wrefs = parse_cmd(learned['out'], 'wref')
    rules_cmd = parse_cmd(learned['out'], 'wpmrules')
    oracle = {}
    for name, fixture, oracle_file in [
        ('is_even', 'is_even', 'wpm_oracle_is_even_run.l'),
        ('triple', 'triple', 'wpm_oracle_triple_run.l'),
        ('fizzbuzz', 'fizzbuzz_small', 'wpm_oracle_fizzbuzz_run.l')]:
        path = GEN / f'{fixture}.l'
        if path.exists():
            oracle[name] = run_generated(path, oracle_file)
            (ROOT/f'out/wpm_oracle_{name}_raw.txt').write_text(oracle[name]['out'])
    expected = {'is_even': [True, False], 'triple': [16, 1],
                'fizzbuzz': py_expected('fizzbuzz_small', 'fizzbuzz')}
    obs = {
      'is_even': None if 'is_even' not in oracle else
        [True if x == 'true' else (False if x == '()' else x)
         for x in (parse_result(oracle['is_even']['out'], 'is_even') or [])],
      'triple': None if 'triple' not in oracle else
        [int(x) for x in (parse_result(oracle['triple']['out'], 'triple') or [])],
      'fizzbuzz': None if 'fizzbuzz' not in oracle else parse_outs(oracle['fizzbuzz']['out']),
    }
    checks = {
      'dlm_rc0': baseline['rc'] == 0 and learned['rc'] == 0,
      'baseline_abstain': (len(b_py) >= 2 and all('status abstain' in x for x in b_py)),
      'web_search_live': (len(searches) >= 2 and 'task FizzBuzz' in searches[0] and
                          'task Factorial' in searches[1]),
      'web_refs_live': (len(wrefs) >= 2 and 'pyfiles 2' in wrefs[0] and 'lispfiles 2' in wrefs[0] and
                        'pyfiles 2' in wrefs[1] and 'lispfiles 2' in wrefs[1] and
                        'prov 12' in wrefs[1]),
      'rules_learned': (len(rules_cmd) >= 1 and all(r in rules_cmd[0] for r in
                        ('def','return','if','for_range','print','mod','eq'))),
      'translation_ok': (len(l_py) >= 4 and all('status ok' in x for x in l_py[:3])),
      'unknown_abstain': (len(l_py) >= 4 and 'status abstain' in l_py[3]),
      'generated_files_exist': all((GEN / f'{n}.l').exists() for n in
                                   ('is_even','triple','fizzbuzz_small')),
      'oracle_rc0': all(r['rc'] == 0 and '@@WPM-ORACLE-DONE true@@' in r['out']
                        for r in oracle.values()),
      'is_even_parity': obs['is_even'] == expected['is_even'],
      'triple_parity': obs['triple'] == expected['triple'],
      'fizzbuzz_parity': obs['fizzbuzz'] == expected['fizzbuzz'],
      'refs_written': len(list(REFS.glob('*'))) >= 8,
    }
    res = {'baseline_py2m': b_py, 'learned_py2m': l_py, 'searches': searches,
           'wrefs': wrefs, 'rules': rules_cmd, 'expected': expected, 'observed': obs,
           'checks': checks, 'pass': all(checks.values())}
    (ROOT/'out/web_py2maru_bench.json').write_text(json.dumps(res, indent=2))
    print('WPM baseline:', b_py)
    print('WPM searches:', searches)
    print('WPM wrefs:', wrefs)
    print('WPM rules:', rules_cmd)
    print('WPM learned:', l_py)
    print('WPM expected:', expected)
    print('WPM observed:', obs)
    if not all(checks.values()):
        print('PREREG-MISS', ','.join(k for k, v in checks.items() if not v))
        print(learned['out'][-1500:])
    print('G-WEB-PY2MARU', 'PASS' if all(checks.values()) else 'FAIL')
    if not all(checks.values()): sys.exit(1)
if __name__ == '__main__': main()
