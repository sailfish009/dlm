#!/usr/bin/env python3
"""G-MARU-LANG-LEARN: DLM REPL Maru language self-learning experiment.
All tokenization/model updates/prediction/generation run in DLM Lisp through
the actual Maru/DLM REPL. Python only drives stdin, runs fresh-Maru syntax
oracle, and computes independent checks/corpus novelty."""
import json, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from maru_runtime import require_runtime, channel_files  # noqa: E402

TRAIN = 'data/maru_corpus/train_manifest.txt'
HELD = 'data/maru_corpus/heldout_manifest.txt'
ROUNDS = [f'data/maru_corpus/train_round{i}_manifest.txt' for i in (1, 2, 3)]
GEN = ROOT / 'out/mll_generated.l'

def run_dlm(lines, timeout=180):
    maru = require_runtime()
    cmd = [maru] + channel_files(root=ROOT) + [str(ROOT / 'src/agent/maru_lang_learn_run.l')]
    p = subprocess.run(cmd, input='\n'.join(lines) + '\n', capture_output=True,
                       text=True, timeout=timeout, cwd=str(ROOT))
    return {'rc': p.returncode, 'out': (p.stdout or '') + (p.stderr or '')}

def parse_tag(out, tag):
    return [m.group(1) for m in re.finditer(r'@@CMD \(' + re.escape(tag) + r' ([^\n]*?)\)@@', out)]

def parse_fields(body, keys):
    d = {}
    for k in keys:
        m = re.search(r'\b' + k + r' (-?\d+)', body)
        if m: d[k] = int(m.group(1))
    return d

def parse_eval(out):
    res = []
    for b in parse_tag(out, 'mlleval'):
        res.append(parse_fields(b, ['files','tokens','top1','top5','uni_top1','uni_top5','vocab','total']))
    return res

def py_tokenize(s):
    toks = []; i = 0; n = len(s)
    delim = set('()[]{}' + "'`," + ';' + '"')
    ws = set(' \t\n\r')
    while i < n:
        c = s[i]
        if c in ws: i += 1; continue
        if c == ';':
            while i < n and s[i] != '\n': i += 1
            continue
        if c == '"':
            i += 1; closed = False
            while i < n and not closed:
                if s[i] == '\\': i += 2
                elif s[i] == '"': closed = True; i += 1
                else: i += 1
            toks.append('"<str>"'); continue
        if c == '?':
            st = i; i += 1
            if i < n and s[i] == '\\': i += 2
            elif i < n: i += 1
            toks.append(s[st:i]); continue
        if c in delim:
            toks.append(c); i += 1; continue
        st = i
        while i < n and s[i] not in ws and s[i] not in delim: i += 1
        if i == st: i += 1
        toks.append(s[st:i])
    return toks

