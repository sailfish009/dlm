#!/usr/bin/env bash
# 0.0271 게이트: 기저공리 프로브의 타당성 + 관계형 fixture 측정.
set -euo pipefail
cd "$(dirname "$0")"
echo "== 1. 기구 검증: 알려진 기저를 회복하는가"
python3 tools/basis_synth.py | tee out/basis_synth.txt
grep -qE 'recovered=6/6' out/basis_synth.txt || { echo "SYNTH-FAIL true basis not recovered"; exit 1; }
grep -qE 'recognition=20/20' out/basis_synth.txt || { echo "SYNTH-FAIL recognition incomplete"; exit 1; }
echo "SYNTH-PASS (기저 회복 + held-out 인식 완전)"

echo "== 2. 관계형 fixture 측정 (결정성)"
python3 tools/basis_probe.py | tee out/basis_rel.txt
python3 tools/basis_probe.py > out/basis_rel2.txt
cmp -s out/basis_rel.txt out/basis_rel2.txt || { echo "PROBE-DETERMINISM-FAIL"; exit 1; }
echo "PROBE-DETERMINISM-PASS"

echo "== 3. 보고 값이 산출물과 일치"
grep -qE '^GROWTH \|B\|=[0-9]+' out/basis_rel.txt || { echo "PROBE-FAIL missing GROWTH"; exit 1; }
grep -qE '^ATOMICITY' out/basis_rel.txt || { echo "PROBE-FAIL missing ATOMICITY"; exit 1; }
python3 - <<'PY' || { echo "PROBE-CONSISTENCY-FAIL"; exit 1; }
import re
t = open('out/basis_rel.txt').read()
b = int(re.search(r'GROWTH \|B\|=(\d+)', t).group(1))
a = re.search(r'ATOMICITY \|B\|=(\d+) reducible_by_2chain=(\d+) atomic=(\d+)', t)
assert a and int(a.group(1)) == b, 'atomicity counts disagree with basis size'
assert int(a.group(2)) + int(a.group(3)) == b, 'atomic + reducible != |B|'
print(f"PROBE-CONSISTENCY-PASS |B|={b} reducible={a.group(2)} atomic={a.group(3)}")
PY

echo "== 4. 문서 위생"
bash tools/doc_check.sh ../../docs/release-0271.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0271-BASIS-PASS"
