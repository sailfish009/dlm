#!/usr/bin/env bash
# 0424 — B축: support ⊆ **커널 closure**(615) + sham 탐지 + Maru 재계산 + 변이 2종.
# 0423 의 항진명제 결함을 고친다: atom 집합을 support 합집합이 아니라 closure 로 받는다.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"

clang -O2 -Wall -Wextra -o "$BIN/cs" src/cs.c
"$BIN/cs" fixture.txt "$OUT/cs.l" | tee "$OUT/cs.txt" | grep -E '^CS-(FIXTURE|COVER|SUPPORT|SHAM|VACUITY|EMIT)'

python3 - "$OUT/cs.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
f = re.search(r'^CS-FIXTURE closure=(\d+) sentences=(\d+) support_tokens=(\d+) support_union=(\d+) sham=(\d+)', t, re.M)
real = re.search(r'^CS-SUPPORT-(PASS|FAIL) real_missing=(\d+) real_total=(\d+)', t, re.M)
sham = re.search(r'^CS-SHAM-(PASS|FAIL) sham_missing=(\d+)', t, re.M)
vac = re.search(r'^CS-VACUITY closure=(\d+) support_union=(\d+) closure_larger=(\d) detection=(\d)', t, re.M)
assert f and real and sham and vac, 'CS 파싱 실패'
assert real.group(1) == 'PASS' and int(real.group(2)) == 0, real.groups()
assert sham.group(1) == 'PASS' and int(sham.group(2)) >= 1, sham.groups()
assert int(vac.group(1)) > int(vac.group(2)) and vac.group(3) == '1' and vac.group(4) == '1', vac.groups()
print(f"CS-B-PASS closure {vac.group(1)} > support union {vac.group(2)} · 실제 결손 0 · sham 결손 {sham.group(2)} 탐지")
PY

M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
{ cat "$OUT/cs.l"; cat src/cs_check.l; } > "$OUT/unit_cs.l"
"$M" "$BOOT" "$OUT/unit_cs.l" > "$OUT/maru_cs.txt" 2>&1 || true
tail -2 "$OUT/maru_cs.txt"
grep -q 'CS-PARITY-PASS' "$OUT/maru_cs.txt" || { echo "CS-FAIL Maru 불일치"; cat "$OUT/maru_cs.txt"; exit 1; }

# 변이 1: 문장이 쓰는 closure 원자 1개 제거 → real_missing ≥ 1
python3 - "$OUT/unit_cs.l" "$OUT/unit_cs_m1.l" <<'PYC'
import sys, re
t = open(sys.argv[1]).read()
j = t.index('(define cs-supports')
head, tail = t[:j], t[j:]
m = re.search(r'\(define cs-atoms \(list "([^"]+)"', head)
assert m, 'closure 원자 없음'
open(sys.argv[2], 'w').write(head[:m.start()] + '(define cs-atoms (list' + head[m.end():] + tail)
PYC
"$M" "$BOOT" "$OUT/unit_cs_m1.l" > "$OUT/maru_cs_m1.txt" 2>&1 || true
tail -2 "$OUT/maru_cs_m1.txt"
grep -q 'CS-PARITY-FAIL' "$OUT/maru_cs_m1.txt" || { echo "CS-FAIL 변이1 통과(오라클 공허)"; exit 1; }

# 변이 2: sham 기대 결손을 0 으로 변조 → 탐지력 검사가 무너져야 한다
python3 - "$OUT/unit_cs.l" "$OUT/unit_cs_m2.l" <<'PYC'
import sys, re
t = open(sys.argv[1]).read()
m = re.search(r'\(define cs-expect \(list (\d+) (\d+)\)\)', t)
assert m, 'cs-expect 없음'
open(sys.argv[2], 'w').write(t[:m.start()] + f'(define cs-expect (list {m.group(1)} 0))' + t[m.end():])
PYC
"$M" "$BOOT" "$OUT/unit_cs_m2.l" > "$OUT/maru_cs_m2.txt" 2>&1 || true
tail -2 "$OUT/maru_cs_m2.txt"
grep -q 'CS-PARITY-FAIL' "$OUT/maru_cs_m2.txt" || { echo "CS-FAIL 변이2 통과(오라클 공허)"; exit 1; }

echo "CS-MARU-PASS closure 지지·sham 탐지 재계산 일치, 변이 2종(closure 원자 제거·sham 기대 변조) 거부"
echo "CS-DONE-OK"