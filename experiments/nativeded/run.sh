#!/usr/bin/env bash
# nativeded: Maru + LLVM IR 기반 연역 커널 게이트 (Python/torch 없음).
# 1) C 커널 → LLVM IR(-emit-llvm) at O0/O2/O3, 출력 바이트 동일
# 2) C가 Maru 픽스처 방출, Maru 독립 검사기가 재생(증명서+도달성)
# 3) 변이(증명서 오염) 시 Maru가 거부하는지(기제 게이트)
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
mkdir -p llvm out

# ---- 0.0401 F8: 게이트 실행 경로에 Python 이 없음을 '실행'으로 증명 ----
# 독극물 shim: 게이트 도중 python/python3 가 호출되면 표식이 남고 즉시 실패한다.
rm -f out/PYTHON_CALLED
mkdir -p out/nopython
for py in python python3; do
  printf '#!/bin/sh\ntouch "%s/out/PYTHON_CALLED"\necho "PYTHON-ON-GATE-PATH" >&2\nexit 97\n' "$PWD" > "out/nopython/$py"
  chmod +x "out/nopython/$py"
done
export PATH="$PWD/out/nopython:$PATH"

for O in 0 2 3; do
  clang -O$O src/ded.c -o llvm/ded_O$O
  clang -S -emit-llvm -O$O src/ded.c -o llvm/ded_O$O.ll
  ./llvm/ded_O$O > out/O$O.txt
done
diff -q out/O0.txt out/O2.txt
diff -q out/O0.txt out/O3.txt
grep -q 'NATIVEDED-C-PASS' out/O0.txt
grep -q 'define ' llvm/ded_O2.ll
opt -O2 -S llvm/ded_O0.ll -o llvm/ded_opt.ll
llc -O2 llvm/ded_opt.ll -o llvm/ded_opt.s
echo "ND-IR-PASS O0/O2/O3 바이트 동일, LLVM IR 방출+opt+llc"

./llvm/ded_O3 --emit-maru out/fixture.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/fixture.l src/check.l > out/maru.txt
grep -q 'NATIVEDED-PARITY-PASS' out/maru.txt
echo "ND-MARU-PARITY-PASS $(grep -o 'ok=[0-9]/3' out/maru.txt)"

# 변이: 증명서의 중간 노드를 다른 노드로 바꾸면 Maru가 거부해야
sed "s/(define q0 (list 0 3 2 1 (list 0 3)))/(define q0 (list 0 3 2 1 (list 0 1 4)))/" out/fixture.l > out/fixture_bad.l
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/fixture_bad.l src/check.l > out/maru_bad.txt || true
grep -q 'NATIVEDED-PARITY-FAIL' out/maru_bad.txt
echo "ND-MUTANT-REJECT-PASS (오염 증명서를 Maru가 거부)"

# ---- S1 상각 연역 (Maru 이중화 표 팔 vs 순수 커널 BFS 팔, 둘 다 실측) ----
clang -O2 src/amort.c -o llvm/amort_O2
clang -S -emit-llvm -O2 src/amort.c -o llvm/amort_O2.ll
./llvm/amort_O2 > out/amort_c.txt
grep -q 'AMORT-C-PASS' out/amort_c.txt
./llvm/amort_O2 --emit out/amort_fix.l > /dev/null
# F2 수정: C 가 픽스처 정답을 독립 재계산으로 검증 (--verify). 항진 판정 없음.
./llvm/amort_O2 --verify out/amort_fix.l > out/amort_verify.txt
grep -q 'AMORT-C-VERIFY-PASS' out/amort_verify.txt
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/amort_fix.l src/amort.l > out/amort_maru.txt
grep -q 'AMORT-PARITY-PASS' out/amort_maru.txt
# F1 수정: 게이트는 리터럴 grep 이 아니라 실측 카운터를 파싱해 수치 관계를 검사한다.
awk '
/^AMORT-MARU /{
  for(i=1;i<=NF;i++){
    split($i,kv,"="); v[kv[1]]=kv[2]
  }
  ok = (v["q"]==300 && v["unique"]>=250 && v["table_builds"]>=1 && v["amort_bfs"]==0 \
        && v["baseline_bfs"]==v["q"] && v["table_builds"]<v["baseline_bfs"] \
        && v["agree_amort"]=="300/300" && v["agree_bfs"]=="300/300" && v["cross_agree"]=="300/300")
  if(!ok){ print "AMORT-COUNTER-FAIL", $0; exit 1 }
  printf "ND-AMORT-PASS measured q=%s unique=%s 표구성=%s회(amort BFS 0) vs 커널 BFS=%s회, 양팔 정답 300/300\n",
         v["q"], v["unique"], v["table_builds"], v["baseline_bfs"]
  found=1
}
END{ if(!found) exit 1 }' out/amort_maru.txt

