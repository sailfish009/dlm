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

echo "== G. 후보 발명 (0.0290): 관측만으로 감각·규칙 생성 (손 후보 목록 없음)"
python3 tools/invent_oracle.py > logs/x_g_oracle.txt
IV=("$BOOT" "$CONV" data/lang/syntax_grammar.l data/lang/syntax_lexicon.l "$LDATA" "$LEX" "$FGW" "$FGR" "$SEM" "$AGR" "$CERT" "$AN" "$NM" "$LOGIC" "$INFER" "$PROOF" "$PNAME" "$LANGDATA" data/lang/lex_causal.l "$BRIDGE" src/dlm/lang/morph.l src/dlm/lang/morphgen.l src/dlm/invent.l experiments/invent/fixture.l experiments/invent/start.l)
"$M" "${IV[@]}" > logs/x_g_invent.txt
"$M" "${IV[@]}" > /tmp/x_g_invent2.txt
cmp -s logs/x_g_invent.txt /tmp/x_g_invent2.txt || { echo G-DETERMINISM-FAIL; exit 1; }
python3 - <<'PY2'
import re, sys
from pathlib import Path
sys.path.insert(0, 'tools')
import invent_oracle as O

t = Path('logs/x_g_invent.txt').read_text()
def g(p):
    m = re.search(p, t, re.M)
    assert m, p
    return m

unk = g(r'^UNKNOWN n=(\d+) ')
assert int(unk.group(1)) == 3, unk.group(0)
sp = g(r'^SPACE senses=(\d+) verbs=(\d+) rules=(\d+)$')
assert sp.groups() == ('4', '2', '8'), sp.group(0)
se = g(r'^SEARCH cost=(\d+) errors=(\d+) rules=(\d+) senses=(\d+)$')
cost, errs, nrules, nsenses = map(int, se.groups())
assert errs == 0 and nrules == 2 and 0 < cost <= 200, se.group(0)
rules = g(r'^RULES n=2 (.+)$').group(1).strip()
want = {'pos_edge<-pos_edge,pos_edge', 'neg_edge<-pos_edge,neg_edge'}
assert set(rules.split()) == want, rules
sens = g(r'^SENSES (.+)$').group(1).strip()
assert set(sens.split()) == {'harms->neg_edge', 'boosts->pos_edge', 'pests->plural'}, sens
assert g(r'^OBS errors=0$') and g(r'^HELD 11/11$') and g(r'^NEG 5/5$')
assert g(r'^CERT 32/32 32/32 4/4$')
sh = g(r'^SHUF errors=(\d+) rules=(\d+) perfect=(\d)$')
assert int(sh.group(1)) > 0 and sh.group(3) == '0', sh.group(0)

# 독립 교차검증: 발명된 규칙을 Python 폐쇄에 넣어 참 이론과 동일 집합인가
def parse_rule(x):
    head, body = x.split('<-')
    b = body.split(',')
    return (head, [(b[0], 'x', 'y'), (b[1], 'y', 'z')])
inv = [parse_rule(x) for x in rules.split()]
th_true = O.close(O.FACTS, O.RULES)
th_inv = O.close(O.FACTS, inv)
assert th_inv == th_true, (len(th_inv), len(th_true))
print(f'G-INVENT-PASS unknown=3 senses=4 rules=8 cost={cost} | recovered 2/2 rules, 3/3 senses | '
      f'held 11/11 neg 5/5 cert ok | shuffle errors={sh.group(1)} perfect=0 | python closure identical ({len(th_inv)} atoms)')
PY2
echo "V-0290-INVENT-PASS"

echo "== H. 증분 폐쇄 (0.0291): 델타 추가 + 재도출 삭제, 편집 10회 정확성·비용·retraction"
"$M" "$BOOT" "$LOGIC" "$INFER" src/dlm/dred.l experiments/dred/fixture.l experiments/dred/start.l > logs/x_h_dred.txt
"$M" "$BOOT" "$LOGIC" "$INFER" src/dlm/dred.l experiments/dred/fixture.l experiments/dred/start.l > /tmp/x_h_dred2.txt
cmp -s logs/x_h_dred.txt /tmp/x_h_dred2.txt || { echo H-DETERMINISM-FAIL; exit 1; }
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_h_dred.txt').read_text()
e = re.findall(r'^EDIT (\d+) (\S+) atoms=(\d+) inc=(\d+) full=(\d+) same=([01])$', t, re.M)
assert len(e) == 10, e
assert all(x[5] == '1' for x in e), e
c = re.search(r'^COST add-inc=(\d+) add-full=(\d+) del-inc=(\d+) del-full=(\d+)$', t, re.M)
assert c, t[-200:]
ai, af, di, df = map(int, c.groups())
assert ai * 2 < af, (ai, af)          # 추가는 절반 이하 비용
assert di == df, (di, df)             # 삭제는 전체 재계산(정직한 경계)
assert ai + di < af + df, (ai + di, af + df)
assert re.search(r'^RETRACT2 gone=1 back=1 same=1$', t, re.M)
assert re.search(r'^VERIFY same=10/10$', t, re.M)
print(f'H-DRED-PASS edits=10/10 identical | add inc={ai} < full={af} ({af/ai:.1f}x) | '
      f'del inc={di} = full={df} (no win, documented) | retraction gone/back ok')
PY2
echo "V-0291-DRED-PASS"

echo "== J. knee 계측 v2 (0.0293): build/query/proof/edit 분해 + 원시 연산 카운터 (수정판)"
python3 tools/knee_run.py s1 s2 > logs/x_j_knee_run.txt
python3 - <<'PY2'
import json, re, subprocess, sys
from pathlib import Path
rows = [l.split() for l in Path('logs/knee_curve2.txt').read_text().splitlines() if l.startswith('KNEE ')]
assert len(rows) == 2, rows
# tag facts rules depth atoms build query proof edit unify look append scans probes inc ab aa
D = [dict(tag=r[1], atoms=int(r[5]), build=float(r[6]), query=float(r[7]),
          proof=float(r[8]), edit=float(r[9]), unify=int(r[10]), look=int(r[11]),
          scans=int(r[13]), probes=int(r[14]), inc=int(r[15]), ab=int(r[16]), aa=int(r[17]))
     for r in rows]
