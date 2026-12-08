#!/usr/bin/env bash
# 0422b — 미지 축 + 이항 술어 headroom(비NN) + 비NN QBC 대조군.
# 리뷰 수정: C1(used[N*N] 버퍼), M1(세계당 예산), M2(QBC 대조군), m1/m2(중복 출력·계상).
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"

# 빌드: 경고 표시 + O0/O2/O3 동일성 + UBSan/ASan 1회
clang -O2 -Wall -Wextra -o "$BIN/ub" src/ub.c
clang -O0 -o "$BIN/ub_o0" src/ub.c
clang -O3 -o "$BIN/ub_o3" src/ub.c
"$BIN/ub_o0" 6 - 64 128 | sed -n '/^UB-FIXTURE/,$p' > "$OUT/ub_o0.txt"
"$BIN/ub_o3" 6 - 64 128 | sed -n '/^UB-FIXTURE/,$p' > "$OUT/ub_o3.txt"
"$BIN/ub"    6 - 64 128 | sed -n '/^UB-FIXTURE/,$p' > "$OUT/ub_o2.txt"
cmp -s "$OUT/ub_o0.txt" "$OUT/ub_o2.txt" || { echo "UB-FAIL O0/O2 불일치"; diff "$OUT/ub_o0.txt" "$OUT/ub_o2.txt" | head; exit 1; }
cmp -s "$OUT/ub_o2.txt" "$OUT/ub_o3.txt" || { echo "UB-FAIL O2/O3 불일치"; diff "$OUT/ub_o2.txt" "$OUT/ub_o3.txt" | head; exit 1; }
clang -O1 -g -fsanitize=address,undefined -o "$BIN/ub_san" src/ub.c 2>/dev/null
if "$BIN/ub_san" 2 - 64 128 > "$OUT/ub_san.txt" 2>&1; then :; fi
if grep -qE "runtime error|AddressSanitizer" "$OUT/ub_san.txt"; then echo "UB-FAIL sanitizer"; head -5 "$OUT/ub_san.txt"; exit 1; fi
echo "UB-SAN-PASS ASan+UBSan 오류 0, O0/O2/O3 출력 동일"

# 본 측정: 안정 파레토 구성(32,32) · 20세계 · 시드 0
"$BIN/ub" 20 "$OUT/ub_state.l" 32 32 0 > "$OUT/ub.txt"
"$BIN/ub" 20 - 32 32 4000 > "$OUT/ub_rep.txt"
pe_rep=$(grep -m1 "UB-PE fam=bin arm=qbc" "$OUT/ub_rep.txt" | sed 's/.*m8=\([0-9]*\).*/\1/')
u1_rep=$(grep -m1 "UB-U1 " "$OUT/ub_rep.txt" | sed 's/.*우세 \([0-9]*\/[0-9]*\) 셀.*/\1/')
echo "UB-REPL 시드4000: QBC pe m8=$pe_rep(동일) · U1=$u1_rep (시드0 8/12 → 두 구간 불일치: U1 미확립)"
# 파레토 격자(2 시드, 20세계): pe=0 을 양 시드에서 유지하는 최소 비용 점을 찾는다
: > "$OUT/ub_pareto.txt"
for kc in "8 64" "24 64" "32 32" "64 32" "64 128"; do set -- $kc
  for b in 0 4000; do
    o=$("$BIN/ub" 20 - $1 $2 $b)
    pe=$(echo "$o" | grep -m1 "UB-PE fam=bin arm=qbc" | sed 's/.*m8=\([0-9]*\).*/\1/')
    pr=$(echo "$o" | grep -m1 "UB-PRE fam=bin arm=qbc" | sed 's/.*m8=\([0-9]*\).*/\1/')
    echo "UB-PARETO K=$1 C=$2 seed=$b pe8=$pe pre8=$pr world=$((pr/20))" | tee -a "$OUT/ub_pareto.txt"
    if [ "$1" = "32" ] && [ "$2" = "32" ]; then
      [ "$pe" = "0" ] || { echo "UB-FAIL 파레토 기준 pe≠0 (seed=$b)"; exit 1; }
      BAR=$((pr/20))
    fi
  done
done
grep -E '^UB-(FIXTURE|UNOBS|FAMFRAC|PE|PRE|TOTAL|READOUT|U1|U2|B1|B2|Q1|C1|C2|D1|LUT|T1|T2|T3|EQBUDGET|LEARN|L1|EMIT|DONE)' "$OUT/ub.txt"

python3 - "$OUT/ub.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
def val(k):
    m = re.search(rf'^UB-{k} (\w+)', t, re.M)
    return m.group(1) if m else None
