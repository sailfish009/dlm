#!/usr/bin/env bash
# E2 — 가산 문맥(residual stream 유추) vs 스코프 문맥: 건전성 + 재사용.
#
# 킬/판정 규칙(결과 확인 전 등록):
#   K1  무라벨 가산 문맥(additive)의 unsound >= 1  → residual 유추는 provenance 없이는 불건전
#   K2  labeled 문맥이 unsound 0 이고 work < scoped work → "라벨 달린 가산"은 재사용 이득 + 건전
#   K3  검사기 비공허성: mutant(해제 필터 누락)에서 unsound >= 1, 커널은 독립 오라클과 일치
set -euo pipefail
cd "$(dirname "$0")"
BIN="${BIN:-bin}"; OUT="${OUT:-out}"; mkdir -p "$BIN" "$OUT"

for O in 0 2 3; do
  clang -O$O -Wall src/ctx.c -o "$BIN/ctx_O$O"
  "$BIN/ctx_O$O" > "$OUT/e2_O$O.txt" 2>&1 || { echo "E2-FAIL O$O 실행 실패"; tail -5 "$OUT/e2_O$O.txt"; exit 1; }
  "$BIN/ctx_O$O" --distinct > "$OUT/e2_distinct_O$O.txt" 2>&1 || { echo "E2-FAIL O$O distinct 실패"; exit 1; }
done
cmp -s "$OUT/e2_distinct_O0.txt" "$OUT/e2_distinct_O2.txt" || { echo "E2-FAIL distinct O0/O2 불일치"; exit 1; }
cmp -s $OUT/e2_O0.txt $OUT/e2_O2.txt || { echo "E2-FAIL O0/O2 출력 불일치"; diff $OUT/e2_O0.txt $OUT/e2_O2.txt | head; exit 1; }
cmp -s $OUT/e2_O0.txt $OUT/e2_O3.txt || { echo "E2-FAIL O0/O3 출력 불일치"; exit 1; }
echo "E2-SUBSTRATE-PASS O0/O2/O3 출력 동일"

cp $OUT/e2_O2.txt $OUT/e2.txt
grep -q 'E2-KERNEL-AGREE' $OUT/e2.txt || { echo "E2-FAIL 커널/오라클 불일치"; exit 1; }
echo "$(grep -m1 'E2-KERNEL-AGREE' $OUT/e2.txt)"

grep -q 'E2-PASS' $OUT/e2.txt || { echo "E2-FAIL 정책 게이트"; grep -E 'E2-(FAIL|POLICY)' $OUT/e2.txt; exit 1; }

SC=$(awk '$1=="E2-POLICY" && $2=="scoped" {for(i=3;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]} print v["unsound"], v["work"]}' $OUT/e2.txt)
AD=$(awk '$1=="E2-POLICY" && $2=="additive" {for(i=3;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]} print v["unsound"], v["work"]}' $OUT/e2.txt)
LB=$(awk '$1=="E2-POLICY" && $2=="labeled" {for(i=3;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]} print v["unsound"], v["work"]}' $OUT/e2.txt)
read -r SC_U SC_W <<<"$SC"; read -r AD_U AD_W <<<"$AD"; read -r LB_U LB_W <<<"$LB"
[ "$SC_U" = "0" ] || { echo "E2-FAIL scoped 불건전 $SC_U"; exit 1; }
[ "$AD_U" -ge 1 ] || { echo "E2-FAIL additive 누설 0"; exit 1; }
[ "$LB_U" = "0" ] || { echo "E2-FAIL labeled 불건전 $LB_U"; exit 1; }
[ "$LB_W" -lt "$SC_W" ] || { echo "E2-FAIL labeled 재사용 이득 없음 ($LB_W vs $SC_W)"; exit 1; }
echo "E2-KILL1 additive 무라벨 가산 = 불건전 $AD_U 건 (provenance 없이는 residual 유추 불가)"
echo "E2-KILL2 labeled 가산 = 건전 + 작업 $SC_W → $LB_W (절감 $(( (SC_W-LB_W)*100/SC_W ))%)"

# 가정이 서로 다른 변형: 재사용 이득이 사라지고 건전성은 유지되어야 한다(구조 주장의 경계)
grep -q 'E2-PASS-DISTINCT' $OUT/e2_distinct_O2.txt || { echo "E2-FAIL distinct 게이트"; grep -E 'E2-(FAIL|POLICY|WORK)' $OUT/e2_distinct_O2.txt; exit 1; }
DW=$(grep -m1 'E2-WORK' $OUT/e2_distinct_O2.txt)
DU=$(awk '$1=="E2-POLICY" && $2=="labeled" {for(i=3;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]} print v["unsound"]}' $OUT/e2_distinct_O2.txt)
[ "$DU" = "0" ] || { echo "E2-FAIL distinct labeled 불건전 $DU"; exit 1; }
echo "E2-BOUNDARY $(grep -m1 'E2-FIXTURE' $OUT/e2_distinct_O2.txt)"
echo "E2-BOUNDARY $DW (가정이 다르면 labeled=scoped)"
echo "E2-WORK $(grep -m1 'E2-WORK' $OUT/e2.txt)"
echo "E2-DONE"