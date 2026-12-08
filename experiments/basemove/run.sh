#!/usr/bin/env bash
# 0.0403-R1 1순위 — 기저 이동(basemove): 고정 관측 하 공리 수정 + 철회 영수증.
# C 커널(유도·탐색·계측) + Maru 독립 검증기(영수증·유지분·O 재계산·가드 의미론·집합 동등성).
# 라벨: 관측은 measured, 의도된 의미는 by construction(문서 명시).
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
M="${MARU:-$ROOT/maru-compiler}"
mkdir -p llvm out

# ---- 기질(substrate): 최적화 수준 불변 + libc 단독 링크 ----
clang -O0 src/basemove.c -o llvm/basemove_O0
clang -O2 src/basemove.c -o llvm/basemove_O2
clang -O3 src/basemove.c -o llvm/basemove_O3
clang -S -emit-llvm -O2 src/basemove.c -o llvm/basemove_O2.ll
./llvm/basemove_O2 > out/bm.txt
for O in O0 O3; do
  ./llvm/basemove_$O > out/bm_$O.txt
  cmp -s out/bm.txt out/bm_$O.txt \
    || { echo "BM-G11-FAIL $O 출력이 O2 와 다르다"; diff out/bm.txt out/bm_$O.txt | head; exit 1; }
done
bad_link="$(ldd llvm/basemove_O2 | sed 's/^[[:space:]]*//' | grep -Ev '^(linux-vdso|libc\.so|/lib64/ld-linux|ld-linux)' || true)"
[ -z "$bad_link" ] || { echo "BM-G11-FAIL libc 외 링크: $bad_link"; exit 1; }
bad_sym="$(nm -D --undefined-only llvm/basemove_O2 | awk '{print $NF}' | sed 's/@.*//' \
  | grep -Ev '^(_|__cxa_finalize|__gmon_start__|_ITM_.*|fclose|fopen|fprintf|fwrite|__libc_start_main|memset|printf|puts|__stack_chk_fail|strcmp|strtol)$' || true)"
[ -z "$bad_sym" ] || { echo "BM-G11-FAIL libc 외 심볼: $bad_sym"; exit 1; }
echo "BM-G11-PASS 기질: O0/O2/O3 출력 바이트 동일, 링크=libc 단독(심볼 화이트리스트)"

./llvm/basemove_O2 --emit out/bm_fix.l > out/bm_emit.txt
"$M" "$ROOT/src/maru/boot.l" out/bm_fix.l src/bm_check.l > out/bm_maru.txt
grep -q 'BM-PARITY-PASS' out/bm_maru.txt

# ---- 공통 파서: BM <arm> <opos> <oneg_viol> <hold> <dl> <sel_ops> <derive_ops> <receipts> <keep>
armval() { awk -v a="$1" -v f="$2" '$1=="BM" && $2==a { print $f }' out/bm.txt; }
num() { echo "$1" | awk -F/ '{print $1}'; }
statval() { awk -v k="$1" '$1=="BM-NULL" { for (i=2;i<=NF;i++) if (index($i, k "=")==1) { split($i,a,"="); print a[2] } }' out/bm.txt; }

G_OPOS="$(armval guard 3)"; G_ONEZ="$(armval guard 4)"; G_HOLD="$(armval guard 5)"
G_DL="$(armval guard 6)";  G_REC="$(armval guard 9)"; G_KEEP="$(armval guard 10)"
X_HOLD="$(armval exception 5)"; X_DL="$(armval exception 6)"
B_HOLD="$(armval base 5)";  B_ONEZ="$(armval base 4)"
S_DL="$(armval split 6)";   S_HOLD="$(armval split 5)"
R_OPOS="$(armval random 3)"; R_HOLD="$(armval random 5)"
T_OPOS="$(armval retract 3)"

# G1 관측 일관성: 모든 O+ 유도, O- 위반 0
[ "$(num "$G_OPOS")" = "86" ] || { echo "BM-G1-FAIL O+ 미충족 $G_OPOS"; exit 1; }
[ "$(num "$G_ONEZ")" = "0" ]  || { echo "BM-G1-FAIL O- 위반 $G_ONEZ"; exit 1; }
echo "BM-G1-PASS 관측 일관성: O+ $G_OPOS, O- 위반 $G_ONEZ (base 는 O- $(num "$B_ONEZ")/34 위반)"

