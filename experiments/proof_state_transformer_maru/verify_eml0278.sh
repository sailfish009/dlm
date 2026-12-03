#!/usr/bin/env bash
# 0.0278 게이트: 논리식 조합의 세기를 EML로 압축한 순위가 실제로 다른가 + 오라클 근접도.
set -euo pipefail
cd "$(dirname "$0")"
echo "== 1. EML 원본 핑거프린트"
sha256sum /research/eml_20260524_v0.9/{lisp_core.py,eml_domain.py,facade.py} > out/eml_fp278.txt
grep -q lisp_core.py out/eml_fp278.txt || { echo FINGERPRINT-FAIL; exit 1; }

echo "== 2. 프로브 (결정성)"
PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=1 python3 tools/eml_clause_probe.py > out/eml_clause_278.txt 2>&1
PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=1 python3 tools/eml_clause_probe.py > out/eml_clause_278b.txt 2>&1
grep -E '^(==|RESULT|RANK|ORACLE)' out/eml_clause_278.txt > out/eml_clause_rows.txt
grep -E '^(==|RESULT|RANK|ORACLE)' out/eml_clause_278b.txt > out/eml_clause_rows2.txt
cmp -s out/eml_clause_rows.txt out/eml_clause_rows2.txt || { echo DETERMINISM-FAIL; exit 1; }
cat out/eml_clause_rows.txt | sed 's/^/  /'
echo "DETERMINISM-PASS"

echo "== 3. 사전등록 예측"
python3 - <<'PY' || { echo "CLAUSE-PREDICTION-FAIL"; exit 1; }
import re
t = open('out/eml_clause_rows.txt').read()
m = re.search(r'RANKDIFF support-vs-eml_multi: (\d+)/(\d+) \(([0-9.]+)%\)', t)
assert m, 'missing RANKDIFF'
diff, tot, pct = int(m[1]), int(m[2]), float(m[3])
# 예측 1: 다특징 EML 순위는 support와 달라야 한다
assert diff > 0, 'multi-feature EML reproduced the single-feature order exactly (prediction failed)'
cl = re.search(r'ORACLE-CLOSE support:top1=(\d+)/(\d+),meandisp=([0-9.]+) '
               r'eml_multi:top1=(\d+)/(\d+),meandisp=([0-9.]+)', t)
assert cl, 'missing ORACLE-CLOSE'
s_disp, e_disp = float(cl[3]), float(cl[6])
assert float(cl[1]) / float(cl[2]) >= 0.9 and float(cl[4]) / float(cl[5]) >= 0.9, \
    'top-1 agreement with the kernel DP oracle below 0.9'
print(f'CLAUSE-PREDICTION-PASS rank differs on {pct:.1f}% of candidates; '
      f'top-1 vs DP oracle support={cl[1]}/{cl[2]} eml={cl[4]}/{cl[5]}; '
      f'mean displacement support={s_disp:.2f} eml={e_disp:.2f}')
# 예측 2: EML의 평균 순위변위가 support 이하
assert e_disp <= s_disp + 1e-9, f'EML displacement {e_disp} worse than support {s_disp}'
print('CLAUSE-DISPLACEMENT-PASS EML <= support (오라클 근접도 비열등)')
PY
grep -q '순위가 실제로 달라' ../../docs/release-0278.md || { echo "DOC-CLAIM-MISSING"; exit 1; }

echo "== 4. 문서 위생"
bash tools/doc_check.sh ../../docs/release-0278.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0278-EMLCLAUSE-PASS"
