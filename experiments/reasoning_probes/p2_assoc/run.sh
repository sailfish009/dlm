#!/usr/bin/env bash
# P2 — 연상 기억: 부분 단서 검색. 평면 스캔 vs (rel,a) 인덱스. 예산 단위 = cell traversal.
#   K2: 모든 예산에서 index recall == scan recall 이면 연상 구조 이득 없음.
#   P4: Maru 인덱스 구현이 C 기준 구현과 같은 응답 라인을 내야 한다.
set -euo pipefail
cd "$(dirname "$0")"
BIN="${BIN:-bin}"; OUT="${OUT:-out}"; mkdir -p "$BIN" "$OUT"

for O in 0 2 3; do
  clang -O$O -Wall src/p2.c -o "$BIN/p2_O$O"
  "$BIN/p2_O$O" "${WORLDS:-20}" > "$OUT/p2_O$O.txt" 2>&1 || { echo "P2-FAIL O$O"; tail -5 "$OUT/p2_O$O.txt"; exit 1; }
done
cmp -s "$OUT/p2_O0.txt" "$OUT/p2_O2.txt" || { echo "P2-FAIL O0/O2 불일치"; exit 1; }
cmp -s "$OUT/p2_O0.txt" "$OUT/p2_O3.txt" || { echo "P2-FAIL O0/O3 불일치"; exit 1; }
cp "$OUT/p2_O2.txt" "$OUT/p2.txt"
echo "P2-SUBSTRATE-PASS O0/O2/O3 출력 동일"

grep -q 'P2-K2 PASS' "$OUT/p2.txt" || { echo "P2-FAIL K2 (index == scan, 구조 이득 없음)"; grep 'P2-TABLE' "$OUT/p2.txt"; exit 1; }
echo "$(grep -m1 'P2-K2' "$OUT/p2.txt")"
echo "$(grep -m1 'P2-BUILD' "$OUT/p2.txt")"
echo "$(grep -m1 'P2-SAT' "$OUT/p2.txt")"
awk '$1=="P2-TABLE" {printf "P2-TABLE %s scan=%s index=%s\n", $2, $3, $4}' "$OUT/p2.txt"

# ---- P4 계약: Maru 인덱스 vs C 기준 구현 (응답 라인 동일) ----
M="${MARU:-$(cd ../../.. && pwd)/maru-compiler}"
"$BIN/p2_O2" --emit-facts   "$OUT/facts.l"
"$BIN/p2_O2" --emit-queries "$OUT/queries_c.txt"
t0=$(date +%s%N)
"$M" "$(cd ../../.. && pwd)/src/maru/boot.l" "$OUT/facts.l" src/p2_maru.l > "$OUT/queries_maru.txt" 2> "$OUT/maru_err.txt" \
  || { echo "P2-FAIL Maru 인덱스 실행"; tail -5 "$OUT/maru_err.txt"; exit 1; }
t1=$(date +%s%N)
if ! diff -q <(grep '^Q ' "$OUT/queries_c.txt") <(grep '^Q ' "$OUT/queries_maru.txt") >/dev/null; then
  echo "P2-FAIL Maru/C 응답 불일치"; diff <(grep '^Q ' "$OUT/queries_c.txt") <(grep '^Q ' "$OUT/queries_maru.txt") | head -5; exit 1
fi
echo "P2-MARU-PARITY-PASS queries=$(grep -c '^Q ' "$OUT/queries_c.txt") lines identical (C index == Maru index)"
echo "$(grep -m1 'P2-MARU-BUILD' "$OUT/queries_maru.txt")"
echo "P2-MARU-WALL $(awk -v ns=$((t1 - t0)) 'BEGIN{printf "%.3f", ns/1e9}')s (C: <0.01s)"
echo "P2-DONE"