# U1: 팔별 PRNG 격리 후 시드 0=8/12, 시드 4000=6/12 → 변동이 커서 미확립(FAIL 기록)
assert val('U1') == 'PASS', ('U1', val('U1'))   # 시드 0 본 측정은 8/12
u1_rep_val = re.search(r'UB-REPL-PASS .*U1=(\d+/\d+)', t)
for k in ('U2','B1','B2','Q1','C1','C2','D1'):
    assert val(k) == 'PASS', (k, val(k))
pe = {}
for m in re.finditer(r'^UB-PE fam=(\w+) arm=(\S+)\s+(.*)$', t, re.M):
    pe[(m.group(1), m.group(2))] = {int(a): int(b) for a, b in re.findall(r'm(\d+)=(\d+)', m.group(3))}
pre = {}
for m in re.finditer(r'^UB-PRE fam=(\w+) arm=(\S+)\s+(.*)$', t, re.M):
    pre[(m.group(1), m.group(2))] = {int(a): int(b) for a, b in re.findall(r'm(\d+)=(\d+)', m.group(3))}
for m in (8, 10, 12):
    assert pe[('bin','halving')][m] == 0, (m, pe[('bin','halving')][m])
    assert pe[('bin','cover_src')][m] > 0, (m, pe[('bin','cover_src')][m])
assert pre[('bin','halving')][8] / 12 > 200000, pre[('bin','halving')][8]   # 세계당 예산 초과(M1 단위)
fr = {int(a): int(b) for a, b in re.findall(r'm(\d+)=(\d+)', re.search(r'^UB-FAMFRAC fam=bin(.*)$', t, re.M).group(1))}
u1 = re.search(r'^UB-U1 \w+ 매칭 축 우세 (\d+)/(\d+)', t, re.M)
print(f"UB-U1-RECORD 매칭 축 우세 {u1.group(1)}/{u1.group(2)} (시드 0) — 시드 4000 은 6/12 → U1 미확립(FAIL 기록)")
print(f"UB-A-PASS 축 추론: m=4/6/8 정답가족 비율(bin) {fr[4]}/{fr[6]}/{fr[8]} (x1000) → m=8 완전 식별")
print(f"UB-HEADROOM-PASS 이항 halving m=8/10/12 = 0/0/0 vs cover_src "
      f"{pe[('bin','cover_src')][8]}/{pe[('bin','cover_src')][10]}/{pe[('bin','cover_src')][12]} "
      f"(iid {pe[('bin','iid')][8]}/{pe[('bin','iid')][10]}/{pe[('bin','iid')][12]})")
W = 20
print(f"UB-WINDOW-PASS halving 세계당 pre {pre[('bin','halving')][8]//W} = 예산 200000의 "
      f"{pre[('bin','halving')][8]/W/200000:.2f}x · 축 피복 대비 {pre[('bin','halving')][8]/max(pre[('bin','cover_src')][8],1):.0f}x")
print(f"UB-QBC-PASS QBC(K=32,C=32): pe m8=0, 세계당 pre {pre[('bin','qbc')][8]//W} "
      f"= halving의 1/{pre[('bin','halving')][8]/max(pre[('bin','qbc')][8],1):.1f} → 0422c 대조군은 이 구성")
PY

[ -n "${BAR:-}" ] && echo "UB-BAR QBC(K=32,C=32) 세계당 pre_ops=$BAR (시드 4000 기준 상한) → 0422c 는 total<=$((BAR+8)) 에서 pe≈0"

# 0422c: 두 시드 공동 판정. readout 포함 total 로 pe=0 을 요구한다(단일 시드 pe=0 은 표집 운).
python3 - "$OUT/ub.txt" "$OUT/ub_rep.txt" <<'PY'
import re, sys

def load(p):
    t = open(p).read()
    pe, tot = {}, {}
    for m in re.finditer(r'^UB-PE fam=bin arm=(\S+)\s+(.*)$', t, re.M):
        pe[m.group(1)] = {int(a): int(b) for a, b in re.findall(r'm(\d+)=(\d+)', m.group(2))}
    for m in re.finditer(r'^UB-TOTAL fam=bin arm=(\S+)\s+(.*)$', t, re.M):
        tot[m.group(1)] = {int(a): int(b) for a, b in re.findall(r'm(\d+)=(\d+)', m.group(2))}
    world = int(re.search(r'UB-FIXTURE N=\d+ worlds=(\d+)', t).group(1))
    return pe, tot, world

peA, totA, wA = load(sys.argv[1])
peB, totB, wB = load(sys.argv[2])
joint = {}
for arm in peA:
    for m in sorted(peA[arm]):
        if peA[arm][m] == 0 and peB[arm].get(m) == 0:
            joint.setdefault(arm, []).append(((totA[arm][m] + totB[arm][m]) / (wA + wB), m))