# G2 영수증: 무효화분에 영수증, 유지분 보존, 두 집합이 base 유도를 분할
[ "$G_REC" -gt 0 ] || { echo "BM-G2-FAIL 영수증 없음"; exit 1; }
[ "$G_KEEP" -gt 0 ] || { echo "BM-G2-FAIL 유지분 없음"; exit 1; }
grep -q 'BM-COMPLETE base=201 keep=146/146 receipts=55/55 set_bad=0' out/bm_maru.txt \
  || { echo "BM-G2-FAIL 완전성/집합 동등성 불일치"; grep 'BM-COMPLETE' out/bm_maru.txt; exit 1; }
echo "BM-G2-PASS 영수증 $G_REC + 유지분 $G_KEEP = base 201 (Maru 완전성·집합 동등성 재계산 일치)"

# G3 대조 분리: 공리 수정 vs 예외 테이블 암기 (미관측 쌍에서 갈린다)
[ "$(num "$G_HOLD")" -gt "$(num "$X_HOLD")" ] || { echo "BM-G3-FAIL 수정이 암기와 동률/열세 ($G_HOLD vs $X_HOLD)"; exit 1; }
echo "BM-G3-PASS 미관측: guard $G_HOLD > exception $X_HOLD = base $B_HOLD (암기는 관측만 맞히고 귀결을 못 만든다)"

# G4 DL: 동일 확장의 split 은 DL 이 크고, 암기는 DL 이 폭발한다
[ "$G_DL" -lt "$S_DL" ] || { echo "BM-G4-FAIL DL guard=$G_DL split=$S_DL"; exit 1; }
[ "$G_DL" -lt "$X_DL" ] || { echo "BM-G4-FAIL DL guard=$G_DL exception=$X_DL"; exit 1; }
[ "$(num "$S_HOLD")" = "$(num "$G_HOLD")" ] || { echo "BM-G4-FAIL split/guard 확장 불일치"; exit 1; }
echo "BM-G4-PASS DL: guard $G_DL < split $S_DL (동일 확장 $S_HOLD, 잉여 절 없음) < exception $X_DL"

# G5 널 대조: 비정답 가드 **전체 분포의 평균**보다 우세해야 한다(단일 추첨 1개는 분산이 크다)
NULL_OPOS="$(statval opos_mean)"; NULL_HOLD="$(statval hold_mean)"
[ -n "$NULL_OPOS" ] || { echo "BM-G5-FAIL BM-NULL 없음"; exit 1; }
awk -v a="$(num "$G_OPOS")" -v b="$NULL_OPOS" 'BEGIN{exit !(a>b)}' \
  || { echo "BM-G5-FAIL O+ 가 널 평균 이하 ($(num "$G_OPOS") vs $NULL_OPOS)"; exit 1; }
awk -v a="$(num "$G_HOLD")" -v b="$NULL_HOLD" 'BEGIN{exit !(a>b)}' \
  || { echo "BM-G5-FAIL 미관측이 널 평균 이하 ($(num "$G_HOLD") vs $NULL_HOLD)"; exit 1; }
echo "BM-G5-PASS 널: guard O+ $(num "$G_OPOS") / 미관측 $(num "$G_HOLD") vs 비정답 가드 평균 O+ $NULL_OPOS / $NULL_HOLD (단일 추첨 행 random O+ $(num "$R_OPOS") / $R_HOLD)"

# G6 철회 단독은 실패한다(수정 연산의 필요성)
[ "$(num "$T_OPOS")" = "0" ] || { echo "BM-G6-FAIL 철회 팔이 O+ 를 만족"; exit 1; }
echo "BM-G6-PASS 철회 단독: O+ $(num "$T_OPOS")/86 — 규칙 제거만으로는 불충분, 가드 추가가 필요"

