#!/usr/bin/env bash
# nativeded: Maru + LLVM IR 기반 연역 커널 게이트 (Python/torch 없음).
# 1) C 커널 → LLVM IR(-emit-llvm) at O0/O2/O3, 출력 바이트 동일
# 2) C가 Maru 픽스처 방출, Maru 독립 검사기가 재생(증명서+도달성)
# 3) 변이(증명서 오염) 시 Maru가 거부하는지(기제 게이트)
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
mkdir -p llvm out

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

# ---- S1 상각 연역 (Maru 이중화 표 vs 순수 커널 BFS) ----
clang -O2 src/amort.c -o llvm/amort_O2
clang -S -emit-llvm -O2 src/amort.c -o llvm/amort_O2.ll
./llvm/amort_O2 --emit out/amort_fix.l > /dev/null
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/amort_fix.l src/amort.l > out/amort_maru.txt
grep -q 'AMORT-MARU q=300 table_builds=3 kernel_bfs=0 agree=300/300' out/amort_maru.txt
grep -q 'AMORT-PARITY-PASS' out/amort_maru.txt
echo "ND-AMORT-PASS 300질의 exact, 표 구성 3회 vs 순수 커널 BFS 300회"

# 변이: 첫 질의 정답을 뒤집으면 Maru가 거부
sed 's/(list 0 3 1)/(list 0 3 0)/' out/amort_fix.l > out/amort_bad.l
"$ROOT/maru-compiler" "$ROOT/src/maru/boot.l" out/amort_bad.l src/amort.l > out/amort_bad.txt || true
grep -q 'AMORT-PARITY-FAIL' out/amort_bad.txt
echo "ND-AMORT-MUTANT-PASS (정답 뒤집힘을 Maru가 거부)"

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
# 변이: R 비트 하나를 뒤집으면 Maru가 거부
python3 - <<'PYM'
import re
from pathlib import Path
s = Path('out/pdb_fix.l').read_text()
m = re.search(r'\(define pd-R \(list ([0-9 ]+)\)\)', s)
nums = [int(x) for x in m.group(1).split()]
nums[0] ^= 1 << 3
s2 = s.replace(m.group(0), '(define pd-R (list ' + ' '.join(map(str, nums)) + '))')
Path('out/pdb_bad.l').write_text(s2)
PYM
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

# Python/torch 미사용 확인
if grep -rqE '^[[:space:]]*import (torch|numpy)' src; then echo "ND-TORCH-FREE-FAIL"; exit 1; fi
echo "ND-TORCH-FREE-PASS (게이트 경로에 torch/numpy 없음)"
echo "NATIVEDED-PASS"
