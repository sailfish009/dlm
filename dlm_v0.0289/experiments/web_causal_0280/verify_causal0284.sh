#!/usr/bin/env bash
# 0.0284 게이트: 코퍼스 재설계 후 방향성 증거 측정 (동일 추출기·동일 지표).
set -euo pipefail
cd "$(dirname "$0")"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

echo "== 1. 순수성 + 재구성 결정성"
grep -nE 'import torch|openai|transformers|sklearn' tools/*.py && { echo PURITY-FAIL; exit 1; }
python3 tools/build_dataset.py > "$TMP/b1.txt" 2>&1
md5sum corpus/axioms.jsonl corpus/test_docs.jsonl corpus/causal.jsonl > "$TMP/m1"
python3 tools/build_dataset.py > "$TMP/b2.txt" 2>&1
md5sum corpus/axioms.jsonl corpus/test_docs.jsonl corpus/causal.jsonl > "$TMP/m2"
cmp -s "$TMP/m1" "$TMP/m2" || { echo DETERMINISM-FAIL; exit 1; }
echo "PURITY-PASS; DETERMINISM-PASS"

echo "== 2. 적합성 + 해시 + 누출"
head -5 "$TMP/b1.txt" | sed 's/^/  /'
grep -q 'HASH mismatch=0' "$TMP/b1.txt" || { echo HASH-FAIL; exit 1; }
python3 - <<'PY' || { echo "ADEQUACY-FAIL"; exit 1; }
import re, json
from pathlib import Path
build = open('/dev/stdin').read() if False else None
t = Path('corpus/census.txt').read_text()
m = re.match(r'SUSPICIOUS (\d+)/(\d+)', t); susp, total = int(m[1]), int(m[2])
assert susp/total <= 0.10, f'suspicious {susp}/{total}'
ax = [json.loads(l) for l in Path('corpus/axioms.jsonl').read_text().strip().split('\n')]
te = [json.loads(l) for l in Path('corpus/test_docs.jsonl').read_text().strip().split('\n')]
sup = {u for a in ax for u in a['support_urls']}; tv = {d['url'] for d in te}
assert not (sup & tv), 'URL leakage'
assert len(ax) >= 400 and len(te) >= 15, f'scale regression: axioms={len(ax)} test_docs={len(te)}'
print(f'ADEQUACY-PASS axioms={len(ax)} test_docs={len(te)} suspicious={susp}/{total} ({susp/total:.1%}) no_leak')
PY

echo "== 3. 방향성 증거 (confirmation 기반)"
python3 tools/apply_axioms.py > "$TMP/apply.txt" 2>&1
grep -E '^(TOTAL|VOCAB|SELFTEST)' "$TMP/apply.txt" | sed 's/^/  /'
python3 - "$TMP/apply.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
m = re.search(r'TOTAL all=\[(\d+), (\d+), (\d+)\] strict=\[(\d+), (\d+), (\d+)\] '
              r'reverse=\[(\d+), (\d+), (\d+)\] shuffle=\[(\d+), (\d+), (\d+)\]', t)
assert m, 'missing TOTAL'
a_c, s_c, r_c, sh_c = int(m[2]), int(m[5]), int(m[8]), int(m[11])
v = re.search(r'VOCAB .*overlap=(\d+)', t)
assert v, 'missing VOCAB'
assert 'SELFTEST derived=1 confirmed=1 PASS' in t, 'metric selftest failed'
assert a_c > 0, 'no confirmations'
assert a_c > sh_c, f'causal ({a_c}) not above shuffle ({sh_c})'
assert r_c <= sh_c, f'reverse ({r_c}) above shuffle ({sh_c})'
print(f'DIRECTION-PASS confirmed: causal={a_c} shuffle={sh_c} reverse={r_c} overlap={v[1]}')
PY

echo "== 4. 문서 (범위 한정)"
grep -q '문서 간 일관성' ../../docs/release-0284.md || { echo "DOC-SCOPE-FAIL"; exit 1; }
grep -q '개입' ../../docs/release-0284.md || { echo "DOC-SCOPE-FAIL"; exit 1; }
bash ../proof_state_transformer_maru/tools/doc_check.sh ../../docs/release-0284.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0284-CORPUS2-PASS"
