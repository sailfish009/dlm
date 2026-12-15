#!/usr/bin/env bash
# dlm 0.0444 — 언어층 게이트 (오프라인).
#  A: 접지(grounded) 게이트가 근거 없는 '반례'와 공허한 참을 0으로 만드는가 (lg.c)
#  B: deep_sem 5형식 정준화 왕복 + 후보 라벨 (rt.l)
set -euo pipefail
cd "$(dirname "$0")"
OUT=out; mkdir -p $OUT
MARU=runtime/maru-socket

# ---- A. grounded gate ----
clang -O2 -Wall -Wextra -o $OUT/lg src/lang/lg.c
$OUT/lg 20 | tee $OUT/lg.txt > /dev/null
grep -q '^LG-DONE' $OUT/lg.txt || { echo "L-A FAIL lg.c incomplete"; exit 1; }
python3 - $OUT/lg.txt <<'PY'
import re,sys
t=open(sys.argv[1]).read()
def arm(n):
    m=re.search(r'^LG-ARM %-7s found=(\d+).*?abstain=(\d+).*?fake_cm=(\d+)\s+vac_true_open=(\d+)\s+vac_true_closed=(\d+)'%n,t,re.M)
    assert m, n
    return dict(found=int(m.group(1)),abstain=int(m.group(2)),fake=int(m.group(3)),
                vo=int(m.group(4)),vc=int(m.group(5)))
r=re.search(r'^LG-P3-REPRO fake_cm=(\d+)\(search\)\+(\d+)\(xrev1\)=(\d+) vac_true_open=(\d+)',t,re.M)
assert r,'no P3 repro'
tot,vo=int(r.group(3)),int(r.group(4))
assert (tot,vo)==(164,98),(tot,vo)          # 대조군 재현 = 측정이 0408 과 같은 픽스처
a={k:arm(k) for k in ('search','xrev1','xgate','sgate')}
assert a['xrev1']['fake']>0 and a['xgate']['fake']==0, a
assert a['xrev1']['vo']>0 and a['xgate']['vo']==0, a
assert a['search']['vc']>0 and a['sgate']['vc']==0, a
assert a['xgate']['found']==a['xrev1']['found'], a   # 게이트 손실 0
assert a['xgate']['abstain']-a['search']['abstain']==a['search']['fake']+a['search']['vc'], a
print(f"L-GROUND PASS fake {a['search']['fake']}+{a['xrev1']['fake']}={tot}->0, vacuous {a['xrev1']['vo']+a['xrev1']['vc']}->0, loss 0 (found {a['xgate']['found']})")
PY

# ---- B. roundtrip ----
# 실제로 필요한 최소 체인 (측정으로 확정): deep_sem 템플릿 + rt 정준화/표면.
# pname/langdata 는 pn-app(리스트 append) 하나 때문에만 필요하다.
# 나머지 lang 파일(fgrammar/sem/agree/certify/an/nm/proof 등)은 트리에 있으나 이 게이트가 쓰지 않는다.
CHAIN="src/maru/boot.l src/dlm/logic.l src/maru/source/adt.l src/dlm/spatial.l src/dlm/infer.l src/dlm/neg.l \
 data/lang/lexfeat_data.l src/dlm/lang/conversion.l src/dlm/lang/lexfeat.l \
 src/dlm/lang/pname.l src/dlm/lang/langdata.l src/dlm/lang/deep_sem.l data/lang/decomp_rules.l src/dlm/lang/decomp.l src/dlm/lang/fgw.l src/dlm/lang/fgrammar.l"
run_rt() { $MARU $CHAIN src/lang/fixture_deep.l src/lang/rt.l; }
run_rt > $OUT/rt_a.txt 2>&1 || true
run_rt > $OUT/rt_b.txt 2>&1 || true
grep -q '^RT-DONE' $OUT/rt_a.txt || { echo "L-RT FAIL no RT-DONE"; tail -5 $OUT/rt_a.txt; exit 1; }
cmp -s $OUT/rt_a.txt $OUT/rt_b.txt || { echo "L-RT FAIL determinism"; exit 1; }
python3 - $OUT/rt_a.txt <<'PY'
import re,sys
t=open(sys.argv[1]).read()
rows=re.findall(r'^RT (\d+)\|(\w+)\|adopt=(\d)\|rt=(\d)\|vec=(\d{4})\|label=(\d)$',t,re.M)
assert len(rows)==10,rows
adopted=[r for r in rows if r[2]=='1']
assert len(adopted)==9,len(adopted)
assert all(r[3]=='1' for r in adopted),[r for r in adopted if r[3]!='1']
kinds=[r[1] for r in adopted]
assert kinds==['fact','fact','fact','state','state','rule','rule','guard','neg'],kinds
pairs=re.findall(r'^RTPAIR (\S+) vec=(\d{4}) label=(\d)$',t,re.M)
assert len(pairs)==2,pairs
assert all(p[2]=='1' for p in pairs),pairs
full=re.search(r'^RT-FULL vec=(\d{4})',t,re.M)
assert full and full.group(1)=='1100',full and full.group(0)
print("L-ROUNDTRIP PASS 9/9 (fact3 state2 rule2 guard1 neg1), pairs 2/2, FULL=1100")
PY
echo "V0513-LANG-ALL-PASS"