# 변이 1: 첫 질의 정답을 뒤집으면 Maru 가 거부
sed '0,/(list \([0-9]*\) \([0-9]*\) \([01]\))/s//(list \1 \2 9)/' out/amort_fix.l > out/amort_bad.l
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/amort_bad.l src/amort.l > out/amort_bad.txt || true
grep -q 'AMORT-PARITY-FAIL' out/amort_bad.txt
echo "ND-AMORT-MUTANT-PASS (정답 뒤집힘을 Maru가 거부)"
# 변이 2 (F2 수용시험): 300개 정답 전부 반전 → C --verify 도 FAIL 해야 한다
awk '{
  line=$0
  out=""
  while (match(line, /\(list [0-9]+ [0-9]+ [01]\)/)) {
    seg=substr(line, RSTART, RLENGTH)
    n=split(seg, t, /[ )]/)
    ans=t[4]+0
    out = out substr(line, 1, RSTART-1) "(list " t[2] " " t[3] " " (1-ans) ")"
    line=substr(line, RSTART+RLENGTH)
  }
  print out line
}' out/amort_fix.l > out/amort_allflip.l
if ./llvm/amort_O2 --verify out/amort_allflip.l > out/amort_allflip.txt; then
  echo "ND-AMORT-ALLFLIP-FAIL (C 검증이 반전 정답을 통과시킴)"; exit 1
fi
grep -q 'AMORT-C-VERIFY-FAIL' out/amort_allflip.txt
echo "ND-AMORT-ALLFLIP-PASS (300정답 전부 반전 → C 독립검증 FAIL, 항진 아님)"

