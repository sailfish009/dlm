#!/usr/bin/env bash
# 0422a(규모) + 0422b(미지 축·이항·QBC 파레토) 통합 러너.
set -euo pipefail
cd "$(dirname "$0")"
echo "--- 0422a 규모 headroom ---"
bash run_scale.sh | tee out_runall_scale.txt | tail -4
echo "--- 0422b 미지 축·이항 ---"
bash run.sh | tee out_runall_ub.txt | tail -5
for m in HR-A-PASS HR-HEADROOM-PASS HR-BUDGET-CORRECTED HR-SCALE-PASS; do
  grep -q "$m" out_runall_scale.txt || { echo "RUNALL-FAIL $m"; exit 1; }
done
for m in UB-SAN-PASS UB-REPL UB-U1-RECORD UB-A-PASS UB-HEADROOM-PASS UB-WINDOW-PASS UB-QBC-PASS UB-BAR UB-MARU-PASS UB-DONE-OK; do
  grep -q "$m" out_runall_ub.txt || { echo "RUNALL-FAIL $m"; exit 1; }
done
grep -q 'V-0422-HEADROOM-PASS' ../../verify.sh || { echo "RUNALL-FAIL 0422a 게이트 누락"; exit 1; }
grep -q 'V-0422B-UNKNOWN-BINARY-PASS' ../../verify.sh || { echo "RUNALL-FAIL 0422b 게이트 누락"; exit 1; }
echo "HEADROOM-ALL-PASS 0422a(0.30x 예산·H3 정정) + 0422b(축추론 m8 1000 · halving 36.5x · QBC(32,32) 7,371–7,717 op · U1 미확립 8/12·6/12 · dups=0) | 게이트 2건"
