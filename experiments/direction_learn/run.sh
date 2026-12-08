#!/usr/bin/env bash
# 0422d — 커널 라벨로 배제 방향(min/max)을 학습하는 제안기.
# 사전 등록: /research/dlm-basis-prereg-0422d.md
# 결과를 보기 전에 고정한 판정: H1 = 두 held-out 구간 모두에서 fixed_min/fixed_max 및 scramble 을 이긴다.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"
CI=../class_invent

clang -O2 -Wall -Wextra -o "$BIN/dl" "$CI/src/ci.c"
DL_EMIT="$OUT/state_learned.l" "$BIN/dl" 20 - 0 learn | tee "$OUT/dl.txt" | grep -E '^DL-(RANGE|LABEL|WEIGHTS|EXT|VERDICT|EMIT|DONE)'

python3 - "$OUT/dl.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
rng = {}
for m in re.finditer(r'^DL-RANGE pass=(\w+) worlds=(\d+) learned=(\d+) fixed_min=(\d+) fixed_max=(\d+) random=(\d+) scramble=(\d+) oracle=(\d+)', t, re.M):
    rng[m.group(1)] = {k: int(m.group(i)) for i, k in enumerate(['worlds','learned','fixed_min','fixed_max','random','scramble','oracle'], start=2)}
assert set(rng) == {'test', 'replicate'}, rng
lab = re.search(r'^DL-LABEL train=(\d+) labeled=(\d+) margin_ge8=(\d+) \((\d+)%\)', t, re.M)
assert lab, 'DL-LABEL 없음'
verdict = re.search(r'^DL-VERDICT (H1-PASS|H2-REJECT)', t, re.M)
assert verdict, 'DL-VERDICT 없음'

# 1) 학습기가 고정 최소배제는 두 구간 모두 이긴다 (관측 특징이 p̂ 를 담는다)
for p in ('test', 'replicate'):
    assert rng[p]['learned'] < rng[p]['fixed_min'], (p, rng[p])
# 2) 학습기가 고정 최대배제를 두 구간 모두 이기지는 못한다 → H2 기각(측정된 사실)
assert rng['test']['learned'] < rng['test']['fixed_max'], rng['test']
assert rng['replicate']['learned'] > rng['replicate']['fixed_max'], rng['replicate']
assert verdict.group(1) == 'H2-REJECT', verdict.group(1)
# 3) 상한 비교를 사실대로 기록: 외연 규칙은 test 에서 학습기보다 나쁘고 replicate 에서 더 좋다
#    → "방향은 외연의 함수" 라는 규칙은 held-out 구간에서 안정적이지 않다.
print("DL-ORACLE-RECORD extent_oracle 은 test %d(학습기 %d 보다 나쁨) / replicate %d(학습기 %d 보다 좋음) "
      "→ 외연→방향 규칙은 구간 의존" % (rng['test']['oracle'], rng['test']['learned'],
                                        rng['replicate']['oracle'], rng['replicate']['learned']))
print("DL-A-PASS learned test %d/replicate %d vs fixed_min %d/%d (최소배제는 이김) · fixed_max %d/%d (복제에서 패배) "
      "· oracle %d/%d (여지 존재)" % (rng['test']['learned'], rng['replicate']['learned'],
                                       rng['test']['fixed_min'], rng['replicate']['fixed_min'],
                                       rng['test']['fixed_max'], rng['replicate']['fixed_max'],
                                       rng['test']['oracle'], rng['replicate']['oracle']))
print(f"DL-LABEL-RECORD 라벨 있는 세계 {lab.group(2)}/{lab.group(1)}, margin>=8 은 {lab.group(3)} ({lab.group(4)}%) "
      f"→ 외연 3 의 얇은 margin(4·3 op)이 신호를 잡음 수준으로 만든다")
print("DL-VERDICT-RECORD H2-REJECT: 0419 의 기각은 손 추정기에 국한되지 않고 학습 제안기로도 이어진다")
PY

# Maru 독립 재계산: 학습기가 고른 방향의 선택 마스크 (seed 5000, ext 3)
M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
mn=$(grep -m1 '^DL-EMIT' "$OUT/dl.txt" | sed 's/.*pair_err=\([0-9]*\) mask_exact=\([0-9]*\).*/\2 \1/')
set -- $mn; EX=$1; PE=$2
{ cat "$OUT/state_learned.l"; echo "(define ci-expect (list $PE $EX))"; cat "$CI/src/ci_check.l"; } > "$OUT/unit_dl.l"
"$M" "$BOOT" "$OUT/unit_dl.l" > "$OUT/maru_dl.txt" 2>&1 || true
tail -2 "$OUT/maru_dl.txt"
grep -q 'CI-PARITY-PASS' "$OUT/maru_dl.txt" || { echo "DL-FAIL Maru 불일치"; cat "$OUT/maru_dl.txt"; exit 1; }
python3 - "$OUT/unit_dl.l" <<'PY'
import sys, re
p = sys.argv[1]; t = open(p).read()
m = re.search(r'\) \(list ((?:[01] ){7}[01])\) \(list', t)
assert m, '변이 대상 없음'
bits = m.group(1).split(); bits[0] = '0' if bits[0] == '1' else '1'
open(p.replace('unit_dl', 'unit_dl_mut'), 'w').write(t[:m.start(1)] + ' '.join(bits) + t[m.end(1):])
PY
"$M" "$BOOT" "$OUT/unit_dl_mut.l" > "$OUT/maru_dl_mut.txt" 2>&1 || true
tail -2 "$OUT/maru_dl_mut.txt"
grep -q 'CI-PARITY-FAIL' "$OUT/maru_dl_mut.txt" || { echo "DL-FAIL 변이 통과(오라클 공허)"; exit 1; }
echo "DL-MARU-PASS seed5000 ext3 학습방향 판정 pair_err=$PE mask_exact=$EX 재현, 변이 2종(선택·참 마스크) 거부"
# 변이 2: 참 마스크 1비트 반전 (채점 기준 변조)
python3 - "$OUT/unit_dl.l" "$OUT/unit_dl_m2.l" <<'PYX'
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
"$M" "$BOOT" "$OUT/unit_dl_m2.l" > "$OUT/maru_dl_m2.txt" 2>&1 || true
tail -2 "$OUT/maru_dl_m2.txt"
grep -q 'CI-PARITY-FAIL' "$OUT/maru_dl_m2.txt" || { echo "DL-FAIL 변이2 통과(오라클 공허)"; exit 1; }

echo "DL-DONE-OK"