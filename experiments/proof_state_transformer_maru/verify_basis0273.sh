#!/usr/bin/env bash
# 0.0273 게이트: 진단 릴리스. 성능 주장 없음, 재현과 문서 정합만 검사.
set -euo pipefail
cd "$(dirname "$0")"
echo "== 1. 기구 타당성"
python3 tools/basis_synth.py | tee out/basis_synth273.txt
grep -q 'recovered=6/6' out/basis_synth273.txt || { echo SYNTH-FAIL; exit 1; }
grep -q 'recognition=20/20' out/basis_synth273.txt || { echo SYNTH-FAIL; exit 1; }
echo "SYNTH-PASS"

echo "== 2. 0.0272 실험 재현"
python3 tools/basis_exp.py > out/basis_exp273.txt 2>&1
python3 tools/basis_exp.py > out/basis_exp273b.txt 2>&1
cmp -s out/basis_exp273.txt out/basis_exp273b.txt || { echo DETERMINISM-FAIL; exit 1; }
grep -q '^GROWTH n=' out/basis_exp273.txt || { echo REPRO-FAIL; exit 1; }
grep -q 'IN-SPAN' out/basis_exp273.txt || { echo REPRO-FAIL; exit 1; }
python3 - <<'PY' || { echo "REPRO-VALUE-FAIL"; exit 1; }
import re
t = open('out/basis_exp273.txt').read()
ins = int(re.search(r'IN-SPAN  recognized=(\d+)/50', t).group(1))
outs = int(re.search(r'OUT-SPAN recognized=(\d+)/50', t).group(1))
assert (ins, outs) == (49, 34), f'values drifted: {ins}/{outs}'
print(f'REPRO-PASS in-span={ins}/50 out-span={outs}/50 (0.0272와 동일)')
PY

echo "== 3. 문서 정합 (실패 진단이 명시되고 주장과 일치)"
grep -q '단일 규칙 추가로 얻는 이득을 점수로 사용' ../../docs/release-0273.md || { echo DOC-FAIL; exit 1; }
grep -q '세 번째로 반복된 패턴' ../../docs/release-0273.md || { echo DOC-FAIL; exit 1; }
grep -q '새 성능 주장을 하지 않습니다' ../../docs/release-0273.md || { echo DOC-FAIL; exit 1; }
bash tools/doc_check.sh ../../docs/release-0273.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "DOC-PASS"
echo "V0273-BASIS3-PASS"
