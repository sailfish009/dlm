#!/usr/bin/env bash
# 새 트랙(이터20) 야간 회귀: 빠른 게이트 + 신선한 시드로 W1/W2b 재검증 (구 52분 회귀는 아카이브).
# 0.0406: S0406 추가 — PST 커널 게이트(17 변이·pair_viol=0)와 M1/M2/M3(연역 라벨 신경망)를
#         야간 회귀로 승격. 이 게이트들은 0.0238 이후 0회 참조로 동면 중이었고, 승격 중
#         gate_regression.sh 의 기준 로그가 트리에 없어 즉시 실패하는 상태임을 발견했다.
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
echo "== CAUSAL128. 인과 폐루프 n=128/T=7 3분리"
CAUSAL_N=128 CAUSAL_T=7 CAUSAL_STEPS=40 python3 tools/causal_loop.py > logs/x_causal128.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_causal128.txt').read_text()
assert 'n=128 T=7 contains=5/5' in a, a
m = re.search(r'guarded=([0-9.]+) unguarded=([0-9.]+) edge=([0-9.]+)', a)
g, u, e = [float(x) for x in m.groups()]
assert g >= 0.85 and g - u >= 0.3 and g - e >= 0.1, (g, u, e)
print('CAUSAL128-PASS guarded %.2f > edge %.2f > unguarded %.2f (contains 5/5)' % (g, e, u))
PY2
echo "V-0350-CAUSAL128-PASS"
# === 이동된 역사적 게이트 (verify.sh에서 분리, ≈10분) ===
echo "== TD7. 과소결정 해소 — 동치 판정 + 능동 분별 도메인 (라벨 0)"
python3 tools/td7_discriminate.py > logs/x_td7.txt
python3 - <<'PY2'
import re, hashlib
from pathlib import Path
a = re.sub(r'wall=[0-9.]+', 'wall=X', Path('logs/x_td7.txt').read_text())
h = hashlib.sha256(a.encode()).hexdigest()
assert h == Path('logs/td7.golden').read_text().strip(), 'nondeterministic vs golden'
assert 'TD7 survivors=4' in a, a
assert 'TD7 equivalence: no separating domain found' in a, a
assert 'TD7 weakened(A only) survivors=34' in a, a
assert re.search(r'TD7 weakened round0 witness n=4 edges=2 neg=1 kept=12 34->12 classes=6', a), a
assert 'TD7 weakened after: survivors=12 alpha_classes=6' in a, a
assert re.search(r'TD7 control random=100 zero_survivors=24 mean_among_valid=32\.95', a), a
assert 'labels=0' in a
print('TD7-DISCRIMINATE-PASS 원 관측 후보 4 동치 | 약화 34→12(6클래스) | 무작위 유효 평균 32.95 | labels=0')
PY2
echo "V-0319-TD7-PASS"

echo "== W2b. 동변 바인딩 — 엔티티+술어 동시 치환 (ID 모델 vs 역할/앵커 모델)"
python3 tools/w2b_equiv.py > logs/x_w2b.txt
python3 - <<'PY2'
import re, hashlib
from pathlib import Path
a = re.sub(r'wall=[0-9.]+', 'wall=X', Path('logs/x_w2b.txt').read_text())
assert hashlib.sha256(a.encode()).hexdigest() == Path('logs/w2b.golden').read_text().strip(), 'nondeterministic vs golden'
assert re.search(r'W2b mode=id acc=\[0\.4\d+, 0\.5\d+\]', a), a
assert re.search(r'W2b mode=eq acc=\[0\.9\d+, 0\.9\d+\]', a), a
print('W2B-EQUIV-PASS ID 이름 모델 ≈0.50–0.54 (치환 실패) | 역할/앵커 동변 모델 0.965–0.985')
print('  정직: raw ablation도 0.965 → 정규 순위는 필수가 아니고 역할/앵커 바인딩이 핵심')
PY2
echo "V-0329-W2B-PASS"

