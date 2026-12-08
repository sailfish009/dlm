#!/usr/bin/env bash
# 0422a — 규모·예산 headroom 선측정(비NN): 정의역 소진 계측 + N=8/32 대비 + exact halving 예산 초과.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"

clang -O2 -Wall -Wextra -DN=8  -o "$BIN/hr8"  src/hr.c
clang -O2 -Wall -Wextra -DN=32 -o "$BIN/hr32" src/hr.c
"$BIN/hr8"  20 > "$OUT/hr8.txt"
"$BIN/hr32" 20 > "$OUT/hr32.txt"
grep -E '^HR-(FIXTURE|ROW|PE|PRE|H)' "$OUT/hr8.txt" | grep -E 'FIXTURE|ROW|H[1-4]|H2S' || true
grep -E '^HR-(FIXTURE|ROW|PE|PRE|H)' "$OUT/hr32.txt" | grep -E 'FIXTURE|ROW|PE graph=uniform|H[1-4]|H2S' || true

python3 - "$OUT/hr8.txt" "$OUT/hr32.txt" <<'PY'
import re, sys
def load(p):
    t = open(p).read()
    d = {'h': {}, 'pe': {}, 'pre': {}, 'unobs': {}}
    for k in ('H1','H2','H2S','H4'):
        m = re.search(rf'^HR-{k} (\w+)', t, re.M)
        if m: d['h'][k] = m.group(1)
    for m in re.finditer(r'^HR-PE graph=(\w+) arm=(\S+)\s+(.*)$', t, re.M):
        vals = {int(a): int(b) for a, b in re.findall(r'm(\d+)=(\d+)', m.group(3))}
        d['pe'][(m.group(1), m.group(2))] = vals
    for m in re.finditer(r'^HR-PRE graph=(\w+) arm=(\S+)\s+(.*)$', t, re.M):
        vals = {int(a): int(b) for a, b in re.findall(r'm(\d+)=(\d+)', m.group(3))}
        d['pre'][(m.group(1), m.group(2))] = vals
    for m in re.finditer(r'^HR-ROW graph=(\w+)(.*)$', t, re.M):
        d['unobs'][m.group(1)] = {int(a): int(b) for a, b in re.findall(r'm(\d+)_unobs=(\d+)', m.group(2))}
    d['n'] = int(re.search(r'HR-FIXTURE N=(\d+)', t).group(1))
    return d
a, b = load(sys.argv[1]), load(sys.argv[2])   # a=N8, b=N32

# N=8: 정의역 소진 확인 + headroom 없음(H2 FAIL) — 0422 를 N=8 에서 돌리면 안 되는 근거
assert a['unobs']['uniform'][8] == 0, a['unobs']['uniform']
assert a['h'].get('H2') == 'FAIL', a['h']
# N=32: m<<N 에서 미관측 활성 > 0 (일반화 구간) + halving 우세 + 예산 초과
assert b['unobs']['uniform'][12] > 0, b['unobs']['uniform']
for k in ('H1','H2','H2S','H4'):
    assert b['h'].get(k) == 'PASS', (k, b['h'])
for g in ('uniform','hub'):
    for m in (4, 6, 8, 12):
        assert b['pe'][(g,'halving')][m] < b['pe'][(g,'cover_match')][m], (g, m)
# 예산 초과 배율
ratio = max(b['pre'][(g,'halving')][12] for g in ('uniform','hub')) / 200000
print(f"HR-A-PASS 정의역 소진: N=8 m=8 unobs=0(룩업 하한 pe 0) | N=32 m=12 unobs={b['unobs']['uniform'][12]}/40세계")
print(f"HR-HEADROOM-PASS N=32 halving m=4/6/8/12 = "
      f"{b['pe'][('uniform','halving')][4]}/{b['pe'][('uniform','halving')][6]}/"
      f"{b['pe'][('uniform','halving')][8]}/{b['pe'][('uniform','halving')][12]} vs cover_match "
      f"{b['pe'][('uniform','cover_match')][4]}/{b['pe'][('uniform','cover_match')][6]}/"
      f"{b['pe'][('uniform','cover_match')][8]}/{b['pe'][('uniform','cover_match')][12]} (uniform)")
# M1 정정: 세계당 예산과 비교해야 한다. N=32 에서는 세계당 0.29x 로 **예산 안**이다.
pw = max(b['pre'][(g,'halving')][12] for g in ('uniform','hub')) / 20
assert pw < 200000, pw
print(f"HR-BUDGET-CORRECTED exact halving 세계당 pre_ops 최대 {pw:.0f} = 예산 200000의 {pw/200000:.2f}x (예산 안) "
      f"→ '예산 초과' 가정 기각(H3 FAIL 기록), 근사 정당성은 QBC 대조(0422b)에서 나온다")
print(f"HR-SCALE-PASS N=8 에서는 H2 FAIL(headroom 없음), N=32 에서 H2/H2S/H4 PASS · H3 는 세계당 0.29x 로 기각")
PY

echo "HR-DONE-OK"
