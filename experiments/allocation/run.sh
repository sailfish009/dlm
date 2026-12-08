#!/usr/bin/env bash
# 0421 — 배분 축 = 술어 인자(양방향). 0421 리뷰 수정: 중복 간선 제거 · excluded 축 · 두 시드 검사.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"

clang -O2 -Wall -Wextra -o "$BIN/al" src/al.c 2>/dev/null
for sd in 101 907; do
  "$BIN/al" 20 "$OUT/x_src_$sd.l" "$sd" "$OUT/x_tgt_$sd.l" > "$OUT/full_$sd.txt"
  grep -E '^AL2-(FIXTURE|CURVE|ALLOC|K[1-4]|K2-SCOPE|K2-CELL|EMIT|EMPTY|DONE)' "$OUT/full_$sd.txt"
done

python3 - "$OUT/full_101.txt" "$OUT/full_907.txt" <<'PY'
import re, sys, statistics
def load(p):
    t = open(p).read()
    d = {}
    d['k'] = {m.group(1): m.group(2) for m in re.finditer(r'^AL2-K(\d) (\w+)', t, re.M)}
    d['k2s'] = re.search(r'^AL2-K2-SCOPE (\w+)', t, re.M).group(1)
    d['alloc'] = {}
    for m in re.finditer(r'^AL2-ALLOC axis=(\w+) graph=(\w+) m=(\d+) iid=(\d+) cover_matching=(\d+) cover_other=(\d+)', t, re.M):
        d['alloc'][(m.group(1), m.group(2), int(m.group(3)))] = tuple(map(int, m.group(4,5,6)))
    d['curve'] = {}
    for m in re.finditer(r'^AL2-CURVE axis=(\w+) graph=(\w+) m8=(\d+) m12=(\d+) m14=(\d+) full=(\d+)', t, re.M):
        d['curve'][(m.group(1), m.group(2))] = tuple(map(int, m.group(3,4,5,6)))
    d['empty'] = int(re.search(r'AL2-EMPTY empty_cons_set=(\d+)', t).group(1))
    return d
a, b = load(sys.argv[1]), load(sys.argv[2])

# K1: 매칭 축 배분은 m=8,12,14 전 셀 pe 0 (양축·2그래프·2시드)
for d, tag in ((a, '101'), (b, '907')):
    for ax in ('src', 'tgt'):
        for g in ('uniform', 'hub'):
            for m in (8, 12, 14):
                assert d['alloc'][(ax, g, m)][1] == 0, (tag, ax, g, m, d['alloc'][(ax, g, m)])
    # K4: 전수 관측 pe 0
    for ax in ('src', 'tgt'):
        for g in ('uniform', 'hub'):
            assert d['curve'][(ax, g)][3] == 0, (tag, ax, g)
    assert d['empty'] == 0, d['empty']
    # K2/K3 은 사전 등록 판정을 **기록**으로 잠근다(수정 후 K2-SCOPE 는 FAIL)
    assert d['k']['1'] == 'PASS' and d['k']['4'] == 'PASS', d['k']
    assert d['k2s'] == 'FAIL', d['k2s']

# 비매칭 축의 상대 열세: m=N(8) vs m>=12 를 분리 보고
def cells(d, ms):
    out = []
    for ax in ('src', 'tgt'):
        for g in ('uniform', 'hub'):
            for m in ms:
                iid, mat, oth = d['alloc'][(ax, g, m)]
                out.append((ax, g, m, iid, oth, oth / iid if iid else float('inf')))
    return out
n8 = cells(a, (8,)) + cells(b, (8,))
hi = cells(a, (12, 14)) + cells(b, (12, 14))
worse8 = sum(1 for c in n8 if c[4] > c[3])
worsehi = sum(1 for c in hi if c[4] > c[3])
med8 = statistics.median(c[5] for c in n8)
medhi = statistics.median(c[5] for c in hi)
print(f"AL2-RATIO m=8: 비매칭 축이 iid보다 나쁜 셀 {worse8}/{len(n8)}, 중앙 비율 {med8:.2f} | "
      f"m>=12: {worsehi}/{len(hi)}, 중앙 비율 {medhi:.2f}")
assert worse8 == len(n8), (worse8, len(n8))          # m=N 에서는 전 셀 열세
assert 0.8 < medhi < 2.0, medhi                       # m>=12 는 iid 대역(부호 셀 의존)
print(f"AL2-A-PASS 매칭 축 완전 식별: m=8·12·14 전 셀 pe 0 (양축·2그래프·2시드) | "
      f"비매칭 축: m=8 전 셀 열세(중앙 {med8:.2f}x), m>=12 대역(중앙 {medhi:.2f}x, "
      f"{worsehi}/{len(hi)} 셀 열세)")