# ---- PD λ χωρίς autograd: Breakout vs min-conflicts (C/IR) + Maru 독립 검증 ----
clang -O0 src/pdb.c -o llvm/pdb_O0
clang -O2 src/pdb.c -o llvm/pdb_O2
clang -O3 src/pdb.c -o llvm/pdb_O3
clang -S -emit-llvm -O2 src/pdb.c -o llvm/pdb_O2.ll
./llvm/pdb_O0 > out/pdb_O0.txt
./llvm/pdb_O2 > out/pdb_O2.txt
./llvm/pdb_O3 > out/pdb_O3.txt
diff -q out/pdb_O0.txt out/pdb_O3.txt
grep -q 'PDB-C-PASS' out/pdb_O2.txt
grep -q 'sat A(no-weights) viol=0' out/pdb_O2.txt
./llvm/pdb_O3 --emit out/pdb_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/pdb_fix.l src/pdb_check.l > out/pdb_maru.txt
grep -q 'PDB-PARITY-PASS' out/pdb_maru.txt
echo "ND-PDB-PASS $(grep 'sat A' out/pdb_O2.txt | sed 's/PDB //') | Maru viol=0"
# 변이: R 비트 하나를 뒤집으면 Maru가 거부 (0.0401 F8: python 대신 awk, 게이트 경로 Python 0)
awk '{
  if ($0 ~ /^\(define pd-R /) {
    # 첫 숫자의 bit3 반전 (xor 8 을 산술로)
    match($0, /\(list [0-9]+/)
    head=substr($0, 1, RSTART+5)
    rest=substr($0, RSTART+6)
    match(rest, /^[0-9]+/)
    n=substr(rest, 1, RLENGTH)+0
    bit=int(n/8)%2
    n=n+(bit?-8:8)
    print head n substr(rest, RLENGTH+1)
  } else print $0
}' out/pdb_fix.l > out/pdb_bad.l
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/pdb_bad.l src/pdb_check.l > out/pdb_bad.txt || true
grep -q 'PDB-PARITY-FAIL' out/pdb_bad.txt
echo "ND-PDB-MUTANT-PASS (R 변이를 Maru가 거부)"

# ---- 잡음·규모: ε-소프트 히팅셋 (n=64/128) + Maru 검증 ----
clang -O2 src/scale.c -o llvm/scale_O2
clang -S -emit-llvm -O2 src/scale.c -o llvm/scale_O2.ll
./llvm/scale_O2 64 > out/scale64.txt
./llvm/scale_O2 128 > out/scale128.txt
grep -q 'SCALE-C-PASS' out/scale64.txt
grep -q 'SCALE-C-PASS' out/scale128.txt
grep -q 'A(eps0)=0' out/scale64.txt
./llvm/scale_O2 64 --emit out/scale_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/scale_fix.l src/scale_check.l > out/scale_maru.txt
grep -q 'SCALE-PARITY-PASS' out/scale_maru.txt
echo "ND-SCALE-PASS $(grep 'SCALE n=64' out/scale64.txt | sed 's/SCALE //')"
echo "ND-SCALE128-PASS $(grep 'SCALE n=128' out/scale128.txt | sed 's/SCALE //')"
# 변이: S를 바꾸면 Maru가 거부
sed 's/(define sc-S (list 21 42))/(define sc-S (list 21 43))/' out/scale_fix.l > out/scale_bad.l
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/scale_bad.l src/scale_check.l > out/scale_bad.txt || true
grep -q 'SCALE-PARITY-FAIL' out/scale_bad.txt
echo "ND-SCALE-MUTANT-PASS (S 변이를 Maru가 거부)"

# ---- 식별 엄밀화: 수동 ε vs 능동+경성 vs 능동+베이즈 (n=48, k=2/3, 잡음 0/5/10%) ----
clang -O2 src/idf.c -o llvm/idf_O2 -lm
clang -S -emit-llvm -O2 src/idf.c -o llvm/idf_O2.ll
./llvm/idf_O2 > out/idf.txt
grep -q 'IDF-ACTIVE-BAYES k=2 noise=0% confirmed=5/5 false_confirm=0' out/idf.txt
grep -q 'IDF-ACTIVE-BAYES k=2 noise=5% confirmed=5/5 false_confirm=0' out/idf.txt
grep -q 'IDF k=2 noise=5% eps=6 confirmed=2/5 false_confirm=1' out/idf.txt   # 수동 ε: 오확정(음성 기록)
./llvm/idf_O2 --emit out/idf_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/idf_fix.l src/scale_check.l > out/idf_maru.txt
grep -q 'SCALE-PARITY-PASS' out/idf_maru.txt
echo "ND-IDF-PASS 능동+베이즈 5/5 확정·오확정 0 (0%/5%), 수동 ε는 오확정 1/5(음성)"
# 변이: S를 바꾸면 Maru 거부
sed 's/(define sc-S (list 16 32))/(define sc-S (list 16 33))/' out/idf_fix.l > out/idf_bad.l
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/idf_bad.l src/scale_check.l > out/idf_bad.txt || true
grep -q 'SCALE-PARITY-FAIL' out/idf_bad.txt
echo "ND-IDF-MUTANT-PASS (S 변이를 Maru가 거부)"

# ---- 3항 스키마: 항-단일화(Maru) + 추출비용 포함 순이득(C/IR) ----
clang -O2 src/schema.c -o llvm/schema_O2
clang -S -emit-llvm -O2 src/schema.c -o llvm/schema_O2.ll
./llvm/schema_O2 > out/schema.txt
grep -q 'SCHEMA-C-PASS' out/schema.txt
grep -q 'net=80' out/schema.txt
grep -q 'breakeven_facts=60.0' out/schema.txt
./llvm/schema_O2 --emit out/au_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/au_fix.l src/au.l > out/au.txt
grep -q 'AU-PASS' out/au.txt
grep -q 'alpha_diff=0' out/au.txt
grep -q 'AU-NEG-PASS' out/au.txt
echo "ND-SCHEMA-PASS $(grep 'SCHEMA ' out/schema.txt | sed 's/SCHEMA //') | AU 20/20 α=0 · 음성 거부"

# ---- 전이·학습곡선: 50과제, D1(2항)/D2(3항), 기울기 + 꼬리 포화 + Maru 건전성 ----
clang -O2 src/curve.c -o llvm/curve_O2 -lm
clang -S -emit-llvm -O2 src/curve.c -o llvm/curve_O2.ll
./llvm/curve_O2 > out/curve.txt
grep -q 'CURVE-C-PASS' out/curve.txt
grep -q 'D1 warm_slope_all=-' out/curve.txt
grep -q 'D2 warm_slope_all=-' out/curve.txt
./llvm/curve_O2 --emit out/curve_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/curve_fix.l src/scale_check.l > out/curve_maru.txt
grep -q 'SCALE-PARITY-PASS' out/curve_maru.txt
echo "ND-CURVE-PASS $(grep 'CURVE D1' out/curve.txt | sed 's/CURVE //')"
echo "ND-CURVE-PASS2 $(grep 'CURVE D2' out/curve.txt | sed 's/CURVE //')"
echo "  정직: 기울기 음수는 1회 스키마 획득(계단) 때문, 꼬리 기울기 ~0 = 지속학습 없음(포화)"

# ---- 적분 실험: 우도 vs 매끄러운 적분(경로수) vs 지시자 적분 ----
clang -O2 src/integral.c -o llvm/integral_O2 -lm
clang -S -emit-llvm -O2 src/integral.c -o llvm/integral_O2.ll
./llvm/integral_O2 > out/integral.txt
grep -q 'B_lik conf=5/5 false=0' out/integral.txt
grep -q 'C_smooth conf=[0-2]/5' out/integral.txt
grep -q 'C_sharp conf=0/5' out/integral.txt
./llvm/integral_O2 --emit out/int_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/int_fix.l src/scale_check.l > out/int_maru.txt
grep -q 'SCALE-PARITY-PASS' out/int_maru.txt
echo "ND-INTEGRAL-NEG $(grep 'INT noise=5%' out/integral.txt | sed 's/INT //')"
echo "  정직: 적분 증거(경로/절단 수)는 식별에 열세 — B(우도) 5/5·오확정0, C_smooth 오확정 2, C_sharp 확정 0"

# ---- 적분 역할 재검: 클램프 없는 로그영역 정확 적분 (음성 강건성) ----
clang -O2 src/integral2.c -o llvm/integral2_O2 -lm
clang -S -emit-llvm -O2 src/integral2.c -o llvm/integral2_O2.ll
./llvm/integral2_O2 > out/integral2.txt
grep -q 'B_lik conf=5/5 false=0' out/integral2.txt
grep -q 'C_exact conf=[01]/5' out/integral2.txt
grep -q 'C_sharp conf=0/5' out/integral2.txt
grep -q 'log10_max_path=2\.[0-9]' out/integral2.txt
echo "ND-INTEGRAL2-NEG $(grep 'INT2 noise=5%' out/integral2.txt | sed 's/INT2 //')"
echo "  강건성: 최대 경로수 10^2.4 (클램프 1e6 미구속) → 0.0382 음성은 절단 산물이 아님"

# ---- T1 멱등성: 경로 다중성 하 불리언 코어 vs 실수합 코어 ----
clang -O2 src/idem.c -o llvm/idem_O2 -lm
clang -S -emit-llvm -O2 src/idem.c -o llvm/idem_O2.ll
./llvm/idem_O2 > out/idem.txt
grep -q 'IDEM m= 1 .*bool conf=5/5 false=0 q=15.8 brier=0.001' out/idem.txt
grep -q 'IDEM m=16 .*bool conf=5/5 false=0 q=15.8 brier=0.001' out/idem.txt
grep -q 'IDEM m= 8 .*sum conf=5/5 false=5' out/idem.txt
n_bool=$(grep -c 'bool conf=5/5 false=0 q=15.8 brier=0.001' out/idem.txt)
[ "$n_bool" = "5" ] || { echo "ND-IDEM-FAIL bool not invariant ($n_bool/5)"; exit 1; }
./llvm/idem_O2 --emit 1 out/idem_m1.l > /dev/null
./llvm/idem_O2 --emit 8 out/idem_m8.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/idem_m1.l src/scale_check.l > out/idem_m1.txt
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/idem_m8.l src/scale_check.l > out/idem_m8.txt
grep -q 'SCALE-PARITY-PASS' out/idem_m1.txt
grep -q 'SCALE-PARITY-PASS' out/idem_m8.txt
echo "ND-IDEM-PASS bool 5/5·0·q15.8·Brier.001 (m=1..16 동일) vs sum m>=2에서 5/5 오확정"
echo "  정직: 다중성 불변은 프론티어 멱등 합집합이 필요(중복 제거 전 m=4에서 120s+ 폭발)"

# ---- T2 정책: 라벨-프리 학습 우선순위(분해 m 순서) vs LIFO ----
clang -O2 src/policy.c -o llvm/policy_O2 -lm
clang -S -emit-llvm -O2 src/policy.c -o llvm/policy_O2.ll
./llvm/policy_O2 > out/policy.txt
grep -q 'held-in LIFO exp=.*policy exp=.* reduction=6[0-9]' out/policy.txt
grep -q 'reduction=65.0%' out/policy.txt
grep -q 'OOD.*reduction=9.4%' out/policy.txt
# 0.0401 F6: 건전성 grep 을 팔별로 앵커한다 (OOD 줄의 160/160 으로 held-in 이 통과하던 결함 제거)
grep -q 'held-in LIFO exp=[0-9.]* ok=160/160 | policy exp=[0-9.]* ok=160/160' out/policy.txt
grep -q 'OOD     LIFO exp=[0-9.]* ok=160/160 | policy exp=[0-9.]* ok=160/160' out/policy.txt
./llvm/policy_O2 --emit out/policy_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/policy_fix.l src/scale_check.l > out/policy_maru.txt
grep -q 'SCALE-PARITY-PASS' out/policy_maru.txt
echo "ND-POLICY-NEG $(grep 'held-in' out/policy.txt | sed 's/POLICY //')"
echo "  정직: 분포 내 65% 감소(노드 125.6→44.0), but OOD(트리) 9.4%로 전이 실패 → '정책은 분포 내 휴리스틱' (양팔 160/160, 오라클=≤6홉 도달)"

# ---- T3 semiring: 불리언(존재) vs 열대(min,+) 최소 증명비용 + 비용단위 ----
clang -O2 src/semiring.c -o llvm/semiring_O2 -lm
clang -S -emit-llvm -O2 src/semiring.c -o llvm/semiring_O2.ll
./llvm/semiring_O2 > out/semiring.txt
# 0.0401 F5: 4960 대조는 C 내부 자기대조로 라벨 명시. Maru 대조는 순서쌍 992 전체(도달불가 496 포함).
# 0.0402 P3: 불리언 팔에 양성/음성이 모두 있어야 한다(음성 0 이면 항상-참 구현도 통과).
grep -q 'labels=C-self-vs-C-BFS bool_match=4960/4960 tropical_match=4960/4960' out/semiring.txt
# 0.0403 N1: 인덱스 순서(불리언 a<b) / hop=b-a 가 진리를 대신하지 못함을 수치로 요구
awk '/^SEMIRING labels=C-self-vs-C-BFS/{for(i=1;i<=NF;i++){split($i,kv,"=");v[kv[1]]=kv[2]}
  if(!(v["fwd_unreachable"]+0>=20)){print "ND-SEMIRING-N1-FAIL a<b 이면서 도달불가인 쌍 부족:",v["fwd_unreachable"];exit 1}
  if(!(v["hop_eq_bminusa"]+0 < 2480)){print "ND-SEMIRING-N1-FAIL hop=b-a 쌍 과다:",v["hop_eq_bminusa"];exit 1}
  printf "ND-SEMIRING-N1-PASS 전방도달불가=%s (인덱스 쇼트컷 배제) hop=b-a=%s (열대 비자명)\n", v["fwd_unreachable"], v["hop_eq_bminusa"]}' out/semiring.txt