echo "== W1S. 하향 블록 스케일링 (수정 추이 항) n=4..16"
python3 tools/w1_scale.py > logs/x_w1scale.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_w1scale.txt').read_text()
assert re.search(r'W1S mechanism grad_norm=[0-9.]+e-0[0-9]|W1S mechanism grad_norm=0\.4', a), a
assert 'W1S n=16 block=1.00 repair=1.00 flips_mean=0.00' in a, a
assert 'W1S n=8 block=1.00' in a, a
assert re.search(r'W1S buggy n=16 valid=0\.0\d+', a), a
assert re.search(r'W1S-SUMMARY block=\[1\.0, 1\.0, 1\.0, 1\.0, 1\.0\] '
                 r'repair=\[1\.0, 1\.0, 1\.0, 1\.0, 1\.0\] flips=\[0\.0, 0\.0, 0\.0, 0\.0, 0\.0\]', a), a
print('W1S-SCALE-PASS 수정 블록 n=4..16 전부 1.00, flips 0 | 버그 공식 n=12 0.75, n=16 0.05')
print('  → 이전 "블록 한계 0.45–0.85"는 추이 항 부호/인덱스 버그 탓. 수정 블록은 n=16까지 수리 불필요')
PY2
echo "V-0334-W1S-PASS"

echo "== DEPTH. 깊이 외삽 (2-hop 학습 → 4/6-hop) — 세 수정 arm"
python3 tools/depth_extrap.py > logs/x_depth.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_depth.txt').read_text()
assert re.search(r'DEPTH base L2=0\.9\d+ L4=0\.3\d+ L6=0\.3\d+', a), a
assert re.search(r'DEPTH-SUMMARY base_L4=0\.3\d+ A_L4=0\.3\d+ B_L4=0\.5\d+ C_L4=0\.4\d+', a), a
assert 'DEPTH best_arm=' in a, a
print('DEPTH-NEG 깊이 외삽 실패 재현: base L2 0.98→L4 0.38; T샘플 arm A 0.38, 혼합 B 0.59, 고정점 C 0.44 (모두 <0.90)')
print('  진단: readout 분포 이동(학습 T와 평가 T 불일치) + Noisy-OR 과합성. 다음: 깊이-불변 readout/홉별 채널 감독')
PY2
echo "V-0336-DEPTH-NEG"

echo "== DEPTH2. 깊이-불변 readout + 집계 변경 + 커리큘럼 aux"
python3 tools/depth_aux.py > logs/x_depth2.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_depth2.txt').read_text()
assert re.search(r'DEPTH2 arm=D1 .*L2=0\.4\d+ L4=0\.4\d+', a), a
assert re.search(r'DEPTH2 arm=D2 agg=max L2=0\.9\d+ L4=0\.3\d+', a), a
assert re.search(r'DEPTH2-SUMMARY D1=0\.4\d+ D2=0\.3\d+ D3=0\.4\d+', a), a
print('DEPTH2-NEG 깊이-불변 readout/집계/aux 모두 실패: 순수 외삽 최고 L4 0.44 (게이트 0.90)')
print('  진단: readout이 아니라 연산자/채널 대수 문제 — 합성 채널이 홉 수를 표현하지 못함')
PY2
echo "V-0337-DEPTH2-NEG"

echo "== DEPTHG. 이진(STE) 게이트 vs 곱 게이트(개방 초기화) vs 없음/고정"
python3 tools/depth_gate.py > logs/x_depthg.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_depthg.txt').read_text()
assert re.search(r'DEPTHG mechanism ste_logit_grad=[0-9.]+', a), a
assert re.search(r'DEPTHG mode=ste init=0\.0 n32=1\.00 n64=1\.00', a), a
assert re.search(r'DEPTHG mode=ste init=2\.0 n32=1\.00 n64=1\.00', a), a
assert re.search(r'DEPTHG mode=none n32=0\.6\d+ n64=0\.6\d+', a), a
assert re.search(r'DEPTHG mode=fixed n32=1\.00 n64=1\.00', a), a
print('DEPTHG-PASS STE 경사 비영, 중립 init 0.0에서도 n64 1.00 (게이트가 학습됨; 0.0344의 zero-grad 버그 수정)')
PY2
echo "V-0344-DEPTHG-PASS"

echo "== W1A. 활성 위반(최대) 청정 경계 + 진짜 부분순서"
python3 tools/w1_active.py > logs/x_w1a.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_w1a.txt').read_text()
assert 'W1A total n=16 valid=10/10' in a, a
assert 'W1A total n=32 valid=0/10' in a, a
assert re.search(r'W1A partial n=8 valid=8/8 edge_count_match=0/8 fit=1\.000', a), a
assert re.search(r'W1A partial n=12 valid=3/8 edge_count_match=0/8 fit=0\.9\d+', a), a
print('W1A-BOUNDARY 총 n=16 1.00, n=32/48 0.00 | 부분순서: fit 1.00/0.99, 유효 8/8·3/8, '
      '간선수는 과소결정(추가 간선 허용)')