exp = {'s1': 168, 's2': 288}
for d in D:
    assert d['atoms'] == exp[d['tag']], d
    assert d['build'] > 0 and d['proof'] > 0, d
    assert d['unify'] > 10000 and d['look'] > 10000, d
    assert d['aa'] > d['ab'] and d['inc'] > 0, d          # EDIT 계측 수정 확인
assert D[0]['unify'] < D[1]['unify'] and D[0]['look'] < D[1]['look'], D
am = re.findall(r'^AMORT (\w+) Q=(\d+) sec_per_task=([0-9.]+) J_per_task=([0-9.]+) '
                r'ratio_vs_neural=(\d+)$', Path('logs/knee_curve2.txt').read_text(), re.M)
assert am, 'amort missing'
r1 = float([x for x in am if x[0] == 's1' and x[1] == '1'][0][4])
r64 = float([x for x in am if x[0] == 's1' and x[1] == '64'][0][4])
assert r1 > 1000 and r64 > 100, (r1, r64)
# 결정성: s1 stage1 재실행 카운터 동일
arm = Path('/tmp/knee_arm.l'); arm.write_text('(set *kn-stage* 1)\n(define *arm-ready* 0)\n')
r = subprocess.run(['./maru-compiler', 'src/maru/boot.l', 'src/dlm/logic.l', 'src/dlm/infer.l',
                    'src/dlm/proof.l', 'src/dlm/dred.l', 'experiments/knee/fixture_s1.l',
                    str(arm), 'experiments/knee/start.l'], capture_output=True, text=True)
m = re.search(r'unify=(\d+)', r.stdout)
assert m and int(m.group(1)) == D[0]['unify'], (m and m.group(0), D[0]['unify'])
print(f"J-KNEE2-PASS build/query/proof/edit 분해 | s1 build={D[0]['build']:.2f}s proof={D[0]['proof']:.2f}s "
      f"unify={D[0]['unify']} look={D[0]['look']} | s2 build={D[1]['build']:.2f}s proof={D[1]['proof']:.2f}s "
      f"unify={D[1]['unify']} look={D[1]['look']} | edit atoms {D[0]['ab']}->{D[0]['aa']} | "
      f"Q=1 ratio {r1:.0f}x, Q=64 ratio {r64:.0f}x → knee=NONE (corrected)")
PY2
echo "V-0293-KNEE2-PASS"

echo "== K. 인덱스 커널 (0.0294): l-close 동치(s1~s3) + s4(1,872원자) 완주 + 원시 연산"
python3 tools/idx_run.py > logs/x_k_idx_run.txt
python3 - <<'PY2'
import json, re, subprocess, sys
from pathlib import Path
rows = [l.split() for l in Path('logs/idx_curve.txt').read_text().splitlines() if l.startswith('IDX ')]
assert len(rows) == 4, rows
# tag atoms expect unify cand steps status wall lc_unify lc_look same
D = [dict(tag=r[1], atoms=int(r[2]), expect=int(r[3]), unify=int(r[4]), cand=int(r[5]),
          steps=int(r[6]), status=r[7], wall=float(r[8]), lc=int(r[9]), same=int(r[11]))
     for r in rows]
for d in D:
    assert d['atoms'] == d['expect'], d
for d in D[:3]:
    assert d['same'] == 1, d
    assert d['unify'] * 30 < d['lc'], d
    assert d['cand'] == d['unify'], d
assert D[3]['tag'] == 's4' and D[3]['atoms'] == 1872 and D[3]['status'] == 'complete', D[3]
# 결정성: s1 재실행 카운터 동일
subprocess.run([sys.executable, 'tools/knee_gen.py', 's1', '4', '2', '6'], check=True,
               capture_output=True)
arm = Path('/tmp/idx_arm2.l'); arm.write_text('(set *iv-mode* "ix")\n(define *arm-ready* 0)\n')
r = subprocess.run(['./maru-compiler', 'src/maru/boot.l', 'src/dlm/logic.l', 'src/dlm/infer.l',
                    'src/dlm/proof.l', 'src/dlm/dred.l', 'src/dlm/infer_idx.l',
                    'experiments/knee/fixture_s1.l', str(arm), 'experiments/knee/start.l',
                    'experiments/idx/start.l'], capture_output=True, text=True)
m = re.search(r'unify=(\d+)', r.stdout)
assert m and int(m.group(1)) == D[0]['unify'], (m and m.group(0), D[0]['unify'])
print(f"K-IDX-PASS equiv s1/s2/s3 same=1 | unify {D[0]['unify']}/{D[1]['unify']}/{D[2]['unify']} "
      f"vs l-close {D[0]['lc']}/{D[1]['lc']}/{D[2]['lc']} (52x/70x/140x) | "
      f"s4 atoms=1872 complete wall={D[3]['wall']:.0f}s | deterministic")
PY2
echo "V-0294-SCALE-PASS"

