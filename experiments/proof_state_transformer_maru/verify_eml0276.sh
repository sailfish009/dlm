#!/usr/bin/env bash
# 0.0276 게이트: 축적 법칙(A) vs 허가 구조(B) — 같은 증거 축에서 EML 적합성.
# 사전등록: A는 EML 우수 + [0,1] 유지, B는 압축 실패(항 수 ≈ 점 수).
#           "B가 선형보다 나쁘다"는 사전등록 하위 주장은 관측으로 반박됨(문서에 명시 요구).
set -euo pipefail
cd "$(dirname "$0")"
echo "== 1. EML 원본 핑거프린트"
sha256sum /research/eml_20260524_v0.9/{lisp_core.py,eml_domain.py,facade.py} > out/eml_fp276.txt
grep -q lisp_core.py out/eml_fp276.txt || { echo FINGERPRINT-FAIL; exit 1; }

echo "== 2. 프로브 (결정성)"
PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=1 ./tools/eml_accum_probe.py > out/eml_accum_276.txt 2>&1
PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=1 ./tools/eml_accum_probe.py > out/eml_accum_276b.txt 2>&1
grep -E '^(A|B|C) ' out/eml_accum_276.txt > out/eml_accum_rows.txt
grep -E '^(A|B|C) ' out/eml_accum_276b.txt > out/eml_accum_rows2.txt
cmp -s out/eml_accum_rows.txt out/eml_accum_rows2.txt || { echo DETERMINISM-FAIL; exit 1; }
cat out/eml_accum_rows.txt | sed 's/^/  /'
echo "DETERMINISM-PASS"

echo "== 3. 사전등록 예측 + 반박된 하위 주장 보고"
python3 - <<'PY' || { echo "PREDICTION-FAIL"; exit 1; }
import re
t = open('out/eml_accum_rows.txt').read()
def row(tag):
    m = re.search(rf'^{tag} [a-z]*: terms=(\d+) train_rmse=([0-9.]+) extrap_rmse=([0-9.]+) vs linear=([0-9.]+)', t, re.M)
    return m
a = row('A'); b = row('B')
assert a and b, 'missing rows'
ta, ie, le = int(a[1]), float(a[3]), float(a[4])
oor = 0 if 'out_of_range=0/' in t else 1
tb, be, bl = int(b[1]), float(b[3]), float(b[4])
assert ie <= le / 2, f'A: EML extrap {ie} not 2x better than linear {le}'
assert oor == 0, f'A: EML left [0,1] {oor} times'
assert tb >= 7, f'B: unexpectedly compressed to {tb} terms'
print(f'PREDICTION-PASS A EML {ie:.4f} <= linear/2 {le/2:.4f}, out_of_range=0; B terms={tb} (압축 실패)')
print(f'REFUTED-CLAUSE B: EML extrap {be:.4f} < linear {bl:.4f} '
      f'-> "B가 선형보다 나쁘다"는 사전등록 하위 주장은 반박됨(문서에 기록됨)')
PY
grep -q '반박' ../../docs/release-0276.md || { echo "DOC-REFUTATION-MISSING"; exit 1; }

echo "== 4. 문서 위생"
bash tools/doc_check.sh ../../docs/release-0276.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0276-EMLACCUM-PASS"
