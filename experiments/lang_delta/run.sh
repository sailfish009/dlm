#!/usr/bin/env bash
# 0409 B — 단일 상태 레코드 위 국소 vs 전역 개정 δ + Maru 영수증 오라클(변이 프로브 포함).
#   K1: touched_local == touched_global 이면 δ=0 → 0411 착수 금지 후보.
#   K2: 영수증 오라클이 누락/중복 변이를 통과하면 오라클 무효(FAIL).
#   K3: local unsound > 0 이면 0411 착수 금지.
set -euo pipefail
cd "$(dirname "$0")"
BIN="${BIN:-bin}"; OUT="${OUT:-out}"; mkdir -p "$BIN" "$OUT"
ROOT=$(cd ../.. && pwd); M="${MARU:-$ROOT/maru-compiler}"

for O in 0 2 3; do
  clang -O$O -Wall src/delta.c -o "$BIN/delta_O$O"
  { "$BIN/delta_O$O"; "$BIN/delta_O$O" --distinct; } > "$OUT/ld_O$O.txt" 2>&1 \
    || { echo "LD-FAIL O$O"; tail -5 "$OUT/ld_O$O.txt"; exit 1; }
done
cmp -s "$OUT/ld_O0.txt" "$OUT/ld_O2.txt" || { echo "LD-FAIL O0/O2 불일치"; exit 1; }
cmp -s "$OUT/ld_O0.txt" "$OUT/ld_O3.txt" || { echo "LD-FAIL O0/O3 불일치"; exit 1; }
cp "$OUT/ld_O2.txt" "$OUT/ld.txt"
echo "LD-SUBSTRATE-PASS O0/O2/O3 출력 동일"

# δ 표
grep -E "^LD-(FIXTURE|TABLE|DELTA|PROV)" "$OUT/ld.txt" | sed 's/^/LD-TABLE /'

# K1/K3 하드 게이트: 조건별로 수치를 강제한다(문자열 존재 검사 아님)
awk '
/^LD-FIXTURE/           {for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}; cond=v["condition"]}
/^LD-TABLE arm=local/   {for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}; L[cond]=v["touched"]; LP[cond]=v["preserved"]; U[cond]=v["unsound"]}
/^LD-TABLE arm=global/  {for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}; G[cond]=v["touched"]; GP[cond]=v["preserved"]; UG[cond]=v["unsound"]}
END { bad=0
      for (c in L) {
        printf "LD-K1 condition=%s local_touched=%d global_touched=%d delta=%d preserved_delta=%d\n",
               c, L[c], G[c], L[c]-G[c], LP[c]-GP[c];
        if (L[c] >= G[c]) { printf "LD-K1-FAIL delta>=0 (%s)\n", c; bad=1 }
        if (U[c] > 0 || UG[c] > 0) { printf "LD-K3-FAIL unsound (%s)\n", c; bad=1 }
      }
      if (LP["shared"] - GP["shared"] <= 0) { printf "LD-K1-FAIL shared preserved_delta<=0\n"; bad=1 }
      exit bad }' "$OUT/ld.txt" || { echo "LD-FAIL K1/K3"; exit 1; }

# ---- Maru 오라클: 양팔 × 2조건 (local/global 모두) ----
"$BIN/delta_O2" --emit-dir "$OUT" > /dev/null
"$BIN/delta_O2" --distinct --emit-dir "$OUT" > /dev/null
for st in shared_local shared_global distinct_local distinct_global; do
  "$M" "$ROOT/src/maru/boot.l" "$OUT/state_$st.l" src/ld_check.l > "$OUT/maru_$st.txt" 2>&1 \
    || { echo "LD-FAIL Maru 오라클 실행($st)"; tail -5 "$OUT/maru_$st.txt"; exit 1; }
  grep -q 'LD-PARITY-PASS' "$OUT/maru_$st.txt" || { echo "LD-FAIL 오라클 불일치($st)"; cat "$OUT/maru_$st.txt"; exit 1; }
  grep -q 'LD-MARU-FIELDS' "$OUT/maru_$st.txt" || { echo "LD-FAIL 필드 검증 누락($st)"; exit 1; }
  echo "LD-MARU-PASS state=$st $(grep -m1 'LD-MARU-FIELDS' "$OUT/maru_$st.txt")"
