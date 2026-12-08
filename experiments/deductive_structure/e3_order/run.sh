#!/usr/bin/env bash
# E3 — 도출 순서(위상 순서)가 증명 비용을 바꾸는가 (트랜스포머 causal mask 의 연역 대응).
#
# 등록된 킬 조건(결과 확인 전):
#   K1  폐포가 순서에 따라 달라지면 엔진 결함 → FAIL
#   K2  어떤 엔진도 오라클 하한(최소 비용 증명 발화 수)보다 적게 발화할 수 없다
#   K3  all-goals 모드에서 모든 엔진의 발화 수가 같으면(ratio 1.00) 순서 구조 없음 → 0407 폐기
#   K4  subset+방해 모드에서 ratio > 1 이면 순서 구조가 있다(0407 전제 성립)
#   K5  subset 모드에서 goal 휴리스틱이 오라클 하한과 같으면 **학습 여지 0** → "순서 학습" 범위 재설계
set -euo pipefail
cd "$(dirname "$0")"
BIN="${BIN:-bin}"; OUT="${OUT:-out}"; mkdir -p "$BIN" "$OUT"

for O in 0 2 3; do
  clang -O$O -Wall src/order.c -o "$BIN/order_O$O"
  "$BIN/order_O$O" > "$OUT/e3_unit_O$O.txt" 2>&1 || { echo "E3-FAIL unit O$O"; tail -5 "$OUT/e3_unit_O$O.txt"; exit 1; }
  "$BIN/order_O$O" --sweep > "$OUT/e3_all_O$O.txt" 2>&1 || { echo "E3-FAIL all-goals O$O"; exit 1; }
  "$BIN/order_O$O" --subset 6 > "$OUT/e3_sub_O$O.txt" 2>&1 || { echo "E3-FAIL subset O$O"; exit 1; }
  "$BIN/order_O$O" --subset 6 v > "$OUT/e3_sub_verbose_O$O.txt" 2>&1 || { echo "E3-FAIL subset-v O$O"; exit 1; }
done
for f in e3_unit e3_all e3_sub e3_sub_verbose; do
  cmp -s "out/${f}_O0.txt" "out/${f}_O2.txt" || { echo "E3-FAIL $f O0!=O2"; exit 1; }
  cmp -s "out/${f}_O0.txt" "out/${f}_O3.txt" || { echo "E3-FAIL $f O0!=O3"; exit 1; }
done
echo "E3-SUBSTRATE-PASS O0/O2/O3 출력 동일"

cp $OUT/e3_unit_O2.txt $OUT/e3_unit.txt
cp $OUT/e3_all_O2.txt $OUT/e3_all.txt
cp $OUT/e3_sub_O2.txt $OUT/e3_sub.txt
cp $OUT/e3_sub_verbose_O2.txt $OUT/e3_sub_verbose.txt

grep -q 'E3-PASS' $OUT/e3_unit.txt || { echo "E3-FAIL 단위 픽스처"; cat $OUT/e3_unit.txt; exit 1; }
grep -q 'E3-CLOSURE-INVARIANT' $OUT/e3_unit.txt || { echo "E3-FAIL K1 폐포 불변"; exit 1; }
grep -q 'E3-SWEEP-PASS' $OUT/e3_all.txt || { echo "E3-FAIL K2 all-goals 오라클 하한"; exit 1; }
grep -q 'E3-SUBSET-PASS' $OUT/e3_sub.txt || { echo "E3-FAIL K2 subset 오라클 하한"; exit 1; }

# K3: all-goals 는 순서 무관이어야 한다
if awk '$1=="E3-SWEEP" { for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]} if (v["ratio"]+0 != 1.0) bad++ } END{ exit (bad>0) }' $OUT/e3_all.txt; then
  echo "E3-ALLGOALS-INVARIANT all-goals ratio 1.00 (목표=층 전체면 발화 수 = 폐포 크기 - 사실 수)"
else
  echo "E3-FAIL K3 all-goals 에서 순서 이득이 나타남(가정 위반)"; grep 'ratio=1.0[1-9]' $OUT/e3_all.txt | head -3; exit 1
fi

# K4: subset+방해는 순서 의존
MAXR=$(awk '$1=="E3-SWEEP" { for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]} if (v["ratio"]+0 > m) m=v["ratio"]+0 } END{ printf "%.2f", m }' $OUT/e3_sub.txt)
awk -v r="$MAXR" 'BEGIN{ exit !(r > 1.5) }' || { echo "E3-FAIL K4 subset 순서 의존 없음(ratio $MAXR)"; exit 1; }
echo "E3-ORDER-MATTERS subset+방해: 최대 ratio $MAXR 배 (순서 구조 실재)"

# K5: goal 휴리스틱이 오라클과 같은가(=학습 여지)
HEADROOM=$(awk '
  $1=="E3-ENGINE" { for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}
                    if (v["engine"]=="goal") g[v["W"]" "v["D"]]=v["to_goals"] }
  $1=="E3-SWEEP"  { for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}
                    if (v["mode"]=="subset") { key=v["W"]" "v["D"]; o[key]=v["oracle"] } }
  END{ n=0; for (k in o) if (k in g) { n++; if (g[k] != o[k]) worse++ }
       printf "%d %d", n, worse+0 }' $OUT/e3_sub_verbose.txt)
set -- $HEADROOM
echo "E3-HEADROOM goal_heuristic_equals_tree_ref=$(( $1 - $2 ))/$1 points (worse=$2)"
[ "$2" = "0" ] && echo "E3-KILL5 학습 여지 0(참조값 기준) — 거리 휴리스틱이 tree_cost_ref 에 도달. 진짜 하한은 유도집합 전수/ILP 로 재검증 필요(R1)"
echo "E3-DONE"