# G7 라벨
grep -q 'labels=measured-obs,intended-by-construction' out/bm.txt || { echo "BM-G7-FAIL 라벨 누락"; exit 1; }
echo "BM-G7-PASS 라벨: 관측=measured, 의도된 의미=by construction (숨은 가드 복원 실험)"

# G8 Maru 독립 검증 + 완전성 + 미관측 재계산
grep -q 'BM-MARU opos=86/86 ominus_ok=34/34 receipts=55/55 keep=146/146 hold=81/81' out/bm_maru.txt \
  || { echo "BM-G8-FAIL Maru 재계산 불일치"; cat out/bm_maru.txt; exit 1; }
echo "BM-G8-PASS Maru 독립 재계산: O+ 86/86, O- 34/34, 영수증 55/55, 유지분 146/146, 미관측 81/81"

# G12 비용 원장 분리: 선택 비용(sel_ops)과 이 팔의 유도 비용(derive_ops)은 별도다.
#      (0.0403 결함: 한 카운터에 두 번 누적해 ops 가 2배로 부풀고 선택 비용은 출력에서 사라졌다)
EDGES=$(( $(num "$(armval base 10)") + $(num "$(armval base 9)") ))
B_DER="$(armval base 8)"; G_DER="$(armval guard 8)"; S_DER="$(armval split 8)"
T_DER="$(armval retract 8)"; X_DER="$(armval exception 8)"
[ "$EDGES" = "201" ] || { echo "BM-G12-FAIL 간선 수 $EDGES"; exit 1; }
[ "$B_DER" = "$EDGES" ]         || { echo "BM-G12-FAIL base 유도 $B_DER != $EDGES"; exit 1; }
[ "$G_DER" = "$((EDGES * 2))" ] || { echo "BM-G12-FAIL guard 유도 $G_DER != $((EDGES * 2))"; exit 1; }
[ "$S_DER" = "$((EDGES * 3))" ] || { echo "BM-G12-FAIL split 유도 $S_DER != $((EDGES * 3))"; exit 1; }
[ "$T_DER" = "$EDGES" ]         || { echo "BM-G12-FAIL retract 유도 $T_DER != $EDGES"; exit 1; }
[ "$X_DER" = "$((EDGES * 2))" ] || { echo "BM-G12-FAIL exception 유도 $X_DER != $((EDGES * 2))"; exit 1; }
SEL_TOTAL="$(awk '$1=="BM-SEL" { for (i=2;i<=NF;i++) if (index($i,"total=")==1) { split($i,a,"="); print a[2] } }' out/bm.txt)"
[ -n "$SEL_TOTAL" ] && [ "$SEL_TOTAL" -gt 0 ] || { echo "BM-G12-FAIL 선택 비용 원장 없음"; exit 1; }
echo "BM-G12-PASS 비용 분리: 유도 ops base=$B_DER guard=$G_DER split=$S_DER (<- 이중 합산이면 3배가 된다), 선택 ops total=$SEL_TOTAL 별도"

# G10 가드 의미론 패리티: 13개 가드 전부에서 C(차수 가드 11,12 포함)와 Maru 가 같은 수를 낸다
./llvm/basemove_O2 --gmap > out/bm_gmap.txt
for g in $(seq 0 12); do
  ./llvm/basemove_O2 --emit "out/bm_g$g.l" --guard "$g" > /dev/null
  if "$M" "$ROOT/src/maru/boot.l" "out/bm_g$g.l" src/bm_check.l > "out/bm_g$g.txt" 2>&1; then :; fi
  want="$(awk -v g="$g" '$1=="BM-GMAP" && $2==g { split($4,b,"/");
           printf "opos=%s ominus_ok=%d/%s hold=%s", $3, b[2]-b[1], b[2], $5 }' out/bm_gmap.txt)"
  got="$(sed -n 's/^BM-MARU opos=\([^ ]*\) ominus_ok=\([^ ]*\) receipts=[^ ]* keep=[^ ]* hold=\([^ ]*\)$/opos=\1 ominus_ok=\2 hold=\3/p' "out/bm_g$g.txt")"
  [ "$want" = "$got" ] || { echo "BM-G10-FAIL g=$g C[$want] != Maru[$got]"; exit 1; }
