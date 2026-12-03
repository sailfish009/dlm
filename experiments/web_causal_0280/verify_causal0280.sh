#!/usr/bin/env bash
# 0.0280 게이트: 다양한 웹 문서 → 인과 공리 데이터셋 구성 + 적용 측정.
set -euo pipefail
cd "$(dirname "$0")"
echo "== 1. 순수성 (LLM/외부 fitter 없음)"
grep -nE 'import torch|openai|transformers|sklearn|scipy\.optimize' tools/*.py && { echo PURITY-FAIL; exit 1; }
echo "PURITY-PASS"

echo "== 2. 재구성 결정성"
python3 tools/build_dataset.py > /dev/null
md5sum corpus/sentences.jsonl corpus/axioms.jsonl corpus/facts_test.jsonl > /tmp/c280a
python3 tools/build_dataset.py > /dev/null
md5sum corpus/sentences.jsonl corpus/axioms.jsonl corpus/facts_test.jsonl > /tmp/c280b
cmp -s /tmp/c280a /tmp/c280b || { echo DETERMINISM-FAIL; exit 1; }
echo "DETERMINISM-PASS"

echo "== 3. 데이터 적합성 보고"
cat corpus/adequacy.txt | sed 's/^/  /'

echo "== 4. 누출 없음 (공리 지지 URL ∩ test URL = ∅)"
python3 - <<'PY' || { echo "LEAKAGE-FAIL"; exit 1; }
import json
from pathlib import Path
C = Path('corpus')
ax = [json.loads(l) for l in (C/'axioms.jsonl').read_text().strip().split('\n')]
te = [json.loads(l) for l in (C/'facts_test.jsonl').read_text().strip().split('\n')]
sup = {u for a in ax for u in a['support_urls']}
test = {r['url'] for r in te}
inter = sup & test
assert not inter, f'URL leakage: {sorted(inter)[:3]}'
print(f'LEAKAGE-PASS support_urls={len(sup)} test_urls={len(test)}')
PY

echo "== 5. 적용 측정: 방향성 증거가 있는가 (정직 보고 강제)"
python3 tools/apply_axioms.py > corpus/apply.txt 2>&1
grep -E '^(URLS|RULES|TOTAL)' corpus/apply.txt | sed 's/^/  /'
python3 - <<'PY' || { echo "APPLY-FAIL"; exit 1; }
import re
t = open('corpus/apply.txt').read()
m = re.search(r'TOTAL all=\[(\d+), (\d+), (\d+)\] strict=\[(\d+), (\d+), (\d+)\] reverse=\[(\d+), (\d+), (\d+)\] shuffle=\[(\d+), (\d+), (\d+)\]', t)
assert m, 'missing TOTAL'
all_d, all_c = int(m[1]), int(m[2])
shuf_d = int(m[10]); rev_d = int(m[7])
assert all_d > 0, 'no derivations at all'
# 정직성: 방향성 증거가 없으면 그 사실이 문서에 명시되어야 한다
doc = open('../../docs/release-0280.md').read()
if not (all_c > 0 and shuf_d < all_d):
    assert '방향성이 쓰였다는 증거가 아직 없습니다' in doc, 'doc must admit the missing directional evidence'
    print(f'APPLY-PASS derivations={all_d} confirmed={all_c} shuffle={shuf_d} '
          f'reverse={rev_d} -> 방향성 증거 없음(문서에 명시됨)')
else:
    print(f'APPLY-PASS directional evidence: confirmed={all_c}, shuffle={shuf_d} < all={all_d}')
PY

echo "== 6. 문서 위생"
bash ../proof_state_transformer_maru/tools/doc_check.sh ../../docs/release-0280.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0280-CAUSALDATA-PASS"
