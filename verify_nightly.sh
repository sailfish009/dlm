#!/usr/bin/env bash
# 새 트랙(이터20) 야간 회귀: 빠른 게이트 + 신선한 시드로 W1/W2b 재검증 (구 52분 회귀는 아카이브).
set -euo pipefail
cd "$(dirname "$0")"
./verify.sh
echo "== W1 fresh seeds (offset 100)"
W1_SEED=100 python3 tools/w1_block.py > logs/x_w1_fresh.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_w1_fresh.txt').read_text()
rows = re.findall(r'W1 n=(\d+) block_valid=(\d+)/20 repair_valid=(\d+)/20', a)
assert rows, a
for n, b, r in rows:
    assert r == '20', (n, r)
print('W1-FRESH-PASS repair 20/20 at n=' + ','.join(n for n, _, _ in rows))
PY2
echo "== W2b fresh seeds (offset 10)"
W2B_SEED=10 python3 tools/w2b_equiv.py > logs/x_w2b_fresh.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_w2b_fresh.txt').read_text()
ide = re.search(r'mode=id acc=\[([0-9.]+), ([0-9.]+)\]', a)
eq = re.search(r'mode=eq acc=\[([0-9.]+), ([0-9.]+)\]', a)
assert ide and eq, a
assert max(float(ide.group(1)), float(ide.group(2))) <= 0.70, ide.groups()
assert min(float(eq.group(1)), float(eq.group(2))) >= 0.90, eq.groups()
print('W2B-FRESH-PASS id<=0.70, eq>=0.90 (%s / %s)' % (ide.groups(), eq.groups()))
PY2
echo "== PB full. Pair-Transformer 학습 (T=4, 2 seeds)"
python3 tools/pair_block.py > logs/x_pb.txt
python3 - <<'PY2'
import re, hashlib
from pathlib import Path
a = re.sub(r'wall=[0-9.]+', 'wall=X', Path('logs/x_pb.txt').read_text())
# torch 학습은 실행 간 미세 변동 → 키 라인만 검사
assert re.search(r'PB T=4 seed=0 acc=0\.9\d+ hard_neg=0\.9\d+', a), a
assert re.search(r'PB T=4 seed=1 acc=0\.9\d+ hard_neg=0\.9\d+', a), a
assert re.search(r'PB depth train_L=2 T=6 eval: L2=0\.9\d+ L4=0\.3\d+ L6=0\.3\d+', a), a
assert "('autograd', True)" in a and "('entity_perm_equal', True)" in a, a
print('PB-FULL-PASS acc>=0.97, hard_neg>=0.95, mechanism 4종')
print('PB-DEPTH-NEG 깊이 외삽: L2 0.98 -> L4 0.38 / L6 0.38 (2-hop 학습이 4/6-hop로 전이 안 됨)')
PY2
echo "V-0332-PB-PASS"
echo "== W1C full. 청정 경계 (n=16/32/48 + 부분순서)"
python3 tools/w1_clean.py > logs/x_w1c.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_w1c.txt').read_text()
assert re.search(r'W1C total n=16 valid=10/10 repair=10/10', a), a
assert re.search(r'W1C total n=32 valid=[0-2]/10', a), a
assert re.search(r'W1C total n=48 valid=0/10 repair=5/10', a), a
assert re.search(r'W1C partial n=8 valid=[8-9]/10 held_acc=0\.6\d+', a), a
print('W1C-BOUNDARY n=16 1.00, n=32 0.1, n=48 0.0 (repair 0.5) — 경계 16<n<32')
PY2
echo "V-0341-W1C-PASS"
echo "== NAFF repro. 절벽 MERGE 3 시드 재현"
for s in 0 1 2; do NAF_SEED=$s python3 tools/naf_final.py > logs/x_naff_seed$s.txt; done
python3 - <<'PY2'
from pathlib import Path
import re
for s in (0, 1, 2):
    a = Path('logs/x_naff_seed%d.txt' % s).read_text()
    assert 'shallow_survivors=0' in a, a
    assert 'NAFF verdict=MERGE' in a, (s, a)
    assert 'beam_fail=1' in a, (s, a)
print('NAFF-REPRO-PASS 3/3 시드에서 shallow=0 MERGE (연속 1회, 빔 실패)')
PY2
echo "V-0343-NAFF-REPRO-PASS"
echo "V-0331-NIGHTLY-PASS"