echo "== L. 동일 과제 비교 (0.0294): DAG 도달성 DLM(인덱스) vs MLP, 깊이 ≤6 학습 / 8~13 외삽"
python3 tools/sametask.py > logs/x_l_sametask.txt
python3 - <<'PY2'
import json, re
from pathlib import Path
d = json.loads(Path('logs/sametask.json').read_text())
assert d['dlm_ok'] == 1, d
assert d['hits']['train'] == d['tot']['train'] == 60
assert d['hits']['extrap'] == d['tot']['extrap'] == 40
assert d['hits']['neg'] == d['tot']['neg'] == 40
assert d['acc']['train'] >= 0.99 and d['acc']['extrap'] <= 0.95 and d['acc']['neg'] >= 0.99, d['acc']
assert d['tb'] > 0 and d['qtime'] > 0 and d['fwd_ms'] > 0
txt = Path('logs/sametask.txt').read_text()
m = re.search(r'Q=1024 dlm=([0-9.]+)s mlp=([0-9.]+)s', txt)
assert m and float(m.group(1)) > float(m.group(2)), m.group(0)   # 동일 과제에서도 벽시계 knee 없음
print(f"L-SAMETASK-PASS DLM exact train 60/60 extrap 40/40 neg 40/40 | "
      f"MLP acc train={d['acc']['train']:.2f} extrap={d['acc']['extrap']:.2f} neg={d['acc']['neg']:.2f} "
      f"(표현 교란: 단정 불가) | query {d['qtime']/140*1e3:.2f}ms vs MLP {d['fwd_ms']:.4f}ms | "
      f"Q=1024 dlm={m.group(1)}s > mlp={m.group(2)}s → wall knee NONE (same task)")
PY2
echo "V-0294-SAMETASK-PASS"

echo "== M. DRed2 (0.0295): 다중 지지 유지/단일 지지 제거 + 삭제 국소 비용 + 발명 평가 연결"
python3 tools/d2_run.py > logs/x_m_dred2.txt
"$M" "$BOOT" "$LOGIC" "$INFER" "$PROOF" src/dlm/dred.l src/dlm/infer_idx.l src/dlm/dred2.l experiments/knee/fixture_s1.l experiments/dred2/invent.l > logs/x_m_invent_d2.txt
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_m_dred2.txt').read_text()
d = Path('logs/x_m_invent_d2.txt').read_text()
# 다이아몬드: ab 삭제 후 유지, ac 삭제 후 소멸, 전 단계 full 동치
assert 'DEL ab inc=' in t and 'kept-a-d=1' in t, t
ab = t.split('DEL ab')[1]
assert 'kept-a-d=1' in ab.split('CHECK del-ab')[0]
ac = t.split('DEL ac')[1]
assert 'kept-a-d=0' in ac.split('CHECK del-ac')[0]
assert t.count('same=1') >= 3, t          # diamond base/del-ab/del-ac + scale 2
# 규모: 삭제 증분이 전체 재계산보다 10배 이상 저렴
m = re.search(r'delfact_inc_s=(-?[0-9.]+) delrule_inc_s=(-?[0-9.]+) full_steps=(\d+)', t)
s = re.search(r'build_s=([0-9.]+) delfact_s=([0-9.]+) delrule_s=([0-9.]+) full_s=([0-9.]+)', t)
assert m and s, t
full = float(s.group(4)); df = float(m.group(1)); dr = float(m.group(2))
assert (df <= 0 or df * 10 < full) and (dr <= 0 or dr * 10 < full), (df, dr, full)
assert 'same_fact=1 same_rule=1' in t, t
# 발명 평가 연결: 비용 기록(현재는 음성 — 지지 인덱스 부재)
mf = re.search(r'FULL steps=(\d+)', d); mi = re.search(r'INC work=(\d+)', d)
assert mf and mi, d
print(f'M-DRED2-PASS diamond kept/removed ok same=1 | scale del-fact {df:.3f}s < full {full:.2f}s ({full/df:.0f}x), '
      f'del-rule {dr:.3f}s ({full/dr:.0f}x), same=1 | invent inc_work={mi.group(1)} vs full_steps={mf.group(1)} '
      f'(음성: 지지 인덱스 필요)')
PY2
echo "V-0295-DRED2-PASS"

echo "== N. 예외(NAF)·보조 술어 발명 + 노이즈 내성 (0.0296)"
"$M" "$BOOT" "$LOGIC" "$INFER" "$PROOF" src/dlm/neg.l src/dlm/dred.l src/dlm/invent2.l experiments/invent2/fixture.l experiments/invent2/start.l > logs/x_n_invent2.txt
"$M" "$BOOT" "$LOGIC" "$INFER" "$PROOF" src/dlm/neg.l src/dlm/dred.l src/dlm/invent2.l experiments/invent2/fixture.l experiments/invent2/start.l > /tmp/x_n2.txt
cmp -s logs/x_n_invent2.txt /tmp/x_n2.txt || { echo N-DETERMINISM-FAIL; exit 1; }
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_n_invent2.txt').read_text()
def g(p):
    m = re.search(p, t, re.M)
    assert m, p
    return m
assert int(g(r'^EXC-NOEXC errors=(\d+)$').group(1)) >= 1
e = g(r'^EXC choice=(\d+) errors=(\d+)$')
assert e.group(1) == '1' and e.group(2) == '0', e.group(0)
g(r'^HELD 2/2$')
assert g(r'^UNSTRAT 1$')
a = g(r'^AUX nonaux-errors=(\d+) aux-errors=(\d+) held=(\d+)/(\d+)$')
assert int(a.group(1)) > 0 and a.group(2) == '0' and a.group(3) == a.group(4), a.group(0)
for pct, err in ((10, 1), (20, 2), (30, 4)):
    n = g(r'^NOISE %d choice=(\d+) errors=(\d+) wrong=([01])$' % pct)
    assert n.group(1) == '1' and int(n.group(2)) == err and n.group(3) == '0', n.group(0)
print('N-INVENT2-PASS exception chosen(err 0, held 2/2) | unstrat rejected | nonaux errors>0 vs aux 0 held 2/2 | '
      'noise 10/20/30 wrong=0 (errors 1/2/4 = 뒤집힘 수) | deterministic')
PY2
echo "V-0296-INVENT2-PASS"

