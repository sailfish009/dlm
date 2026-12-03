#!/usr/bin/env bash
# 0.0272 게이트: 기구 타당성 + 성장 곡선 + abstain 방향성.
set -euo pipefail
cd "$(dirname "$0")"
echo "== 1. 기구 타당성 (알려진 기저 회복)"
python3 tools/basis_synth.py | tee out/basis_synth.txt
grep -q 'recovered=6/6' out/basis_synth.txt || { echo SYNTH-FAIL; exit 1; }
grep -q 'recognition=20/20' out/basis_synth.txt || { echo SYNTH-FAIL; exit 1; }
echo "SYNTH-PASS"

echo "== 2. 스키마 반복 세계: 성장 곡선 + abstain"
python3 tools/basis_exp.py > out/basis_exp.txt 2>&1
python3 tools/basis_exp.py > out/basis_exp2.txt 2>&1
cmp -s out/basis_exp.txt out/basis_exp2.txt || { echo DETERMINISM-FAIL; exit 1; }
cat out/basis_exp.txt
python3 - <<'PY' || { echo "ABSTAIN-FAIL"; exit 1; }
import re
t = open('out/basis_exp.txt').read()
ins = int(re.search(r'IN-SPAN  recognized=(\d+)/50', t).group(1))
outs = int(re.search(r'OUT-SPAN recognized=(\d+)/50', t).group(1))
assert ins >= 40, f'in-span recognition too low: {ins}/50'
assert ins - outs >= 10, f'abstain separation too weak: {ins} vs {outs}'
print(f'ABSTAIN-PASS in-span {ins}/50 > out-span {outs}/50 (separation {ins-outs})')
PY

echo "== 3. 성장 곡선이 유한하고 규칙 수보다 작다"
python3 - <<'PY' || { echo "GROWTH-FAIL"; exit 1; }
import re
rows = re.findall(r'GROWTH n=\s*(\d+) \|B\|=\s*(\d+)', open('out/basis_exp.txt').read())
assert rows, 'no growth rows'
sizes = [int(b) for _, b in rows]
assert all(b <= 40 for b in sizes), f'basis exploded: {sizes}'
print(f'GROWTH-PASS sizes={sizes}')
PY

echo "== 4. 문서 위생"
bash tools/doc_check.sh ../../docs/release-0272.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0272-BASIS2-PASS"
