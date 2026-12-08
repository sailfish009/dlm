#!/usr/bin/env bash
# 0407b — 가중 다목표 Covering 순서 정책 학습 판정.
#   0407a 오라클을 파일 그대로 include 해서 쓴다(동결). 판정은 두 층:
#     (1) 사전 등록: 학습 vs 튜닝 복합   (2) 실질: 학습 vs 사후 최강 정적 포트폴리오
#   기대값은 docs/release-0407b.md 에 고정되어 있고, 달라지면 게이트가 FAIL 한다(판정 드리프트 방지).
set -euo pipefail
cd "$(dirname "$0")"
BIN="${BIN:-bin}"; OUT="${OUT:-out}"; mkdir -p "$BIN" "$OUT"

for O in 0 2 3; do
  clang -O$O -Wall src/op.c -o "$BIN/op_O$O"
  "$BIN/op_O$O" > "$OUT/op_O$O.txt" 2>&1 || { echo "OP-FAIL O$O"; tail -5 "$OUT/op_O$O.txt"; exit 1; }
done
cmp -s "$OUT/op_O0.txt" "$OUT/op_O2.txt" || { echo "OP-FAIL O0/O2 불일치"; exit 1; }
cmp -s "$OUT/op_O0.txt" "$OUT/op_O3.txt" || { echo "OP-FAIL O0/O3 불일치"; exit 1; }
cp "$OUT/op_O2.txt" "$OUT/op.txt"
echo "OP-SUBSTRATE-PASS O0/O2/O3 출력 동일"

grep -E "^OP-(TUNE|TRAIN)" "$OUT/op.txt" | sed 's/^/OP-CFG /'
grep -E "^OP-(K1 |DIAG)" "$OUT/op.txt"
grep -E "^OP-TRANSFER-SUMMARY|^OP-G5" "$OUT/op.txt"

# 판정 드리프트 게이트: 문서에 고정된 값과 다르면 FAIL
DIAG=$(grep -m1 'OP-DIAG' "$OUT/op.txt" | grep -o 'wins=[0-9]*' | cut -d= -f2)
K1W=$(grep -m1 'OP-K1 learned_vs_tuned_composite' "$OUT/op.txt" | grep -o 'wins=[0-9]*' | cut -d= -f2)
TR=$(grep -m1 'OP-TRANSFER-SUMMARY' "$OUT/op.txt")
TW=$(echo "$TR" | grep -o 'wins=[0-9]*' | cut -d= -f2)
TL=$(echo "$TR" | grep -o 'losses=[0-9]*' | cut -d= -f2)
echo "OP-VERDICT pre_registered_wins=$K1W hindsight_best_wins=$DIAG transfer_wins=$TW transfer_losses=$TL"
[ "$K1W" = "4" ] || { echo "OP-DRIFT 사전 등록 승수 변화($K1W)"; exit 1; }
[ "$DIAG" = "0" ] || { echo "OP-DRIFT 사후 최강 대비 승수 변화($DIAG) — 결론 재작성 필요"; exit 1; }
[ "$TW" = "2" ] && [ "$TL" = "8" ] || { echo "OP-DRIFT 전이 승/패 변화($TW/$TL)"; exit 1; }
grep -q 'OP-G5-NOGAIN' "$OUT/op.txt" || { echo "OP-DRIFT G5 판정 변화"; exit 1; }
echo "OP-DRIFT-GUARD-PASS 문서 고정값(4 / 0 / 2-8)과 일치"
echo "OP-DONE"