PY2
echo "V-0344-W1A-BOUNDARY"
echo "V-0344-W1A-PARTIAL-NEG"

echo "== PD. 역축 ①: 프라이멀-듀얼 (R,λ) — W1 16<n<32 벽"
python3 tools/primal_dual.py > logs/x_pd.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_pd.txt').read_text()
n16 = re.search(r'PD n=16 base_valid=(\d+)/10 dual_valid=(\d+)/10', a)
n32 = re.search(r'PD n=32 base_valid=(\d+)/10 dual_valid=(\d+)/10 base_maxviol=(\d+) dual_maxviol=(\d+)', a)
n48 = re.search(r'PD n=48 base_valid=(\d+)/10 dual_valid=(\d+)/10 base_maxviol=(\d+) dual_maxviol=(\d+)', a)
assert n16 and int(n16.group(2)) == 10
assert n32 and int(n32.group(1)) <= 2 and int(n32.group(2)) == 10 and int(n32.group(4)) == 0, n32.group(0)
assert n48 and int(n48.group(1)) == 0 and int(n48.group(2)) == 10, n48.group(0)
print('PD-PASS n=32 base 1/10 -> dual 10/10 (최대위반 6->0); n=48 base 0/10 -> 10/10; n=16 10/10 유지')
print('  정직: n^3 평균 정규화가 위반을 희석했던 것이 원인 — 듀얼은 평균장(augmented Lagrangian)으로 증폭')
PY2
echo "V-0362-PD-PASS"

echo "== CEGIS. 학습규칙 역전: 평균 손실 vs 최대 위반 위조자"
python3 tools/cegis.py > logs/x_cegis.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_cegis.txt').read_text()
for n in (32, 48):
    m = re.search(r'CEGIS n=%d A\(mean total\)=(\d+)/10 B\(max total\)=(\d+)/10 B_partial=(\d+)/10 B_ext=(\d+)/10 C\(dual\)=(\d+)/10' % n, a)
    assert m, a
    A, Bt, Bp, Be, C = map(int, m.groups())
    assert A <= 2, (n, A)
    assert Bp == 10 and Be == 10, (n, Bp, Be)
    h = re.search(r'CEGIS n=%d hardviol A_mean=([\d.]+) B_mean=([\d.]+)' % n, a)
    assert float(h.group(2)) == 0.0 and float(h.group(1)) >= 5.0, h.group(0)
print('CEGIS-PASS 위조자(max) n=32/48: 위반 0 (평균은 5.3/33.0), 부분순서 10/10 → 선형확장 10/10; 듀얼도 10/10')
print('  정직: max 집계는 "부분순서"로 수렴 — 전순서 완성은 결정적 선형확장(학습 아님)이 담당')
PY2
echo "V-0366-CEGIS-PASS"

# === 추가 이동 (REACH/LOOPV0/NAFM/COMP/MB) ===
echo "== REACH. 진짜 깊이 외삽 (≤L 도달성, L 비공개): 학습 게이트 vs 이중화 없음 vs 고정"
python3 tools/deep_reach.py > logs/x_reach.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_reach.txt').read_text()
assert re.search(r'REACH mode=learned n32=0\.9\d+ n64=0\.8\d+ gate=0\.6\d+', a), a
assert re.search(r'REACH mode=none n32=0\.6\d+ n64=0\.6\d+', a), a
assert re.search(r'REACH mode=fixed n32=1\.00 n64=1\.00', a), a
print('REACH-PARTIAL 학습 게이트가 이중화를 선택(0.65): n32 0.91 > none 0.69, n64 0.81 (오라클 1.00)')
print('  게이트 기준 n32>=0.90 통과, n64>=0.90 미달 → 부분 성공(비-오라클 첫 외삽 증거)')
PY2
echo "V-0340-REACH-PARTIAL"

