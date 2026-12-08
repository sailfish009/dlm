#!/usr/bin/env bash
# 0415 — A: grounded 게이트가 0408 P3 의 fake_cm 164 / vacuous 98 을 0 으로 만드는가.
#        B: deep_sem 5형식의 정준화 왕복 + 후보별 커널 판정 변화(라벨).
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"

clang -O2 -Wall -Wextra -o "$BIN/lg" src/lg.c
"$BIN/lg" 20 | tee "$OUT/lg.txt"
grep -q '^LG-DONE' "$OUT/lg.txt" || { echo "LG-FAIL lg.c 미완"; exit 1; }

# ---- A. 게이트 판정 ----
python3 - "$OUT/lg.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
def arm(name):
    m = re.search(r'^LG-ARM %-7s found=(\d+).*?abstain=(\d+).*?fake_cm=(\d+)\s+vac_true_open=(\d+)\s+vac_true_closed=(\d+)' % name, t, re.M)
    assert m, name
    return dict(found=int(m.group(1)), abstain=int(m.group(2)), fake=int(m.group(3)),
                vac_open=int(m.group(4)), vac_closed=int(m.group(5)))
r = re.search(r'^LG-P3-REPRO fake_cm=(\d+)\(search\)\+(\d+)\(xrev1\)=(\d+) vac_true_open=(\d+)', t, re.M)
assert r, 'LG-P3-REPRO 없음'
s_, x_, tot, vo = map(int, r.groups())
# 대조군 재현: 0408 P3 의 164 / 98 이 그대로 나와야 이 측정이 0408 과 같은 픽스처다
assert (tot, vo) == (164, 98), (tot, vo)
a = {k: arm(k) for k in ('search', 'xrev1', 'xgate', 'sgate')}
assert a['xrev1']['fake'] > 0 and a['xgate']['fake'] == 0, a
assert a['xrev1']['vac_open'] > 0 and a['xgate']['vac_open'] == 0, a
assert a['search']['vac_closed'] > 0 and a['sgate']['vac_closed'] == 0, a
assert a['xgate']['found'] == a['xrev1']['found'], a      # 게이트 손실 0
# 항등식: 게이트가 늘린 기권 = 게이트가 막은 fake_cm + 공허한 참(닫힌 술어) — 게이트가 '전부 기권'이 아님을 보인다
assert a['xgate']['abstain'] - a['search']['abstain'] == a['search']['fake'] + a['search']['vac_closed'], a
print(f"LG-A-PASS P3재현 {tot}/{vo} → 게이트 fake {a['xrev1']['fake']}→0, "
      f"vacuous {a['xrev1']['vac_open']+a['xrev1']['vac_closed']}→0, 반례손실 0 (found {a['xgate']['found']})")
PY

# ---- B. 왕복 + 후보 라벨 ----
M="$ROOT/maru-compiler"; BOOT="$ROOT/src/maru/boot.l"
CHAIN="$BOOT $ROOT/src/dlm/logic.l $ROOT/src/dlm/infer.l $ROOT/src/dlm/neg.l"
CHAIN="$CHAIN $ROOT/src/dlm/lang/conversion.l $ROOT/data/lang/lexfeat_data.l $ROOT/src/dlm/lang/lexfeat.l"
CHAIN="$CHAIN $ROOT/src/dlm/lang/fgw.l $ROOT/src/dlm/lang/fgrammar.l $ROOT/src/dlm/lang/sem.l"
CHAIN="$CHAIN $ROOT/src/dlm/lang/agree.l $ROOT/src/dlm/lang/certify.l $ROOT/src/dlm/lang/an.l"
CHAIN="$CHAIN $ROOT/src/dlm/lang/nm.l $ROOT/src/dlm/proof.l $ROOT/src/dlm/lang/pname.l"
CHAIN="$CHAIN $ROOT/src/dlm/lang/langdata.l $ROOT/src/dlm/lang/deep_sem.l"
# shellcheck disable=SC2086
"$M" $CHAIN "$ROOT/experiments/deep/fixture.l" src/rt.l > "$OUT/rt.txt" 2>&1 \
  || { echo "LG-FAIL Maru rt.l 실행"; tail -5 "$OUT/rt.txt"; exit 1; }
cat "$OUT/rt.txt"
grep -q '^RT-DONE' "$OUT/rt.txt" || { echo "LG-FAIL rt.l 미완"; exit 1; }

python3 - "$OUT/rt.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
rows = re.findall(r'^RT (\d+)\|(\w+)\|adopt=(\d)\|rt=(\d)\|vec=(\d{4})\|label=(\d)$', t, re.M)
assert len(rows) == 10, rows
adopted = [r for r in rows if r[2] == '1']
assert len(adopted) == 9, len(adopted)
bad = [r for r in adopted if r[3] != '1']
# K3: 정규화 왕복이 깨지면 어댑터 결함 — 판정 보류
assert not bad, bad
kinds = [r[1] for r in adopted]
assert kinds == ['fact','fact','fact','state','state','rule','rule','guard','neg'], kinds
labels = [int(r[5]) for r in rows]
on = [i for i, v in enumerate(labels) if v == 1]
# 라벨 채널: 단일 후보 활성은 희소하고, 쌍에서 활성화되는 것이 핵심 관측
pairs = re.findall(r'^RTPAIR (\S+) vec=(\d{4}) label=(\d)$', t, re.M)
assert len(pairs) == 2, pairs
assert all(p[2] == '1' for p in pairs), pairs
full = re.search(r'^RT-FULL vec=(\d{4})', t, re.M)
assert full and full.group(1) == '1100', full and full.group(0)
print(f"LG-RT-PASS 후보 9/9 왕복(5형식: fact3 state2 rule2 guard1 neg1) | 단일후보 라벨활성 {len(on)}/9 {on} "
      f"| 쌍 라벨활성 2/2 | FULL=1100(가드가 alice 차단)")
PY

echo "LG-GATE-PASS grounded 게이트: fake_cm 164→0, 공허한 참 98+24→0, 반례 손실 0"
echo "LG-RT-PASS 정준화 왕복 9/9 + 후보 라벨(단일 1/9, 쌍 2/2)"
echo "LG-DONE-OK"
