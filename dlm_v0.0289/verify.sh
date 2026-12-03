#!/usr/bin/env bash
# dlm 0.0287 — 단일 트리 통합: dlm 커널(추론·증명·기저) + 언어층(lang/) + 교차 경계.
#
# 게이트(사전등록, docs/release-0287.md):
#   A. 커널 회귀: 0.0286 native active / TTT (변경 없음)
#   B. 언어 회귀: sem458 + 증명서 + an + eq + surface + nm (meowdlm 0.0071 동일)
#   C. 교차 경계: 문장→원자→커널 폐쇄→증명→표면→역파싱 (dlm infer/proof 만 사용)
#
# 환경: LANG_CHUNKS=200 이면 sem 코퍼스 200문장만(0.0288 기본), 1000 이면 0.0287 전체.
#       LANG_FULL=1 이면 an 코퍼스 청크(느림)까지 실행.
set -euo pipefail
cd "$(dirname "$0")"
M="$PWD/maru-compiler"
export MARU="$M"

BOOT=src/maru/boot.l
CONV=src/dlm/lang/conversion.l
LDATA=data/lang/lexfeat_data.l
LEX=src/dlm/lang/lexfeat.l
FGW=src/dlm/lang/fgw.l
FGR=src/dlm/lang/fgrammar.l
SEM=src/dlm/lang/sem.l
SYN=src/dlm/lang/syntax.l
AGR=src/dlm/lang/agree.l
CERT=src/dlm/lang/certify.l
AN=src/dlm/lang/an.l
NM=src/dlm/lang/nm.l
MORPH=src/dlm/lang/morph.l
LOGIC=src/dlm/logic.l
INFER=src/dlm/infer.l
PROOF=src/dlm/proof.l
PNAME=src/dlm/lang/pname.l
LANGDATA=src/dlm/lang/langdata.l
BRIDGE=src/dlm/lang/bridge.l

CHUNKS="${LANG_CHUNKS:-200}"
mkdir -p logs state

echo "== 0. 경계 순수성: 언어층은 horn.l 을 쓰지 않고, 학습/추론은 커널이 전담"
test ! -e src/dlm/lang/horn.l
if grep -rnE 'import (torch|openai|transformers|sklearn)' src/dlm/lang 2>/dev/null; then echo PURITY-FAIL; exit 1; fi
grep -q 'l-close' "$INFER" && grep -q 'p-prove' "$PROOF"
echo "PURITY-PASS (lang/*.l 에 horn.l 없음, 커널 폐쇄·증명 사용)"

echo "== A. 커널 회귀 (0.0286 native active / TTT)"
"$M" "$BOOT" "$LOGIC" experiments/native_a1/world.l src/dlm/active.l experiments/native_a1/start.l > logs/x_a_active.txt
"$M" "$BOOT" "$LOGIC" experiments/native_a1/world.l src/dlm/active.l experiments/native_a1/random.l > logs/x_a_random.txt
"$M" "$BOOT" "$LOGIC" experiments/native_a1/ttt_id3.l > logs/x_a_ttt.txt
python3 - <<'PY'
import re
from pathlib import Path
a = Path('logs/x_a_active.txt').read_text(); r = Path('logs/x_a_random.txt').read_text(); t = Path('logs/x_a_ttt.txt').read_text()
at = int(re.search(r'FINAL test=(\d+)/16', a).group(1)); al = int(re.search(r'l90=(\d+)', a).group(1))
rt = int(re.search(r'RANDOM test=(\d+)/16', r).group(1)); rl = int(re.search(r'l90=(\d+)', r).group(1))
tt = int(re.search(r'test=(\d+)/288', t).group(1))
assert at == 16 and rt == 16 and al < rl and tt >= 240, (at, al, rt, rl, tt)
print(f'A-KERNEL-PASS active test={at}/16 l90={al}<random={rl} | TTT ID3={tt}/288')
PY