done
echo "BM-G10-PASS 가드 패리티 13종: C(gdeg) == Maru(bm-deg) O+/O-/미관측 일치 (g=11,12 차수 가드 포함)"

# ---- 변이 거부 (영수증 누락·조작·중복+누락·O- 주입·가드 변조) ----
reject() { # $1=tag $2=파일
  if "$M" "$ROOT/src/maru/boot.l" "$2" src/bm_check.l > "out/bm_bad_$1.txt" 2>&1; then :; fi
  grep -q 'BM-PARITY-FAIL' "out/bm_bad_$1.txt" || { echo "BM-G9-FAIL $1 변이 통과"; cat "out/bm_bad_$1.txt"; exit 1; }
  printf "  변이 %-14s -> %s\n" "$1" "$(grep -m1 'BM-COMPLETE' "out/bm_bad_$1.txt" | head -1)"
}
mut() { # $1=tag $2=sed 스크립트
  sed "$2" out/bm_fix.l > "out/bm_bad_$1.l"
  reject "$1" "out/bm_bad_$1.l"
}
# 영수증 1건 삭제: 완전성 불일치(누락 검출)
mut receipt_drop '0,/bm-receipts (list (list [0-9]* [0-9]*)/s//bm-receipts (list/'
# 영수증 좌표 조작: 유지분과 겹치게 만들어 무효 영수증 생성
mut receipt_fake '0,/bm-receipts (list (list [0-9]* [0-9]*)/s//bm-receipts (list (list 0 0)/'
# 영수증 중복+누락(길이 55 유지): 한 쌍을 두 번 적고 다른 쌍을 지운다 → 집합 동등성 검사가 잡아야 한다
dupdropper() { # $1=섹션명 $2=출력
  awk -v sec="$1" '
    index($0, "(define " sec) == 1 {
      line=$0
      match(line, /\(list [0-9]+ [0-9]+\)/); p=substr(line, RSTART, RLENGTH)
      line=substr(line,1,RSTART-1) substr(line,RSTART+RLENGTH)
      match(line, /\(list [0-9]+ [0-9]+\)/); r=RSTART; l=RLENGTH
      line=substr(line,1,r-1) substr(line,r+l)
      sub(/\(define [a-z-]+ \(list /, "(define " sec " (list " p " " p " ", line)
      print line; next
    }
    { print }' out/bm_fix.l > "$2"
}
dupdropper bm-receipts out/bm_bad_receipt_dupdrop.l
reject receipt_dupdrop out/bm_bad_receipt_dupdrop.l
dupdropper bm-keep out/bm_bad_keep_dupdrop.l
reject keep_dupdrop out/bm_bad_keep_dupdrop.l
# O+ 오염: 영수증 쌍(간선 O, 가드 실패)을 O+ 로 주입 → 모순된 관측
badpair="$(grep -o 'bm-receipts (list (list [0-9]* [0-9]*)' out/bm_fix.l | grep -o '(list [0-9]* [0-9]*)' | head -1)"
[ -n "$badpair" ] || { echo "BM-G9-FAIL 주입할 영수증 쌍을 못 찾음"; exit 1; }
awk -v bad="$badpair" '/^\(define bm-opos/ { sub(/\(list /, "(list " bad " ") } { print }' \
  out/bm_fix.l > out/bm_bad_opos_conflict.l
reject opos_conflict out/bm_bad_opos_conflict.l
# 가드 변조: bm-g=0(항상 참) 으로 바꾸면 O- 가 유도된다
mut guard_off 's/(define bm-g 5)/(define bm-g 0)/'
# 가드 id 범위 밖: 의미론 없음 → BM-BAD-G 로 실패해야 한다
mut guard_oob 's/(define bm-g 5)/(define bm-g 13)/'
echo "BM-G9-PASS 변이 7종(영수증 누락·조작·중복+누락×2·O- 모순·가드 변조·범위 밖 id) 전부 거부"

echo "BASEMOVE-ALL-PASS"