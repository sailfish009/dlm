#!/usr/bin/env bash
# 0409 통합 진입점 — 모니터가 재실행하는 단일 명령.
#   B 산출물(δ + Maru 오라클 + 변이)을 실행하고, A 산출물(lang 기준선)은 기록된 로그로 확인한다.
#   A 를 다시 돌리려면(EXIT 를 반드시 함께 기록):
#     bash -c 'timeout 3600 ./verify_full.sh > logs/x_lang_baseline.txt 2>&1; echo EXIT=$? >> logs/x_lang_baseline.txt'
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)

echo "== B. δ 측정 + Maru 영수증 오라클"
bash run.sh | tee out_runall_delta.txt | tail -6
grep -q 'LD-K1 condition=shared' out_runall_delta.txt
grep -q 'LD-MARU-PASS state=shared_local' out_runall_delta.txt
grep -q 'LD-MARU-PASS state=distinct_global' out_runall_delta.txt
grep -q 'LD-GATE-SENSITIVE-PASS' out_runall_delta.txt
grep -q 'LD-MUTATION-REJECT drop' out_runall_delta.txt
grep -q 'LD-MUTATION-REJECT dup' out_runall_delta.txt

echo "== A. lang 기준선(기록 확인)"
if grep -q 'V-0287-DONE' "$ROOT/logs/x_lang_baseline.txt"; then
  grep -q 'EXIT=0' "$ROOT/logs/x_lang_baseline.txt" || { echo "LANG-BASELINE-EXIT-FAIL"; exit 1; }
  echo "LANG-BASELINE-LOG-OK PASS=$(grep -c PASS "$ROOT/logs/x_lang_baseline.txt") FAIL=$(grep -c FAIL "$ROOT/logs/x_lang_baseline.txt")"
else
  echo "LANG-BASELINE-LOG-MISSING — 0410 진입 판정 불가"; exit 1
fi

SH=$(grep -m1 'LD-K1 condition=shared' out_runall_delta.txt | sed 's/^LD-K1 //')
DI=$(grep -m1 'LD-K1 condition=distinct' out_runall_delta.txt | sed 's/^LD-K1 //')
echo "LANGDELTA-ALL-PASS A(LANG-ALIVE) + B(shared: $SH | distinct: $DI | 양팔 오라클·변이·감도 거부)"