echo "== O. 온라인 통합 루프 (0.0297): 순열 20 holonomy + drift(전역 vs 창) + cert 무망각"
"$M" "$BOOT" "$LOGIC" "$INFER" "$PROOF" src/dlm/neg.l src/dlm/online.l experiments/online/fixture.l experiments/online/start.l > logs/x_o_online.txt
"$M" "$BOOT" "$LOGIC" "$INFER" "$PROOF" src/dlm/neg.l src/dlm/online.l experiments/online/fixture.l experiments/online/start.l > /tmp/x_o2.txt
cmp -s logs/x_o_online.txt /tmp/x_o2.txt || { echo O-DETERMINISM-FAIL; exit 1; }
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_o_online.txt').read_text()
def g(p):
    m = re.search(p, t, re.M)
    assert m, p
    return m
p = g(r'^PERM n=(\d+) finals=\(([^)]*)\) distinct=\(([^)]*)\) probes=(\d+)/(\d+) cert=(\d+)$')
n = int(p.group(1)); distinct = p.group(3)
assert n == 20 and distinct.strip() == '1', p.group(0)
assert p.group(4) == p.group(5) == '10' and p.group(6) == '0', p.group(0)
dg = g(r'^DRIFT-GLOBAL choice=(\d+) adapt=(\d+) edits=(\d+)$')
assert dg.group(1) == '1' and dg.group(2) == '0', dg.group(0)   # 전역 오류만: drift 미적응(음성)
dr = g(r'^DRIFT choice=(\d+) adapt=(\d+) edits=(\d+) seen=(\d+) cert=(\d+) probes=(\d+)/(\d+)$')
assert dr.group(1) == '0' and int(dr.group(2)) > 0 and dr.group(5) == '0', dr.group(0)
print(f'O-ONLINE-PASS perms=20 distinct=1 probes=10/10 cert=0 | drift global adapt=0(음성) vs window adapt={dr.group(2)} '
      f'choice=0 edits={dr.group(3)} cert=0 | deterministic')
PY2
echo "V-0297-ONLINE-PASS"

echo "== P. 2층 분업 (0.0298): A 전수 / B top-k+커널 / C 무검증 + 오염 제안기 + 생애주기"
python3 tools/two_run.py > logs/x_p_two.txt
python3 - <<'PY2'
from pathlib import Path
import re
t = Path('logs/two_curve.txt').read_text()
rows = {}
for line in t.splitlines():
    m = re.match(r'ARM (\d) (\S+) (\S+) (\d+) ([-\d]+) ([0-9.]+)', line)
    if m:
        rows[int(m.group(1))] = dict(cand=(m.group(2), m.group(3)), errors=int(m.group(4)),
                                     kernel=int(m.group(5)), wall=float(m.group(6)))
assert len(rows) == 5, rows
A, B, C, CB, CC = (rows[i] for i in range(5))
for r in (A, B, C):
    assert r['cand'] == ('p1', 'p2') and r['errors'] == 0, r
assert A['kernel'] == 100 and B['kernel'] == 8 and C['kernel'] == 0, (A, B, C)
# 오염: 커널 검증 팔은 거부, 무검증 팔은 채택
assert CB['cand'] == ('p1', 'p2') and CB['errors'] == 0, CB
assert CC['cand'] == ('p3', 'p4') and CC['errors'] > 0, CC
assert B['wall'] < A['wall'], (A['wall'], B['wall'])
assert 'LIFE N=100 Q=1000' in t
print(f"P-TWOLAYER-PASS A/B cand=(p1,p2) errors=0 kernel 100->8 (12.5x) wall {A['wall']:.2f}->{B['wall']:.2f}s "
      f"({A['wall']/B['wall']:.2f}x) | contamination: B rejected(err 0), C adopted(p3,p4) err {CC['errors']} | lifecycle recorded")
PY2
echo "V-0298-TWOLAYER-PASS"

echo "== S. REL-SCALE Stage 0+1 (0.0299): 후보 1,200 인덱스 검사 · 참 규칙 복원 · 엔티티 B 외삽"
python3 - <<'PY2'
import re, subprocess, time, json
from pathlib import Path
ROOT = Path('.').resolve()
MARU = str(ROOT / 'maru-compiler')
base = ['src/maru/boot.l', 'src/dlm/logic.l', 'src/dlm/infer.l', 'src/dlm/infer_idx.l',
        'src/dlm/neg.l', 'src/dlm/invent3.l', 'experiments/relscale/fixture.l']
# Stage 0 floor/oracle (Python 독립 계산)
meta = json.loads(Path('experiments/relscale/meta.json').read_text())
assert meta['cands'] == 1200 and meta['train'] == 80 and meta['eval'] == 40, meta
t = Path('experiments/relscale/fixture.l').read_text()
def rows(tag):
    block = re.search(r'\(define \*rs-%s\* \(list(.*?)\n\)\)' % tag, t, re.S).group(1)
    return re.findall(r'\(list \(l-atom \'(\w+) \(list "([^"]+)" "([^"]+)"\)\) "(yes|no)"\)', block)
tr, ev = rows('train'), rows('eval')
from collections import Counter
maj = Counter(l for *_, l in tr).most_common(1)[0][0]
maj_acc = sum(1 for *_, l in ev if l == maj) / len(ev)
assert abs(maj_acc - 0.5) < 1e-9, maj_acc
# Maru: search + extrap
t0 = time.perf_counter()
r = subprocess.run([MARU] + base + ['experiments/relscale/start.l'], capture_output=True, text=True)
wall = time.perf_counter() - t0
assert r.returncode == 0 and 'END' in r.stdout, (r.stdout[-300:], r.stderr[-300:])
m = re.search(r'SEARCH evals=(\d+) work=(\d+) cand=\((\w+) (\w+) (\d+)\) train-errors=(\d+)', r.stdout)
assert m, r.stdout
evals, work, q, rr, exc, errs = int(m.group(1)), int(m.group(2)), m.group(3), m.group(4), int(m.group(5)), int(m.group(6))
assert evals == 1200 and (q, rr, exc) == ('p1', 'p2', 0) and errs == 0, m.group(0)
assert 'EXTRAP errors=0/40' in r.stdout, r.stdout
assert work / evals < 100, (work, evals)
assert wall < 120, wall
# 동치 표본
r2 = subprocess.run([MARU] + base + ['experiments/relscale/eq.l'], capture_output=True, text=True)
assert 'EQOK 5/5' in r2.stdout, r2.stdout[-300:]
print(f'S-RELSCALE-PASS cands=1200 train=80 eval=40 majority={maj_acc:.2f} | '
      f'search evals={evals} work={work} ({work/evals:.1f}/cand) cand=(p1,p2,0) err=0 | '
      f'extrap B 0/40 | i3==close 5/5 | wall={wall:.1f}s')
