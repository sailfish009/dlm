#!/usr/bin/env bash
# 0.0283 게이트: 의미 정규화 시도의 음성 결과 + 파이프라인 복원 확인.
set -euo pipefail
cd "$(dirname "$0")"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
echo "== 1. 파이프라인 0.0282 상태 복원"
python3 tools/build_dataset.py > "$TMP/build.txt" 2>&1
grep -q '^AXIOMS 262' "$TMP/build.txt" || { echo "REVERT-FAIL"; head -3 "$TMP/build.txt"; exit 1; }
python3 - <<'PY'
import re
t=open('corpus/census.txt').read(); m=re.match(r'SUSPICIOUS (\d+)/(\d+)',t)
susp,total=int(m[1]),int(m[2]); rate=susp/total
assert rate <= 0.10, f'precision {rate:.1%} > 10%'
print(f'REVERT-PASS suspicious={susp}/{total} ({rate:.1%})')
PY

echo "== 2. 음성 결과 문서화"
grep -q '형태소 확장은 순손실' ../../docs/release-0283.md || { echo "NEGATIVE-DOC-FAIL"; exit 1; }
grep -q '12.4%' ../../docs/release-0283.md || { echo "NEGATIVE-DOC-FAIL"; exit 1; }
echo "NEGATIVE-DOC-PASS"

echo "== 3. 적용 수치 보고"
python3 tools/apply_axioms.py > "$TMP/apply.txt" 2>&1
grep -E '^(TOTAL|VOCAB|SELFTEST)' "$TMP/apply.txt" | sed 's/^/  /'
grep -q 'SELFTEST derived=1 confirmed=1 PASS' "$TMP/apply.txt" || { echo "APPLY-FAIL"; exit 1; }

echo "== 4. 문서 위생"
bash ../proof_state_transformer_maru/tools/doc_check.sh ../../docs/release-0283.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0283-SEMNORM-PASS"
