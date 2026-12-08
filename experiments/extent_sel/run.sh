#!/usr/bin/env bash
# 0419 — 외연 추정 → 방향 자동 선택. 0418 픽스처 함정 2건 계측·제거 + iid 표집 주 실험.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"

clang -O2 -Wall -Wextra -o "$BIN/es" src/es.c
for sd in 101 907; do
  "$BIN/es" 20 "$OUT/es_state_$sd.l" "$sd" > "$OUT/full_$sd.txt"
  grep -E '^ES-(FIXTURE|K[1-4]|AMB|TOT|EMIT|TRAP|CONS|MISS|DONE)' "$OUT/full_$sd.txt"
done

python3 - "$OUT/full_101.txt" "$OUT/full_907.txt" <<'PY'
import re, sys
def load(p):
    t = open(p).read()
    g = lambda pat: re.search(pat, t, re.M).groups()
    d = {}
    d['k1'] = re.search(r'^ES-K1 (\w+) emp_edge=(\d+) emp_node=(\d+) vs fixed_min=(\d+) fixed_max=(\d+) \(oracle=(\d+)\)', t, re.M).groups()
    d['total'] = {m.group(1): int(m.group(2)) for m in re.finditer(r'^ES-TOT proto=iid m=12 arm=(\S+)\s+pair_err=(\d+)', t, re.M)}
    d['emit'] = re.search(r'^ES-EMIT-SUM worlds=(\d+) pe=(\d+) cons_viol=(\d+)', t, re.M).groups()
    d['trap'] = re.search(r'^ES-TRAP forced_edges=(\d+) deg_in_changed=(\d+) quota_worlds=(\d+) quota_pos_short=(\d+)', t, re.M).groups()
    d['cons'] = {m.group(1): int(m.group(2)) for m in re.finditer(r'^ES-CONS proto=iid m=(\d+) consistent_avg=(\d+)', t, re.M)}
    d['miss'] = sum(int(x) for x in re.findall(r'=(\d+)', re.search(r'^ES-MISS (.*)$', t, re.M).group(1)))
    return d
a, b = load(sys.argv[1]), load(sys.argv[2])

# 사전 등록 K1: 자동 선택이 양 고정팔을 **엄격히** 이겨야 채택 → 두 시드 모두 미달이면 기각
for d, tag in ((a, '101'), (b, '907')):
    st, pe, pn, pmin, pmax, porc = d['k1']
    assert st == 'FAIL', (tag, st)                       # 기록된 판정을 잠근다
    assert int(pn) >= int(pmax), (tag, pn, pmax)         # emp_node 가 fixed_max 를 못 이긴다
    assert d['emit'][2] == '0'                            # 선택 mask 는 관측과 모순 없음
    assert d['miss'] == 0                                 # 후보 일관집합 공집합 0(치명 버그 회귀 금지)
    assert d['cons']['8'] > d['cons']['12'] >= d['cons']['16']
# 정보가 관측에 있다: 같은 예산 2건 추가(emp_ext)가 방향을 아는 팔(oracle)보다 낫다
for d, tag in ((a, '101'), (b, '907')):
    assert d['total']['emp_ext'] < d['total']['oracle_dir'], (tag, d['total'])
    assert d['total']['emp_ext'] < d['total']['fixed_max'], (tag, d['total'])
# 함정 계측: quota 고정 할당량 고갈이 실제로 발생한다
assert int(a['trap'][3]) > 0 and int(a['trap'][0]) > 0
print(f"ES-A-PASS K1 기각(양 시드): emp_node {a['k1'][2]}/{b['k1'][2]} >= fixed_max {a['k1'][4]}/{b['k1'][4]} "
      f"| oracle 상한 {a['k1'][5]}/{b['k1'][5]} | 예산 2건 추가 emp_ext {a['total']['emp_ext']}/{b['total']['emp_ext']} "
      f"< oracle {a['total']['oracle_dir']}/{b['total']['oracle_dir']} | 일관집합 m8/m12/m16 = {a['cons']['8']}/{a['cons']['12']}/{a['cons']['16']}")
print(f"ES-TRAP-PASS quota_pos_short={a['trap'][3]}/{a['trap'][2]} deg_in_changed={a['trap'][1]} forced_edges={a['trap'][0]} "
      f"(0418 샘플러·보정 순서 함정 재현)")
PY

# Maru 독립 재계산 + 변이 2종
M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
check() {
  { cat "$1"; echo "(define es-expect (list $2 $3))"; cat src/es_check.l; } > "$OUT/unit_$4.l"
  case "$5" in
    mask) python3 - "$OUT/unit_$4.l" <<'PY'
import sys
p = sys.argv[1]; t = open(p).read()
pat = "(list 1 0 0 0 0 0 0 0)"
i = t.find(pat)
assert i > 0, "mask 변이 대상 없음"
open(p, "w").write(t[:i] + "(list 1 1 0 0 0 0 0 0)" + t[i + len(pat):])
PY
      ;;
    sign) python3 - "$OUT/unit_$4.l" <<'PY'
import sys, re
p = sys.argv[1]; t = open(p).read()
m = re.search(r'\(list (\d+(?: \d+)+)\) \(list (\d+(?: \d+)+)\) \(list (\d+ \d+ \d+ \d+ \d+ \d+ \d+ \d+)\)', t)
assert m, "sign 변이 대상 없음"
signs = m.group(2).split()
signs[0] = '0' if signs[0] == '1' else '1'
t = t[:m.start(2)] + ' '.join(signs) + t[m.end(2):]
open(p, "w").write(t)
PY
      ;;
  esac
  "$M" "$BOOT" "$OUT/unit_$4.l" > "$OUT/maru_$4.txt" 2>&1 || true
  tail -2 "$OUT/maru_$4.txt"
}
check "$OUT/es_state_101.l" 59 0 m101 ""
grep -q 'ES-PARITY-PASS' "$OUT/maru_m101.txt" || { echo "ES-FAIL Maru 101 불일치"; cat "$OUT/maru_m101.txt"; exit 1; }
check "$OUT/es_state_907.l" 70 0 m907 ""
grep -q 'ES-PARITY-PASS' "$OUT/maru_m907.txt" || { echo "ES-FAIL Maru 907 불일치"; cat "$OUT/maru_m907.txt"; exit 1; }
check "$OUT/es_state_101.l" 59 0 mut_mask mask
grep -q 'ES-PARITY-FAIL' "$OUT/maru_mut_mask.txt" || { echo "ES-FAIL mask 변이 통과"; cat "$OUT/maru_mut_mask.txt"; exit 1; }
check "$OUT/es_state_101.l" 59 0 mut_sign sign
grep -q 'ES-PARITY-FAIL' "$OUT/maru_mut_sign.txt" || { echo "ES-FAIL sign 변이 통과"; cat "$OUT/maru_mut_sign.txt"; exit 1; }

echo "ES-MARU-PASS 101(pe59/0) 907(pe70/0) 재현, 변이 2종(선택mask·관측부호) 거부"
echo "ES-VERDICT 자동방향=기각(K1 양 시드 FAIL) 기권정책=기각(K4 FAIL) 정보는관측=채택(예산2건>방향지식)"
echo "ES-DONE-OK"