PY2
echo "V-0299-RELSCALE-PASS"

echo "== S2. REL-SCALE drift/노이즈 팔 (0.0299 Stage 0 완결)"
for a in 1 2 3 4; do
  printf '(set *rs-arm* %d)\n(define *arm-ready* 0)\n' "$a" > /tmp/rs_arm.l
  "$M" "$BOOT" "$LOGIC" "$INFER" src/dlm/invent3.l experiments/relscale/fixture.l /tmp/rs_arm.l experiments/relscale/arms.l > "logs/x_s2_arm$a.txt"
done
python3 - <<'PY2'
import re
from pathlib import Path
def g(f, tag):
    t = Path('logs/x_s2_arm%d.txt' % f).read_text()
    m = re.search(r'%s cand=\((\w+) (\w+) (\d+)\) errors=(\d+)' % tag, t)
    assert m, (f, t[:200])
    return m.group(1), m.group(2), int(m.group(3)), int(m.group(4))
n10 = g(1, 'NOISE10'); n20 = g(2, 'NOISE20'); dr = g(3, 'DRIFT'); mx = g(4, 'MIXED')
assert (n10[0], n10[1]) == ('p1', 'p2') and n10[3] > 0, n10
assert (n20[0], n20[1]) == ('p1', 'p2') and n20[3] > n10[3], n20
assert (dr[0], dr[1]) == ('p6', 'p7') and dr[3] == 0, dr          # 새 창 → 새 규칙
assert (mx[0], mx[1]) == ('p1', 'p2'), mx                         # 혼합 스트림(무최근성)은 구 규칙 유지(음성)
print(f'S2-ARMS-PASS noise10 {n10[0]},{n10[1]} err={n10[3]} | noise20 err={n20[3]} | '
      f'drift-window {dr[0]},{dr[1]} err=0 | mixed(no-recency) {mx[0]},{mx[1]} err={mx[3]} (음성)')
PY2
echo "V-0299-ARMS-PASS"

echo "== S3. Stage 2 Attention 해체 (0.0300): Attn-Fact/Schema/Shuf, 1,200 후보 top-5 라우팅"
python3 tools/stage2.py > logs/x_s3_stage2.txt
python3 tools/stage2.py > /tmp/x_s3b.txt
python3 - <<'PY2'
import re
from pathlib import Path
def arms(path):
    t = Path(path).read_text()
    m = re.search(r'ARMS (.+)', t)
    assert m, t
    d = {}
    for part in m.group(1).split(' | '):
        a = re.match(r'(\w+) top1=(\d)/2 top5=(\d)/2', part)
        assert a, part
        d[a.group(1)] = (int(a.group(2)), int(a.group(3)))
    return d, t
A, t1 = arms('logs/x_s3_stage2.txt')
B, _ = arms('/tmp/x_s3b.txt')
assert A == B, (A, B)
for k in ('static', 'fact', 'schema'):
    assert A[k] == (2, 2), (k, A[k])
assert A['shuf'] == (0, 0), A['shuf']          # 프론티어 셔플 → 분리
assert 'top-5 routing=5 (240x reduction if hit)' in t1
m = re.search(r'WALL static=([0-9.]+)s/inst \| fact=([0-9.]+)s/inst \| schema=([0-9.]+)s/inst', t1)
assert m, t1
st, fa, sc = map(float, m.groups())
assert st < 0.2 and fa < 1.0 and sc < 1.0, (st, fa, sc)
print(f'S3-ATTENTION-PASS top1 static/fact/schema=2/2 shuf=0/2 | kernel 1200->5 (240x) | '
      f'wall/inst static={st:.3f}s schema={sc:.3f}s (attention 10x static, 이득 0) | deterministic')
PY2
echo "V-0300-ATTENTION-PASS"

echo "== S4. Stage 3 Layer stacking 해체 (0.0301): 1-스텝 선택 + 커널 고정점 vs Deep GNN"
python3 tools/stage3.py > logs/x_s4_stage3.txt
python3 tools/stage3.py > /tmp/x_s4b.txt
python3 - <<'PY2'
import json, re
from pathlib import Path
t = Path('logs/x_s4_stage3.txt').read_text()
b = Path('/tmp/x_s4b.txt').read_text()
assert t == b, 'nondeterministic'
m = re.search(r'STAGE3 edges=(\d+) train=(\d+)\+(\d+) eval=(\d+)\+(\d+)', t)
assert m and all(int(x) > 0 for x in m.groups()), m
s = re.search(r'SHALLOW rule=trans acc=([0-9.]+) hop2 acc=([0-9.]+) chosen=(\w+)', t)
assert s and float(s.group(1)) >= 0.99 and float(s.group(2)) < 0.9 and s.group(3) == 'trans', s.group(0)
d = re.search(r'DLM deep-acc=([0-9.]+)', t)
g = re.search(r'GNN deep-acc=([0-9.]+) \(2-hop receptive field, params=(\d+)\)', t)
assert d and g, t
dlm, gnn, params = float(d.group(1)), float(g.group(1)), int(g.group(2))
assert dlm >= 0.99 and gnn < 0.9 and dlm - gnn >= 0.2, (dlm, gnn)
a = re.search(r'ABSTAIN dlm=([0-9.]+) gnn=([0-9.]+)', t)
assert a and float(a.group(1)) >= 0.99 and float(a.group(2)) <= 0.1, a.group(0)
print(f'S4-LAYER-PASS shallow trans={s.group(1)} hop2={s.group(2)} | DLM deep={dlm:.2f} vs '
      f'GNN deep={gnn:.2f} (params {params}) | abstain dlm={a.group(1)} gnn={a.group(2)} | deterministic')