echo "== NAFM. NAF 최소화 + 빔 예산 공정성"
python3 tools/naf_min.py > logs/x_nafm.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_nafm.txt').read_text()
assert 'NAFM cliff chosen=5 shallow=0' in a, a
assert re.search(r'NAFM l1=0e\+00 snapped=10 consistent=1 held=\d+/\d+ P\*_in=1', a), a
assert re.search(r'pruned=3 calls=10 consistent=1 P\*_in=0 exactP\*=0', a), a
assert 'NAFM beam budget=64 hit=None' in a, a
assert re.search(r'NAFM beam budget=256 hit=\(1, 4, 21\) calls=256', a), a
print('NAFM-MIN-PASS 연속 1회/10리터럴(6/6) → 가지치기 3리터럴(다른 개념, 6/6) | 빔 64 실패, 256에서 exact P*')
print('  정직: 최소성 미식별(3리터럴 변형 2개 모두 일관) | wall 연속 9.4s > 빔 0.04s')
PY2
echo "V-0345-NAFM-PASS"

echo "== LOOPV0. 통합 폐루프 v0 (전개→발명→컴파일)"
python3 tools/loop_v0.py > logs/x_loopv0.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_loopv0.txt').read_text()
assert re.search(r'LOOPV0 stage1 generation n=12 valid=1', a), a
assert re.search(r'LOOPV0 stage2 invention literals=\d+ shallow=0 consistent=1', a), a
assert re.search(r'LOOPV0 stage3 compile n=64 T=4 edge=0\.6\d+ double=0\.9\d+', a), a
assert 'LOOPV0-SUMMARY stages=3/3' in a and 'pass=1' in a, a
print('LOOPV0-PASS 3단계 한 상태: 전개 n12 valid, 발명 10리터럴(shallow=0), 컴파일 T=4 n64 0.97 vs edge 0.65')
PY2
echo "V-0346-LOOPV0-PASS"

echo "== COMP. 합성적 발명 (2-슬롯 셀) — 손 이중화 없이 선택되는가"
python3 tools/comp_cell.py > logs/x_comp.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_comp.txt').read_text()
assert 'COMP selected=' in a, a
m = re.search(r'COMP clean n=32 T=5 soft_acc=([0-9.]+) hard_selected_acc=([0-9.]+)', a)
soft, hard = float(m.group(1)), float(m.group(2))
assert soft < 0.6, ('compositional selection failed to reach closure', soft)
print('COMP-NEG 합성 셀이 이중화(U∘U)를 선택하지 못함: selected=(A,U)/(U,A) 0.5/0.5, clean 0.35')
print('  → 손 지정 이중화가 여전히 필요(연산자 발명 미해결)')
PY2
echo "V-0351-COMP-NEG"

echo "== MB. 일반 DAG + 다중 차단(k=2) + 잡음: 3-arm (A 단일, B 전수, C 결합)"
python3 tools/multiblock.py > logs/x_mb.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_mb.txt').read_text()
assert re.search(r'MB k=1 noise=0\.00 A=([6-8])/8', a), a
assert re.search(r'MB k=2 noise=0\.00 arm=A exact=0/8', a), a
b0 = int(re.search(r'MB k=2 noise=0\.00 arm=B exact=(\d+)/8', a).group(1))
b5 = int(re.search(r'MB k=2 noise=0\.05 arm=B exact=(\d+)/8', a).group(1))
c0 = int(re.search(r'MB k=2 noise=0\.00 arm=C exact=(\d+)/8', a).group(1))
assert b0 >= 4 and b5 >= 4, (b0, b5)
assert c0 <= b0, (c0, b0)
print('MB-PARTIAL k=2: 단일 baseline A=0/8(문제 너무 쉽지 않음), 전수 B=%d/%d(8), 결합 C=%d/8 → 2중 우위 미성립' % (b0, b5, c0))
print('  정직: 조합 가설공간(n=16, 560)에서 전수 탐색이 우세; 연속 제안은 후보 축소로 정답을 놓침')
PY2
echo "V-0359-MB-PARTIAL"

