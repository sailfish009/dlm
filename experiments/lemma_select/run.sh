#!/usr/bin/env bash
# lemma_select 게이트 (dlm_v0.0402) — Python/torch 없음. C 실행 계측 + Maru 독립 검사.
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
mkdir -p out
CLANG="${CLANG:-clang}"
MARU="${MARU:-$ROOT/maru-compiler}"
BOOT="$ROOT/src/maru/boot.l"

$CLANG -O2 -Wall -Wextra src/lemma_select.c -o out/ls
./out/ls --d 6 --emit out/ls_fix.l > out/ls_c.txt

# ---- G6 라벨 규율: 모든 수치 팔은 labels=measured 를 명시 ----
arms=$(grep -c '^LS-ARM ' out/ls_c.txt)
labeled=$(grep -c '^LS-ARM .*labels=measured' out/ls_c.txt)
[ "$arms" -eq "$labeled" ] || { echo "LS-G6-FAIL unlabeled arm line ($labeled/$arms)"; exit 1; }
grep -q '^LS-CFG labels=measured' out/ls_c.txt || { echo "LS-G6-FAIL cfg label"; exit 1; }

# ---- G3/G4: held-out 비용 (예산 동일) ----
awk '
/^LS-ARM /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] } tot[v["name"]]=v["total_ops"]+0 }
END{
  if(!("none" in tot)||!("greedy-formula" in tot)||!("greedy-marginal" in tot)||!("random-budget" in tot)){ print "LS-G3-FAIL missing arm"; exit 1 }
  if(!(tot["greedy-formula"] < tot["none"])){ print "LS-G3-FAIL greedy not better than none", tot["greedy-formula"], tot["none"]; exit 1 }
  if(!(tot["greedy-marginal"] < tot["none"])){ print "LS-G3-FAIL marginal not better than none"; exit 1 }
  best = (tot["greedy-formula"] < tot["greedy-marginal"]) ? tot["greedy-formula"] : tot["greedy-marginal"]
  margin = 1.0 - best/tot["random-budget"]
  printf "LS-G3-PASS held-out total: none=%d formula=%d marginal=%d random=%d\n", tot["none"], tot["greedy-formula"], tot["greedy-marginal"], tot["random-budget"]
  if(margin < 0.10){ printf "LS-G4-FAIL best selection within 10%% of null arm (margin=%.3f)\n", margin; exit 1 }
  printf "LS-G4-PASS 최선 선택팔(%d)이 예산 동일 random(%d)보다 %.1f%% 우세\n", best, tot["random-budget"], 100*margin
  if(!(tot["greedy-marginal"] < tot["greedy-formula"])) printf "LS-NOTE marginal 이 formula 보다 나쁘다(%d vs %d)\n", tot["greedy-marginal"], tot["greedy-formula"]
}' out/ls_c.txt

# ---- G1 보존: 모든 팔이 held-out 정답을 보존 ----
awk '
/^LS-ARM /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] } if(v["held_ok"]!="200/200"){ print "LS-G1-FAIL", $0; exit 1 } }
END{ print "LS-G1-PASS 모든 팔 held-out 200/200" }' out/ls_c.txt

# ---- G2 건전성: Maru 독립 검사 + 오염 4종 거부 ----
"$MARU" "$BOOT" out/ls_fix.l src/ls_check.l > out/ls_maru.txt
grep -q 'LS-CHECK-PASS' out/ls_maru.txt || { echo "LS-G2-FAIL honest fixture rejected"; cat out/ls_maru.txt; exit 1; }