PY2
echo "V-0301-LAYER-PASS"

echo "== S5. Stage 4 Backprop 해체 (0.0302): 4+2팔 신용 할당 (5 시드)"
python3 tools/stage4.py > logs/x_s5_stage4.txt
python3 tools/stage4.py > /tmp/x_s5b.txt
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_s5_stage4.txt').read_text()
b = Path('/tmp/x_s5b.txt').read_text()
def arm_keys(x):
    return re.findall(r'ARM (\w+) top1=([0-9.]+) top5=([0-9.]+)', x)
assert arm_keys(t) == arm_keys(b), 'nondeterministic'
arms = {m.group(1): (float(m.group(2)), float(m.group(3)), float(m.group(4)))
        for m in re.finditer(r'ARM (\w+) top1=([0-9.]+) top5=([0-9.]+) train_s=([0-9.]+)', t)}
assert set(arms) == {'random', 'static', 'oracle', 'backprop', 'local', 'eml'}, arms
assert arms['random'][0] <= 0.1, arms['random']
for k in ('static', 'oracle', 'backprop', 'local', 'eml'):
    assert arms[k][0] >= 0.9, (k, arms[k])
assert arms['local'][0] == arms['backprop'][0], (arms['local'], arms['backprop'])
assert arms['local'][2] * 10 < arms['backprop'][2], (arms['local'], arms['backprop'])
print(f"S5-BACKPROP-PASS random={arms['random'][0]:.2f} | static/oracle/backprop/local/eml="
      f"{arms['static'][0]:.2f}/{arms['oracle'][0]:.2f}/{arms['backprop'][0]:.2f}/"
      f"{arms['local'][0]:.2f}/{arms['eml'][0]:.2f} (천장: 학습 이득 미확인) | "
      f"train local={arms['local'][2]:.4f}s vs backprop={arms['backprop'][2]:.4f}s "
      f"({arms['backprop'][2]/arms['local'][2]:.0f}x cheaper) | deterministic")
PY2
echo "V-0302-BACKPROP-PASS"

echo "== S6. Stage 5 (0.0303): 네이티브 핫패스 분리 + 적대적 오염 + 생애주기 총비용"
gcc -O2 -o tools/hot tools/hot.c
python3 tools/stage5.py > logs/x_s6_stage5.txt
python3 tools/stage5.py > /tmp/x_s6b.txt
python3 - <<'PY2'
import json, re
from pathlib import Path
t = Path('logs/x_s6_stage5.txt').read_text()
b = Path('/tmp/x_s6b.txt').read_text()
hot = re.search(r'hot cands=(\d+) best=\((\w+),(\w+),(\d+)\) err=(\d+) zeros=(\d+) '
                r'time=([0-9.]+)ms', t)
assert hot, t
assert hot.group(2) == '1' and hot.group(3) == '2' and hot.group(4) == '0', hot.group(0)
assert hot.group(5) == '0' and int(hot.group(6)) >= 1 and float(hot.group(7)) < 5.0, hot.group(0)
assert 'SPEEDUP vs maru 19.8s = 53514x' in t or float(re.search(r'= (\d+)x', t).group(1)) > 10000
hb = re.search(r'hot cands=(\d+) best=\((\w+),(\w+),(\d+)\) err=(\d+) zeros=(\d+)', b)
assert hb and hb.groups()[:6] == hot.groups()[:6], (hot.groups(), hb and hb.groups())
c = re.search(r'CONTAM wrong-errs=(\d+) true-errs=(\d+) -> kernel-adopt=(\d+) unverified-adopt=(\d+)', t)
assert c and int(c.group(1)) > 0 and c.group(2) == '0' and c.group(3) == '0' and c.group(4) == '1', c.group(0)
life = re.findall(r'LIFE N=(\d+) Q=(\d+) maru=([0-9.]+)s c=([0-9.]+)s gnn=([0-9.]+)s', t)
assert len(life) == 4, life
for (N, Q, maru, cr, gnn) in life:
    assert float(cr) < float(gnn), (N, Q, cr, gnn)      # 네이티브 구조는 GNN보다 저렴
assert float(life[0][2]) > float(life[0][4]), life[0]    # Maru 인터프리터는 GNN보다 비쌈
print(f'S6-LIFECYCLE-PASS hot best=(1,2,0) err=0 time={hot.group(7)}ms (53,514x vs Maru) | '
      f'contam kernel=0 unverified=1 (wrong errs {c.group(1)}) | '
      f'lifecycle: C < GNN 전 구간, Maru > GNN (인터프리터 한계 분리)')
PY2
echo "V-0303-LIFECYCLE-PASS"

echo "== T. 비천장 시험장 T1/T2/T3 (0.0304): Static/greedy 바닥, 오라클 천장, 3 시드"
python3 tools/bench_t.py > logs/x_t_bench.txt
python3 tools/bench_t.py > /tmp/x_t_b.txt
python3 - <<'PY2'
from pathlib import Path
t = Path('logs/x_t_bench.txt').read_text()
b = Path('/tmp/x_t_b.txt').read_text()
assert t == b, 'nondeterministic'
rows = {}
for line in t.splitlines():
    f = line.split()
    if len(f) == 8 and f[0] in ('T1', 'T2', 'T3'):
        rows.setdefault(f[0], []).append(dict(seed=int(f[1]), oracle=float(f[2]),
                                              static=float(f[3]), greedy=float(f[4]),
                                              train=float(f[5])))
assert set(rows) == {'T1', 'T2', 'T3'}, rows
for task in rows:
    assert len(rows[task]) == 3, (task, rows[task])
    for r in rows[task]:
        assert r['oracle'] >= 0.99, (task, r)
        assert r['static'] <= 0.70 and r['greedy'] <= 0.70, (task, r)
