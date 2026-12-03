#!/usr/bin/env bash
# 0.0277 게이트: EML 신뢰도를 제안 루프에 연결했을 때 순위가 바뀌는가.
set -euo pipefail
cd "$(dirname "$0")"
echo "== 1. EML 원본 핑거프린트"
sha256sum /research/eml_20260524_v0.9/{lisp_core.py,eml_domain.py,facade.py} > out/eml_fp277.txt
grep -q lisp_core.py out/eml_fp277.txt || { echo FINGERPRINT-FAIL; exit 1; }

echo "== 2. 프로브 (결정성)"
PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=1 python3 tools/eml_proposal_probe.py > out/eml_prop_277.txt 2>&1
PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=1 python3 tools/eml_proposal_probe.py > out/eml_prop_277b.txt 2>&1
grep -E '^(==|POOL)' out/eml_prop_277.txt > out/eml_prop_rows.txt
grep -E '^(==|POOL)' out/eml_prop_277b.txt > out/eml_prop_rows2.txt
cmp -s out/eml_prop_rows.txt out/eml_prop_rows2.txt || { echo DETERMINISM-FAIL; exit 1; }
cat out/eml_prop_rows.txt | sed 's/^/  /'
echo "DETERMINISM-PASS"

echo "== 3. 주장: 순서가 중요하고(random 붕괴), EML은 support 순위를 그대로 재현"
python3 - <<'PY' || { echo "PROPOSAL-CLAIM-FAIL"; exit 1; }
import re
t = open('out/eml_prop_rows.txt').read()
rows = {}
for m in re.finditer(r'POOL\s+(\d+) support:succ=([0-9.]+),steps=([0-9.]+),adopt=([0-9.]+) '
                     r'eml:succ=([0-9.]+),steps=([0-9.]+),adopt=([0-9.]+) '
                     r'random:succ=([0-9.]+),steps=([0-9.]+),adopt=([0-9.]+)', t):
    rows[int(m[1])] = [float(x) for x in m.groups()[1:]]
assert rows, 'no POOL rows'
for pool, v in rows.items():
    s_succ, s_steps, s_adopt = v[0:3]
    e_succ, e_steps, e_adopt = v[3:6]
    r_succ, r_steps, r_adopt = v[6:9]
    assert s_succ == e_succ and s_steps == e_steps and s_adopt == e_adopt, \
        f'pool {pool}: EML order differs from support ({v[3:6]} vs {v[0:3]})'
    assert s_adopt - r_adopt >= 0.5, f'pool {pool}: random adoption {r_adopt} too close to support {s_adopt}'
    print(f'PROPOSAL-PASS pool={pool} support==eml (succ={s_succ}, steps={s_steps}, adopt={s_adopt}); '
          f'random adopt={r_adopt} (순서가 결정적)')
PY
grep -q '순위를 그대로' ../../docs/release-0277.md || { echo "DOC-CLAIM-MISSING"; exit 1; }

echo "== 4. 문서 위생"
bash tools/doc_check.sh ../../docs/release-0277.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0277-EMLPROPOSAL-PASS"