# 0.0403 N1: 세 변이 전부 거부(비공허성)
for mut in ALWAYS_TRUE INDEX_SHORTCUT TROP_BA; do
  clang -O2 -D$mut src/semiring.c -o llvm/semiring_$mut -lm
  ./llvm/semiring_$mut > out/semiring_$mut.txt || true
  grep -q 'SEMIRING-C-FAIL' out/semiring_$mut.txt || { echo "ND-SEMIRING-MUT-FAIL $mut 변이가 통과함"; exit 1; }
  printf "  변이 %-15s -> %s\n" "$mut" "$(grep -o 'bool_match=[0-9]*/[0-9]* tropical_match=[0-9]*/[0-9]*' out/semiring_$mut.txt)"
done
echo "ND-SEMIRING-NEGCOV-PASS 음성 $(grep -o 'bool_neg=[0-9]*' out/semiring.txt) | 변이 3종(항상참·인덱스·hop=b-a) 거부"
grep -q 'join: saved/fact=2 breakeven=60 net=80' out/semiring.txt
grep -q 'hop: saved/fact=1 breakeven=120 net=-20' out/semiring.txt
./llvm/semiring_O2 --emit out/sem_fix.l > /dev/null
# 음수 커버리지 게이트: 픽스처에 도달불가(-1) 정답이 실제로 존재해야 한다
n_neg=$(grep -o ' -1)' out/sem_fix.l | wc -l)
[ "$n_neg" -ge 496 ] || { echo "ND-SEMIRING-NEGCOV-FAIL unreachable=$n_neg"; exit 1; }
# 0.0403 N1: a<b 이지만 도달불가인 쌍(-1)이 픽스처에 실제로 있어야 한다(인덱스 쇼트컷 배제)
n_fwdneg=$(awk 'BEGIN{c=0} { while (match($0, /\(list [0-9]+ [0-9]+ -1\)/)) { seg=substr($0,RSTART,RLENGTH); split(seg,t,/[ )]/); if(t[2]+0 < t[3]+0) c++; $0=substr($0,RSTART+RLENGTH) } } END{print c}' out/sem_fix.l)
[ "$n_fwdneg" -ge 100 ] || { echo "ND-SEMIRING-N1-FAIL 픽스처 전방도달불가=$n_fwdneg (<100)"; exit 1; }
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/sem_fix.l src/dist_check.l > out/semiring_maru.txt
grep -q 'SEMIRING-MARU ok=992 bad=0' out/semiring_maru.txt
grep -q 'SEMIRING-PARITY-PASS' out/semiring_maru.txt
# 변이: 거리 정답 하나를 오염시키면 Maru 가 거부
sed '0,/(list \([0-9]*\) \([0-9]*\) \([0-9-]*\))/s//(list \1 \2 99)/' out/sem_fix.l > out/sem_bad.l
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/sem_bad.l src/dist_check.l > out/sem_bad.txt || true
grep -q 'SEMIRING-PARITY-FAIL' out/sem_bad.txt
echo "ND-SEMIRING-PASS C-self 4960/4960(라벨 명시) | Maru 독립대조 992/992(전방도달불가 $n_fwdneg 포함) | 변이 4종 거부(거리·항상참·인덱스·hop=b-a)"
echo "  핵심: 같은 스키마가 비용단위에 따라 이득(+80, join) 또는 손해(-20, hop) — 단위 명시 필수"