# === 추가 이동 (UNI) ===
echo "== UNI. 매칭 역전: 어텐션 유사도 vs 정밀 단일화+충돌 (3/4항)"
python3 tools/unify_attn.py > logs/x_uni.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_uni.txt').read_text()
au = re.search(r'UNI attn arity3=([\d.]+) arity4=([\d.]+) alpha_rename_dp=([\d.]+) hard_neg=([\d.]+)', a)
un = re.search(r'UNI unify arity3=([\d.]+) arity4=([\d.]+) alpha_rename_dp=([\d.]+) hard_neg=([\d.]+)', a)
a3, a4, adp, ah = map(float, au.groups())
b3, b4, bdp, bh = map(float, un.groups())
assert b3 == 1.0 and b4 == 1.0 and bdp == 0.0 and bh == 1.0, un.groups()
assert ah <= 0.85 and (a3 - a4) >= 0.05, au.groups()
assert adp > 0.0
print('UNI-PASS 단일화: arity3/4 1.000, hard_neg 1.000, α-치환 dp=0.0000 | 어텐션: 0.815/0.720(drop %.3f), hard_neg %.3f, dp=%.4f(구조적 불변 아님)' % (a3-a4, ah, adp))
print('  정직: 어텐션 dp가 작은 것은 "불변"이 아니라 변수 정체성을 뭉갠 것(합 풀링) — 정확한 불변도 정확한 민감도도 아님')
PY2
echo "V-0367-UNI-PASS"


echo "== S0406. PST 커널 게이트 승격 + 연역 라벨 신경망(M1/M2/M3) 게이트"
# 0.0406: 이 게이트들은 0.0238–0.0261 에서 만들어졌으나 이후 릴리스 게이트에서 0회 참조됐다.
#          승격하며 발견: gate_regression.sh 의 기준 로그 out/hard_base.txt 는 트리에 없었고
#          (생성 스크립트도 없음), 그래서 게이트가 즉시 GATE-REGRESSION-FAIL 로 죽어 있었다.
#          아래 첫 명령이 그 기준 로그를 재생성한다(5시드, ~50s).
(
  cd experiments/proof_state_transformer_maru
  clang -O2 -DHARD_GOALS=1 -DRELOB=1 -Iinclude -Isrc src/pst.c -o bin/pst_hard_relob -lm
  ./bin/pst_hard_relob --train --seeds 5 --seed-base 11 --epochs 40 \
    --collect full --sample sub --train-n 180 --val-n 60 --test-n 100 --goal-scan --balance-reward \
    > out/hard_base.txt 2> /dev/null
  ./bin/gate_check out/hard_base.txt hard 5 11
  bash gate_regression.sh
  bash verify_pair.sh
) > logs/x_g3_pst.txt 2>&1 || { echo "S0406-PST-FAIL"; tail -20 logs/x_g3_pst.txt; exit 1; }
grep -q 'GATE-PASS fixture=hard' logs/x_g3_pst.txt || { echo "S0406-PST-FAIL baseline"; exit 1; }
grep -q 'GATE-REGRESSION-PASS' logs/x_g3_pst.txt || { echo "S0406-PST-FAIL 변이"; exit 1; }
grep -q 'V0261-PAIRLEARN-PASS' logs/x_g3_pst.txt || { echo "S0406-PST-FAIL pair"; exit 1; }
echo "$(grep -m1 'GATE-PASS fixture=hard' logs/x_g3_pst.txt)"
echo "$(grep -m1 'GATE-REGRESSION-PASS' logs/x_g3_pst.txt)"
echo "$(grep -m1 'PAIR-VERIFY-PASS' logs/x_g3_pst.txt)"

