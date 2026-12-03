#!/usr/bin/env bash
# 0.0275 게이트: '공리의 수치 그림자를 EML로 압축할 수 있는가' 프로브.
# 사전등록: 매끄러운 프로파일은 EML이 이김, 정수 계단은 짐.
set -euo pipefail
cd "$(dirname "$0")"
echo "== 1. EML 원본 핑거프린트 (외부 의존 고정)"
sha256sum /research/eml_20260524_v0.9/{lisp_core.py,eml_domain.py,facade.py} | tee out/eml_fingerprint.txt
grep -q 'lisp_core.py' out/eml_fingerprint.txt || { echo FINGERPRINT-FAIL; exit 1; }

echo "== 2. 프로브 실행 (결정성)"
PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=1 python3 tools/eml_profile_probe.py > out/eml_profile_full.txt 2>&1
PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=1 python3 tools/eml_profile_probe.py > out/eml_profile_full2.txt 2>&1
grep -E '^P[123]' out/eml_profile_full.txt > out/eml_profile.txt
grep -E '^P[123]' out/eml_profile_full2.txt > out/eml_profile2.txt
cmp -s out/eml_profile.txt out/eml_profile2.txt || { echo DETERMINISM-FAIL; exit 1; }
cat out/eml_profile.txt | sed 's/^/  /'
echo "DETERMINISM-PASS"

echo "== 3. 사전등록 예측 검증"
python3 - <<'PY' || { echo "PREDICTION-FAIL"; exit 1; }
import re
t = open('out/eml_profile.txt').read()
def row(tag):
    m = re.search(rf'^{tag}.*terms=(\d+) train_rmse=([0-9.]+) extrap_rmse=([0-9.]+) \| linear extrap=([0-9.]+)', t, re.M)
    return (int(m[1]), float(m[2]), float(m[3]), float(m[4])) if m else None
p2, p3, p1 = row('P2'), row('P3'), row('P1')
assert p2 and p3 and p1, 'missing profile rows'
# 예측 1: 매끄러운 P2는 EML이 선형보다 외삽 우수(2배 이상)
assert p2[2] < p2[3] / 2, f'P2 EML extrap {p2[2]} not 2x better than linear {p2[3]}'
# 예측 2: 계단 P3은 6개 점에 10항 = 압축 실패
assert p3[0] >= 8, f'P3 compressed unexpectedly to {p3[0]} terms'
# 예측 3: 계단 P1은 EML 외삽이 선형보다 나쁨
assert p1[2] > p1[3], f'P1 EML extrap {p1[2]} beat linear {p1[3]}'
print(f"PREDICTION-PASS P2 EML {p2[2]:.4f} < linear/2 {p2[3]/2:.4f}; "
      f"P3 terms={p3[0]} (압축 실패); P1 EML {p1[2]:.4f} > linear {p1[3]:.4f}")
PY

echo "== 4. 문서 위생"
bash tools/doc_check.sh ../../docs/release-0275.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0275-EMLPROFILE-PASS"
