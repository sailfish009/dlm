#!/usr/bin/env bash
# E1 — 깊이 고정 연산자(tied depth)의 연역 대응 실험.
#
# 질문: 하나의 연산자(파라미터)를 모든 패스에 공유하는 것이, 패스마다 별도 파라미터를
#       두는 것보다 **깊이 OOD 증명**에서 유리한가?
#       (트랜스포머의 weight-tied 깊이 베팅을 연역 증명 탐색에 옮긴 것)
#
# 구성: proof_state_transformer_maru 의 PST 모델을 두 가지로 빌드한다.
#   tied    = -DPHASEUNTIE=0 : VAR_LOOP 두 패스가 같은 블록 파라미터를 공유 (src/model.inc:185)
#   untied  = -DPHASEUNTIE=1 : 패스마다 별도 블록 파라미터 (동일 계산량, 파라미터 2배)
#   untrained = tied 빌드 + epochs 0 + 가중치 저장 → 무작위 초기화 대조(모델이 실제로 쓰이는지)
#
# 동일 세계 보장: PST `--goaldepth k` 는 facts/seed-rules/candidates 를 모든 goal depth 에서
# 동일하게 유지한다(src/pst.c:496). 여기서 F/T/C 라인을 dump 해 실제 동일성을 검사한다.
# 학습은 goaldepth 2 에서만. 평가는 goaldepth 2/3/4/6 에서 **가중치 동결**(--load-weights 는
# train_seed 를 호출하지 않는다: src/train.inc:2451-2496).
#
# 지표: goal(목표 증명 커버리지), full(전 목표), nodes/cands(탐색 비용). 커널이 판정자다.
set -euo pipefail
cd "$(dirname "$0")"
PST="$(cd ../../proof_state_transformer_maru && pwd)"
BIN="${BIN:-bin}"; OUT="${OUT:-out}"
mkdir -p "$BIN" "$OUT"
SEEDS="${SEEDS:-3}"; EPOCHS="${EPOCHS:-40}"; DEPTHS="${DEPTHS:-2 3 4 6}"
EVALBUDGET="${EVALBUDGET:-6}"
CFGB="--collect full --sample sub --train-n ${TR:-180} --val-n ${VA:-60} --test-n ${TE:-100} --balance-reward"
CFG="$CFGB --goal-scan"   # 학습 표준(genuine depth)
CFGN="$CFGB"               # 같은 세계 대조(scan 없음 = fallback 목표)

echo "E1-SETUP seeds=$SEEDS epochs=$EPOCHS depths=[$DEPTHS] evalbudget=$EVALBUDGET"

clang -O2 -DHARD_GOALS=1 -DRELOB=1 -DVAR_LOOP=1 -I"$PST/include" -I"$PST/src" "$PST/src/pst.c" -o "$BIN/pst_tied" -lm
clang -O2 -DHARD_GOALS=1 -DRELOB=1 -DVAR_LOOP=1 -DPHASEUNTIE=1 -I"$PST/include" -I"$PST/src" "$PST/src/pst.c" -o "$BIN/pst_untied" -lm

# ---- 동일 세계 검사: depth 2 와 4 의 F/T/C 라인이 같아야 한다 ----
for D in 2 4; do
  "$BIN/pst_tied" --dump-test "$OUT/worlds_d$D.txt" --test-n 20 --seed 11 --goaldepth "$D" >/dev/null
  grep -E '^[FTC]( |$)' "$OUT/worlds_d$D.txt" > "$OUT/wtc_d$D.txt"
done
if ! diff -q "$OUT/wtc_d2.txt" "$OUT/wtc_d4.txt" >/dev/null; then
  echo "E1-FAIL 세계 불일치(F/T/C 가 depth 간 다름)"; diff "$OUT/wtc_d2.txt" "$OUT/wtc_d4.txt" | head; exit 1
fi
echo "E1-WORLD-IDENTICAL facts/rules/candidates depth2==depth4 ($(grep -c '' "$OUT/wtc_d2.txt") lines)"

# ---- 학습(goaldepth 2 고정) + 가중치 동결 평가 ----
seeds=(); for i in $(seq 0 $((SEEDS-1))); do seeds+=($((11+i))); done

for s in "${seeds[@]}"; do
  for arm in tied untied; do
    "$BIN/pst_$arm" --train --seeds 1 --seed-base "$s" --epochs "$EPOCHS" $CFG \
      --goaldepth 2 --save-weights "$BIN/w_${arm}_$s.bin" --no-bound \
      > "$OUT/train_${arm}_$s.log" 2>&1
  done
  "$BIN/pst_tied" --train --seeds 1 --seed-base "$s" --epochs 0 $CFG \
    --goaldepth 2 --save-weights "$BIN/w_untrained_$s.bin" --no-bound \
    > "$OUT/train_untrained_$s.log" 2>&1
done
echo "E1-TRAIN-DONE arms=tied,untied,untrained seeds=${seeds[*]}"