echo "== B1. sem458: Maru 파서/증명서 + 독립 Python 오라클"
: > logs/x_b_sem.txt
: > logs/x_b_syn.txt
START=0
while [ "$START" -lt "$CHUNKS" ]; do
  printf '(set *sm-start* %s)\n(set *sm-limit* 200)\n(define *arm-ready* 0)\n' "$START" > /tmp/x_arm.l
  "$M" "$BOOT" "$CONV" "$SEM" experiments/lang/semlib.l /tmp/x_arm.l experiments/lang/semchunk.l > /tmp/x_sem_chunk.txt 2>&1
  grep '^D' /tmp/x_sem_chunk.txt >> logs/x_b_sem.txt
  printf '(set *syn-start* %s)\n(set *syn-limit* 200)\n(define *arm-ready* 0)\n' "$START" > /tmp/x_synarm.l
  "$M" "$BOOT" "$CONV" "$SEM" "$SYN" experiments/lang/synlib.l /tmp/x_synarm.l experiments/lang/synchunk.l > /tmp/x_syn_chunk.txt 2>&1
  grep '^C' /tmp/x_syn_chunk.txt >> logs/x_b_syn.txt
  START=$((START + 200))
done
python3 - <<PY
import re
from pathlib import Path
N = $CHUNKS
D = {}; C = {}
for l in Path('logs/x_b_sem.txt').read_text().splitlines():
    m = re.match(r'D(\d+)\|([01])\|.*\|([01])$', l)
    if m: D[int(m[1])] = (int(m[2]), int(m[3]))
for l in Path('logs/x_b_syn.txt').read_text().splitlines():
    m = re.match(r'C(\d+)\|([01])$', l)
    if m: C[int(m[1])] = int(m[2])
assert len(D) == N and len(C) == N, (len(D), len(C), N)
d = sum(v[0] for v in D.values()); cert = sum(v[1] for v in D.values())
mism = [k for k in D if D[k][0] != C.get(k)]
rate = d / N
assert d >= 0.25 * N, d
assert cert == d, (cert, d)
assert not mism, mism[:5]
print(f'B1-DERIVE-PASS parsed={d}/{N} cert={cert}/{d} recognizer-parity mismatch=0')
PY
python3 tools/lang_oracle.py > logs/x_b_oracle.txt
python3 - <<'PY'
import re
from pathlib import Path
t = Path('logs/x_b_oracle.txt').read_text()
assert 'DERIVED 286/1000' in t and 'SEM 286/286' in t and 'CERT 286/286' in t, t[:200]
print('B1-ORACLE-PASS independent Python oracle: 286 derived, sem 286/286, cert 286/286')
PY

echo "== B2. 드릴 트리 증명서: 전노드 재유도 + 변조 거부 (9 트리 × 3 변조)"
"$M" "$BOOT" "$CONV" "$SYN" "$AGR" "$CERT" experiments/lang/certdriver.l > logs/x_b_cert.txt
python3 - <<'PY'
import re
from pathlib import Path
t = Path('logs/x_b_cert.txt').read_text()
T = re.findall(r'^T(\d+)\|([01])\|', t, re.M)
M = re.findall(r'^M(\d+)\|([01])\|([01])\|', t, re.M)
C = re.findall(r'^C(\d+)\|([01])$', t, re.M)
assert len(T) == 9 and all(v == '1' for _, v in T), T
assert len(M) == 9 and all(a == b == '0' for _, a, b in M), M
assert len(C) == 9, C
print(f'B2-CERT-PASS trees={len(T)} accepted=9/9 | mutations rejected={len(M)*2}/{len(M)*2}')
PY

echo "== B3. 대명사: 고정 20케이스 (기권 포함)"
printf '(set *an-arm* 0)\n(define *arm-ready* 0)\n' > /tmp/x_anfix.l
"$M" "$BOOT" "$CONV" "$SEM" experiments/lang/semlib.l "$AN" experiments/lang/anlib.l /tmp/x_anfix.l experiments/lang/anchunk.l > logs/x_b_anfix.txt
grep -q 'FIXOK 20/20' logs/x_b_anfix.txt || { echo B3-AN-FAIL; tail -5 logs/x_b_anfix.txt; exit 1; }
echo "B3-ANFIX-PASS 20/20"

