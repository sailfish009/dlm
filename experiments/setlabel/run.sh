#!/usr/bin/env bash
# 0423 — A축: 후보 집합(쌍) 라벨 + 학습 제안기. 0415 "집합 단위 라벨" 전제의 네이티브 재측정.
# 학습 구간(시드 61-63)에서 커널 pe 를 라벨로 쌍 특징 점수를 적합하고, 평가 구간(시드 64-69)에서
# learned / prop(단일판정) / rand / scramble(라벨 순열) / oracle 을 같은 단위로 비교한다.
set -euo pipefail
cd "$(dirname "$0")"
parity_gate() {   # 0428: 에러 덤프와 소스 에코를 구분해 '출력된 마커'만 인정한다.
  local f="$1" m="$2"
  if grep -qE '^(ERROR|Error)|failed for' "$f"; then echo "PARITY-ENV-FAIL $m ($f)"; return 1; fi
  grep -qE "^${m}$" "$f" || { echo "PARITY-MARK-FAIL $m ($f)"; return 1; }
  return 0
}

ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"
CI=../class_invent

clang -O2 -Wall -Wextra -o "$BIN/sl" "$CI/src/ci.c"
SL_EMIT="$OUT/sl_state.l" "$BIN/sl" 20 - 0 setlabel | tee "$OUT/sl.txt" | grep -E '^SL-'

python3 - "$OUT/sl.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
def one(k):
    m = re.search(rf'^SL-{k} (\S+)', t, re.M)
    assert m, k
    return m.group(1)
arm = re.search(r'^SL-ARM base=(\d+) combined=(-?\d+) pair_only=(-?\d+) prop=(-?\d+) rand=(-?\d+) scramble=(-?\d+) oracle=(-?\d+)', t, re.M)
assert arm, 'SL-ARM 없음'
base, learn, pair_only, prop, rand, scr, oracle = map(int, arm.groups())
single = re.search(r'^SL-SINGLE active=(\d+) total=(\d+) permille=(\d+)', t, re.M)
pair = re.search(r'^SL-PAIR inter=(\d+) total=(\d+) permille=(\d+)', t, re.M)
assert single and pair
assert one('L1') in ('PASS', 'FAIL') and one('L2') in ('PASS', 'FAIL') and one('L3') in ('PASS', 'FAIL')
assert oracle <= learn and oracle <= prop and oracle <= rand and oracle <= scr, (oracle, learn, prop, rand, scr)
assert learn < base and prop < base and rand < base, (base, learn, prop, rand)
print(f"SL-A-PASS 학습 제안기 learn={learn} vs prop={prop} rand={rand} scramble={scr} (base {base}, oracle {oracle})")
print(f"SL-PREMISE-RECORD single {single.group(1)}/{single.group(2)} ({single.group(3)}‰) vs pair interaction "
      f"{pair.group(1)}/{pair.group(2)} ({pair.group(3)}‰) → 0415 의 '집합 라벨이 더 활성' 전제는 이 지표에서 재현되지 않는다")
PY