def main():
    OUT = ROOT / 'out'; OUT.mkdir(exist_ok=True)
    if GEN.exists(): GEN.unlink()
    before = run_dlm([':mllgen 5 out/mll_generated_before.l', ':mllstatus'])
    learned = run_dlm([
      ':mllreset', f':mllingest {TRAIN}', f':mlleval {HELD}',
      ':mllgen 5 out/mll_generated.l', ':save out/mll_model_state.l', ':mllstatus'])
    reversed_run = run_dlm([':mllreset', f':mllingest {TRAIN} 1', f':mlleval {HELD}'])
    accum = run_dlm([':mllreset',
      f':mllingest {ROUNDS[0]}', f':mlleval {HELD}',
      f':mllingest {ROUNDS[1]}', f':mlleval {HELD}',
      f':mllingest {ROUNDS[2]}', f':mlleval {HELD}'])
    load = run_dlm([':load out/mll_model_state.l', f':mlleval {HELD}', ':mllstatus'])
    web = run_dlm([':mllreset',
      ':mllingesturl raw.githubusercontent.com /acmeism/RosettaCodeData/main/Task/FizzBuzz/Common-Lisp/fizzbuzz-1.lisp',
      ':mllstatus'])
    (OUT/'mll_before_raw.txt').write_text(before['out'])
    (OUT/'mll_learned_raw.txt').write_text(learned['out'])
    (OUT/'mll_reversed_raw.txt').write_text(reversed_run['out'])
    (OUT/'mll_accum_raw.txt').write_text(accum['out'])
    (OUT/'mll_load_raw.txt').write_text(load['out'])
    (OUT/'mll_web_raw.txt').write_text(web['out'])

    le = parse_eval(learned['out'])[0]
    re_ev = parse_eval(reversed_run['out'])[0]
    ac = parse_eval(accum['out'])
    ld = parse_eval(load['out'])[0]
    meta = parse_fields(parse_tag(learned['out'], 'mllingest')[0], ['files','tokens','vocab','total'])
    genb = parse_tag(learned['out'], 'mllgen')
    gen_status = {'status': 'ok' if 'status ok' in genb[0] else ('abstain' if 'status abstain' in genb[0] else '?'),
                  'count': int(m.group(1)) if (m := re.search(r'count (\d+)', genb[0])) else 0}

    # Fresh Maru parse of generated quoted forms
    gen_rc = None; gen_out = ''; parsed_forms = []
    if GEN.exists():
        maru = require_runtime()
        p = subprocess.run([maru] + channel_files(root=ROOT) +
                           [str(GEN), str(ROOT/'src/agent/mll_generated_oracle_run.l')],
                           capture_output=True, text=True, timeout=120, cwd=str(ROOT))
        gen_rc = p.returncode; gen_out = (p.stdout or '') + (p.stderr or '')
        parsed_forms = [m.group(1).strip() for m in re.finditer(r'@@MLL-GEN (.*?)@@', gen_out)]
    (OUT/'mll_gen_oracle_raw.txt').write_text(gen_out)

    # independent novelty check against training corpus token sequences
    train_tokens = []
    for rel in (ROOT/TRAIN).read_text().splitlines():
        if rel.strip():
            train_tokens.extend(py_tokenize((ROOT/rel.strip()).read_text()))
    def occurs(seq):
        L = len(seq)
        if L == 0: return True
        return any(train_tokens[i:i+L] == seq for i in range(0, len(train_tokens)-L+1))
    def balanced(seq):
        stack = []; pairs = {')':'(', ']':'[', '}':'{'}
        for tok in seq:
            if tok in '([{': stack.append(tok)
            elif tok in ')]}':
                if not stack or stack.pop() != pairs[tok]: return False
        return not stack
    gen_toks = [py_tokenize(f) for f in parsed_forms]
    novel = [ (not occurs(t)) and len(t) > 0 for t in gen_toks ]
    balanced_all = [balanced(t) for t in gen_toks]

    checks = {
      'all_rc0': all(r['rc'] == 0 for r in (before, learned, reversed_run, accum, load, web)),
      'model_files_tokens': (meta.get('files') == 14 and meta.get('tokens', 0) >= 1000 and meta.get('vocab', 0) > 50),
      'understanding_beats_unigram': (le['top1'] > le['uni_top1'] and le['top5'] > le['uni_top5']),
      'understanding_beats_reversed': (le['top1'] > re_ev['top1'] and le['top5'] > re_ev['top5']),
      'accumulation_improves': (len(ac) >= 3 and ac[-1]['top1'] > ac[0]['top1'] and ac[-1]['top5'] > ac[0]['top5'] and ac[-1]['total'] > ac[0]['total']),
      'persistence_parity': all(ld.get(k) == le.get(k) for k in ('files','tokens','top1','top5','uni_top1','uni_top5','vocab')),
      'generation_before_abstains': 'status abstain' in before['out'] and 'no-model' in before['out'],
      'generation_count_5': gen_status['status'] == 'ok' and gen_status['count'] >= 5,
      'fresh_maru_parse': gen_rc == 0 and '@@MLL-ORACLE-DONE true@@' in gen_out and len(parsed_forms) == gen_status['count'],
      'generated_balanced': len(gen_toks) == gen_status['count'] and all(balanced_all),
      'generated_novel': len(novel) == gen_status['count'] and all(novel),
      'web_ingest': ('status ok' in web['out'] and 'tokens ' in web['out'] and
                     re.search(r'@@CMD \(mllingesturl status ok .*?tokens ([1-9]\d*)', web['out']) is not None and
                     re.search(r'@@CMD \(mllstatus .*?web 1', web['out']) is not None),
    }
    res = {'learned_eval': le, 'reversed_eval': re_ev, 'accum_evals': ac,
           'load_eval': ld, 'meta': meta, 'gen_status': gen_status,
           'generated_forms': parsed_forms, 'novelty': novel, 'balanced': balanced_all,
           'checks': checks, 'pass': all(checks.values())}
    (OUT/'maru_lang_learn_bench.json').write_text(json.dumps(res, indent=2))
    print('MLL learned eval', le)
    print('MLL reversed eval', re_ev)
    print('MLL accumulation', [(e['total'], e['top1'], e['top5']) for e in ac])
    print('MLL load eval', ld)
    print('MLL generated', parsed_forms, 'novel', novel, 'balanced', balanced_all)
    if not all(checks.values()):
        print('PREREG-MISS', ','.join(k for k, v in checks.items() if not v))
        for label, r in (('learned', learned), ('reversed', reversed_run), ('accum', accum), ('load', load), ('web', web), ('before', before)):
            if r['rc'] != 0: print(label, r['out'][-600:])
    print('G-MARU-LANG-LEARN', 'PASS' if all(checks.values()) else 'FAIL')
    if not all(checks.values()): sys.exit(1)
if __name__ == '__main__': main()