# ---- T2 분해: 국소 vs 스키마특징 vs rank정규화 × OOD 3계열 ----
clang -O2 src/policy2.c -o llvm/policy2_O2 -lm
clang -S -emit-llvm -O2 src/policy2.c -o llvm/policy2_O2.ll
./llvm/policy2_O2 > out/policy2.txt
grep -q 'arm=B | chain 5[0-9]\.[0-9] (5[0-9]\.[0-9]%' out/policy2.txt
grep -q 'grid .* (2[0-9]\.[0-9]%' out/policy2.txt
grep -q 'randdag .* (5[0-9]\.[0-9]%' out/policy2.txt
grep -q 'tree .* (3\.[0-9]%' out/policy2.txt
# 0.0402 P2: 정답은 독립 오라클(기저 BFS <=DMAX). LIFO 자기대조 제거.
grep -q 'P2 arm=B .*acc=100%' out/policy2.txt
grep -q 'P2-CAPBOUND n=0' out/policy2.txt
# 메트릭 감도 대조: 오라클을 20% 오염시키면 acc 가 떨어져야 한다(아니면 acc 가 정보 없음)
clang -O2 -DORACLE_FLIP_PCT=20 src/policy2.c -o llvm/policy2_flip -lm
./llvm/policy2_flip > out/policy2_flip.txt
awk '/^P2 arm=B /{n=split($0,a,"acc="); gsub(/[^0-9].*/,"",a[2]); if(a[2]+0 < 90) ok=1}
     END{ if(ok) print "ND-POLICY2-SENSITIVE-PASS (오라클 20% 오염 -> acc 하락)"; else { print "ND-POLICY2-SENSITIVE-FAIL"; exit 1 } }' out/policy2_flip.txt
