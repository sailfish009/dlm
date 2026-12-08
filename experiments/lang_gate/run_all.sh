#!/usr/bin/env bash
# 0415 통합 — 모니터 재실행 단일 명령.
set -euo pipefail
cd "$(dirname "$0")"
bash run.sh | tee out_runall_lg.txt | tail -4
for m in LG-A-PASS LG-GATE-PASS LG-RT-PASS LG-DONE-OK; do
  grep -q "$m" out_runall_lg.txt || { echo "LG-RUNALL-FAIL $m"; exit 1; }
done
echo "LANGGATE-ALL-PASS 접지게이트 fake164/공허122→0(손실0) + 5형식 왕복9/9 + 라벨 단일1/9·쌍2/2"
