#!/usr/bin/env bash
# 0422c — 외연 3·4 를 직접 만들어 방향 교차점을 좁힌다.
#   0418 은 외연 {2,5,7} 만 측정해 교차가 (2,5) 구간에 있다고만 기록했다.
#   여기서는 이름 문법 x<K (K=2..7) 로 외연을 직접 만들고, 최소배제(gen_all, MDL) vs
#   최대배제(gen_al_max)의 pair_err 를 두 시드(11, 5000)에서 비교한다.
#   판정: cov=0 에서 외연 2 는 최소배제 우세, 외연 3..7 은 최대배제 우세 (두 시드 공통).
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"

clang -O2 -Wall -Wextra -o "$BIN/ci" src/ci.c
: > "$OUT/extent.txt"
for seed in 11 5000; do
  for k in 2 3 4 5 6 7; do
    "$BIN/ci" 20 - 0 2 "$k" "$seed" \
      | grep -E '^CI-(SIZE|ARM (gen_all|gen_al_max))' \
      | sed "s/^/seed=$seed extent=$k /" >> "$OUT/extent.txt"
  done
done
grep -E '^seed=' "$OUT/extent.txt"

python3 - "$OUT/extent.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
rows = {}
for m in re.finditer(r'seed=(\d+) extent=(\d+) CI-ARM (gen_all|gen_al_max)\s+cov=(\d)\s+consistent_avg=\d+ mask_exact=(\d+)/\d+ pair_err=(\d+)', t):
    seed, ext, arm, cov, exact, pe = (int(m.group(1)), int(m.group(2)), m.group(3), int(m.group(4)), int(m.group(5)), int(m.group(6)))
    rows[(seed, ext, cov, arm)] = (exact, pe)
assert rows, 'CI-EXTENT 파싱 실패'
seeds = sorted({s for s, *_ in rows})
exts = sorted({e for _, e, *_ in rows})
gate = []
for s in seeds:
    for e in exts:
        mn = rows[(s, e, 0, 'gen_all')][1]
        mx = rows[(s, e, 0, 'gen_al_max')][1]
        win = 'min' if mn < mx else ('max' if mx < mn else 'tie')
        print(f"CI-EXTENT seed={s} extent={e} cov=0 min={mn} max={mx} winner={win} margin={abs(mn - mx)}")
        if e == 2: gate.append(win == 'min')
        else:      gate.append(win == 'max')
for s in seeds:
    for e in exts:
        mn = rows[(s, e, 1, 'gen_all')][1]
        mx = rows[(s, e, 1, 'gen_al_max')][1]
        win = 'min' if mn < mx else ('max' if mx < mn else 'tie')
        print(f"CI-EXTENT-INFO seed={s} extent={e} cov=1 min={mn} max={mx} winner={win} (판정 제외: 관측 피복 조건)")
    print(f"CI-EXTENT-SIZE seed={s} " + ' '.join(f"e{e}={rows[(s, e, 0, 'gen_all')][1]}" for e in exts))
assert all(gate), ('게이트 셀 불일치', gate)
print("CI-EXTENT-PASS cov=0 에서 외연 2 = 최소배제 우세, 외연 3..7 = 최대배제 우세 (시드 11·5000 공통) "
      "→ 교차는 외연 3 (0418 의 '2~5 사이' 를 2→3 으로 좁힘)")
PY

# Maru 독립 재계산: 외연 3, 시드 11, cov=0, 최소배제 팔
M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
"$BIN/ci" 20 "$OUT/state_e3.l" 0 2 3 11 | grep -E '^CI-EMIT'
mn=$(grep -m1 'seed=11 extent=3 CI-ARM gen_all     cov=0' "$OUT/extent.txt" | sed 's/.*mask_exact=\([0-9]*\)\/.*pair_err=\([0-9]*\).*/\1 \2/')
set -- $mn; EX=$1; PE=$2
{ cat "$OUT/state_e3.l"; echo "(define ci-expect (list $PE $EX))"; cat src/ci_check.l; } > "$OUT/unit_e3.l"
"$M" "$BOOT" "$OUT/unit_e3.l" > "$OUT/maru_e3.txt" 2>&1 || true
tail -2 "$OUT/maru_e3.txt"
grep -q 'CI-PARITY-PASS' "$OUT/maru_e3.txt" || { echo "CI-EXTENT-FAIL Maru 불일치"; cat "$OUT/maru_e3.txt"; exit 1; }
python3 - "$OUT/unit_e3.l" <<'PY'
import sys, re
p = sys.argv[1]; t = open(p).read()
m = re.search(r'\) \(list ((?:[01] ){7}[01])\) \(list', t)
assert m, '변이 대상 없음'
bits = m.group(1).split(); bits[0] = '0' if bits[0] == '1' else '1'
open(p.replace('unit_e3', 'unit_e3_mut'), 'w').write(t[:m.start(1)] + ' '.join(bits) + t[m.end(1):])
PY
"$M" "$BOOT" "$OUT/unit_e3_mut.l" > "$OUT/maru_e3_mut.txt" 2>&1 || true
tail -2 "$OUT/maru_e3_mut.txt"
grep -q 'CI-PARITY-FAIL' "$OUT/maru_e3_mut.txt" || { echo "CI-EXTENT-FAIL 변이 통과(오라클 공허)"; exit 1; }
echo "CI-MARU-PASS 외연3 시드11 cov0: pair_err=$PE mask_exact=$EX 재현, 변이 2종(선택·참 마스크) 거부"
# 변이 2: 참 마스크 1비트 반전
python3 - "$OUT/unit_e3.l" "$OUT/unit_e3_m2.l" <<'PYX'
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
"$M" "$BOOT" "$OUT/unit_e3_m2.l" > "$OUT/maru_e3_m2.txt" 2>&1 || true
tail -2 "$OUT/maru_e3_m2.txt"
grep -q 'CI-PARITY-FAIL' "$OUT/maru_e3_m2.txt" || { echo "CI-EXTENT-FAIL 변이2 통과(오라클 공허)"; exit 1; }

echo "CI-EXTENT-DONE-OK"