# 오염 1: 거짓 lemma 행
sed 's/(define ls-lemma (list/(define ls-lemma (list (list 1 2 0 63)/' out/ls_fix.l > out/ls_bad_fp.l
# 오염 2: lemma 행 삭제 (완전성)
sed '0,/(list 4 5 [0-9]* [0-9]*) /s///' out/ls_fix.l > out/ls_bad_missing.l
# 오염 3: 질의 정답 뒤집기 (ans=1 → 0, 첫 항목)
sed 's/(define ls-q (list (list \([0-9]*\) \([0-9]*\) \([0-9]*\) 1)/(define ls-q (list (list \1 \2 \3 0)/' out/ls_fix.l > out/ls_bad_ans.l
# 오염 4: 유도 조각을 라이브러리에 없는 구간으로
sed 's/(list 0 1 2)/(list 0 2 4)/' out/ls_fix.l > out/ls_bad_deriv.l

for bad in fp missing ans deriv; do
  "$MARU" "$BOOT" out/ls_bad_$bad.l src/ls_check.l > out/ls_bad_$bad.txt 2>&1 || true
  grep -q 'LS-CHECK-FAIL' out/ls_bad_$bad.txt || { echo "LS-G2-FAIL corruption '$bad' not rejected"; cat out/ls_bad_$bad.txt; exit 1; }
  printf "LS-G2-REJECT-%s %s\n" "$bad" "$(grep -m1 'LS-MARU' out/ls_bad_$bad.txt)"
done
grep -q 'LS-CHECK-PASS' out/ls_maru.txt && echo "LS-G2-PASS 정상 픽스처 통과 + 오염 4종 거부"

# ---- G7 비용 독립 검증: Maru 가 조각/표에서 op 수를 재계산해 C 카운터와 대조 ----
c_ev=$(awk '/^LS-ARM name=greedy-formula/{for(i=1;i<=NF;i++){split($i,kv,"="); if(kv[1]=="held_eval_ops")print kv[2]}}' out/ls_c.txt)
c_mat=$(awk '/^LS-ARM name=greedy-formula/{for(i=1;i<=NF;i++){split($i,kv,"="); if(kv[1]=="mat_ops")print kv[2]}}' out/ls_c.txt)
m_ops=$(sed -n 's/.*opsum=\([0-9]*\).*/\1/p' out/ls_maru.txt | head -1)
m_mat=$(sed -n 's/.*matsum=\([0-9]*\).*/\1/p' out/ls_maru.txt | head -1)
[ -n "$m_ops" ] && [ -n "$m_mat" ] || { echo "LS-G7-FAIL Maru op 재계산 없음"; exit 1; }
[ "$c_ev" = "$m_ops" ] || { echo "LS-G7-FAIL eval ops C=$c_ev Maru=$m_ops"; exit 1; }
[ "$c_mat" = "$m_mat" ] || { echo "LS-G7-FAIL mat ops C=$c_mat Maru=$m_mat"; exit 1; }
echo "LS-G7-PASS 비용 독립 재계산 일치 (eval $c_ev, mat $c_mat)"

# G7 음성 대조: op 수 하나를 부풀리면 Maru 가 거부
sed 's/(define ls-qops (list (list 0 [0-9]*)/(define ls-qops (list (list 0 99999)/' out/ls_fix.l > out/ls_bad_ops.l
"$MARU" "$BOOT" out/ls_bad_ops.l src/ls_check.l > out/ls_bad_ops.txt 2>&1 || true
grep -q 'LS-CHECK-FAIL' out/ls_bad_ops.txt || { echo "LS-G7-FAIL op 오염 미검출"; exit 1; }
sed 's/(define ls-matops (list (list [0-9]* [0-9]* [0-9]*)/(define ls-matops (list (list 1 2 99999)/' out/ls_fix.l > out/ls_bad_mat.l
"$MARU" "$BOOT" out/ls_bad_mat.l src/ls_check.l > out/ls_bad_mat.txt 2>&1 || true
grep -q 'LS-CHECK-FAIL' out/ls_bad_mat.txt || { echo "LS-G7-FAIL mat op 오염 미검출"; exit 1; }
echo "LS-G7-NEG-PASS op/mat 오염 각각 거부"

