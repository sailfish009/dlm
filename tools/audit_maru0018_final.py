#!/usr/bin/env python3
import json, re
from pathlib import Path
ROOT = Path('/research/maru_v0.0018')
rt = ROOT/'runtime/maru-socket.ll'; img = ROOT/'out/selfhost18_image0.ll'
gc = (ROOT/'src/maru/source/evaluator/gc.l').read_text()
checks = {
 'runtime_equals_image0': rt.read_bytes() == img.read_bytes(),
 'g1_adaptive_present': 'gc/adaptive-gc-factor' in gc and '(when (> gc/allocations-until-gc 1)' in gc,
 'g2_freelist_absent': 'gc/free-bins' not in gc and 'gc/bin-of-size' not in gc,
 'verify_all18': 'V0018-ALL-SUITES-PASS' in (ROOT/'out/verify_all18.log').read_text(),
 'selfhost_gen2': 'PASS: self-host fixed point at generation 2' in (ROOT/'out/verify_all18.log').read_text(),
}
text = rt.read_text()
lines = text.splitlines()
checks['lines_54377'] = len(lines) == 54377
checks['word_const_zero'] = text.count('inttoptr %word') > 0
# use maru0017 audit on same sha
sha = __import__('hashlib').sha256(rt.read_bytes()).hexdigest()
checks['sha_matches_v0017_g1'] = sha.startswith('938120e6a9028782e5d85734024560c66aa771b23aa53b7c76f543a711c01d95')
print('MARU0018-FINAL sha=%s lines=%d checks=%s' % (sha, len(lines), ','.join(k for k,v in checks.items() if v)))
print('G-MARU0018-FINAL-BASE', 'PASS' if all(checks.values()) else 'FAIL')
if not all(checks.values()): raise SystemExit(1)