: > "$OUT/e1_raw.txt"
for mode in scan noscan; do
  cfg="$CFG"; [ "$mode" = noscan ] && cfg="$CFGN"
  for arm in tied untied untrained; do
    build="tied"; [ "$arm" = untied ] && build="untied"
    for s in "${seeds[@]}"; do
      for D in $DEPTHS; do
        log="$OUT/eval_${mode}_${arm}_${s}_d${D}.log"
        "$BIN/pst_$build" --train --seeds 1 --seed-base "$s" $cfg --goaldepth "$D" \
          --eval-budget "$EVALBUDGET" --dfs --load-weights "$BIN/w_${arm}_$s.bin" --no-bound \
          > "$log" 2>&1 || { echo "E1-FAIL 평가 실행 실패 $mode $arm s=$s d=$D"; exit 1; }
        line="$(grep -m1 '^DFS ' "$log" || true)"
        [ -n "$line" ] || { echo "E1-FAIL DFS 라인 없음 $mode $arm s=$s d=$D"; tail -5 "$log"; exit 1; }
        printf "%s %s %s %s %s\n" "$mode" "$arm" "$s" "$D" "$line" >> "$OUT/e1_raw.txt"
      done
    done
  done
done
# 깊이별 목표 진위(genuine=정확히 depth 단계 필요, fallback=더 얕은 목표로 대체) 공시
: > "$OUT/e1_census.txt"
for mode in scan noscan; do
  for D in $DEPTHS; do
    c="$CFG"; [ "$mode" = noscan ] && c="$CFGN"
    l="$OUT/census_${mode}_d${D}.log"
    "$BIN/pst_tied" --dump-test /dev/null --test-n 20 --seed 11 --goaldepth "$D" $c >"$l" 2>&1 || true
    grep -h "CENSUS split=2" "$l" | tail -1 | sed "s/^/E1-CENSUS mode=$mode /" >> "$OUT/e1_census.txt"
  done
done
cat "$OUT/e1_census.txt"
echo "E1-EVAL-DONE runs=$(grep -c '' "$OUT/e1_raw.txt")"

# ---- 표: arm x depth 평균 ----
awk '
$1=="E1-TABLE" {next}
{
  mode=$1; arm=$2; d=$4;
  for(i=5;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}
  k=mode" "arm" "d;
  goal[k]+=v["goal"]; full[k]+=v["full"]; nodes[k]+=v["nodes"]; cands[k]+=v["cands"]; n[k]++;
}
END{
  printf "E1-TABLE mode arm depth goal_mean full_mean nodes_mean cands_mean n\n"
  split("scan noscan", modes, " ");
  split("tied untied untrained", arms, " ");
  split("2 3 4 6", ds, " ");
  for(mi=1; mi<=2; mi++){ m=modes[mi];
    for(ai=1; ai<=3; ai++){ a=arms[ai];
      for(di=1; di<=4; di++){ d=ds[di]; k=m" "a" "d; if(!n[k]) continue;
        printf "E1-TABLE %-6s %-9s %s %.4f %.4f %.0f %.0f %d\n", m, a, d, goal[k]/n[k], full[k]/n[k], nodes[k]/n[k], cands[k]/n[k], n[k];
      }
    }
  }
}' "$OUT/e1_raw.txt" | tee "$OUT/e1_table.txt"

# ---- 비공허성: 학습된 팔이 무작위 초기화와 구분되는가 (depth 2) ----
g2() { awk -v a="$1" -v d="$2" '$1==a && $3==d { for(i=4;i<=NF;i++){split($i,kv,"="); if(kv[1]=="goal") print kv[2]} }' "$OUT/e1_raw.txt"; }
mean2() { awk -v a="$1" -v d="$2" -v m="${3:-scan}" '$1==m && $2==a && $4==d { for(i=5;i<=NF;i++){split($i,kv,"="); if(kv[1]=="goal"){s+=kv[2]; n++}} } END{ if(n) printf "%.4f", s/n; else print "" }' "$OUT/e1_raw.txt"; }
T2="$(mean2 tied 2)"; U2="$(mean2 untied 2)"; N2="$(mean2 untrained 2)"
[ -n "$T2" ] && [ -n "$N2" ] || { echo "E1-FAIL depth2 측정 없음"; exit 1; }
awk -v t="$T2" -v n="$N2" 'BEGIN{ exit !((t>n+0.02) || (n>t+0.02)) }' \
  || { echo "E1-INERT trained(BOTH) ~ untrained at depth2 (tied=$T2 untrained=$N2) → 모델이 증명 탐색에 쓰이지 않는다"; exit 1; }
echo "E1-NONVACUOUS-PASS trained(tied=$T2 untied=$U2) != untrained($N2) at depth2"

# ---- 대조 활성 검사: tied 와 untied 가 비트 동일하면 구조 대조가 무효다 ----
#   (VAR_LOOP 미설정 시 NPASS=1 이 되어 PHASEUNTIE 가 무시되는 함정 — iter1 에서 실제로 밟았다)
awk '$1=="E1-TABLE" && $2=="scan" && ($3=="tied" || $3=="untied") { print $3, $4, $5, $6 }' "$OUT/e1_table.txt" \
  | sort | awk '{k=$2; v[k]=v[k]" "$3" "$4} END{ for(kk in v) x[v[kk]]++; if(length(x) < 2) exit 1 }' \
  || { echo "E1-CONTRAST-INERT tied 와 untied 지표가 동일 → 빌드 플래그(VAR_LOOP/PHASEUNTIE) 확인"; exit 1; }
echo "E1-CONTRAST-ACTIVE tied/untied 지표가 구분됨"

# ---- 킬 판정은 결과표와 함께 기록한다(하드 게이트 아님) ----
echo "E1-KILL-RULE tied(goal_mean) <= untied(goal_mean) at depth>=4 이면 tying 무효로 기록"
echo "E1-ARTIFACTS out/e1_table.txt out/e1_raw.txt out/wtc_d2.txt out/wtc_d4.txt"
echo "E1-DONE"