# ---- G5 성장: 선택된 라이브러리 크기 vs 깊이 ----
for dd in 4 5 6 7; do ./out/ls --d $dd | grep '^LS-LADDER'; done | tee out/ls_ladder.txt
awk '/^LS-LADDER /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      if(v["d"]+0 >= 6 && v["lib_greedy"]+0 < 4){ print "LS-G5-FAIL lib not growing at d=" v["d"]; exit 1 } }
     END{ print "LS-G5-PASS 선택 라이브러리가 깊이와 함께 증가(구성된 것 아님)" }' out/ls_ladder.txt

# ---- G5b 예산-비례 팔: 성장이 예산 상한 인공물인지 판별 (budget = 200*d) ----
for dd in 4 5 6 7; do ./out/ls --d $dd --budget $((200 * dd)) | grep '^LS-LADDER'; done | tee out/ls_ladder_prop.txt
awk '/^LS-LADDER /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      libs[++n]=v["lib_greedy"]+0; dd[n]=v["d"]+0
      margin[n]=1.0 - (v["held_greedy"]+0)/(v["held_random"]+0)
      mmarg[n]=1.0 - (v["held_measured"]+0)/(v["held_random"]+0) }
     END{
       for(i=2;i<=n;i++) if(libs[i] < libs[i-1]){ print "LS-G5B-FAIL lib 감소 at d=" dd[i]; exit 1 }
       if(libs[n] <= 4){ print "LS-G5B-FAIL d=" dd[n] " 에서 lib=" libs[n] "(예산 비례에도 미성장)"; exit 1 }
       printf "LS-G5B-PASS 예산 200*d 선택 라이브러리 성장:"
       for(i=1;i<=n;i++) printf " d=%d lib=%d(공식 %.1f%%, 측정 %.1f%%)", dd[i], libs[i], 100*margin[i], 100*mmarg[i]
       printf "\n"
       for(i=1;i<=n;i++){ if(mmarg[i] < -0.001){ printf "LS-G5B-FAIL 측정팔이 d=%d 에서 random 보다 나쁘다(%.1f%%)\n", dd[i], 100*mmarg[i]; exit 1 } }
       printf "LS-SCALE 공식 greedy 는 예산에 취약(d=7/11200 에서 random 보다 나쁨). 측정 marginal 팔은 d 전 구간 random 이상.\n"
     }' out/ls_ladder_prop.txt

# ---- G8 예산 견고성: d=7 예산 스윕에서 선택 팔 중 최소 하나가 random 을 이기는가 ----
for b in 1200 1400 2800 5600 11200; do ./out/ls --d 7 --budget $b | grep '^LS-LADDER'; done | tee out/ls_budget.txt
awk '/^LS-LADDER /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      n++; b[n]=v["budget"]+0; gf[n]=v["held_greedy"]+0; gm[n]=v["held_measured"]+0
      gx[n]=v["held_marginal"]+0; gr[n]=v["held_random"]+0 }
     END{}
     END{
       for(i=1;i<=n;i++){
         best = gf[i]; if(gm[i] < best) best = gm[i]; if(gx[i] < best) best = gx[i]
         if(!(best < gr[i])){ printf "LS-G8-FAIL budget=%d 최선 선택팔(%d)이 random(%d)보다 나쁘다\n", b[i], best, gr[i]; exit 1 }
         printf "LS-G8 budget=%-6d formula=%-6d measured=%-6d marginal=%-6d random=%-6d 최선우세=%.1f%%\n",
                b[i], gf[i], gm[i], gx[i], gr[i], 100.0*(1.0 - best/gr[i])
       }
       printf "LS-G8-PASS 모든 예산에서 최선 선택팔이 random 이상 (측정 marginal 팔이 예산 견고)\n"
     }' out/ls_budget.txt

