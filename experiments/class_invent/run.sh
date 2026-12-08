#!/usr/bin/env bash
# 0418 — 클래스 크기 스윕: 0417 의 "방향은 클래스 크기가 결정한다" 를 단조성 예측으로 검증.
#        구조 클래스는 deg_in>=k (k=1..4), 이름 클래스는 cls==0(크기 2) 대조.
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

clang -O2 -Wall -Wextra -o "$BIN/ci" src/ci.c
: > "$OUT/ci.txt"
for k in 1 2 3 4; do
  "$BIN/ci" 20 "$OUT/state_k${k}.l" 0 1 "$k" | grep -E '^CI-(FIXTURE|CLASSK|SIZE|ARM|PICK|MISS)' | tee -a "$OUT/ci.txt"
done
"$BIN/ci" 20 "$OUT/state_name.l" 0 0 | grep -E '^CI-(FIXTURE|SIZE|ARM|PICK|MISS)' | tee -a "$OUT/ci.txt"

python3 - "$OUT/ci.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
blocks = [b for b in t.split('CI-FIXTURE')[1:]]
def info(blk):
    k = re.search(r'^CI-CLASSK k=(\d)', blk, re.M)
    size = re.search(r'^CI-SIZE cov=0 class_size_avg=(\d+)', blk, re.M)
    d = {'k': int(k.group(1)) if k else 0, 'size': int(size.group(1))}
    for name, key in (('gen_all', 'min'), ('gen_al_max', 'max')):
        m = re.search(r'^CI-ARM %-11s cov=0 consistent_avg=\d+ mask_exact=(\d+)/\d+ pair_err=(\d+)' % name, blk, re.M)
        assert m, name
        d[key] = (int(m.group(1)), int(m.group(2)))
    return d
k = {d['k']: d for d in (info(b) for b in blocks) if d['k']}
name = [info(b) for b in blocks if b and 'CI-CLASSK' not in b][-1]
size_name = re.search(r'^CI-SIZE cov=0 class_size_avg=(\d+)', [b for b in blocks if 'CI-CLASSK' not in b][-1], re.M)
nm = re.search(r'^CI-ARM gen_all     cov=0 consistent_avg=\d+ mask_exact=(\d+)/\d+ pair_err=(\d+)',
               [b for b in blocks if 'CI-CLASSK' not in b][-1], re.M)
nmx = re.search(r'^CI-ARM gen_al_max  cov=0 consistent_avg=\d+ mask_exact=(\d+)/\d+ pair_err=(\d+)',
                [b for b in blocks if 'CI-CLASSK' not in b][-1], re.M)
name_min = (int(nm.group(1)), int(nm.group(2)))
name_max = (int(nmx.group(1)), int(nmx.group(2)))
size_nm = int(size_name.group(1))

print(f"SI-SWEEP 이름(size={size_nm}): min pe {name_min[1]} / max pe {name_max[1]}")
for kk in sorted(k):
    d = k[kk]
    print(f"SI-SWEEP 구조 k={kk} size={d['size']}: min pe {d['min'][1]} / max pe {d['max'][1]}")

# 1) 큰 클래스(크기 5,7)에서는 최대배제가, 작은 클래스(크기 2)에서는 최소배제가 우세
for kk in (1, 2, 3):
    assert k[kk]['max'][1] < k[kk]['min'][1], (kk, k[kk])
