#!/usr/bin/env bash
# E4 — 비용 모델 v2(가중 유도집합 최소비용) 오라클 + 교차검증 (0407a).
#   K1: exact tier 에서 bitset Dijkstra == 전수 열거 (한 점이라도 불일치면 실험 무효)
#   K6: relevant_atoms > 18 은 scaled-probe 로만 표기(exact 주장 금지)
#   R1: 트리 비용(v1)이 공유 부분증명을 이중계산함을 반증 형태로 확인
set -euo pipefail
cd "$(dirname "$0")"
BIN="${BIN:-bin}"; OUT="${OUT:-out}"; mkdir -p "$BIN" "$OUT"

for O in 0 2 3; do
  clang -O$O -Wall src/cover.c -o "$BIN/cover_O$O"
  "$BIN/cover_O$O" --cmp  > "$OUT/e4_O$O.txt" 2>&1 || { echo "E4-FAIL O$O oracle"; tail -5 "$OUT/e4_O$O.txt"; exit 1; }
  "$BIN/cover_O$O" --arms > "$OUT/e4s_O$O.txt" 2>&1 || { echo "E4-FAIL O$O arms"; tail -5 "$OUT/e4s_O$O.txt"; exit 1; }
  "$BIN/cover_O$O" --e3   > "$OUT/e4k_O$O.txt" 2>&1 || { echo "E4-FAIL O$O k5"; tail -5 "$OUT/e4k_O$O.txt"; exit 1; }
done
for f in e4 e4s e4k; do
  cmp -s "$OUT/${f}_O0.txt" "$OUT/${f}_O2.txt" || { echo "E4-FAIL $f O0/O2 불일치"; exit 1; }
  cmp -s "$OUT/${f}_O0.txt" "$OUT/${f}_O3.txt" || { echo "E4-FAIL $f O0/O3 불일치"; exit 1; }
done
echo "E4-SUBSTRATE-PASS O0/O2/O3 출력 동일"
cp "$OUT/e4_O2.txt" "$OUT/e4.txt"; cp "$OUT/e4s_O2.txt" "$OUT/e4s.txt"; cp "$OUT/e4k_O2.txt" "$OUT/e4k.txt"

grep -q 'E4-ORACLE-AGREE' "$OUT/e4.txt" || { echo "E4-FAIL K1 오라클 불일치"; grep E4-CROSS "$OUT/e4.txt"; exit 1; }
echo "E4-K1-PASS $(grep -c 'E4-CROSS.*agree' "$OUT/e4.txt")/$(grep -c 'E4-CROSS' "$OUT/e4.txt") 점에서 Dijkstra == 전수 열거"

grep -q 'V1-OVERESTIMATES-CONFIRMED' "$OUT/e4.txt" || { echo "E4-FAIL R1 반례에서 v1 우세가 재현되지 않음"; exit 1; }
echo "E4-R1-PASS $(grep -m1 'E4-R1-CHECK' "$OUT/e4.txt")"

# K6: 모든 점이 exact tier 인지 확인(현 픽스처 기준)
if grep -q 'tier=scaled-probe' "$OUT/e4.txt"; then
  echo "E4-K6-NOTE scaled-probe 점 존재 — exact 로 표기 금지"
else
  echo "E4-K6-PASS 전 점 exact tier (relevant_atoms <= 18)"
fi

# 2x2 격자 오라클 값 표
echo "E4-TABLE costmodel=v2-covering"
awk '$1=="E4-ORACLE" && $2 ~ /^name=/ {for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}
      printf "E4-TABLE %-20s cost=%-3s fires=%-3s v1_tree=%s\n", v["name"], v["exact_min_cost"], v["exact_min_fires"], v["v1_tree_cost"]}' "$OUT/e4.txt"

# ---- 팔(arm) 표 + 기준점/요인/게이트 판정 ----
grep -q 'E4-K2 PASS' "$OUT/e4s.txt" || { echo "E4-FAIL K2 기준점(Unique-Tree) 위반"; grep 'E4-K2' "$OUT/e4s.txt"; exit 1; }
echo "$(grep -m1 'E4-K2' "$OUT/e4s.txt")"
echo "$(grep -m1 'E4-FACTOR' "$OUT/e4s.txt")"
# headroom 비율을 사전 등록 게이트(30%)와 비교
PCT=$(grep -m1 'E4-HEADROOM' "$OUT/e4s.txt" | grep -o '([0-9]*%)' | tr -dc '0-9')
[ -n "$PCT" ] || { echo "E4-FAIL headroom 라인 없음"; exit 1; }
if [ "$PCT" -ge 30 ]; then echo "E4-K4-PASS headroom ${PCT}% (게이트 30%) -> 0407B 진입 허용"
else echo "E4-K4-KILL headroom ${PCT}% < 30% -> 0407B 착수 금지"; fi
echo "E4-TABLE-ARMS costmodel=v2-covering"
awk '$1=="E4-ARMROW" {for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}
      printf "E4-TABLE-ARMS %-13s cost_mean=%-4s gap=%-4s pre_ops=%-4s total=%s\n",
             v["arm"], v["cost_mean"], v["gap_vs_exact"], v["pre_ops"], v["total_mean"]}' "$OUT/e4s.txt" | sed -n '1,5p' 

# ---- K5: 0406 E3 재측정 (v1 tree vs v2 covering) ----
grep -q 'E3V2-K5' "$OUT/e4k.txt" || { echo "E4-FAIL K5 라인 없음"; exit 1; }
echo "$(grep -m1 'E3V2-SUMMARY' "$OUT/e4k.txt")"
echo "$(grep -m1 'E3V2-K5' "$OUT/e4k.txt")"
grep -q 'tier=exact' "$OUT/e4k.txt" || { echo "E4-FAIL K5 점 없음"; exit 1; }
echo "E4-TABLE-K5 costmodel=v2-covering (0406 E3 재측정)"
awk '$1=="E3V2" { for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}
      printf "E4-TABLE-K5 %-11s o406=%-3s v1_tree=%-3s v2_covering=%-3s greedy=%-3s headroom_v2=%s\n",
             $2, v["o406(rule-count)"], v["v1_tree_cost"], v["v2_covering"], v["greedy_det"], v["headroom_v2"] }' "$OUT/e4k.txt"
echo "E4-DONE"
