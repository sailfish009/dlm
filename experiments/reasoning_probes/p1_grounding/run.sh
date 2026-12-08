#!/usr/bin/env bash
# P1 — 지각 접지: 관측(정수 그리드) → 술어 → 커널 검증.
#   K1: relational F1 이 lookup 이하이면 지각 접지 미달.
#   구조 경계: lookup 은 관계 술어를 **구조적으로** 낼 수 없다(recall 0) — 이것이 측정의 핵심.
set -euo pipefail
cd "$(dirname "$0")"
BIN="${BIN:-bin}"; OUT="${OUT:-out}"; mkdir -p "$BIN" "$OUT"

for O in 0 2 3; do
  clang -O$O -Wall src/p1.c -o "$BIN/p1_O$O"
  "$BIN/p1_O$O" "${WORLDS:-40}" > "$OUT/p1_O$O.txt" 2>&1 || { echo "P1-FAIL O$O"; tail -5 "$OUT/p1_O$O.txt"; exit 1; }
done
cmp -s "$OUT/p1_O0.txt" "$OUT/p1_O2.txt" || { echo "P1-FAIL O0/O2 불일치"; exit 1; }
cmp -s "$OUT/p1_O0.txt" "$OUT/p1_O3.txt" || { echo "P1-FAIL O0/O3 불일치"; exit 1; }
cp "$OUT/p1_O2.txt" "$OUT/p1.txt"
echo "P1-SUBSTRATE-PASS O0/O2/O3 출력 동일"

grep -q 'P1-K1 PASS' "$OUT/p1.txt" || { echo "P1-FAIL K1 (relational <= lookup)"; grep 'P1-ARM' "$OUT/p1.txt"; exit 1; }
echo "$(grep -m1 'P1-K1' "$OUT/p1.txt")"

# 구조 경계: lookup 은 nearwall/path/pathlen 에서 recall 0, relational 은 1
LW=$(awk '$1=="P1-CLASS" && ($2=="nearwall"||$2=="path"||$2=="pathlen") {
             split($4,a,"="); split($5,b,"="); sum_l+=a[2]; sum_r+=b[2]; n++ }
          END{ printf "%.3f %.3f %d", sum_l/n, sum_r/n, n }' "$OUT/p1.txt")
set -- $LW
[ "$3" = "3" ] || { echo "P1-FAIL 관계 클래스 3종 미검출"; exit 1; }
awk -v l="$1" -v r="$2" 'BEGIN{ exit !((l+0)==0 && (r+0)==1) }' \
  || { echo "P1-FAIL 구조 경계 위반 (lookup=$1 relational=$2)"; exit 1; }
echo "P1-CLASS-BOUNDARY-PASS 관계 클래스에서 lookup recall=$1 relational recall=$2 (구조적 차이)"

grep -q 'P1-RELSCORE' "$OUT/p1.txt" && echo "$(grep -m1 'P1-RELSCORE' "$OUT/p1.txt")"

# ---- P4 계약: Maru 추출기 vs C 기준 구현 (원자 라인 바이트 동일) ----
M="${MARU:-$(cd ../../.. && pwd)/maru-compiler}"
"$BIN/p1_O2" --emit-worlds "$OUT/worlds.l"
"$BIN/p1_O2" --emit-atoms  "$OUT/atoms_c.txt"
t0=$(date +%s%N)
"$M" "$(cd ../../.. && pwd)/src/maru/boot.l" "$OUT/worlds.l" src/p1_maru.l > "$OUT/atoms_maru.txt" 2> "$OUT/maru_err.txt" \
  || { echo "P1-FAIL Maru 추출기 실행"; tail -5 "$OUT/maru_err.txt"; exit 1; }
t1=$(date +%s%N)
cmp -s "$OUT/atoms_c.txt" "$OUT/atoms_maru.txt" || { echo "P1-FAIL Maru/C 원자 불일치"; diff "$OUT/atoms_c.txt" "$OUT/atoms_maru.txt" | head -5; exit 1; }
echo "P1-MARU-PARITY-PASS atoms=$(wc -l < "$OUT/atoms_c.txt") lines byte-identical (C reference == Maru extractor)"
echo "P1-MARU-WALL $(awk -v ns=$((t1 - t0)) 'BEGIN{printf "%.3f", ns/1e9}')s for 40 worlds (C reference: <0.01s) — 위임 경계 근거"

echo "P1-TABLE arm precision recall f1 exact_match ops_per_world"
awk '$1=="P1-ARM" {printf "P1-TABLE %-10s %-9s %-9s %-9s %-11s %s\n", $2, $3, $4, $5, $6, $7}' "$OUT/p1.txt"
echo "P1-DONE"
