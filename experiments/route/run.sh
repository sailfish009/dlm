#!/usr/bin/env bash
# 0425 — C축: proof-state/route 후보 랭킹 (sparse routing 최소 실험).
# 사전 등록: /research/dlm-basis-prereg-0424.md §3. 채택 C1 = learned > static, rand, scramble.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"

clang -O2 -Wall -Wextra -o "$BIN/rt" src/rt.c
"$BIN/rt" "$OUT/rt_state.l" | tee "$OUT/rt.txt" | grep -E '^RT-(FIXTURE|WEIGHTS|ARM|C1|EMIT)'

python3 - "$OUT/rt.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
arm = re.search(r'^RT-ARM learned=(\d+) static=(\d+) rand=(\d+) scramble=(\d+) oracle=(\d+)', t, re.M)
assert arm, 'RT-ARM 없음'
learned, static, rand, scr, oracle = map(int, arm.groups())
c1 = re.search(r'^RT-C1 (PASS|FAIL)', t, re.M)
assert c1
assert oracle >= max(learned, static, rand, scr), (oracle, learned, static, rand, scr)
# 사전 등록 C1 판정과 실제 수치가 일치해야 한다
expect_pass = learned > static and learned > rand and learned > scr
assert (c1.group(1) == 'PASS') == expect_pass, (c1.group(1), learned, static, rand, scr)
print(f"RT-RECORD learned={learned} static={static} rand={rand} scramble={scr} oracle={oracle} → C1 {c1.group(1)}")
PY

M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
{ cat "$OUT/rt_state.l"; cat src/rt_check.l; } > "$OUT/unit_rt.l"
"$M" "$BOOT" "$OUT/unit_rt.l" > "$OUT/maru_rt.txt" 2>&1 || true
grep -E 'RT-MARU reach|RT-PARITY' "$OUT/maru_rt.txt"
grep -E 'RT-MARU-PICK|RT-PICK' "$OUT/maru_rt.txt"
grep -q 'RT-PARITY-PASS' "$OUT/maru_rt.txt" || { echo "RT-FAIL Maru 불일치"; cat "$OUT/maru_rt.txt"; exit 1; }

# 변이 1: 기대 도달 수 +1
python3 - "$OUT/unit_rt.l" "$OUT/unit_rt_m1.l" <<'PYC'
import sys, re
t = open(sys.argv[1]).read()
m = re.search(r'\(define rt-expect (\d+)\)', t)
assert m, 'rt-expect 없음'
open(sys.argv[2], 'w').write(t[:m.start()] + f'(define rt-expect {int(m.group(1)) + 1})' + t[m.end():])
PYC
"$M" "$BOOT" "$OUT/unit_rt_m1.l" > "$OUT/maru_rt_m1.txt" 2>&1 || true
tail -2 "$OUT/maru_rt_m1.txt"
grep -q 'RT-PARITY-FAIL' "$OUT/maru_rt_m1.txt" || { echo "RT-FAIL 변이1 통과(오라클 공허)"; exit 1; }

# 변이 2: 첫 행의 간선을 모두 제거 → 도달 수가 줄어야 한다
python3 - "$OUT/unit_rt.l" "$OUT/unit_rt_m2.l" <<'PYC'
import sys, re
t = open(sys.argv[1]).read()
m = re.search(r'\(define rt-adj \(list \(list(?: [01]){16}\)', t)
assert m, 'rt-adj 첫 행 없음'
zero = ' (list' + ' 0' * 16 + ')'
open(sys.argv[2], 'w').write(t[:m.start()] + '(define rt-adj (list' + zero + t[m.end():])
PYC
"$M" "$BOOT" "$OUT/unit_rt_m2.l" > "$OUT/maru_rt_m2.txt" 2>&1 || true
tail -2 "$OUT/maru_rt_m2.txt"
grep -q 'RT-PARITY-FAIL' "$OUT/maru_rt_m2.txt" || { echo "RT-FAIL 변이2 통과(오라클 공허)"; exit 1; }

echo "RT-MARU-PASS reach 재계산 일치, 변이 2종(기대 수·첫 행 제거) 거부"
echo "RT-DONE-OK"