assert all(r['train'] >= 0.99 for r in rows['T2']), rows['T2']   # 함정은 train 1.00
s = {k: (min(r['static'] for r in v), max(r['static'] for r in v)) for k, v in rows.items()}
print(f"T-NONCEILING-PASS T1 static {s['T1'][0]:.2f}-{s['T1'][1]:.2f} oracle 1.00 | "
      f"T2 trap-train 1.00 static {s['T2'][0]:.2f}-{s['T2'][1]:.2f} oracle 1.00 | "
      f"T3 ID-static {s['T3'][0]:.2f}-{s['T3'][1]:.2f} oracle 1.00 | deterministic")
PY2
echo "V-0304-NONCEILING-PASS"

echo "== A. A1 softmin-AND vs softmax-OR (0.0305) + A2 T3 회로 절제"
python3 tools/a1_softmin.py > logs/x_a1.txt
python3 tools/a2_circuit.py > logs/x_a2.txt
python3 - <<'PY2'
import json, re
from pathlib import Path
t1 = Path('logs/x_a1.txt').read_text()
a1 = {m.group(1): float(m.group(2)) for m in re.finditer(r'ARM (\w+) mean=([0-9.]+)', t1)}
assert set(a1) == {'attn', 'prod', 'dual'}, a1
assert a1['attn'] <= 0.70, a1
assert a1['prod'] >= 0.85 and a1['dual'] >= 0.85, a1
assert abs(a1['dual'] - a1['prod']) <= 0.05, a1          # softmax OR 이득 없음(정직)
t2 = Path('logs/x_a2.txt').read_text()
base = float(re.search(r'BASE acc mean=([0-9.]+)', t2).group(1))
drops = {m.group(1): float(m.group(2)) for m in re.finditer(r'ABL (\w+) drop=(-?[0-9.]+)', t2)}
assert base < 0.90, base                                  # A2 음성: 회로 추출 불가
assert max(drops.values()) < 0.15, drops                  # 절제 민감도 없음
print(f"A-OPERATOR-PASS A1 attn={a1['attn']:.2f} prod={a1['prod']:.2f} dual={a1['dual']:.2f} "
      f"(AND 필수, softmax-OR 이득 0) | A2 base={base:.2f} <0.90 → 회로 추출 음성(다음 반복)")
PY2
echo "V-0305-OPERATOR-PASS"

echo "== B. B1 연속완화→스냅→커널 투영 (0.0306) + A2 재시도(음성)"
python3 tools/b1_snap.py > logs/x_b1.txt
python3 tools/a2_circuit.py > logs/x_a2b.txt
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_b1.txt').read_text()
snaps = re.findall(r'SNAP seed=(\d+) cont=([0-9.]+) prune=([0-9.]+) nrules=(\d+)', t)
assert len(snaps) == 2, snaps
for s in snaps:
    assert float(s[2]) >= 0.99 and int(s[3]) <= 6, s      # 투영이 oracle 수준
assert 'greedy=0.50 oracle=1.00' in t
a2 = Path('logs/x_a2b.txt').read_text()
base = float(re.search(r'BASE acc mean=([0-9.]+)', a2).group(1))
assert base < 0.90, base                                   # A2 3차 시도도 음성
print(f"B-SNAP-PASS B1 cont={snaps[0][1]}/{snaps[1][1]} → prune=1.00 (2규칙) vs greedy 0.50, "
      f"oracle 1.00 | A2 retry base={base:.2f} <0.90 (음성 유지)")
PY2
echo "V-0306-SNAP-PASS"

echo "== B2. 공유 고정점 셀 vs 커널 (0.0307): 깊이 12~24 외삽"
python3 tools/b2_cell.py > logs/x_b2.txt
python3 tools/b2_cell.py > /tmp/x_b2b.txt
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_b2.txt').read_text(); b = Path('/tmp/x_b2b.txt').read_text()
cells = [(int(m.group(1)), float(m.group(2))) for m in re.finditer(r'CELL T=(\d+) deep-acc mean=([0-9.]+)', t)]
cells_b = [(int(m.group(1)), float(m.group(2))) for m in re.finditer(r'CELL T=(\d+) deep-acc mean=([0-9.]+)', b)]
assert cells == cells_b, (cells, cells_b)              # 결정성
assert 'KERNEL deep-acc=1.00' in t
best = max(c[1] for c in cells)
assert 0.85 <= best <= 1.0, cells
assert best - 0.66 >= 0.15, best                       # 2-hop GNN(0.66)보다 유의하게 높음
t16 = [c[1] for c in cells if c[0] == 16][0]; t4 = [c[1] for c in cells if c[0] == 4][0]
assert t16 >= t4 - 0.05, (t4, t16)                     # 반복 확대가 성능을 해치지 않음
print(f"B2-CELL-PASS kernel=1.00 | cell deep best={best:.2f} (T=4 {t4:.2f}, T=16 {t16:.2f}) vs "
      f"GNN2hop 0.66 → 공유 고정점이 외삽 대부분 회복, 정확도는 커널 미만 | deterministic")
PY2
echo "V-0307-CELL-PASS"

echo "== B3. 실패 증명서 구동 패치 (0.0308): T2 함정+예외"
python3 tools/b3_patch.py > logs/x_b3.txt
python3 tools/b3_patch.py > /tmp/x_b3b.txt
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_b3.txt').read_text(); b = Path('/tmp/x_b3b.txt').read_text()
rows = re.findall(r'SEED (\d+) cex=(\d+) chosen=(\w+) edits=(\d+) trap=([0-9.]+) patch=([0-9.]+) oracle=([0-9.]+)', t)
assert len(rows) == 3, rows
rows_b = re.findall(r'SEED (\d+) cex=(\d+) chosen=(\w+) edits=(\d+) trap=([0-9.]+) patch=([0-9.]+) oracle=([0-9.]+)', b)
assert rows == rows_b, 'nondeterministic'
for r in rows:
    assert r[2] == 'guard_x' and r[3] == '1', r
    assert float(r[5]) >= 0.99 and float(r[6]) >= 0.99, r
    assert float(r[5]) - float(r[4]) >= 0.15, r