echo "== B4. 수 동치 3팔 (off / on / 붕괴)"
"$M" "$BOOT" "$CONV" src/dlm/lang/eq.l experiments/lang/eqdriver.l > logs/x_b_eq.txt
python3 - <<'PY'
import re
from pathlib import Path
t = Path('logs/x_b_eq.txt').read_text()
arm = {int(m[1]): (int(m[2]), int(m[5])) for m in re.finditer(r'EQARM (\d) correct=(\d+) hit=(\d+) wrong=(\d+) of=(\d+)', t)}
assert set(arm) == {0, 1, 2}, arm
n = arm[1][1]
r = {k: v[0] / n for k, v in arm.items()}
assert r[0] <= 0.50 and r[1] >= 0.90 and r[2] <= 0.60, r
print(f'B4-EQUIV-PASS off={r[0]:.2f} on={r[1]:.2f} overmerge={r[2]:.2f} (n={n})')
PY

echo "== B5. 표면 실현 15범주"
"$M" "$BOOT" "$CONV" src/dlm/lang/surface.l experiments/lang/surfacedriver.l > logs/x_b_surface.txt
python3 - <<'PY'
import re
from pathlib import Path
t = Path('logs/x_b_surface.txt').read_text()
rows = re.findall(r'^S(\d+):([a-z_]+)=(.+)$', t, re.M)
assert len(rows) == 15, len(rows)
none = [r for r in rows if r[2].strip() == 'NONE']
assert not none, none
print(f'B5-SURFACE-PASS 15/15 범주 실현 (예: {rows[5][2]})')
PY

echo "== B6. 명명층 nm: 의미항 전수 → 원자 (fg/lf/rt 플래그)"
"$M" "$BOOT" "$CONV" "$LDATA" "$LEX" "$FGW" "$FGR" "$AN" "$NM" "$LOGIC" "$PNAME" "$LANGDATA" experiments/lang/nmdriver.l > logs/x_b_nm.txt
python3 - <<'PY'
import re
from pathlib import Path
t = Path('logs/x_b_nm.txt').read_text()
at = re.findall(r'^ATOM\|(\d+)\|(\d+)\|([a-z_]+)\|([^|]*)\|\|([01])\|([01])\|([01])$', t, re.M)
n = int(re.search(r'NM-ATOMS (\d+)', t).group(1))
assert n >= 336 and len(at) == n, (n, len(at))
bad = [a for a in at if a[4] != '1' or a[5] != '1' or a[6] != '1']
assert not bad, bad[:3]
print(f'B6-NM-PASS atoms={n} (모두 fg/lf/rt 통과)')
PY

echo "== C. 교차 경계: 문장 → 원자 → 커널 폐쇄 → 증명 → 표면 → 역파싱"
LANG_SRC=("$BOOT" "$CONV" "$LDATA" "$LEX" "$FGW" "$FGR" "$SEM" "$SYN" "$AGR" "$CERT" "$AN" "$NM" "$LOGIC" "$INFER" "$PROOF" "$PNAME" "$LANGDATA" "$BRIDGE")
"$M" "${LANG_SRC[@]}" experiments/lang/x1_cross.l > logs/x_c_cross.txt
"$M" "${LANG_SRC[@]}" experiments/lang/x1_cross.l > logs/x_c_cross2.txt
cmp -s logs/x_c_cross.txt logs/x_c_cross2.txt || { echo C-DETERMINISM-FAIL; exit 1; }
python3 - <<'PY'
import re
from pathlib import Path
t = Path('logs/x_c_cross.txt').read_text()
def g(p):
    m = re.search(p, t, re.M)
    assert m, p
    return m