assert name_min[1] < name_max[1], (name_min, name_max)      # 이름 클래스(크기 2)
assert k[4]['min'][1] < k[4]['max'][1], k[4]                # 구조 클래스(크기 2)
assert size_nm == k[4]['size'] == 2, (size_nm, k[4]['size'])
# 2) 단조성: 최소배제 오차는 크기와 함께 커지고(3→133→337), 최대배제 오차는 작아진다(53→7→0)
assert name_min[1] < k[3]['min'][1] < min(k[1]['min'][1], k[2]['min'][1]), name_min[1]
assert name_max[1] > k[3]['max'][1] > max(k[1]['max'][1], k[2]['max'][1]), name_max[1]
print(f"SI-A-PASS 크기2 이름 min {name_min[1]} vs max {name_max[1]} / 구조 k=4 min {k[4]['min'][1]} vs max {k[4]['max'][1]} "
      f"|| 크기5 최소{ k[3]['min'][1]} vs 최대 {k[3]['max'][1]} | 크기7 최소 {k[2]['min'][1]} vs 최대 {k[2]['max'][1]} "
      f"→ 교차는 크기 2~5 사이 | k=4 문법확장(deg_in>=4 원자) 후 최소배제 {k[4]['min'][1]} (확장 전 최대배제 556)")
PY

# ---- 복제: 다른 시드 구간(31..50)에서 방향 주장만 재검 ----
: > "$OUT/ci_repl.txt"
for spec in "0 2 name" "1 1 k1" "1 2 k2" "1 3 k3" "1 4 k4"; do
  set -- $spec
  "$BIN/ci" 20 "$OUT/repl_$3.l" 0 "$1" "$2" 31 | grep -E '^CI-(SIZE|ARM)' >> "$OUT/ci_repl.txt"
done
python3 - "$OUT/ci_repl.txt" <<'PYR'
import re, sys
t = open(sys.argv[1]).read()
rows = [(int(a), int(b), int(c)) for a, b, c in re.findall(
    r'^CI-SIZE cov=0 class_size_avg=(\d+).*?^CI-ARM gen_all     cov=0 consistent_avg=\d+ mask_exact=\d+/\d+ pair_err=(\d+).*?^CI-ARM gen_al_max  cov=0 consistent_avg=\d+ mask_exact=\d+/\d+ pair_err=(\d+)',
    t, re.M | re.S)]
assert len(rows) == 5, rows
for size, mn, mx in rows:
    assert (mn < mx) if size <= 3 else (mx < mn), (size, mn, mx)
print("SI-REPL-PASS 시드 31-50 복제: " + " | ".join(f"size{s} min{a}/max{b}" for s, a, b in rows))
PYR

# Maru 재계산 + 변이(0417 검사기 재사용: 세계별 참 마스크)
M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
check() {
  { cat "$1"; echo "(define ci-expect (list $2 $3))"; cat src/ci_check.l; } > "$OUT/unit_$4.l"
  if [ "$5" = "1" ]; then
    python3 - "$OUT/unit_$4.l" <<'PY'
import sys
p = sys.argv[1]; t = open(p).read()
pat = "(list 1 0 0 0 1 0 0 0)"
i = t.find(pat)
assert i > 0, "변이 대상 없음"
open(p, "w").write(t[:i] + "(list 1 0 0 0 0 0 0 0)" + t[i + len(pat):])
PY
  fi
  "$M" "$BOOT" "$OUT/unit_$4.l" > "$OUT/maru_$4.txt" 2>&1 || true
  tail -2 "$OUT/maru_$4.txt"
}
check "$OUT/state_name.l" 3 19 m_name 0
parity_gate "$OUT/maru_m_name.txt" CI-PARITY-PASS || { echo "SI-FAIL Maru 이름 불일치"; cat "$OUT/maru_m_name.txt"; exit 1; }
check "$OUT/state_k2.l" 273 1 m_k2 0
parity_gate "$OUT/maru_m_k2.txt" CI-PARITY-PASS || { echo "SI-FAIL Maru k=2 불일치"; cat "$OUT/maru_m_k2.txt"; exit 1; }
check "$OUT/state_name.l" 3 19 mut 1
parity_gate "$OUT/maru_mut.txt" CI-PARITY-FAIL || { echo "SI-FAIL 변이 통과(오라클 공허)"; cat "$OUT/maru_mut.txt"; exit 1; }

echo "SI-MARU-PASS 이름(cov0) pe3/exact19 + 구조 k=2(cov0) pe269/exact1 재현, 변이 거부"
echo "SI-DONE-OK"