done

# ---- 변이 2종: 오라클 비공허성 ----
sed '/(RCP/d' "$OUT/state_shared_local.l" > "$OUT/state_mut_drop.l"
"$M" "$ROOT/src/maru/boot.l" "$OUT/state_mut_drop.l" src/ld_check.l > "$OUT/maru_drop.txt" 2>&1 || true
grep -q 'LD-PARITY-FAIL' "$OUT/maru_drop.txt" || { echo "LD-K2-FAIL 영수증 누락 변이 통과"; cat "$OUT/maru_drop.txt"; exit 1; }
echo "LD-MUTATION-REJECT drop $(grep -m1 'LD-MARU ' "$OUT/maru_drop.txt")"

python3 - "$OUT/state_shared_local.l" "$OUT/state_mut_dup.l" <<'PY2'
import sys
src, dst = sys.argv[1], sys.argv[2]
out = []
for ln in open(src).read().splitlines():
    out.append(ln)
    if "(RCP" in ln:
        out.append(ln)
open(dst, "w").write("\n".join(out) + "\n")
PY2
"$M" "$ROOT/src/maru/boot.l" "$OUT/state_mut_dup.l" src/ld_check.l > "$OUT/maru_dup.txt" 2>&1 || true
grep -q 'LD-PARITY-FAIL' "$OUT/maru_dup.txt" || { echo "LD-K2-FAIL 영수증 중복 변이 통과"; cat "$OUT/maru_dup.txt"; exit 1; }
echo "LD-MUTATION-REJECT dup $(grep -m1 'LD-MARU ' "$OUT/maru_dup.txt")"


# ---- K1 게이트 감도 프로브: local 팔을 전역과 동일하게 만든 변이를 주입해 게이트가 FAIL 하는지 ----
TMPD=$(mktemp -d)
sed 's/if (arm == 0) {/if (arm == 0 \&\& 0) {/' src/delta.c > "$TMPD/inert.c"
clang -O2 "$TMPD/inert.c" -o "$TMPD/inert" 2>/dev/null || { echo "LD-FAIL 감도 프로브 빌드"; exit 1; }
"$TMPD/inert" > "$TMPD/out.txt" 2>&1 || true
if awk '
/^LD-FIXTURE/          {for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}; cond=v["condition"]}
/^LD-TABLE arm=local/  {for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}; L[cond]=v["touched"]; LP[cond]=v["preserved"]}
/^LD-TABLE arm=global/ {for(i=1;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]}; G[cond]=v["touched"]; GP[cond]=v["preserved"]}
END { bad=0; for (c in L) if (L[c] >= G[c]) bad=1; if (LP["shared"]-GP["shared"] <= 0) bad=1; exit (bad ? 0 : 1) }' "$TMPD/out.txt"; then
  echo "LD-GATE-SENSITIVE-PASS delta=0 주입 변이를 게이트가 거부"
else
  echo "LD-FAIL 게이트 감도: delta=0 변이가 통과함(게이트 무효)"; cat "$TMPD/out.txt"; exit 1
fi
rm -rf "$TMPD"


# ---- Maru 참 판정 트랩 고정: 정수 0 은 참이다. 구 방식은 미유도 몸체에서 헤드를 오도출한다 ----
"$M" "$ROOT/src/maru/boot.l" src/truthy_probe.l > "$OUT/truthy.txt" 2>&1 \
  || { echo "LD-FAIL truthy 프로브 실행"; cat "$OUT/truthy.txt"; exit 1; }
grep -q 'old_style=DERIVED' "$OUT/truthy.txt" || { echo "LD-FAIL 트랩 재현 실패"; cat "$OUT/truthy.txt"; exit 1; }
grep -q 'new_style=NO' "$OUT/truthy.txt" || { echo "LD-FAIL 신 방식이 오도출"; cat "$OUT/truthy.txt"; exit 1; }
echo "LD-TRUTHY-GUARD-PASS $(grep -m1 'old_style' "$OUT/truthy.txt" | tr -d '\n') / $(grep -m1 'new_style' "$OUT/truthy.txt")"

echo "LD-DONE"