lang = g(r'^LANG n=(\d+) naming=(\d+) rt=(\d+) shuf=(\d+)$')
n, naming, rt, shuf = map(int, lang.groups())
assert n == 32 and naming == n and rt == n and shuf == 0, (n, naming, rt, shuf)
cl = g(r'^CLOSE status=(\w+) new=(\d+) has-g1=(\d+) has-g2=(\d+)$')
assert cl.group(1) == 'complete' and int(cl.group(2)) == 2 and cl.group(3) == cl.group(4) == '1', cl.groups()
pr = g(r'^PROOF g1=1 g2=1 chk=1 rules2=\(1\) facts2=\(f1 f3\) cf-fail=1$')
ps = g(r'^PROOF-SURFACE g2=(.+?) fg=1 lf=1 same=1 why-rules=\(1\) why-facts=\(f1 f3\)$')
isa = g(r'^ISA derived=1 proof=1 chk=1 toks=(.+?) fg=1 lf=1 same=1$')
print(f'C-CROSS-PASS naming={naming}/32 rt={rt}/32 shuf={shuf} | closure 2 | proof ok+cf | surface "{ps.group(1)}" | isa "{isa.group(1)}"')
PY

if [ "${LANG_FULL:-0}" = "1" ]; then
  echo "== B7. 대명사 코퍼스 감사 (느림: LANG_FULL=1)"
  : > logs/x_b_ancorpus.txt
  START=0
  while [ "$START" -lt "$CHUNKS" ]; do
    printf '(set *an-arm* 1)\n(set *an-start* %s)\n(set *an-limit* 200)\n(define *arm-ready* 0)\n' "$START" > /tmp/x_anarm.l
    "$M" "$BOOT" "$CONV" "$SEM" experiments/lang/semlib.l "$AN" experiments/lang/anlib.l /tmp/x_anarm.l experiments/lang/anchunk.l >> logs/x_b_ancorpus.txt 2>&1
    START=$((START + 200))
  done
  python3 - <<'PY'
import re
from pathlib import Path
t = Path('logs/x_b_ancorpus.txt').read_text()
tot = sum(int(x) for x in re.findall(r'PRON total=(\d+)', t))
res = sum(int(x) for x in re.findall(r'resolved=(\d+)', t))
print(f'B7-ANCORPUS pron={tot} resolved={res}')
assert tot > 0
PY
fi


echo "== D. 교차 경계 능동 개정 (0.0288): 오류원 분리 + 1-편집 + 능동/무작위"
cp experiments/xrev/fixture.l /tmp/xr_fixture1.l
python3 tools/xrev_oracle.py > logs/x_d_oracle.txt
cmp -s /tmp/xr_fixture1.l experiments/xrev/fixture.l || { echo XREV-FIXTURE-NONDET; exit 1; }
"$M" "$BOOT" "$CONV" data/lang/syntax_grammar.l data/lang/syntax_lexicon.l "$LDATA" "$LEX" "$FGW" "$FGR" "$SEM" "$AGR" "$CERT" "$AN" "$NM" "$LOGIC" "$INFER" "$PROOF" "$PNAME" "$LANGDATA" data/lang/lex_causal.l "$BRIDGE" src/dlm/xrev.l experiments/xrev/fixture.l experiments/xrev/start.l > logs/x_d_xrev.txt
"$M" "$BOOT" "$CONV" data/lang/syntax_grammar.l data/lang/syntax_lexicon.l "$LDATA" "$LEX" "$FGW" "$FGR" "$SEM" "$AGR" "$CERT" "$AN" "$NM" "$LOGIC" "$INFER" "$PROOF" "$PNAME" "$LANGDATA" data/lang/lex_causal.l "$BRIDGE" src/dlm/xrev.l experiments/xrev/fixture.l experiments/xrev/start.l > /tmp/x_d_xrev2.txt
cmp -s logs/x_d_xrev.txt /tmp/x_d_xrev2.txt || { echo XREV-DETERMINISM-FAIL; exit 1; }
python3 - <<'PY2'
import json, re
from pathlib import Path
t = Path('logs/x_d_xrev.txt').read_text()
labels = json.loads(Path('experiments/xrev/labels.json').read_text())['faults']

def g(p):
    m = re.search(p, t, re.M)
    assert m, p
    return m

before = g(r'^CERT before lang=(\d+)/32 rt=(\d+)/32 logic=(\d+)/4$').groups()
after = g(r'^AFTER cert lang=(\d+)/32 rt=(\d+)/32 logic=(\d+)/4$').groups()
assert before == ('32', '32', '4') and after == before, (before, after)