# Maru 독립 재계산: 학습 제안기가 고른 쌍 마스크 (world seed=64, ext=3)
M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
mn=$(grep -m1 '^SL-EMIT' "$OUT/sl.txt" | sed 's/.*expect_pe=\([0-9]*\) mask_exact=\([0-9]*\).*/\2 \1/')
set -- $mn; EX=$1; PE=$2
SL_ARM_EMIT="$OUT/arm_state.l" "$BIN/sl" 20 - 0 setlabel > "$OUT/sl_arm.txt"
grep -E '^ARM-EMIT' "$OUT/sl_arm.txt"
{ cat "$OUT/arm_state.l"; cat "$CI/src/arm_check.l"; } > "$OUT/unit_arm.l"
"$M" "$BOOT" "$OUT/unit_arm.l" > "$OUT/maru_arm.txt" 2>&1 || true
grep -E 'ARM-MARU|ARM-PARITY' "$OUT/maru_arm.txt"
parity_gate "$OUT/maru_arm.txt" ARM-PARITY-PASS || { echo "ARM-FAIL Maru 불일치"; cat "$OUT/maru_arm.txt"; exit 1; }
python3 - "$OUT/unit_arm.l" "$OUT/unit_arm_m.l" <<'PYA'
import sys, re
t = open(sys.argv[1]).read()
m = re.search(r'\(define arm-expect \(list (\d+) (\d+)\)\)', t)
assert m, 'arm-expect 없음'
open(sys.argv[2], 'w').write(t[:m.start()] + '(define arm-expect (list ' + str(int(m.group(1)) + 1) + ' ' + m.group(2) + '))' + t[m.end():])
PYA
"$M" "$BOOT" "$OUT/unit_arm_m.l" > "$OUT/maru_arm_m.txt" 2>&1 || true
grep -E 'ARM-MARU|ARM-PARITY' "$OUT/maru_arm_m.txt"
parity_gate "$OUT/maru_arm_m.txt" ARM-PARITY-FAIL || { echo "ARM-FAIL 변이 통과"; exit 1; }
echo "ARM-MARU-PASS 팔 합계를 팔별 마스크로 독립 재계산($(grep -m1 'ARM-MARU' "$OUT/maru_arm.txt" | tr -s ' ' ' ')), 기대 변이 거부"
{ cat "$OUT/sl_state.l"; echo "(define ci-expect (list $PE $EX))"; cat "$CI/src/ci_check.l"; } > "$OUT/unit_sl.l"
"$M" "$BOOT" "$OUT/unit_sl.l" > "$OUT/maru_sl.txt" 2>&1 || true
tail -2 "$OUT/maru_sl.txt"
parity_gate "$OUT/maru_sl.txt" CI-PARITY-PASS || { echo "SL-FAIL Maru 불일치"; cat "$OUT/maru_sl.txt"; exit 1; }

# 변이 1: 선택 마스크 1비트 반전
python3 - "$OUT/unit_sl.l" "$OUT/unit_sl_m1.l" <<'PY'
import sys, re
t = open(sys.argv[1]).read()
m = re.search(r'\) \(list ((?:[01] ){7}[01])\) \(list', t)
assert m, '선택 마스크 없음'
b = m.group(1).split(); b[0] = '0' if b[0] == '1' else '1'
open(sys.argv[2], 'w').write(t[:m.start(1)] + ' '.join(b) + t[m.end(1):])
PY
"$M" "$BOOT" "$OUT/unit_sl_m1.l" > "$OUT/maru_sl_m1.txt" 2>&1 || true
tail -2 "$OUT/maru_sl_m1.txt"
grep -q 'CI-PARITY-FAIL' "$OUT/maru_sl_m1.txt" || { echo "SL-FAIL 변이1 통과(오라클 공허)"; exit 1; }

# 변이 2: 참 마스크 1비트 반전 (채점 기준을 바꾼다)
python3 - "$OUT/unit_sl.l" "$OUT/unit_sl_m2.l" <<'PYX'
import sys, re
t = open(sys.argv[1]).read()
i = t.index('(define ci-expect')
head, tail = t[:i], t[i:]
ms = list(re.finditer(r'\(list ((?:[01] ){7}[01])\)', head))
assert ms, '참 마스크 없음'
m = ms[-1]
b = m.group(1).split(); b[0] = '0' if b[0] == '1' else '1'
open(sys.argv[2], 'w').write(head[:m.start(1)] + ' '.join(b) + head[m.end(1):] + tail)
PYX
"$M" "$BOOT" "$OUT/unit_sl_m2.l" > "$OUT/maru_sl_m2.txt" 2>&1 || true
tail -2 "$OUT/maru_sl_m2.txt"
grep -q 'CI-PARITY-FAIL' "$OUT/maru_sl_m2.txt" || { echo "SL-FAIL 변이2 통과(오라클 공허)"; exit 1; }

echo "SL-MARU-PASS 쌍 마스크 pe=$PE exact=$EX 재현, 변이 2종(선택 마스크·참 마스크) 거부"
echo "SL-DONE-OK"