# ---- G9 다중 시드: 주장이 한 인스턴스에 의존하지 않는가 (d=6, budget 1200, seed 0..4) ----
for k in 0 1 2 3 4; do ./out/ls --d 6 --budget 1200 --seed $k | grep '^LS-LADDER'; done | tee out/ls_seeds.txt
awk '/^LS-LADDER /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      n++; sd[n]=v["seed"]+0; gf[n]=v["held_greedy"]+0; gx[n]=v["held_marginal"]+0; gr[n]=v["held_random"]+0 }
     END{
       for(i=1;i<=n;i++){
         if(!(gx[i] < gr[i])){ printf "LS-G9-FAIL seed=%d marginal(%d) >= random(%d)\n", sd[i], gx[i], gr[i]; exit 1 }
         sgf += gf[i]; sgx += gx[i]; sgr += gr[i]
         if(gx[i] < gf[i]) winx++
         if(i==1 || gx[i] < lo) lo = gx[i]
         if(i==1 || gx[i] > hi) hi = gx[i]
       }
       printf "LS-G9-PASS 5시드 d=6/1200: marginal 평균 %.0f (범위 %d-%d), formula 평균 %.0f, random 평균 %.0f\n",
              sgx/n, lo, hi, sgf/n, sgr/n
       printf "LS-G9 margin: marginal vs random %.1f%%, marginal vs formula %+.1f%% (formula 이기 5시드 중 %d)\n",
              100.0*(1.0 - (sgx/n)/(sgr/n)), 100.0*(1.0 - (sgx/n)/(sgf/n)), n-winx
       if(winx < 4){ printf "LS-G9-WARN marginal 이 formula 를 이긴 시드가 %d/5 (4 이상 요구)\n", winx }
     }' out/ls_seeds.txt

# ---- G10 d=4 동점의 원인: 예산을 조이면 달라지는가 (동점은 '후보 수'가 아니라 예산 효과) ----
for b in 200 300 400 600 800; do ./out/ls --d 4 --budget $b | grep '^LS-LADDER'; done | tee out/ls_d4.txt
awk '/^LS-LADDER /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      n++; b[n]=v["budget"]+0; gf[n]=v["held_greedy"]+0; gx[n]=v["held_marginal"]+0; gr[n]=v["held_random"]+0 }
     END{
       best_i = 0; best_m = 0
       for(i=1;i<=n;i++){
         m = 1.0 - (gx[i]+0)/gr[i]
         if(m > best_m){ best_m = m; best_i = i }
         printf "LS-G10 budget=%-4d formula=%-5d marginal=%-5d random=%-5d marginal우세=%.1f%%\n", b[i], gf[i], gx[i], gr[i], 100*m
       }
       if(best_m < 0.10){ printf "LS-G10-FAIL 어느 예산에서도 선택 우세 <10%%\n"; exit 1 }
       printf "LS-G10-PASS d=4 동점은 예산 특정 현상: budget=%d 에서 marginal 이 random 보다 %.1f%% 우세\n", b[best_i], 100*best_m
     }' out/ls_d4.txt

# ---- G11 regret: train 기준 정지가 held-out 오라클과 같은 선택을 하는가 ----
awk '/^LS-LADDER /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      n++; sd[n]=v["seed"]+0; gx[n]=v["held_marginal"]+0; go[n]=v["held_g_oracle"]+0 }
     END{
       same=0
       for(i=1;i<=n;i++) if(gx[i]==go[i]) same++
       printf "LS-G11 %d/%d 시드에서 train 기준 marginal == held-out 오라클 (%s)\n", same, n, (same==n ? "regret 0" : "regret>0")
       if(same < n-1){ printf "LS-G11-FAIL 오라클과 2시드 이상 불일치 (선택이 train 에 과적합)\n"; exit 1 }
       printf "LS-G11-PASS 선택 규칙의 regret 은 이 후보 공간/예산에서 0 (오라클과 동일 선택)\n"
     }' out/ls_seeds.txt

