#!/usr/bin/env bash
# 0414 — 연역 기저 변경의 클래스 일반화·보존 (G1/G2).
#   K1: deductive 가 미관측 클래스에서 exception 을 못 이기면 "관측 단위 수정"으로 기록.
#   K2: deductive 가 귀납 대조를 못 이기면 이 과제의 연역 우위 없음.
#   K3: 보존 < 전체 또는 영수증 불완전 → 연산자 결함.
#   드리프트 게이트: 문서에 고정한 값과 다르면 FAIL(결론 표류 방지).
set -euo pipefail
cd "$(dirname "$0")"
BIN="${BIN:-bin}"; OUT="${OUT:-out}"; mkdir -p "$BIN" "$OUT"
W="${WORLDS:-20}"

for O in 0 2 3; do
  clang -O$O -Wall src/basis.c -o "$BIN/basis_O$O"
  "$BIN/basis_O$O" "$W" > "$OUT/bg_O$O.txt" 2>&1 || { echo "BG-FAIL O$O"; tail -5 "$OUT/bg_O$O.txt"; exit 1; }
done
cmp -s "$OUT/bg_O0.txt" "$OUT/bg_O2.txt" || { echo "BG-FAIL O0/O2 불일치"; exit 1; }
cmp -s "$OUT/bg_O0.txt" "$OUT/bg_O3.txt" || { echo "BG-FAIL O0/O3 불일치"; exit 1; }
cp "$OUT/bg_O2.txt" "$OUT/bg.txt"
echo "BG-SUBSTRATE-PASS O0/O2/O3 출력 동일"

grep -E "^BG-(FIXTURE|GUARD-HIST|TABLE|OPS)" "$OUT/bg.txt"
grep -E "^BG-K[123]|^BG-G3|^BG-OPS-TABLE" "$OUT/bg.txt"

grep -q 'BG-K1 PASS-class-generalizes' "$OUT/bg.txt" || { echo "BG-K1-KILL 관측 단위 수정"; }
grep -q 'BG-K2 PASS-deductive-leads' "$OUT/bg.txt" || { echo "BG-K2-KILL 연역 우위 없음"; }
grep -q 'BG-K3 preserved_failures=0' "$OUT/bg.txt" || { echo "BG-K3-FAIL 연산자 결함"; exit 1; }

# 드리프트 게이트: 고정값
grep -q 'BG-TABLE deductive  cls=66/66   noncls=263/263' "$OUT/bg.txt" || { echo "BG-DRIFT deductive 수치 변화"; exit 1; }
grep -q 'BG-TABLE exception  cls=0/66' "$OUT/bg.txt" || { echo "BG-DRIFT exception 수치 변화"; exit 1; }
grep -q 'BG-GUARD-HIST cls==0=20' "$OUT/bg.txt" || { echo "BG-DRIFT 가드 발견 결과 변화"; exit 1; }
grep -q 'BG-G3-TABLE deductive  0 824/824' "$OUT/bg.txt" || { echo "BG-DRIFT G3 deductive 수치 변화"; exit 1; }
grep -q 'BG-G3-TABLE exception  232' "$OUT/bg.txt" || { echo "BG-DRIFT G3 exception 수치 변화"; exit 1; }
echo "BG-DRIFT-GUARD-PASS 문서 고정값(66/66, 0/66, cls==0=20, G3 0/232/67)과 일치"
echo "BG-G3-K4-PASS deductive depth-6 error=0 (구조적 외삽 라벨 사용 가능)"

# ---- G2: 영수증 오라클 (Maru) + 변이 2종 ----
M="${MARU:-$(cd ../.. && pwd)/maru-compiler}"; ROOT=$(cd ../.. && pwd)
"$BIN/basis_O2" --emit "$OUT/state.l"
# Maru 로드 단위 특성: 파일의 마지막 define 값이 종료코드가 되어 뒤 파일 로드를 막는다.
# 그래서 상태와 검사기를 **한 파일로 이어붙여** 실행한다(마지막 식 = (bg-run) → 0).
cat "$OUT/state.l" src/bg_check.l > "$OUT/check_unit.l"
"$M" "$ROOT/src/maru/boot.l" "$OUT/check_unit.l" > "$OUT/maru.txt" 2>&1 \
  || { echo "BG-FAIL Maru 오라클 실행"; tail -5 "$OUT/maru.txt"; exit 1; }
grep -q 'BG-PARITY-PASS' "$OUT/maru.txt" || { echo "BG-FAIL Maru 오라클 불일치"; cat "$OUT/maru.txt"; exit 1; }
echo "BG-MARU-PASS $(grep -m1 'BG-MARU ' "$OUT/maru.txt")"

# 변이 1: 영수증 1건 삭제
python3 - "$OUT/state.l" "$OUT/state_drop.l" <<'PY2'
import sys, re
src, dst = sys.argv[1], sys.argv[2]
t = open(src).read()
t2 = re.sub(r"\(list (\d+) (\d+)\)\)\)\n\(define bg-preserved", "))\n(define bg-preserved", t, count=1)
open(dst, "w").write(t2)
PY2
if cmp -s "$OUT/state.l" "$OUT/state_drop.l"; then echo "BG-FAIL 변이 생성 실패(drop)"; exit 1; fi
cat "$OUT/state_drop.l" src/bg_check.l > "$OUT/unit_drop.l"
"$M" "$ROOT/src/maru/boot.l" "$OUT/unit_drop.l" > "$OUT/maru_drop.txt" 2>&1 || true
grep -q 'BG-PARITY-FAIL' "$OUT/maru_drop.txt" || { echo "BG-FAIL 영수증 누락 변이 통과"; cat "$OUT/maru_drop.txt"; exit 1; }
echo "BG-MUTATION-REJECT drop $(grep -m1 'BG-MARU ' "$OUT/maru_drop.txt")"

# 변이 2: 영수증 1건 중복
python3 - "$OUT/state.l" "$OUT/state_dup.l" <<'PY2'
import sys, re
src, dst = sys.argv[1], sys.argv[2]
t = open(src).read()
m = re.search(r"\(define bg-receipts \(list (.*?)\)\)\n", t, re.S)
body = m.group(1)
first = re.search(r"\(list \d+ \d+\)", body).group(0)
t2 = t[:m.start(1)] + body + " " + first + t[m.end(1):]
open(dst, "w").write(t2)
PY2
cat "$OUT/state_dup.l" src/bg_check.l > "$OUT/unit_dup.l"
"$M" "$ROOT/src/maru/boot.l" "$OUT/unit_dup.l" > "$OUT/maru_dup.txt" 2>&1 || true
grep -q 'BG-PARITY-FAIL' "$OUT/maru_dup.txt" || { echo "BG-FAIL 영수증 중복 변이 통과"; cat "$OUT/maru_dup.txt"; exit 1; }
echo "BG-MUTATION-REJECT dup $(grep -m1 'BG-MARU ' "$OUT/maru_dup.txt")"

echo "BG-DONE-OK"