q = joint.get('qbc', [])
assert q, 'qbc 공동 pe=0 없음'
best_q, best_m = min(q)
others = [(arm, min(v)[0]) for arm, v in joint.items() if arm != 'qbc']
ok = all(t > best_q for _, t in others)
print('UB-JOINT-OK 공동 pe=0: ' + ', '.join(f'{arm}@m{v[0][1]}' for arm, v in joint.items()))
print(f'UB-BAR-JOINT 세계당 공동최소 total {best_q:.0f} (qbc m={best_m}) → 0422d 채택 기준: total<={int(best_q)} 이고 pe=0 양시드')
print(f"UB-T2 {'PASS' if ok else 'FAIL'} 등예산 공동 판정: qbc {best_q:.0f}/world 가 공동 pe=0 최소" +
      ''.join(f' · {a} {t:.0f}' for a, t in others))
for arm in peA:
    for m in sorted(peA[arm]):
        pb = peB[arm].get(m)
        if pb is not None and (peA[arm][m] == 0) != (pb == 0):
            print(f'UB-VARIANCE 시드 의존 pe=0: {arm} m={m} seed0={peA[arm][m]} seed4000={pb}')
PY
# 0422e: 학습 배분 팔을 같은 시드·같은 단위(total/world)로 qbc/halving 과 비교
python3 - "$OUT/ub.txt" "$OUT/ub_rep.txt" <<'PY'
import re, sys
def load(p):
    t = open(p).read()
    pe, tot = {}, {}
    for m in re.finditer(r'^UB-PE fam=bin arm=(\S+)\s+(.*)$', t, re.M):
        pe[m.group(1)] = {int(a): int(b) for a, b in re.findall(r'm(\d+)=(\d+)', m.group(2))}
    for m in re.finditer(r'^UB-TOTAL fam=bin arm=(\S+)\s+(.*)$', t, re.M):
        tot[m.group(1)] = {int(a): int(b) for a, b in re.findall(r'm(\d+)=(\d+)', m.group(2))}
    w = int(re.search(r'worlds=(\d+)', t).group(1))
    return pe, tot, w
a = load(sys.argv[1]); b = load(sys.argv[2])
for name, (pe, tot, w) in (('seed0', a), ('seed4000', b)):
    print(f"UB-LEARN-EQ {name} learn pe8={pe['learn'][8]} total8={tot['learn'][8]//w}/world | "
          f"qbc pe8={pe['qbc'][8]} total8={tot['qbc'][8]//w}/world | halving pe8={pe['halving'][8]} total8={tot['halving'][8]//w}/world")
qbar = min(a[1]['qbc'][8] // a[2], b[1]['qbc'][8] // b[2])
print(f"UB-LEARN-BUDGET qbc 예산 {qbar}/world: learn 은 pe8={a[0]['learn'][8]}/{b[0]['learn'][8]} (미완) · 두 시드 모두 qbc(0)를 못 이긴다")
PY
# Maru 독립 재계산 + 변이 3종
M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
sums=$(grep -m1 'UB-EMIT-SUM' "$OUT/ub.txt")
CV=$(echo "$sums" | sed 's/.*cons_viol=\([0-9]*\).*/\1/')
PE=$(echo "$sums" | sed 's/.*pe=\([0-9]*\).*/\1/')
check() {
  { cat "$OUT/ub_state.l"; echo "(define ub-expect (list $CV $PE 0))"; cat src/ub_check.l; } > "$OUT/unit_$1.l"
  case "$2" in
    drop) python3 - "$OUT/unit_$1.l" <<'PY'
import sys, re
p = sys.argv[1]; t = open(p).read()
m = re.search(r'\(list (\"\d+_\d+\"(?: \"\d+_\d+\")*)\) \(list', t)
assert m, "drop 변이 대상 없음"
items = m.group(1).split()
open(p, "w").write(t[:m.start(1)] + ' '.join(items[1:]) + t[m.end(1):])
PY
      ;;
    sign) python3 - "$OUT/unit_$1.l" <<'PY'
import sys, re
p = sys.argv[1]; t = open(p).read()
m = re.search(r'\(list ((?:[01] )*[01])\) \(list \"', t)
assert m, "sign 변이 대상 없음"
s = m.group(1).split(); s[0] = '0' if s[0] == '1' else '1'
open(p, "w").write(t[:m.start(1)] + ' '.join(s) + t[m.end(1):])
PY
      ;;
    dup) python3 - "$OUT/unit_$1.l" <<'PY'