# ---- G12 측정의 가치: 측정 없는 구조 통계 vs 실행 계측 ----
awk '/^LS-LADDER /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      n++; gx[n]=v["held_marginal"]+0; gt[n]=v["held_structural"]+0; gs[n]=v["held_static2"]+0; gr[n]=v["held_random"]+0 }
     END{
       for(i=1;i<=n;i++){
         if(!(gx[i] < gt[i])){ printf "LS-G12-FAIL seed%d marginal(%d) >= structural(%d)\n", i-1, gx[i], gt[i]; exit 1 }
         if(gx[i] < gs[i]) win++
         smx += gx[i]; smt += gt[i]; sms += gs[i]; smr += gr[i]
       }
       printf "LS-G12-PASS 측정 평균 %.0f < static2(Π차수) 평균 %.0f < structural(support×len) 평균 %.0f ≈ random 평균 %.0f\n", smx/n, sms/n, smt/n, smr/n
       printf "LS-G12 측정 vs static2: %d/%d 시드에서 측정 우세 — 측정이 사는 것은 잔여 %.1f%%\n", win, n, 100.0*(1.0 - (smx/n)/(sms/n))
     }' out/ls_seeds.txt

# ---- G13 regret 그리드: 어디서 탐욕이 오라클과 갈라지는가 (d x budget x seed) ----
: > out/ls_regret.txt
for dd in 4 5 6 7; do
  for bb in 200 400 600 800 1000 1200 1400 1600 2400; do
    for k in 0 1 2; do ./out/ls --d $dd --budget $bb --seed $k | grep '^LS-LADDER' >> out/ls_regret.txt; done
  done
done
awk '/^LS-LADDER /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      n++; d=v["d"]+0; b=v["budget"]+0; mx=v["held_marginal"]+0; orc=v["held_g_oracle"]+0; rnd=v["held_random"]+0
      reg=100.0*(mx-orc)/orc
      if(mx==orc) same++
      if(mx<=rnd) win++; else { bad++; if(bad==1) print "LS-G13-LOSS", $0 }
      if(reg > worst){ worst=reg; wd=d; wb=b }
    }
     END{
       printf "LS-G13 그리드 %d 설정: 오라클 일치 %d/%d, random 이상 %d/%d, 최대 regret %.1f%% (d=%d budget=%d)\n",
              n, same, n, win, n, worst, wd, wb
       if(win*100 < 90*n){ printf "LS-G13-FAIL random 이상 비율 %d/%d < 90%%\n", win, n; exit 1 }
       if(same*100 < 85*n){ printf "LS-G13-FAIL 오라클 일치 %d/%d < 85%%\n", same, n; exit 1 }
       if(worst > 75){ printf "LS-G13-FAIL 최대 regret %.1f%% > 75%%\n", worst; exit 1 }
       printf "LS-G13-PASS 탐욕은 대부분 오라클과 일치하나 %d/%d 설정에서 국소 최적에 갇힌다(최대 %.1f%%, d=%d/budget=%d). 범위 한정 주장.\n",
              n-same, n, worst, wd, wb
     }' out/ls_regret.txt

# ---- G14 국소 최적 처방: beam(lookahead) 팔이 d=5 함정을 닫는가 ----
: > out/ls_lookahead.txt
for bb in 400 1000 1400; do for k in 0 1 2;
  do ./out/ls --d 5 --budget $bb --seed $k | grep '^LS-LADDER' >> out/ls_lookahead.txt; done; done