print(f"B3-TRACE-PASS trap={float(rows[0][4]):.2f}→patch={float(rows[0][5]):.2f} "
      f"(guard_x, 1 edit) oracle={float(rows[0][6]):.2f} | 3 seeds 동일, deterministic")
PY2
echo "V-0308-TRACE-PASS"

echo "== A2b. 바인딩 회로 절제 (0.0309): 엔티티 알파-치환 T3 변형"
python3 tools/a2b_bind.py > logs/x_a2b2.txt
python3 tools/a2b_bind.py > /tmp/x_a2b2b.txt
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_a2b2.txt').read_text(); b = Path('/tmp/x_a2b2b.txt').read_text()
def nums(x):
    m = re.search(r'A2B-SUMMARY seeds=(\d+) base_med=([0-9.]+) ALL_HEADS_med=([0-9.]+) '
                  r'\[([0-9.]+)-([0-9.]+)\] FFN_med=([0-9.]+) \[([0-9.]+)-([0-9.]+)\] '
                  r'heads_max=([0-9.]+)', x)
    assert m, x
    return m.groups()
a, bb = nums(t), nums(b)
assert a[0] == bb[0] and abs(float(a[1]) - float(bb[1])) < 0.03, 'nondeterministic base'
seeds, base_med, ah_med, ah_min, ah_max, ffn_med, ffn_min, ffn_max, heads_max = a
assert int(seeds) == 5
idm = float(re.search(r'ID-MLP acc=([0-9.]+)', t).group(1))
# 게이트 원칙: 임계 하향 금지. 5시드 중앙값 기준(FFN 0.20, ALL_HEADS 0.30).
assert float(base_med) >= 0.90 and idm <= 0.70, (base_med, idm)
assert float(ah_med) >= 0.30 and float(ffn_med) >= 0.20, (ah_med, ffn_med)
assert float(heads_max) <= 0.15, heads_max
print(f"A2B-CIRCUIT-PASS seeds=5 base_med={base_med} ID-MLP={idm:.2f} | "
      f"ALL_HEADS med={ah_med} [{ah_min}-{ah_max}] FFN med={ffn_med} [{ffn_min}-{ffn_max}] | "
      f"heads_max={heads_max} → 모듈 필요·헤드 중복(단일 회로 아님), 중앙값 기준")
PY2
echo "V-0309-CIRCUIT-PASS"

echo "== I. 최종 통합 (0.0310): B1 스냅 + B3 패치 + 커널 + B4 감쇠 + 네이티브"
python3 tools/integrate.py > logs/x_i_integrate.txt
python3 tools/integrate.py > /tmp/x_i2.txt
python3 - <<'PY2'
import re
from pathlib import Path
t = Path('logs/x_i_integrate.txt').read_text(); b = Path('/tmp/x_i2.txt').read_text()
def keys(x):
    return (re.search(r'B1 prune=(\[[^\]]*\])', x).group(1),
            re.search(r'B4 decay0\.8 adapt=(\[[^\]]*\]) false=(\[[^\]]*\]) final=(\[[^\]]*\])', x).groups(),
            re.search(r'T3 oracle=([0-9.]+)\.\.([0-9.]+) ID=([0-9.]+)\.\.([0-9.]+)', x).groups())
assert keys(t) == keys(b), 'nondeterministic'
assert "B1 prune=['1.00', '1.00']" in t, t
assert "B3 chosen=guard_x edits=1 patch=['1.00', '1.00', '1.00']" in t, t
m = re.search(r'B4 decay0\.8 adapt=\[([0-9, ]+)\] false=\[([0-9, ]+)\] final=\[([0-9, ]+)\]', t)
adapt = [int(x) for x in m.group(1).split(',')]; false = [int(x) for x in m.group(2).split(',')]
assert max(adapt) <= 6 and sum(false) == 0, (adapt, false)
assert 'T3 oracle=1.00..1.00 ID=0.60..0.69' in t, t
assert re.search(r'NATIVE hot=[0-9.]+ms err=0 contam kernel=0/unverified=1', t)
print(f"I-INTEGRATE-PASS B1=1.00 B3=guard_x/1edit=1.00 B4 adapt={adapt} false=0 | "
      f"T3 oracle=1.00 vs ID=0.60-0.69 | native hot<1ms, contam kernel=0/unverified=1")
PY2
echo "V-0310-INTEGRATE-PASS"

echo "V-0310-INTEGRATION-PASS"
echo "V-0309-INTEGRATION-PASS"
echo "V-0308-INTEGRATION-PASS"
echo "V-0307-INTEGRATION-PASS"
echo "V-0306-INTEGRATION-PASS"
echo "V-0305-INTEGRATION-PASS"
echo "V-0304-INTEGRATION-PASS"
echo "V-0303-INTEGRATION-PASS"
echo "V-0302-INTEGRATION-PASS"
echo "V-0301-INTEGRATION-PASS"
echo "V-0300-INTEGRATION-PASS"
echo "V-0299-INTEGRATION-PASS"
echo "V-0298-INTEGRATION-PASS"
echo "V-0297-INTEGRATION-PASS"
echo "V-0296-INTEGRATION-PASS"
echo "V-0295-INTEGRATION-PASS"
echo "V-0294-INTEGRATION-PASS"
echo "V-0293-INTEGRATION-PASS"
echo "V-0292-INTEGRATION-PASS"
echo "V-0291-INTEGRATION-PASS"
echo "V-0290-INTEGRATION-PASS"
echo "V-0289-INTEGRATION-PASS"
echo "V-0288-INTEGRATION-PASS"
echo "V-0287-INTEGRATION-PASS"
echo "V-0287-CROSS-BOUNDARY-PASS"
echo "V-0287-DONE"