#!/usr/bin/env python3
import hashlib
from pathlib import Path
ROOT=Path('/research/maru_v0.0019')
rt=ROOT/'runtime/maru-socket.ll'; img=ROOT/'out/selfhost19_image0.ll'
gc=(ROOT/'src/maru/source/evaluator/gc.l').read_text()
v=(ROOT/'verify.sh').read_text()
checks={
 'runtime_equals_image0': rt.read_bytes()==img.read_bytes(),
 'sha_matches_g1': hashlib.sha256(rt.read_bytes()).hexdigest().startswith('938120e6a9028782e5d85734024560c66aa771b23aa53b7c76f543a711c01d95'),
 'g3_absent': 'gc/mark-body' not in gc and 'G3: slot prefilter' not in gc,
 'g1_adaptive_present': 'gc/adaptive-gc-factor' in gc,
 'verify_all19': 'V0019-ALL-SUITES-PASS' in (ROOT/'out/verify_all19.log').read_text(),
 'selfhost_gen2': 'PASS: self-host fixed point at generation 2' in (ROOT/'out/verify_all19.log').read_text(),
 'brif_structural_gate': 'BRIF-STRUCTURAL old_triples=0 bad_conds=0' in v,
 'logic_not_structural_gate': 'LOGIC-NOT-STRUCTURAL old=0' in v,
 'literal_structural_gate': 'LITERAL-ALIAS word_const=0' in v,
 'no_exact_brif_snapshot': 'null_pairs=2055 branches=2057' not in v,
 'no_exact_literal_snapshot': 'ptrtoint_rows=2530 reduction=3618' not in v,
}
print('MARU0019-FINAL sha=%s checks=%s' % (hashlib.sha256(rt.read_bytes()).hexdigest(), ','.join(k for k,v in checks.items() if v)))
print('G-MARU0019-FINAL-STRUCTURAL', 'PASS' if all(checks.values()) else 'FAIL')
if not all(checks.values()): raise SystemExit(1)