print(f"AL2-CORRECTION 이전 보고(379/360)는 중복 간선 삽입 버그 산물 — 중복 제거 후 "
      f"src/tgt m=12 = {a['alloc'][('src','uniform',12)][2]}/{a['alloc'][('tgt','uniform',12)][2]} "
      f"(iid {a['alloc'][('src','uniform',12)][0]}/{a['alloc'][('tgt','uniform',12)][0]})")
PY

# Maru 독립 재계산(중복 0 검증 포함) + 변이 3종(mask, sign, dup)
M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
check() {
  { cat "$1"; echo "(define al-axis $3)"; echo "(define al-expect (list $2 0 0))"; cat src/al_check.l; } > "$OUT/unit_$4.l"
  case "$5" in
    mask) python3 - "$OUT/unit_$4.l" <<'PY'
import sys
p = sys.argv[1]; t = open(p).read()
pat = "(list 1 0 0 0 0 0 0 0)"; i = t.find(pat); assert i > 0, "mask 변이 대상 없음"
open(p, "w").write(t[:i] + "(list 1 1 0 0 0 0 0 0)" + t[i + len(pat):])
PY
      ;;
    sign) python3 - "$OUT/unit_$4.l" <<'PY'
import sys, re
p = sys.argv[1]; t = open(p).read()
m = re.search(r'\(list (\d+(?: \d+)+)\) \(list (\d+ \d+ \d+ \d+ \d+ \d+ \d+ \d+)\)', t)
assert m, "sign 변이 대상 없음"
s = m.group(1).split(); s[0] = '0' if s[0] == '1' else '1'
open(p, "w").write(t[:m.start(1)] + ' '.join(s) + t[m.end(1):])
PY
      ;;
    dup) python3 - "$OUT/unit_$4.l" <<'PY'
import sys, re
p = sys.argv[1]; t = open(p).read()
m = re.search(r'\(list \d+ \d+ \d+ \d+ \d+ \d+ \d+ \d+\) \(list (\d+(?: \d+)+)\)\)', t)
assert m, "dup 변이 대상 없음"
e = m.group(1).split(); e[1] = e[0]
open(p, "w").write(t[:m.start(1)] + ' '.join(e) + t[m.end(1):])
PY
      ;;
  esac
  "$M" "$BOOT" "$OUT/unit_$4.l" > "$OUT/maru_$4.txt" 2>&1 || true
  tail -2 "$OUT/maru_$4.txt"
}
PS=$(grep -m1 'AL2-EMIT axis=src' "$OUT/full_101.txt" | sed 's/.*pe=\([0-9]*\).*/\1/')
PT=$(grep -m1 'AL2-EMIT axis=tgt' "$OUT/full_101.txt" | sed 's/.*pe=\([0-9]*\).*/\1/')
check "$OUT/x_src_101.l" "$PS" 0 m_src ""
grep -q 'AL-PARITY-PASS' "$OUT/maru_m_src.txt" || { echo "AL2-FAIL Maru src"; cat "$OUT/maru_m_src.txt"; exit 1; }
check "$OUT/x_tgt_101.l" "$PT" 1 m_tgt ""
grep -q 'AL-PARITY-PASS' "$OUT/maru_m_tgt.txt" || { echo "AL2-FAIL Maru tgt"; cat "$OUT/maru_m_tgt.txt"; exit 1; }
check "$OUT/x_src_101.l" "$PS" 0 mut_dup dup
grep -q 'AL-PARITY-FAIL' "$OUT/maru_mut_dup.txt" || { echo "AL2-FAIL 중복 변이 통과"; cat "$OUT/maru_mut_dup.txt"; exit 1; }
check "$OUT/x_tgt_101.l" "$PT" 1 mut_mask mask
grep -q 'AL-PARITY-FAIL' "$OUT/maru_mut_mask.txt" || { echo "AL2-FAIL mask 변이 통과"; cat "$OUT/maru_mut_mask.txt"; exit 1; }
check "$OUT/x_tgt_101.l" "$PT" 1 mut_sign sign
grep -q 'AL-PARITY-FAIL' "$OUT/maru_mut_sign.txt" || { echo "AL2-FAIL sign 변이 통과"; cat "$OUT/maru_mut_sign.txt"; exit 1; }

echo "AL2-MARU-PASS src(pe=$PS,axis0) tgt(pe=$PT,axis1) 재현 dups=0, 변이 3종(mask·sign·중복) 거부"
echo "AL2-DUP-GUARD 오라클이 관측 간선 중복 0 을 독립 확인(0421 C2 회귀 감시)"
echo "AL2-DONE-OK"