loc = {int(m[1]): m[2] for m in re.finditer(r'^LOC (\d+) first=(\w+) out=(\w+) depth=(\d+)$', t, re.M)}
assert len(loc) == 16, loc
# 사전등록 기대: 첫 관측 시점의 남은 결함 기준
expected = {0: 'lang', 1: 'domain', 2: 'lang', 3: 'ok', 4: 'domain', 5: 'lang', 6: 'ok', 7: 'ok'}
for i in range(8, 16):
    expected[i] = 'ok'
wrong = {i: (loc[i], expected[i]) for i in expected if loc.get(i) != expected[i]}
assert not wrong, wrong

ed = g(r'^EDITS lang=(\d+) domain=(\d+) abstain=(\d+) log=(.+)$')
assert (int(ed.group(1)), int(ed.group(2)), int(ed.group(3))) == (3, 2, 0), ed.group(0)
log = ed.group(4)
for want in ('lang harms', 'lang boosts', 'lang pests'):
    assert want in log, (want, log)
assert g(r'^RESOLVE 1$') and g(r'^HELD 11/11$') and g(r'^NEGHOLD 5/5$')
act = int(g(r'^ACTIVE q=(\d+)$').group(1))
rand = [int(x) for x in g(r'^RANDOM q=\(([^)]*)\) median=(\d+) min=(\d+) max=(\d+)$').group(1).split()]
med = int(g(r'^RANDOM q=\([^)]*\) median=(\d+)').group(1))
assert act == 4, act
assert act < med, (act, med)
g(r'^CONTROL-WORDS 2/2$')
cr = g(r'^CONTROL-RULES i1=(\d+) i2=(\d+)$')
assert cr.group(1) == '0' and cr.group(2) == '1', cr.group(0)
print(f'D-XREV-PASS loc=16/16 edits lang=3 domain=2 abstain=0 | active={act} < random median={med} (n=20) | cert 32/32 32/32 4/4')
PY2

echo "V-0288-XREV-PASS"

echo "== E. 의미항 확장 (0.0289): fact/rule/guard(unless)/neg/3항 + NAF + 계층화"
python3 tools/deep_oracle.py > logs/x_e_oracle.txt 2>/dev/null
"$M" "$BOOT" "$LOGIC" "$INFER" src/dlm/neg.l "$CONV" "$LDATA" "$LEX" "$FGW" "$FGR" "$SEM" "$AGR" "$CERT" "$AN" "$NM" "$PROOF" "$PNAME" "$LANGDATA" src/dlm/lang/deep_sem.l experiments/deep/fixture.l experiments/deep/start.l > logs/x_e_deep.txt
cmp -s logs/x_e_oracle.txt logs/x_e_deep.txt || { echo E-DEEP-DIFF; diff logs/x_e_oracle.txt logs/x_e_deep.txt | head; exit 1; }
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_e_deep.txt').read_text()
terms = re.findall(r'^TERM (\d+)\|(\w+)\|', t, re.M)
kinds = [k for _, k in terms]
assert len(terms) == 10, terms
assert kinds[:9] == ['fact', 'fact', 'fact', 'state', 'state', 'rule', 'rule', 'guard', 'neg'], kinds
assert kinds[9] == 'abstain', kinds           # 토큰 재배열 변조 → 기권
m = re.search(r'^CLOSE status=complete new=(\d+) summary=(\d+) budget=(\d+)$', t, re.M)
assert m and tuple(map(int, m.groups())) == (4, 3, 1), m and m.group(0)
assert re.search(r'^GOALS carol-budget=1 alice-budget=0 bob-budget=0$', t, re.M)
assert re.search(r'^EXC-OFF budget=111$', t, re.M)         # 예외 제거 대조
assert re.search(r'^UNSTRAT status=unstratified$', t, re.M)
assert re.search(r'^FORBID n=1$', t, re.M)                 # 금지 원자 충돌 탐지
print('E-DEEP-PASS terms=9+1abstain(변조) rule=2 guard=1 neg=3 | NAF summary=3 budget=1 | exc-off=111 | unstrat reject | forbid=1')
PY2
echo "V-0289-SEM-EXT-PASS"

