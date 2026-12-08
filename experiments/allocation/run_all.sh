#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash run.sh | tee out_runall_ax.txt | tail -3
for m in AL2-A-PASS AL2-RATIO AL2-CORRECTION AL2-DUP-GUARD AL2-MARU-PASS AL2-DONE-OK; do
  grep -q "$m" out_runall_ax.txt || { echo "AL2-RUNALL-FAIL $m"; exit 1; }
done
# C1 회귀 감시: 주 게이트(verify.sh)에 이 릴리스의 S0421 블록이 실제로 존재해야 한다
grep -q 'V-0421-AXIS-SYMMETRY-PASS' ../../verify.sh || { echo "AL2-RUNALL-FAIL 게이트 누락"; exit 1; }
echo "AXIS-SYMMETRY-ALL-PASS 매칭축 m=N pe0(양축) | 비매칭 중앙 1.14~1.15x | 중복0 오라클 | 변이 3종 거부 | 게이트 존재 확인"