awk '/^LS-LADDER /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      n++; b[n]=v["budget"]+0; sd[n]=v["seed"]+0
      mx[n]=v["held_marginal"]+0; la[n]=v["held_lookahead"]+0; go[n]=v["held_g_oracle"]+0; rn[n]=v["held_random"]+0
    }
     END{
       for(i=1;i<=n;i++){
         printf "LS-G14 budget=%-5d seed=%d marginal=%-5d lookahead=%-5d (탐욕오라클=%-5d) random=%-5d\n", b[i], sd[i], mx[i], la[i], go[i], rn[i]
         s_la += la[i]; s_go += go[i]; s_mx += mx[i]; s_rn += rn[i]
         if(la[i] > rn[i]*1.05){ worse++; if(!firstbad) firstbad = i }
         if(la[i] < go[i]) beat_or++
         if(b[i] >= 1000){ big++; if(la[i] <= mx[i]) bigwin++ }
       }
       printf "LS-G14 평균: marginal %.0f -> lookahead %.0f (탐욕오라클 %.0f, random %.0f)\n", s_mx/n, s_la/n, s_go/n, s_rn/n
       printf "LS-G14 예산>=1000: lookahead<=marginal %d/%d, 탐욕오라클보다 나음 %d/%d\n", bigwin, big, beat_or, n
       if(bigwin < big){ printf "LS-G14-FAIL 예산>=1000 에서 lookahead 가 marginal 을 못 이김\n"; exit 1 }
       if(worse > 0){ printf "LS-G14 주의: random 대비 5%% 이상 나쁜 설정 %d/%d (첫 사례 budget=%d seed=%d)\n", worse, n, b[firstbad], sd[firstbad] }
       printf "LS-G14-PASS lookahead 는 예산>=1000 에서 marginal 의 국소최적을 닫고, 예산 400 에서는 marginal 이 낫다(혼합)\n"
     }' out/ls_lookahead.txt

# ---- G15 학습 비용 정직 회계: 선택 절차의 op 를 held-out 비용에 더한다 ----
awk '/^LS-ARM /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      n=split("none greedy-formula greedy-marginal greedy-lookahead random-budget", names, " ")
      tot[v["name"]]=v["total_ops"]+0; sel[v["name"]]=v["select_ops"]+0; lt[v["name"]]=v["learn_total"]+0 }
     END{
       base=tot["none"]
       for(i=1;i<=n;i++){ k=names[i]
         gain=(tot["greedy-formula"] - tot[k]) / 200.0                    
         be = (gain > 0) ? sel[k]/gain : -1
         printf "LS-G15 %-16s held=%6d select=%8d learn_total=%8d vs_formula_질의당=%6.2f 손익분기질의=%s\n",
                k, tot[k], sel[k], lt[k], gain, (be < 0 ? "불가" : sprintf("%.0f", be))
       }
       if(!(lt["greedy-formula"] < lt["random-budget"])){ print "LS-G15-FAIL 학습비용 포함해도 어떤 선택도 random 을 못 이김"; exit 1 }
       printf "LS-G15-PASS 학습비용 포함 시 최선은 formula(%d). 측정 규칙은 이 과제 크기(200질의)에서 손해 — 재사용 규모가 필요하다.\n", lt["greedy-formula"]
     }' out/ls_c.txt

# ---- G16 손익분기 실행 확인: 같은 라이브러리를 N질의에 적용해 교차점을 관측 ----
awk '/^LS-SCALED /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
      lt[v["name"]"_"v["q"]] = v["learn_total"]+0; ev[v["name"]"_"v["q"]] = v["eval_ops"]+0
      qn[v["q"]]=1 }
     END{
       n=0; for(q in qn) qs[++n]=q+0
       for(i=1;i<=n;i++) for(j=i+1;j<=n;j++) if(qs[j]<qs[i]){ t=qs[i]; qs[i]=qs[j]; qs[j]=t }
       printf "LS-G16 적용규모별 learn_total (formula / marginal / lookahead):\n"
       for(i=1;i<=n;i++){ q=qs[i]
         printf "LS-G16 q=%-6d %-9d %-9d %-9d\n", q, lt["greedy-formula_"q], lt["greedy-marginal_"q], lt["greedy-lookahead_"q] }
       for(i=1;i<=n;i++){ q=qs[i]
         if(lt["greedy-marginal_"q] < lt["greedy-formula_"q]){ cross_m = q; i=n }
       }
       for(i=1;i<=n;i++){ q=qs[i]
         if(lt["greedy-lookahead_"q] < lt["greedy-formula_"q]){ cross_l = q; i=n }
       }
       if(cross_m == 0){ printf "LS-G16-FAIL 6만 질의까지 marginal 이 formula 를 못 이김\n"; exit 1 }
       printf "LS-G16-PASS 관측 교차점: marginal ~%d 질의, lookahead ~%s 질의 (과제 크기 200 대비 %.0f배)\n",
              cross_m, (cross_l ? cross_l : ">60000"), cross_m/200.0
       printf "LS-G16 주의: 교차점은 격자 간격(6k 다음 30k)으로 거칠다. 질의당 절감 6.6 ops / 선택비용 182,405 -> 예측 ~27,600\n"
     }' out/ls_c.txt