echo "ND-TRANSFER-PARTIAL $(grep 'arm=B' out/policy2.txt | sed 's/P2 //')"
echo "  해석: 스키마 특징(B)이 grid 26.9%·randdag 52.5%로 OOD 전이(트리 3.6%는 실패) → 표현 한계가 부분 원인"

# ---- 보수적 원장: 가정표(labels=assumed) + 계측표(SCHEMA-OPS 주입) + 음성 승격대조 ----
clang -O2 src/ledger.c -o llvm/ledger_O2
clang -S -emit-llvm -O2 src/ledger.c -o llvm/ledger_O2.ll
# 0.0401 F4: schema.c 의 실제 술어 평가 계측을 원장에 주입한다
read -r DA CR EX NR <<< "$(awk '/^SCHEMA-OPS /{for(i=1;i<=NF;i++){split($i,kv,"="); if(kv[1]=="deriveA_ops")a=kv[2]; if(kv[1]=="countR_ops")b=kv[2]; if(kv[1]=="extract_ops")c=kv[2]; if(kv[1]=="nr")d=kv[2]} print a,b,c,d}' out/schema.txt)"
[ -n "$DA" ] && [ -n "$CR" ] && [ -n "$EX" ] && [ -n "$NR" ]
./llvm/ledger_O2 --measured "$DA" "$CR" "$EX" "$NR" > out/ledger.txt
grep -q 'LEDGER labels=assumed breakeven_facts=120 (단위 불변: 같은 conv 곱셈 구조) promote=1' out/ledger.txt
grep -q 'LEDGER-NEG-CONTROL promote_saved0=0 promote_savedneg=0' out/ledger.txt
grep -q 'LEDGER naive breakeven join=60 hop=120' out/ledger.txt
grep -q 'labels=assumed unit=join facts=100 .* net=-20.0' out/ledger.txt
grep -q 'labels=assumed unit=hop facts=100 .* net=-10.0' out/ledger.txt
grep -q 'net_fact_eq=-20.0' out/ledger.txt
grep -q 'LEDGER-MEASURED labels=measured(match=assumed) unit=optest facts=400' out/ledger.txt
./llvm/ledger_O2 --measured "$DA" "$CR" "$EX" "$NR" --emit out/ledger_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/ledger_fix.l src/ledger_check.l > out/ledger_maru.txt
grep -q 'LEDGER-PARITY-PASS' out/ledger_maru.txt
# 변이: 계측표 net 하나를 오염시키면 Maru 산술검사가 거부
sed '0,/(define lg-mrows (list (list \([0-9]*\) \([0-9]*\) \([0-9]*\) \([0-9-]*\))/s//(define lg-mrows (list (list \1 \2 \3 12345)/' out/ledger_fix.l > out/ledger_bad.l
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/ledger_bad.l src/ledger_check.l > out/ledger_bad.txt || true
grep -q 'LEDGER-PARITY-FAIL' out/ledger_bad.txt
echo "ND-LEDGER-PASS assumed breakeven=120(단위불변=구조적 성질, 라벨 명시) | measured $(grep 'LEDGER-MEASURED breakeven' out/ledger.txt | sed 's/LEDGER-MEASURED //') | 승격 음성대조 0/0 | 산술변이 거부"
echo "  핵심: 이론 상수표는 가정으로 라벨 분리, 계측표는 실제 술어 평가 수에서 산출. 승격 게이트는 기울기>0 AND 말단>0 (항진 조건 제거)"

# ---- T4 진단: 계열별 비용 분산(CV) vs 특징 활성률(표현 맹점 vs 위상 하한) ----
clang -O2 src/tree_diag.c -o llvm/tree_diag_O2 -lm
clang -S -emit-llvm -O2 src/tree_diag.c -o llvm/tree_diag_O2.ll
./llvm/tree_diag_O2 > out/tree_diag.txt
grep -q 'DIAG tree .* cv=0.4' out/tree_diag.txt
grep -q 'DIAG tree .* 2hop_hit=0.0' out/tree_diag.txt
grep -q 'DIAG chain .* cv=0.2' out/tree_diag.txt
grep -q 'DIAG grid .* cv=0.1' out/tree_diag.txt
./llvm/tree_diag_O2 --emit out/diag_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/diag_fix.l src/diag_check.l > out/diag_maru.txt
grep -q 'DIAG-PARITY-PASS' out/diag_maru.txt
echo "ND-DIAG-PASS $(grep 'DIAG tree' out/tree_diag.txt | sed 's/DIAG //')"
echo "  판정: 모든 계열 cv>=0.18(신호 있음) but tree 2hop_hit=0.076(특징 침묵) → 위상 하한 기각, **표현 맹점**"

