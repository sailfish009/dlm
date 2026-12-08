#!/usr/bin/env bash
# 0407b 통합 진입점 — 모니터가 재실행하는 단일 명령.
set -euo pipefail
cd "$(dirname "$0")"
echo "== 0407b 순서 정책 판정"
bash run.sh | tee out_runall_op.txt | tail -6
grep -q 'OP-DRIFT-GUARD-PASS' out_runall_op.txt
grep -q 'OP-G5-NOGAIN' out_runall_op.txt
V=$(grep -m1 'OP-VERDICT' out_runall_op.txt)
echo "ORDERPOLICY-NOGAIN-DEMONSTRATED $V (사전 등록 통과, 실질 기준 이득 없음)"