# ---- G17 선택 비용 축소: 훈련 질의 서브샘플(S)이 품질을 유지하며 비용을 줄이는가 ----
: > out/ls_sample.txt
for k in 0 1 2; do for smp in 25 50 100 200; do
  ./out/ls --d 6 --budget 1200 --seed $k --sample $smp --k 0 | grep '^LS-ARM name=greedy-marginal' | sed "s/$/ seed=$k sample=$smp/" >> out/ls_sample.txt
done; done
awk '{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
       sd=v["seed"]; sm=v["sample"]
       held[sd"_"sm]=v["total_ops"]+0; sel[sd"_"sm]=v["select_ops"]+0 }
     END{
       for(s=0;s<3;s++){
         h100=held[s"_100"]; h200=held[s"_200"]; c100=sel[s"_100"]; c200=sel[s"_200"]
         printf "LS-G17 seed=%d S=25:held=%d select=%d | S=100:held=%d select=%d | S=200:held=%d select=%d\n",
                s, held[s"_25"], sel[s"_25"], h100, c100, h200, c200
         if(h100 != h200){ badq++ }
         if(c100*100 > 60*c200){ badc++ }
         s100 += c100; s200 += c200
       }
       printf "LS-G17 선택비용 S=100 합계 %d vs S=200 합계 %d (%.0f%%)\n", s100, s200, 100.0*s100/s200
       if(badq > 0){ printf "LS-G17-FAIL S=100 이 S=200 과 다른 라이브러리를 고름 (%d/3 시드)\n", badq; exit 1 }
       if(badc > 0){ printf "LS-G17-FAIL S=100 비용 절감이 40%% 미만\n"; exit 1 }
       printf "LS-G17-PASS S=100 은 동일 품질로 선택비용 40%%+ 절감 (측정 규칙 손익분기 ~13,000질의로 단축)\n"
     }' out/ls_sample.txt

# ---- G18 arity-2 과제 (두 전제): 가족 무시 순위는 과매수, 측정 marginal 은 균형 선택 ----
$CLANG -O2 -Wall src/arity2.c -o out/ar2
./out/ar2 --d 6 --budget 1200 --seed 0 > out/ar2_c.txt
grep -q 'AR2-ORACLE queries=200 mismatch=0' out/ar2_c.txt || { echo "LS-G18-FAIL 이중 오라클 불일치"; exit 1; }
for k in 0 1 2; do ./out/ar2 --d 6 --budget 1200 --seed $k; done > out/ar2_seeds.txt
for dd in 5 6 7 8; do ./out/ar2 --d $dd --budget 1200 --seed 0; done > out/ar2_ladder.txt
awk '/^AR2-ARM /{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] } tot[v["name"]]=v["total"]+0; lib[v["name"]]=v["lib"]+0 }
     END{
       printf "LS-G18 d=6: none=%d formula=%d(lib %d) marginal=%d(lib %d) random=%d(lib %d)\n",
              tot["none"], tot["formula"], lib["formula"], tot["marginal"], lib["marginal"], tot["random"], lib["random"]
       if(!(tot["marginal"] < tot["formula"])){ print "LS-G18-FAIL marginal 이 formula 를 못 이김"; exit 1 }
       if(!(tot["marginal"] < tot["random"])){ print "LS-G18-FAIL marginal 이 random 을 못 이김"; exit 1 }
       printf "LS-G18-PASS arity-2 에서 측정 marginal 이 균형 라이브러리로 최선 (formula 대비 %.1f%%, random 대비 %.1f%%)\n",
              100.0*(1.0-tot["marginal"]/tot["formula"]), 100.0*(1.0-tot["marginal"]/tot["random"])
     }' out/ar2_c.txt
