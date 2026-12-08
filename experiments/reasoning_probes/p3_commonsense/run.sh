#!/usr/bin/env bash
# P3 — 비형식 상식/반례: 템플릿 NL 주장에 대한 반례 모델 탐색 + xrev 1-편집.
#   K3: 열린 어휘에서 **근거 있는** 반례가 0 이면 abstain 유지로 기록.
#   필수 보고: 근거 없는 술어로 만든 '반례'(UNGROUNDED-REFUTATION)와 공허한 참(VACUOUS-RISK).
#   이 둘을 숨기면 K6(근거 없는 주장) 위반이므로 게이트가 존재 자체를 요구한다.
set -euo pipefail
cd "$(dirname "$0")"
BIN="${BIN:-bin}"; OUT="${OUT:-out}"; mkdir -p "$BIN" "$OUT"

for O in 0 2 3; do
  clang -O$O -Wall src/p3.c -o "$BIN/p3_O$O"
  "$BIN/p3_O$O" "${WORLDS:-20}" > "$OUT/p3_O$O.txt" 2>&1 || { echo "P3-FAIL O$O"; tail -5 "$OUT/p3_O$O.txt"; exit 1; }
done
cmp -s "$OUT/p3_O0.txt" "$OUT/p3_O2.txt" || { echo "P3-FAIL O0/O2 불일치"; exit 1; }
cmp -s "$OUT/p3_O0.txt" "$OUT/p3_O3.txt" || { echo "P3-FAIL O0/O3 불일치"; exit 1; }
cp "$OUT/p3_O2.txt" "$OUT/p3.txt"
echo "P3-SUBSTRATE-PASS O0/O2/O3 출력 동일"

grep -q 'P3-WITNESS-BAD kernel_verify_failures=0' "$OUT/p3.txt" || { echo "P3-FAIL 모델 검사 결함"; exit 1; }
echo "$(grep -m1 'P3-WITNESS-BAD' "$OUT/p3.txt")"
grep -q 'P3-K3 ABSTAIN-MAINTAINED' "$OUT/p3.txt" || { echo "P3-FAIL K3 (열린 어휘에서 근거 있는 반례가 나옴)"; grep 'P3-K3' "$OUT/p3.txt"; exit 1; }
echo "$(grep -m1 'P3-K3' "$OUT/p3.txt")"
# 위험 보고가 실제로 존재해야 한다(0 이면 하네스가 위험을 측정하지 못한 것)
grep -q 'P3-UNGROUNDED-REFUTATION' "$OUT/p3.txt" || { echo "P3-FAIL 근거 없는 반례 보고 누락"; exit 1; }
grep -q 'P3-VACUOUS-RISK' "$OUT/p3.txt" || { echo "P3-FAIL 공허한 참 보고 누락"; exit 1; }
echo "$(grep -m1 'P3-UNGROUNDED-REFUTATION' "$OUT/p3.txt")"
echo "$(grep -m1 'P3-VACUOUS-RISK' "$OUT/p3.txt")"
awk '$1=="P3-ARM" {printf "P3-TABLE %-7s %s %s %s %s %s\n", $2,$3,$4,$5,$6,$7}' "$OUT/p3.txt"
echo "P3-DONE"