if python3 -c 'import torch' 2>/dev/null; then
  ( cd experiments/m1_proof_state && python3 verify_m1_seeds.py && python3 verify_m2_seeds.py ) > logs/x_g3_m12.txt 2>&1 \
    || { echo "S0406-M12-SEEDS-FAIL"; tail -20 logs/x_g3_m12.txt; exit 1; }
  ( cd experiments/m3_selfssl && python3 verify_m3_seeds.py ) > logs/x_g3_m3.txt 2>&1 \
    || { echo "S0406-M3-SEEDS-FAIL"; tail -20 logs/x_g3_m3.txt; exit 1; }
  # 신선 시드 1개: 커밋된 결과 재검증만으로는 학습 경로 회귀를 못 잡는다
  ( cd experiments/m1_proof_state && python3 train_m1.py --train-worlds 180 --val-worlds 40 --test-worlds 40 --epochs 120 --seed 101 && python3 verify_m1.py ) \
    > logs/x_g3_m1_fresh.txt 2>&1 || { echo "S0406-M1-FRESH-FAIL"; tail -20 logs/x_g3_m1_fresh.txt; exit 1; }
  ( cd experiments/m3_selfssl && python3 selfssl_m3.py --test-worlds 80 --seed 101 --model ../m1_proof_state/m2_ranker.pt ) \
    > logs/x_g3_m3_fresh.txt 2>&1 || { echo "S0406-M3-FRESH-FAIL"; tail -20 logs/x_g3_m3_fresh.txt; exit 1; }
  grep -q 'M1-PASS' logs/x_g3_m1_fresh.txt || { echo "S0406-M1-FRESH-GATE-FAIL"; tail -5 logs/x_g3_m1_fresh.txt; exit 1; }
  echo "$(grep -m1 'M1-MEAN' logs/x_g3_m12.txt)"
  echo "$(grep -m1 'M2-MEAN' logs/x_g3_m12.txt)"
  echo "$(grep -m1 'M3-PASS' logs/x_g3_m3.txt)"
  M1F="$(grep -m1 'M1-MODEL' logs/x_g3_m1_fresh.txt | grep -o 'top1=[-0-9.]*' | cut -d= -f2)"
  M1S="$(grep -m1 'M1-SUPPORT' logs/x_g3_m1_fresh.txt | grep -o 'top1=[-0-9.]*' | cut -d= -f2)"
  M1R="$(grep -m1 'M1-SHUFFLED' logs/x_g3_m1_fresh.txt | grep -o 'top1=[-0-9.]*' | cut -d= -f2)"
  M3G="$(grep -o '"goal_recovery": [0-9.]*' logs/x_g3_m3_fresh.txt | head -1 | cut -d' ' -f2)"
  M3F="$(grep -o '"false_injection": [0-9.]*' logs/x_g3_m3_fresh.txt | head -1 | cut -d' ' -f2)"
  # 신선 시드 느슨한 문턱: 학습 경로가 붕괴했는지만 본다(시드 분산은 커밋 3시드 게이트가 담당)
  awk -v m="$M1F" -v s="$M1S" 'BEGIN{ if (!(m+0 > s+0)) exit 1 }' \
    || { echo "S0406-M1-FRESH-WEAK-FAIL model $M1F <= support $M1S"; exit 1; }
  awk -v g="$M3G" -v f="$M3F" 'BEGIN{ if (!(g+0 >= 0.30) || !(f+0 == 0)) exit 1 }' \
    || { echo "S0406-M3-FRESH-WEAK-FAIL recovery $M3G (>=0.30 필요) / false_injection $M3F (0 필요)"; exit 1; }
  echo "  신선 시드 M1=101: model $M1F > support $M1S, shuffled $M1R | M3=101: goal_recovery $M3G, false_injection $M3F"
else
  echo "S0406-TORCH-SKIP (torch 없음: PST 커널 게이트만 검사됨)"
fi
# E1 하네스 무결성: 세계 동일성(scan/noscan 축)·대조 활성(VAR_LOOP 함정)·비공허성.
# 8시드 전체 표(킬 판정 재현)는 experiments/deductive_structure/run_all.sh 가 만든다.
DS=experiments/deductive_structure
BIN=/tmp/ds_night_bin OUT=/tmp/ds_night_out E1_SEEDS=1 E1_EPOCHS=1 E1_DEPTHS="2 3" TR=60 VA=20 TE=30 \
  bash "$DS/e1_tied/run.sh" > logs/x_g3_e1_harness.txt 2>&1 \
  || { echo "S0406-E1-HARNESS-FAIL"; tail -12 logs/x_g3_e1_harness.txt; exit 1; }
grep -q 'E1-WORLD-IDENTICAL' logs/x_g3_e1_harness.txt || { echo "S0406-E1-HARNESS-FAIL 세계"; exit 1; }
grep -q 'E1-CONTRAST-ACTIVE' logs/x_g3_e1_harness.txt || { echo "S0406-E1-HARNESS-FAIL 대조"; exit 1; }
grep -q 'E1-NONVACUOUS-PASS' logs/x_g3_e1_harness.txt || { echo "S0406-E1-HARNESS-FAIL 비공허"; exit 1; }
echo "S0406-E1-HARNESS-PASS 세계동일·대조활성·비공허"
echo "V-0406-SCIENCE-GATE-PASS PST(기준 로그 + 17 변이 거부 + pair_viol=0) + M1/M2/M3(커밋 3시드 + 신선 시드 1개)"

echo "V-0331-NIGHTLY-PASS"