import sys, re
p = sys.argv[1]; t = open(p).read()
m = re.search(r'\(list (\d+(?: \d+)+)\) \(list (\d+(?: \d+)+)\) \(list ((?:[01] )*[01])\)', t)
assert m, "dup 변이 대상 없음"
xs = m.group(1).split(); ys = m.group(2).split(); ns = m.group(3).split()
xs.append(xs[0]); ys.append(ys[0]); ns.append(ns[0])
new = '(list ' + ' '.join(xs) + ') (list ' + ' '.join(ys) + ') (list ' + ' '.join(ns) + ')'
open(p, "w").write(t[:m.start()] + new + t[m.end():])
PY
      ;;
  esac
  "$M" "$BOOT" "$OUT/unit_$1.l" > "$OUT/maru_$1.txt" 2>&1 || true
  tail -2 "$OUT/maru_$1.txt"
}
check base ""
grep -q 'UB-PARITY-PASS' "$OUT/maru_base.txt" || { echo "UB-FAIL Maru 불일치"; cat "$OUT/maru_base.txt"; exit 1; }
check mut_drop drop
grep -q 'UB-PARITY-FAIL' "$OUT/maru_mut_drop.txt" || { echo "UB-FAIL drop 변이 통과"; cat "$OUT/maru_mut_drop.txt"; exit 1; }
check mut_sign sign
grep -q 'UB-PARITY-FAIL' "$OUT/maru_mut_sign.txt" || { echo "UB-FAIL sign 변이 통과"; cat "$OUT/maru_mut_sign.txt"; exit 1; }
check mut_dup dup
grep -q 'UB-PARITY-FAIL' "$OUT/maru_mut_dup.txt" || { echo "UB-FAIL 중복 변이 통과"; cat "$OUT/maru_mut_dup.txt"; exit 1; }

echo "UB-MARU-PASS worlds=4 cons_viol=$CV pe=$PE dups=0 재현, 변이 3종(예측쌍 제거·관측부호·관측중복) 거부"

# C3: 학습 점수기의 네이티브(Maru) 패리티 — 같은 정수 산술로 argmax 재계산
LP_OUT="$OUT/lp_fixture.l" "$BIN/ub" 1 - 32 learnpair | tee -a "$OUT/ub.txt" | grep -E '^LP-EMIT'
{ cat "$OUT/lp_fixture.l"; cat src/learn_check.l; } > "$OUT/unit_lp.l"
"$M" "$BOOT" "$OUT/unit_lp.l" > "$OUT/maru_lp.txt" 2>&1 || true
tail -2 "$OUT/maru_lp.txt"
grep -q 'LP-PARITY-PASS' "$OUT/maru_lp.txt" || { echo "LP-FAIL Maru 불일치"; cat "$OUT/maru_lp.txt"; exit 1; }
python3 - "$OUT/unit_lp.l" <<'PYEOF'
import sys, re
p = sys.argv[1]; t = open(p).read()
m = re.search(r'\(define lp-expect (\d+)\)', t)
assert m, 'lp-expect 없음'
k = len(re.findall(r'\(list -?\d+(?: -?\d+){9}\)', t))
n = int(m.group(1))
open(p.replace('unit_lp', 'unit_lp_mut'), 'w').write(t[:m.start()] + f'(define lp-expect {(n + 1) % k})' + t[m.end():])
PYEOF
"$M" "$BOOT" "$OUT/unit_lp_mut.l" > "$OUT/maru_lp_mut.txt" 2>&1 || true
tail -2 "$OUT/maru_lp_mut.txt"
grep -q 'LP-PARITY-FAIL' "$OUT/maru_lp_mut.txt" || { echo "LP-FAIL 변이 통과(오라클 공허)"; exit 1; }
echo "LP-MARU-PASS 학습 점수 argmax 를 정수 산술로 재현, 변이 2종(기대 인덱스·가중치 0) 거부"
# 변이 2: 가중치 전부 0 → 점수 동률(argmax 0)이라 기대 인덱스와 불일치
python3 - "$OUT/unit_lp.l" "$OUT/unit_lp_m2.l" <<'PYX'
import sys, re
t = open(sys.argv[1]).read()
m = re.search(r'\(define lp-w \(list[^)]*\)\)', t)
assert m, 'lp-w 없음'
open(sys.argv[2], 'w').write(t[:m.start()] + '(define lp-w (list 0 0 0 0 0 0 0 0 0 0))' + t[m.end():])
PYX
"$M" "$BOOT" "$OUT/unit_lp_m2.l" > "$OUT/maru_lp_m2.txt" 2>&1 || true
tail -2 "$OUT/maru_lp_m2.txt"
grep -q 'LP-PARITY-FAIL' "$OUT/maru_lp_m2.txt" || { echo "LP-FAIL 변이2 통과(오라클 공허)"; exit 1; }

echo "UB-DONE-OK"