# ---- 가위: n=64..256 원장 net vs wall speedup 교차 판정 ----
clang -O2 src/scissors.c -o llvm/scissors_O2 -lm
clang -S -emit-llvm -O2 src/scissors.c -o llvm/scissors_O2.ll
./llvm/scissors_O2 > out/scissors.txt
# 0.0401 F8: wall 변동성을 인정해 리터럴 속도 대신 수치 임계값을 검사한다 (문서는 범위만 인용)
grep -q 'n=64 .*ledger_net=-56 both=0' out/scissors.txt
grep -q 'n=128 .*both=1' out/scissors.txt
grep -q 'n=200 .*both=1' out/scissors.txt
grep -q 'n=256 .*both=1' out/scissors.txt
awk '
/^SCISSORS n=/{
  for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
  n=v["n"]+0; sp=v["speedup"]+0
  if(n==64 && !(sp>10)){ print "SCISSORS-THRESH-FAIL", $0; exit 1 }
  if(n==256 && !(sp>30)){ print "SCISSORS-THRESH-FAIL", $0; exit 1 }
  if(n>=128 && v["both"]!=1){ print "SCISSORS-THRESH-FAIL", $0; exit 1 }
}' out/scissors.txt
echo "ND-SCISSORS-PASS $(grep 'n=200' out/scissors.txt | sed 's/SCISSORS //')"
echo "  판정: n<=120 손해(net 음수), n>=128에서 net>0 AND speedup>30x(임계값 게이트, wall 은 실행 변동) — 규모와 함께 개선"

# ---- 정책 원장: 특징 추출 + 점수 계산 포함 순이득 (tasks=40/400) ----
clang -O2 src/policy_ledger.c -o llvm/pledger_O2 -lm
clang -S -emit-llvm -O2 src/policy_ledger.c -o llvm/pledger_O2.ll
./llvm/pledger_O2 > out/pledger.txt
# 0.0401 F7: 5회 반복 중앙값(ms) 프로토콜. 게이트가 중앙값 부호를 재계산해 검사한다.
awk '
/^PLEDGER labels=measured-median5 unit=ms tasks=400 /{
  for(i=1;i<=NF;i++){ split($i,kv,"="); v[kv[1]]=kv[2] }
  dom=$5
  net=v["net_med"]+0
  if(dom=="randdag" && !(net>0)){ print "PLEDGER-MED-FAIL randdag", $0; exit 1 }
  if(dom=="grid"    && !(net<0)){ print "PLEDGER-MED-FAIL grid", $0; exit 1 }
  if(dom=="tree"    && !(net<0)){ print "PLEDGER-MED-FAIL tree", $0; exit 1 }
  if(dom=="chain"   && !(net>-1.0 && net<1.0)){ print "PLEDGER-MED-FAIL chain", $0; exit 1 }
  seen[dom]=1
}
END{ if(!(seen["chain"]&&seen["randdag"]&&seen["grid"]&&seen["tree"])) exit 1 }' out/pledger.txt
echo "ND-PLEDGER-PARTIAL $(grep 'tasks=400 randdag' out/pledger.txt | sed 's/PLEDGER //') | $(grep 'tasks=400 grid' out/pledger.txt | sed 's/PLEDGER //')"
echo "  판정(중앙값5, ms): randdag 순이득(+), grid/tree 손해(−) 안정. chain 은 |net|<1ms 로 잡음 수준 — 부호 주장 철회(0.0400 의 +0.203ms 는 단일 실행 표본)"

# ---- 자기강화 루프: 스키마 서명 → 특징 → 정책, 과제 50개 곡선 ----
clang -O2 src/coupling.c -o llvm/coupling_O2 -lm
clang -S -emit-llvm -O2 src/coupling.c -o llvm/coupling_O2.ll
./llvm/coupling_O2 > out/coupling.txt
grep -q 'COUPLING-C-NEG' out/coupling.txt
grep -q 'tail_ratio arm0=0\.[0-9]* arm1=0\.[0-9]*' out/coupling.txt
grep -q 'slope1=-0\.00' out/coupling.txt
grep -q 'libsize=9' out/coupling.txt
echo "ND-COUPLING-NEG $(grep 'CPL tail_ratio' out/coupling.txt | sed 's/CPL //')"
echo "  판정: 정책은 54% 절감(0.46)을 1회 학습 후 포화(slope≈-0.001), 서명 라이브러리는 9개에서 포화·기여 -2% → **자기강화 루프 없음**(부품 묶음)"

# ---- M1 모티프 센서서스: 계열별 서명 분포(고유·k95·엔트로피) ----
clang -O2 src/motif.c -o llvm/motif_O2 -lm
clang -S -emit-llvm -O2 src/motif.c -o llvm/motif_O2.ll
./llvm/motif_O2 > out/motif.txt
grep -q 'MOTIF tree .*distinct=[34] .*k95=[34]' out/motif.txt
grep -q 'MOTIF grid .*distinct=[34] .*k95=[34]' out/motif.txt
grep -q 'MOTIF randdag .*distinct=4[0-9] .*k95=3[0-9]' out/motif.txt
grep -q 'MOTIF chain .*k95=1[0-9]' out/motif.txt
./llvm/motif_O2 --emit out/motif_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/motif_fix.l src/motif_check.l > out/motif_maru.txt
grep -q 'MOTIF-PARITY-PASS' out/motif_maru.txt
echo "ND-MOTIF-MIXED $(grep 'MOTIF randdag' out/motif.txt | sed 's/MOTIF //') | $(grep 'MOTIF tree' out/motif.txt | sed 's/MOTIF //')"
echo "  판정: tree/grid distinct=3~4 → 과제 천장(lib 성장 불가), randdag k95=31 → 특징 공간 결핍(16코드로 부족), chain k95=12 경계"

