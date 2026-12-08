#!/usr/bin/env bash
# 0423 — B축: 최종 문장이 커널 원자로 지지되는가 (support ⊆ atoms) + Maru 독립 재계산 + 변이 2종.
# 픽스처: dlm_v0.0062 mnist 실행(20261207-083527)의 42문장 support 원자 (동결 데이터).
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"

clang -O2 -Wall -Wextra -o "$BIN/rs" src/rs.c
"$BIN/rs" fixture.txt "$OUT/rs.l" | tee "$OUT/rs.txt" | grep -E '^RS-(FIXTURE|COVER|SUPPORT|EMIT)'

M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
{ cat "$OUT/rs.l"; cat src/rs_check.l; } > "$OUT/unit_rs.l"
"$M" "$BOOT" "$OUT/unit_rs.l" > "$OUT/maru_rs.txt" 2>&1 || true
tail -2 "$OUT/maru_rs.txt"
grep -q 'RS-PARITY-PASS' "$OUT/maru_rs.txt" || { echo "RS-FAIL Maru 불일치"; cat "$OUT/maru_rs.txt"; exit 1; }

# 변이 1: 원자 1개 제거 → support 결손이 생겨야 한다
python3 - "$OUT/unit_rs.l" "$OUT/unit_rs_m1.l" <<'PY'
import sys, re
src, dst = sys.argv[1], sys.argv[2]
t = open(src).read()
m = re.search(r'\(define rs-atoms \(list "([^"]+)"', t)
assert m, '원자 목록 없음'
t = t[:m.start()] + '(define rs-atoms (list' + t[m.end():]
open(dst, 'w').write(t)
PY
"$M" "$BOOT" "$OUT/unit_rs_m1.l" > "$OUT/maru_rs_m1.txt" 2>&1 || true
tail -2 "$OUT/maru_rs_m1.txt"
grep -q 'RS-PARITY-FAIL' "$OUT/maru_rs_m1.txt" || { echo "RS-FAIL 변이1 통과(오라클 공허)"; exit 1; }

# 변이 2: 기대 결손 수를 0 → 1 로 변조
python3 - "$OUT/unit_rs.l" "$OUT/unit_rs_m2.l" <<'PY'
import sys, re
src, dst = sys.argv[1], sys.argv[2]
t = open(src).read()
m = re.search(r'\(define rs-expect \(list (\d+) (\d+) (\d+)\)\)', t)
assert m, 'rs-expect 없음'
n = int(m.group(3)) + 1
open(dst, 'w').write(t[:m.start()] + f'(define rs-expect (list {m.group(1)} {m.group(2)} {n}))' + t[m.end():])
PY
"$M" "$BOOT" "$OUT/unit_rs_m2.l" > "$OUT/maru_rs_m2.txt" 2>&1 || true
tail -2 "$OUT/maru_rs_m2.txt"
grep -q 'RS-PARITY-FAIL' "$OUT/maru_rs_m2.txt" || { echo "RS-FAIL 변이2 통과(오라클 공허)"; exit 1; }

echo "RS-MARU-PASS 42문장 support ⊆ atoms 재계산 일치, 변이 2종(원자 제거·기대값 변조) 거부"
echo "RS-DONE-OK"