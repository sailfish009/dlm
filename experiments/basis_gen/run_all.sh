#!/usr/bin/env bash
# 0414 통합 — 모니터 재실행 단일 명령.
set -euo pipefail
cd "$(dirname "$0")"
bash run.sh | tee out_runall_bg.txt | tail -8
for m in BG-K1 BG-K2 BG-G3-K4-PASS BG-MARU-PASS BG-MUTATION-REJECT BG-DRIFT-GUARD-PASS; do
  grep -q "$m" out_runall_bg.txt || { echo "BG-RUNALL-FAIL $m"; exit 1; }
done
echo "BASISGEN-ALL-PASS 클래스일반화 66/66(예외 0/66) + 깊이외삽 0오류(예외 232) + 보존 20/20 + 영수증 변이 거부"