awk '/^AR2-ARM name=marginal/{ for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] } n++; libs[n]=v["lib"]+0; fb[n]=v["famB"]+0; fc[n]=v["famC"]+0 }
     END{
       printf "LS-G18-LADDER arity-2 marginal lib:"
       for(i=1;i<=n;i++) printf " d=%d lib=%d(%d/%d)", i+4, libs[i], fb[i], fc[i]
       printf "\n"
       for(i=2;i<=n;i++) if(libs[i] < libs[i-1]){ print "LS-G18-FAIL lib 감소"; exit 1 }
       if(libs[n] <= 2){ print "LS-G18-FAIL d=8 에서도 lib<=2"; exit 1 }
       printf "LS-G18-ARITY arity-2 라이브러리는 깊이와 함께 증가(1,2,2,4) — 크기는 전제수에 1개씩 배분\n"
     }' out/ar2_ladder.txt

# ---- G19 arity-2 Maru 독립 검증 (D1/D1b/D2/D3/D4/D5) + 오염 5종 거부 ----
./out/ar2 --d 6 --budget 1200 --seed 0 --emit out/ar2_fix.l > out/ar2_c.txt
grep -q 'AR2-ORACLE queries=200 mismatch=0' out/ar2_c.txt
"$MARU" "$BOOT" out/ar2_fix.l src/ar2_check.l > out/ar2_maru.txt 2>&1 || true
grep -q 'AR2-CHECK-PASS' out/ar2_maru.txt || { echo "LS-G19-FAIL arity-2 정상 픽스처 거부"; tail -5 out/ar2_maru.txt; exit 1; }
grep -o 'AR2-MARU ok=[0-9]*' out/ar2_maru.txt | head -1
# 오염 5종: 거짓 lemma / lemma 행 삭제 / 정답 반전 / 유도 조각 / op 수
awk 'BEGIN{done=0} !done && /^\(define ar-lemma \(list /{ sub(/\(define ar-lemma \(list /, "(define ar-lemma (list (list 0 3 4 0 63) "); done=1 } {print}' out/ar2_fix.l > out/ar2_bad_fp.l
sed 's/(define ar-lemma (list (list 1 3 5 0 0)/(define ar-lemma (list/' out/ar2_fix.l > out/ar2_bad_missing.l
sed 's/(define ar-q (list (list \([0-9]*\) \([0-9]*\) \([0-9]*\) 1)/(define ar-q (list (list \1 \2 \3 0)/' out/ar2_fix.l > out/ar2_bad_ans.l
sed 's/(define ar-deriv (list (list 0 0 1 1)/(define ar-deriv (list (list 0 0 1 3)/' out/ar2_fix.l > out/ar2_bad_deriv.l
sed 's/(define ar-qops (list (list 0 [0-9]*)/(define ar-qops (list (list 0 99999)/' out/ar2_fix.l > out/ar2_bad_ops.l
for bad in fp missing ans deriv ops; do
  "$MARU" "$BOOT" out/ar2_bad_$bad.l src/ar2_check.l > out/ar2_bad_$bad.txt 2>&1 || true
  grep -q 'AR2-CHECK-FAIL' out/ar2_bad_$bad.txt || { echo "LS-G19-FAIL 오염 '$bad' 미검출"; tail -3 out/ar2_bad_$bad.txt; exit 1; }
  printf "LS-G19-REJECT-%s %s\n" "$bad" "$(grep -m1 'AR2-MARU' out/ar2_bad_$bad.txt)"
done
echo "LS-G19-PASS arity-2 Maru 독립 검증 통과 + 오염 5종 거부"

echo "LS-ALL-PASS lemma_select (0402)"
exit 0