echo "== F. eq/nm 일반화 + 붕괴 팔 (0.0289 G4): 형태 규칙 · 동치 결합 · 클래스 승격"
python3 tools/g4_oracle.py > logs/x_f_oracle.txt
MG=("$BOOT" "$CONV" "$LDATA" "$LEX" "$FGW" "$FGR" src/dlm/lang/morph.l src/dlm/lang/nm.l "$LOGIC" "$INFER" "$PROOF" "$PNAME" "$LANGDATA" "$BRIDGE" src/dlm/lang/morphgen.l experiments/g4/fixture.l)
printf '(set *mg-mode* "pairs")\n(mg-main)\n' > /tmp/f_pairs.l
"$M" "${MG[@]}" /tmp/f_pairs.l > logs/x_f_pairs.txt
cmp -s experiments/g4/expected_pairs.txt logs/x_f_pairs.txt || { echo F-PAIRS-DIFF; diff experiments/g4/expected_pairs.txt logs/x_f_pairs.txt | head; exit 1; }
for k in 0 1 2 3; do
  printf '(set *mg-mode* "eq")\n(set *mg-arm* %s)\n(mg-main)\n' "$k" > /tmp/f_eq.l
  "$M" "${MG[@]}" /tmp/f_eq.l > "logs/x_f_eq$k.txt"
  cmp -s "experiments/g4/expected_eq$k.txt" "logs/x_f_eq$k.txt" || { echo "F-EQ$k-DIFF"; diff "experiments/g4/expected_eq$k.txt" "logs/x_f_eq$k.txt" | head; exit 1; }
done
"$M" "$BOOT" "$LOGIC" "$INFER" "$PROOF" src/dlm/neg.l "$CONV" "$LDATA" "$LEX" "$FGW" "$FGR" src/dlm/lang/morph.l src/dlm/lang/nm.l "$PNAME" "$LANGDATA" "$BRIDGE" src/dlm/lang/lift.l experiments/g4/fixture.l experiments/g4/start_lift.l > logs/x_f_lift.txt
cmp -s experiments/g4/expected_lift.txt logs/x_f_lift.txt || { echo F-LIFT-DIFF; diff experiments/g4/expected_lift.txt logs/x_f_lift.txt | head; exit 1; }
python3 - <<'PY2'
import re
from pathlib import Path
p = Path('logs/x_f_pairs.txt').read_text()
def arm(line):
    m = re.search(line + r' hand=(\d+) morph=(\d+) naive=(\d+) collapse=(\d+)', p)
    assert m, line
    return tuple(map(int, m.groups()))
ph, pm, pn, pc = arm('ARMS pairs')
ch, cm, cn, cc = arm('ARMS controls')
assert pm >= 38 and cm >= 19, (pm, cm)
assert ph <= 5, ph
assert pn <= 12, pn
assert pc <= 4 and cc <= 20, (pc, cc)
eq = {}
for k in range(4):
    m = re.search(r'EQ %d (\d+)/12' % k, Path('logs/x_f_eq%d.txt' % k).read_text())
    assert m, k
    eq[k] = int(m.group(1))
assert eq[1] >= 11, eq
assert eq[0] <= 2 and eq[2] <= 1 and eq[3] <= 1, eq
lift = Path('logs/x_f_lift.txt').read_text()
assert 'LIFT-SUM lifted=1/3' in lift
assert 'CONTROL machine-force-fp=1 plant-force-fp=0' in lift
print(f'F-GEN-PASS morph pairs={pm}/40 controls={cm}/20 | hand={ph} naive={pn} collapse={pc} | EQN morph={eq[1]}/12 hand={eq[0]} none={eq[2]} collapse={eq[3]} | lift sound=1 blocked=2/3 fp=1')
PY2
echo "V-0289-GEN-PASS"

echo "V-0289-INTEGRATION-PASS"
echo "V-0288-INTEGRATION-PASS"
echo "V-0287-INTEGRATION-PASS"
echo "V-0287-CROSS-BOUNDARY-PASS"
echo "V-0287-DONE"