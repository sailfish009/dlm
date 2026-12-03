#!/usr/bin/env bash
# 0.0274 게이트: EML 부품 이식(부분집합 획득+MDL+CV+재사용 승격+잔차 누적) 측정.
# 주장: 출발 가능(k≤3), 잡음 억제는 CV에서 옴(D 통제로 분리), abstain 방향 유지,
#       커버리지-순도 트레이드오프는 숨기지 않고 수치로 보고.
set -euo pipefail
cd "$(dirname "$0")"
echo "== 1. 기구 타당성 (알려진 기저 회복)"
python3 tools/basis_synth.py | tee out/basis_synth274.txt
grep -q 'recovered=6/6' out/basis_synth274.txt || { echo SYNTH-FAIL; exit 1; }
grep -q 'recognition=20/20' out/basis_synth274.txt || { echo SYNTH-FAIL; exit 1; }
echo "SYNTH-PASS"

echo "== 2. 결정성"
python3 tools/basis_mdl.py > out/basis_mdl274.txt 2>&1
python3 tools/basis_mdl.py > out/basis_mdl274b.txt 2>&1
cmp -s out/basis_mdl274.txt out/basis_mdl274b.txt || { echo DETERMINISM-FAIL; exit 1; }
cat out/basis_mdl274.txt
echo "DETERMINISM-PASS"

echo "== 3. 출발 가능성 + 쌍만으로는 부족 (계획 보정)"
python3 - <<'PY' || { echo "START-FAIL"; exit 1; }
import re
t = open('out/basis_mdl274.txt').read()
g = re.search(r'SUBSET-GAIN k=1:(\d+) k=2:(\d+) k=3:(\d+)', t)
assert g and (int(g[1]), int(g[2]), int(g[3])) == (0, 0, 1), 'subset gain profile drifted'
rows = re.findall(r'GROWTH n=\s*(\d+) B \|B\|=\s*(\d+)', t)
assert len(rows) == 4 and all(int(b) > 0 for _, b in rows), f'MDL acquisition failed to start: {rows}'
print(f'START-PASS k=1,2 이득 0 / k=3 이득 1, 획득 출발 |B|={[int(b) for _,b in rows]} (0273 실패 1 해소)')
PY

echo "== 4. 잡음 억제 원인 분리 (CV 통제 D)"
python3 - <<'PY' || { echo "CV-ATTRIB-FAIL"; exit 1; }
import re
t = open('out/basis_mdl274.txt').read()
def noise(tag):
    return int(re.search(rf'GROWTH n=32 {tag} .*noise=\s*(\d+)', t).group(1))
a, b, d = noise('A'), noise('B'), noise('D')
assert d == a, f'CV-off control should match baseline noise: D={d} A={a}'
assert b < d, f'CV did not suppress noise: B={b} D={d}'
print(f'CV-ATTRIB-PASS n=32 noise A={a} D(CV없음)={d} B(CV)={b} -> 억제는 CV에서 옴')
PY

echo "== 5. abstain 방향 + 인식 하한 (B, C)"
python3 - <<'PY' || { echo "ABSTAIN-FAIL"; exit 1; }
import re
t = open('out/basis_mdl274.txt').read()
for tag in ('B', 'C'):
    ins = int(re.search(rf'IN-SPAN  {tag} recognized=(\d+)/50', t).group(1))
    outs = int(re.search(rf'OUT-SPAN {tag} recognized=(\d+)/50', t).group(1))
    assert ins >= 40, f'{tag} in-span recognition too low: {ins}/50'
    assert ins - outs >= 10, f'{tag} abstain separation too weak: {ins} vs {outs}'
    print(f'ABSTAIN-PASS {tag} in-span {ins}/50 > out-span {outs}/50 (separation {ins-outs})')
PY

echo "== 6. 트레이드오프 정직성 (잔차·정지 사유가 수치로 보고됨)"
python3 - <<'PY' || { echo "TRADEOFF-FAIL"; exit 1; }
import re
t = open('out/basis_mdl274.txt').read()
m = re.search(r'CYCLES n=32 acquisitions=\d+ halt=(\S+) train_covered B=(\d+)/32', t)
assert m, 'n=32 halt/residual report missing'
halt, cov = m[1], int(m[2])
assert halt in ('done', 'no-positive-gain'), f'unknown halt: {halt}'
if halt == 'no-positive-gain':
    assert cov < 32, 'halt with residual must show partial coverage'
held = int(re.search(r'GROWTH n=32 B .*held_recognized=(\d+)/20', t).group(1))
print(f'TRADEOFF-PASS n=32 halt={halt} train_covered={cov}/32 held={held}/20 (커버리지 손실 숨김 없음)')
PY

echo "== 7. 문서 정합"
grep -q 'k=2도 이득 0' ../../docs/release-0274.md || { echo DOC-FAIL; exit 1; }
grep -q 'CV에서 온다' ../../docs/release-0274.md || { echo DOC-FAIL; exit 1; }
grep -q '트레이드오프' ../../docs/release-0274.md || { echo DOC-FAIL; exit 1; }
bash tools/doc_check.sh ../../docs/release-0274.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "DOC-PASS"
echo "V0274-BASIS4-PASS"