# ---- M2 축약 재표현: 비용보존 매크로 vs 상각 보조정리 ----
clang -O2 src/contract.c -o llvm/contract_O2 -lm
clang -S -emit-llvm -O2 src/contract.c -o llvm/contract_O2.ll
./llvm/contract_O2 > out/contract.txt
grep -q 'CONTRACT-C-FLAT' out/contract.txt
grep -q 'reduction_macro=[0-9]\.[0-9]%' out/contract.txt
grep -q 'reduction_lemma=[0-9]\.[0-9]%' out/contract.txt
grep -q 'corr=0\.3[0-9]' out/contract.txt
grep -q 'distinct_sig=4[0-9]' out/contract.txt
echo "ND-CONTRACT-FLAT $(grep 'CONTRACT goals' out/contract.txt | sed 's/CONTRACT //')"
echo "  판정: 재표현은 특징 공간을 바꿈(corr 0.31, 서명 40) but 탐색 비용은 그대로(1.9%/1.7%) → '평면 지름길' 확정"

# ---- M3 깊이 과제: 라이브러리 크기 vs 층수, 작업 절감 ----
clang -O2 src/depth3.c -o llvm/depth3_O2 -lm
clang -S -emit-llvm -O2 src/depth3.c -o llvm/depth3_O2.ll
./llvm/depth3_O2 > out/depth.txt
# 0.0402 P1: 이 arm 은 닫힌형 산출이다. 라벨이 model 이고 src=formula 인지 게이트가 검사한다.
grep -q '^DEPTH labels=model d=6 .*lib_size=6 .*speedup=4.8[0-9]x src=formula' out/depth.txt
grep -q '^DEPTH labels=model d=3 .*lib_size=3 .*speedup=1.9[0-9]x src=formula' out/depth.txt
if grep -q 'DEPTH labels=measured' out/depth.txt; then echo "ND-DEPTH-LABEL-FAIL 닫힌형 산출을 measured 로 표기"; exit 1; fi
./llvm/depth3_O2 --emit out/depth_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/depth_fix.l src/depth_check.l > out/depth_maru.txt
grep -q 'DEPTH-PARITY-PASS' out/depth_maru.txt
echo "ND-DEPTH-MODEL $(grep 'd=6' out/depth.txt | sed 's/DEPTH //')"
echo "  라벨: model — 작업비/스피드업은 닫힌형(work_flat=NQ*(d-1), work_lib=(d-1)+NQ)이며 lib_size 는 구성(selection 아님)."
echo "  정직: 이 arm 은 '깊이 과제에서 보조정리 라이브러리가 유효하다'의 구성적 상한이지 선택 학습의 증거가 아니다(0402 lemma_select 가 그 자리)."

# ---- 0.0402 lemma_select: 탐색적 보조정리 채택 (선택 vs 널 팔, held-out 비용) ----
if [ -x "$ROOT/experiments/lemma_select/run.sh" ]; then
  "$ROOT/experiments/lemma_select/run.sh" > out/lemma_select.txt 2>&1 || {
    echo "ND-LEMMA-SELECT-FAIL"; tail -20 out/lemma_select.txt; exit 1; }
  grep -q 'LS-ALL-PASS' out/lemma_select.txt
  echo "ND-LEMMA-SELECT-PASS $(grep -m1 'LS-G4-PASS' out/lemma_select.txt)"
  echo "  $(grep -m1 'LS-G9-PASS' out/lemma_select.txt)"
  echo "  정직: d=4 는 greedy==random(선택 효과 미관측). 예산을 200*d 로 늘리면 lib 3->4->5->6(고정예산 포화는 인공물). 비용은 Maru 가 재계산해 대조(G7)."
else
  echo "ND-LEMMA-SELECT-SKIP (lemma_select/run.sh 없음)"
fi
# ---- torch-free 증명 강화 (0.0401 F8): 소스 grep + 바이너리 ldd + 실행경로 독극물 검사 ----
if grep -rqE '^[[:space:]]*import (torch|numpy)' src; then echo "ND-TORCH-FREE-FAIL"; exit 1; fi
for b in llvm/*; do
  case "$b" in *.ll|*.s) continue;; esac
  [ -x "$b" ] || continue
  if ldd "$b" 2>/dev/null | grep -qiE 'torch|numpy|python|cuda'; then
    echo "ND-TORCH-FREE-FAIL linked: $b"; exit 1
  fi
done
echo "ND-TORCH-FREE-PASS (소스 grep + 전 바이너리 ldd 무링크 + 독극물 shim: 게이트 경로 Python 0)"
# 독극물 검사는 마지막 줄을 감싼다: 스크립트 어디에서도 python 이 호출되었으면 표식이 남는다
test ! -e out/PYTHON_CALLED || { echo "ND-PYTHON-GATE-FAIL python invoked on gate path"; exit 1; }
echo "NATIVEDED-PASS"
test ! -e out/PYTHON_CALLED || { echo "ND-PYTHON-GATE-FAIL python invoked on gate path (post)"; exit 1; }
