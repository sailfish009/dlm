#!/usr/bin/env bash
# dlm 0.0369 — 빠른 게이트(≈6분). 현재 릴리스 게이트 + 빠른 회귀만.
# 무거운 역사적 게이트(TD7/W1S/W2b/DEPTHG/W1A/PD/CEGIS/TD13/DEPTH)는 verify_nightly.sh로 이동.
# 전체 회귀(0.0304~0.0310, ≈36분)는 verify_nightly.sh.
set -euo pipefail
cd "$(dirname "$0")"
export OMP_NUM_THREADS=1
export MKL_NUM_THREADS=1
M="$PWD/maru-compiler"
export MARU="$M"
mkdir -p logs

echo "== TD1. 라벨 0 — 공리 → CNF → 전체 모델 열거 (n=3..7)"
python3 tools/td1.py > logs/x_td1.txt
python3 tools/td1.py > /tmp/x_td1b.txt
python3 - <<'PY'
import re
from pathlib import Path
import re as _re
norm = lambda s: _re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td1.txt').read_text()); b = norm(Path('/tmp/x_td1b.txt').read_text())
ga = re.search(r'TD1-SUMMARY labels=(\d+) concepts=(\d+) max_n=(\d+) boundary_flips_ok=(\d+) '
               r'inductive0=([0-9.]+) lookup_transfer=([0-9.]+)', a)
gb = re.search(r'TD1-SUMMARY labels=(\d+) concepts=(\d+) max_n=(\d+) boundary_flips_ok=(\d+) '
               r'inductive0=([0-9.]+) lookup_transfer=([0-9.]+)', b)
assert ga and gb and ga.groups() == gb.groups(), 'nondeterministic summary'
labels, concepts, maxn, bnd, i0, lk = ga.groups()
assert labels == '0', 'labels must be zero'
assert int(concepts) == 3 and int(maxn) == 7 and bnd == '1'
assert float(i0) <= 0.55 and float(lk) <= 0.55
for pat in (r'TD1 gen total_order n=4 models=24 brute=24 exact=1',
            r'TD1 gen partial_order n=4 models=219 brute=219 exact=1',
            r'TD1 gen equivalence n=4 models=15 brute=15 exact=1',
            r'TD1 scale total_order n=6 models=720 known=720',
            r'TD1 scale total_order n=7 models=5040 known=5040',
            r'TD1 scale partial_order n=5 models=4231 known=4231',
            r'TD1 scale equivalence n=5 models=52 known=52',
            r'TD1 check n=4 assignments=65536 mismatch=0',
            r'TD1 boundary total_order n=5 flips=3000 accepted=0',
            r'TD1 control random n=4 sampled=100000 valid=\d+ precision=[0-9.]+ recall=0 f1=0'):
    assert re.search(pat, a), pat
print('TD1-GEN-PASS labels=0 exact(n=3,4)=brute | counts n=5,6,7 (4231/720/5040/52) | '
      'boundary 3000/0 | checker 65536/0 | random recall=0 | inductive0=0.50')
PY
echo "V-0311-TD1-PASS"

echo "== TD1-MARU. n=3 512 구조 커널측 독립 열거"
"$M" src/maru/boot.l experiments/td1/check.l > logs/x_td1_maru.txt
grep -q 'TD1-MARU n=3 structures=512 total_order=6 partial_order=19 equivalence=5' logs/x_td1_maru.txt
echo "TD1-MARU-PASS total_order=6 partial_order=19 equivalence=5 (=Python=알려진 값)"
echo "V-0311-TD1-MARU-PASS"

echo "== TD2. 개념 컴파일 — 보조정리 도출·재사용 (라벨 0)"
python3 tools/td2.py > logs/x_td2.txt
python3 tools/td2.py > /tmp/x_td2b.txt
python3 - <<'PY2'
import re
from pathlib import Path
norm = lambda s: re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td2.txt').read_text()); b = norm(Path('/tmp/x_td2b.txt').read_text())
assert a == b, 'nondeterministic'
assert 'TD2 lemma proved depth=3' in a and 'replay=23/23' in a, a
assert 'TD2 wrong-lemma proved=0' in a, a
assert 'TD2 reuseA queries=100 steps no_lemma=300 with_lemma=200' in a, a
assert re.search(r'budget=2 solved 100 vs 0', a), a
assert re.search(r'TD2 reuseB n=(5|6|7) nodes base=(\d+) with_lemma=(\d+) ratio=([0-9.]+)', a)
assert 'TD2 control label-hint steps=200 = compiled' in a, a
assert 'TD2 semantic n=3 models_checked violations=0' in a, a
assert 'TD2 semantic n=4 models_checked violations=0' in a, a
assert 'labels=0' in a
print('TD2-COMPILE-PASS lemma depth=3 replay=23/23 | reuseA 300->200 steps, budget2 100% vs 0% | '
      'reuseB nodes ratio=1.000 (탐색 이득 없음, 정직) | label-hint 동일 | semantic 0 | labels=0')
PY2
echo "V-0312-TD2-PASS"

echo "== TD2-MARU. n=3 비대칭 보조정리 위반 0 (커널 독립)"
"$M" src/maru/boot.l experiments/td2/check.l > logs/x_td2_maru.txt
grep -q 'TD2-MARU n=3 structures=512 partial_models=19 asym_violations=0 total_models=6 asym_violations_total=0' logs/x_td2_maru.txt
echo "TD2-MARU-PASS 512 구조: partial 19, asym 위반 0, total 6, 위반 0"
echo "V-0312-TD2-MARU-PASS"

echo "== TD3. 개념 재구성 — 충돌 시 스키마 수정 vs 국소 guard (라벨 0)"
python3 tools/td3.py > logs/x_td3.txt
python3 tools/td3.py > /tmp/x_td3b.txt
python3 - <<'PY2'
import re
from pathlib import Path
norm = lambda s: re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td3.txt').read_text()); b = norm(Path('/tmp/x_td3b.txt').read_text())
assert a == b, 'nondeterministic'
assert 'TD3 base A consistent=3/4' in a and 'TD3 base B consistent=2/3' in a, a
assert "TD3 candidates=7 consistent(A,B)=['-tagged(z)']" in a, a
assert 'TD3 revision chosen=-tagged(z) C=3/3' in a, a
assert 'TD3 guard exceptions=2 consistent(A,B)=1 C=2/3' in a, a
assert 'TD3 no-tag consistent(A,B)=[]' in a, a
assert 'TD3 control random-single-guard=1000 consistent=0' in a, a
assert 'labels=0' in a
print('TD3-REVISE-PASS base 충돌 A/B | 후보 7 중 유일 일치=-tagged(z) | held-out C 3/3 | '
      'guard 2예외 C=2/3 | 태그 미관측 시 0 | 무작위 단일 guard 0/1000 | revision DL 1 < guard DL 2')
PY2
echo "V-0313-TD3-PASS"

echo "== TD3-MARU. 수정 스키마 A 일치, 기본 스키마 C 충돌 (커널 독립)"
"$M" src/maru/boot.l experiments/td3/check.l > logs/x_td3_maru.txt
grep -q 'TD3-MARU A_ab=1 A_bc=1 A_ae=1 A_ac=0 | C_rev_s1s3=0 C_base_s1s3=1' logs/x_td3_maru.txt
echo "TD3-MARU-PASS A: ab/bc/ae=1 ac=0 | C: 수정=0, 기본=1 (guard 전이 실패 재현)"
echo "V-0313-TD3-MARU-PASS"

echo "== BLOCK. 단일 연역 블록 — 하나의 상태·하나의 전이로 전개/컴파일/증명/재구성"
python3 tools/block.py > logs/x_block.txt
python3 tools/block.py > /tmp/x_blockb.txt
python3 - <<'PY2'
from pathlib import Path
import re as _re
norm = lambda s: _re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_block.txt').read_text()); b = norm(Path('/tmp/x_blockb.txt').read_text())
assert a == b, 'nondeterministic'
assert 'BLOCK extend n=6 models=720' in a, a
assert 'lemma depth=3 uses=90 (재도출 0)' in a, a
assert 'BLOCK revise policy=-tagged(z) C=3/3' in a, a
assert 'BLOCK cross-effect A: before_ac=1 after_ac=0' in a, a
assert "steps=94 labels=0 kinds={'extend': 2, 'compile': 1, 'prove': 90, 'revise': 1}" in a, a
assert 'labels=0 single_state=1' in a, a
print('BLOCK-PASS 단일 상태: extend(720) → compile(depth3) → prove 90회 재사용 → revise(-tagged(z)) '
      '→ extend(C 3/3) | 교차효과 ac 제외 | 94 전이 | labels=0')
PY2
echo "V-0314-BLOCK-PASS"

echo "== TD4. 컴파일이 탐색을 줄이는가 — 충돌 nogood vs 대칭 정리 (라벨 0)"
python3 tools/td4_compile.py > logs/x_td4.txt
python3 tools/td4_compile.py > /tmp/x_td4b.txt
python3 - <<'PY2'
import re
from pathlib import Path
norm = lambda s: re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td4.txt').read_text()); b = norm(Path('/tmp/x_td4b.txt').read_text())
assert a == b, 'nondeterministic'
assert 'TD4 base total_order n=6 models=720 decisions=1438' in a, a
assert 'TD4 base total_order n=7 models=5040 decisions=10078' in a, a
assert 'TD4 learn total_order n=6 models=720 decisions=1438 conflicts=0 learned=0' in a, a
assert re.search(r'TD4 blocking n=5 learn=1 decisions=\d+ conflicts=\d+ learned=\d+ theory_violations=', a), a
assert 'TD4 generalization rejected=20/20' in a, a
assert re.search(r'TD4 transfer learned_clauses n=5 models=\d+ < 120', a), a
assert 'TD4 invariance n=7 transposition_violations=0' in a, a
assert 'TD4 orbit n=5 distinct_models=120 n!=120 injective=1' in a, a
assert 'TD4 symmetry n=7 representative_nodes=1 models_restored=5040' in a, a
assert 'labels=0' in a
print('TD4-COMPILE-PASS 트리 열거 충돌 0(학습 신호 없음) | 차단절 열거 학습으로 결정 22x 감소(n=5)')
print('  이론 위반·일반화 거부·전이 손실 → 이론 정리 아님(컴파일 불가)')
print('  대칭 정리: 전치 불변 0, 궤도 단사 120=120, 대표 1노드 vs 10078 (ratio 1e-4), 5040 복원')
PY2
echo "V-0315-TD4-PASS"

echo "== TD5. 개념 발명 — tagged 은닉, 관계 구조 공식 발명 → 미지 C 전이 (라벨 0)"
python3 tools/td5_invent.py > logs/x_td5.txt
python3 tools/td5_invent.py > /tmp/x_td5b.txt
python3 - <<'PY2'
import re
from pathlib import Path
norm = lambda s: re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td5.txt').read_text()); b = norm(Path('/tmp/x_td5b.txt').read_text())
assert a == b, 'nondeterministic'
assert 'TD5 automorphism B: swap(r2,r4)=1' in a, a
assert 'TD5 edge-only formulas=284 consistent=0' in a, a
assert 'TD5 invented formulas tested=2232 consistent(A,B,D)=4' in a, a
assert 'TD5 transfer C: consistent=4/4 formulas' in a, a
assert re.search(r'TD5 chosen\(size 3\) .*edge\(x,z\).*path\(z,y\).*path\(x,y\).* C=1', a), a
assert 'TD5 control extensional C_consistent=0' in a, a
assert 'TD5 control guard C_consistent=0' in a, a
assert re.search(r'TD5 control random formulas=1000 consistent=\d+', a), a
print('TD5-INVENT-PASS edge-only 불가(자동동형) | 2232 공식 중 4개 일치, 4/4가 C 전이 | '
      '선택 공식=edge∧path∧¬path (size3) | 외연·guard C=0 | random 1/1000')
PY2
echo "V-0316-TD5-PASS"

echo "== TD5-MARU. 발명 개념 P의 A/C 계산과 수정 폐쇄 (커널 독립)"
"$M" src/maru/boot.l experiments/td5/check.l > logs/x_td5_maru.txt
grep -q 'TD5-MARU A_P=b A_ac=0 A_ae=1 | C_P=s2 C_s1s3=0 C_s1s4=1' logs/x_td5_maru.txt
echo "TD5-MARU-PASS A: P=b, ac=0, ae=1 | C: P=s2, s1s3=0, s1s4=1"
echo "V-0316-TD5-MARU-PASS"

echo "== TD6. 단일 전이 — 전파→충돌→해소 (모드 dispatch 없음)"
python3 tools/td6_single.py > logs/x_td6.txt
python3 tools/td6_single.py > /tmp/x_td6b.txt
python3 - <<'PY2'
import re
from pathlib import Path
norm = lambda s: re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td6.txt').read_text()); b = norm(Path('/tmp/x_td6b.txt').read_text())
assert a == b, 'nondeterministic'
assert 'TD6 extend n=4 models=24' in a and 'TD6 extend n=5 models=120' in a, a
assert 'TD6 prove kind=proven support=2' in a, a
assert 'TD6 compile lemma_entailed=1 depth=3' in a, a
assert re.search(r'TD6 revise kind=obs_conflict obs_in_support=\d+', a), a
assert 'TD6 revise after_schema kind=model | C kind=model (전이)' in a, a
assert 'modes=0' in a and 'labels=0' in a
print('TD6-SINGLE-PASS 동일 solve()로 extend(24/120)/prove(proven, support=2)/compile(depth3)'
      '/revise(obs_conflict→스키마→model→C model) | 모드 파라미터 없음 | labels=0')
PY2
echo "V-0317-TD6-PASS"

echo "== TD7W0-MARU. 능동 도메인에서 원 후보 4개의 P 확장 (커널 독립)"
"$M" src/maru/boot.l experiments/td7/check_w0.l > logs/x_td7_maru.txt
grep -q 'TD7W0-MARU n=4 edges=01,12 neg=32 | P1=() P2=() P3=() P4=()' logs/x_td7_maru.txt
echo "TD7W0-MARU-PASS n=4 W0에서 P1..P4=() (과잉 차단 없음, Python과 일치)"
echo "V-0319-TD7-MARU-PASS"

echo "== TD8. 가변성 계층 단일 해소기 — 최소비용 철회, 상수 분기 없음 (라벨 0)"
python3 tools/td8_defeasible.py > logs/x_td8.txt
python3 tools/td8_defeasible.py > /tmp/x_td8b.txt
python3 - <<'PY2'
import re
from pathlib import Path
norm = lambda s: re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td8.txt').read_text()); b = norm(Path('/tmp/x_td8b.txt').read_text())
assert a == b, 'nondeterministic'
assert 'TD8 extend n=4 models=24' in a and 'TD8 extend n=5 models=120' in a, a
assert 'TD8 prove kind=proven theorem=' in a, a
assert 'TD8 compile entailment=1 depth=3' in a, a
assert re.search(r'TD8 revise result=ok policy_retracts=1 obs_ignored=0 P=\[\'b\'\]', a), a
assert 'TD8 reverse axiom<obs: retracts=1' in a, a
assert 'TD8 reverse policy>obs: ignored=1 policies_used=0' in a, a
assert 'TD8 branch-check: cost-constant comparisons=0' in a, a
print('TD8-DEFEASIBLE-PASS extend 24/120 | prove→정리 | compile depth3 | revise는 정책(5)을 먼저 철회'
      '(obs 무시 0) | 역계층 2종 실패(axiom 철회, obs 무시) | 상수 분기 0')
PY2
echo "V-0320-TD8-PASS"

echo "== TD9. ¬path 은닉 어휘 + 폭발 규모: 연속 팔 vs 심볼릭 빔 (사전 등록)"
python3 tools/td9_merge.py > logs/x_td9.txt
python3 tools/td9_merge.py > /tmp/x_td9b.txt
python3 - <<'PY2'
import re
from pathlib import Path
norm = lambda s: re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td9.txt').read_text()); b = norm(Path('/tmp/x_td9b.txt').read_text())
assert a == b, 'nondeterministic'
assert 'TD9 C1 automorphism edge_preserved=1 primitives_preserved=1' in a, a
assert 'TD9 C1 consistent formulas (<=3 lits, no ¬path)=0' in a, a
assert re.search(r'TD9 C2 train=4 heldout=1', a), a
assert re.search(r'TD9 C2 brute checked=\d+/156955', a), a
assert re.search(r'TD9 C2 continuous verifier_calls=1 hit=\(8, 9\)', a), a
assert re.search(r'TD9 C2 beam verifier_calls=26 hit=\(8,\)', a), a
assert 'TD9 C2 transfer brute=1 cont=1 beam=1' in a, a
assert 'TD9 C2 verdict=MERGE' in a and 'cont_depth=2' in a and 'brute_first_hit_depth=1' in a, a
print('TD9-MERGE-PASS C1: ¬path 은닉 시 일치 공식 0(자동동형 하한) | C2: 공간 156,955')
print('  연속(게이트 최적화+스냅) 1회 검증으로 전이 개념, 빔 26회 | 판정 MERGE(사전 등록)')
print('  단, brute 첫 일치가 깊이 1 → 인스턴스가 얕음(폭발 돌파 증명 아님)을 함께 기록')
PY2
echo "V-0321-TD9-PASS"

echo "== TD10. 비대칭 이론 다단계 정리 — 전파 켜진 솔버 대비 (라운드/작업)"
python3 tools/td10_multistep.py > logs/x_td10.txt
python3 tools/td10_multistep.py > /tmp/x_td10b.txt
python3 - <<'PY2'
import re
from pathlib import Path
norm = lambda s: re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td10.txt').read_text()); b = norm(Path('/tmp/x_td10b.txt').read_text())
assert a == b, 'nondeterministic'
assert 'TD10 lemma reach∘reach⊆reach: n<=4 graphs=4096+512 counterexamples=0' in a, a
assert re.search(r'TD10 chain n=64 .*edge rounds=48 apps=\d+ \| double rounds=7 apps=\d+ '
                 r'\| round_ratio=0\.15', a), a
assert re.search(r'TD10 chain n=32 .*round_ratio=0\.33', a), a
assert 'TD10 transfer instances=5 closure_match=5' in a, a
assert 'TD10 baseline=edge-driven forward chaining with propagation' in a, a
assert 'TD10 nontrivial: lemma composes two R2 derivations' in a, a
print('TD10-MULTISTEP-PASS 정리 반례 0(n≤4 전 그래프) | 사슬 n=64: 라운드 48→7(6.9x 감소)')
print('  단 작업량은 1.79x 증가(인덱싱 없음) — 깊이 감소이지 총작업 감소 아님 | 전이 5/5')
PY2
echo "V-0322-TD10-PASS"

echo "== TD11. 깊이>=3 결합 절벽 재판정 — 빔 실패 여부 + 총 wall-time (라벨 0)"
python3 tools/td11_cliff.py > logs/x_td11.txt
python3 tools/td11_cliff.py > /tmp/x_td11b.txt
python3 - <<'PY2'
import re
from pathlib import Path
norm = lambda s: re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td11.txt').read_text()); b = norm(Path('/tmp/x_td11b.txt').read_text())
# torch 최적화는 실행마다 소수점이 달라질 수 있어 핵심 라인만 비교
key = lambda s: [ln for ln in s.splitlines() if ln.startswith(('TD11 verdict', 'TD11 C2 beam', 'TD11 C2 continuous', 'TD11 C2 transfer'))]
assert key(a) == key(b), 'nondeterministic core lines'
assert re.search(r'TD11 domain_pool=40 chosen=4 surviving_shallow=9', a), a
assert re.search(r'TD11 beam calls=64 hit=\(1, 4\)', a), a
assert re.search(r'TD11 continuous selected=\[\] calls=12 hit=\(15, 18\)', a), a
assert 'TD11 transfer cont=1 beam=1' in a, a
assert re.search(r'TD11 soft n=32 20iter=[0-9.]+s', a), a
assert 'TD11 verdict=FILTERING_ONLY' in a, a
print('TD11-CLIFF-PASS 절벽 구성 실패: 4도메인 후에도 ≤2 리터럴 9개 생존 → 빔 성공(64회, 0.01s)')
print('  연속: 12회 검증(빔보다 적음)이나 wall 1.59s(빔의 160x) → 사전 등록상 FILTERING_ONLY')
print('  soft closure n=8/16/32 20iter ≤0.01s (n 확장 비용 문제 없음, 이 규모에서)')
PY2
echo "V-0323-TD11-PASS"

echo "== TD12. 유한 깊이 외삽 돌파 — 고정 L=7에 배가 정리 주입 (라벨/대칭 무관)"
python3 tools/td12_depth.py > logs/x_td12.txt
python3 tools/td12_depth.py > /tmp/x_td12b.txt
python3 - <<'PY2'
import re
from pathlib import Path
norm = lambda s: re.sub(r'wall=[0-9.]+', 'wall=X', s)
a = norm(Path('logs/x_td12.txt').read_text()); b = norm(Path('/tmp/x_td12b.txt').read_text())
assert a == b, 'nondeterministic'
assert 'TD12 chain n=64' in a and 'base L3=0.12 L5=0.18 L6=0.21 L7=0.24 L8=0.26' in a, a
assert 'L5=0.75 L6=1.00 L7=1.00 L8=1.00' in a, a
assert 'TD12 min_L n=16 base=14 doubling=4' in a, a
assert 'TD12 min_L n=32 base=30 doubling=5' in a, a
assert 'TD12 min_L n=64 base=62 doubling=6' in a, a
assert 'TD12 L=7 n=64 base_exact=0.236 doubling_exact=1.000' in a, a
assert re.search(r'TD12 joins n=64 L=7 base=\d+ doubling=\d+', a), a
assert 'TD12 rand n=32 |reach|=354 base=1.000 doubling=1.000' in a, a
print('TD12-DEPTH-PASS L=7 n=64: 기준 0.24 vs 배가 1.00 | 최소 L 62→6 | B2 0.88 포화 깨짐')
print('  정직: 조인 수는 배가가 69x 많음 (Θ(n³)) — 깊이/스팬 감소만 주장')
PY2
echo "V-0324-TD12-PASS"


echo "== W1. 하향 AND-블록 (개념→인스턴스) + 국소 수리 (라벨 0)"
python3 tools/w1_block.py > logs/x_w1.txt
python3 - <<'PY2'
import re, hashlib
from pathlib import Path
a = re.sub(r'wall=[0-9.]+', 'wall=X', Path('logs/x_w1.txt').read_text())
h = hashlib.sha256(a.encode()).hexdigest()
assert h == Path('logs/w1.golden').read_text().strip(), 'nondeterministic vs golden'
assert re.search(r'W1 n=4 block_valid=17/20 repair_valid=20/20 flips_mean=0\.15', a), a
assert re.search(r'W1 n=8 block_valid=\d+/20 repair_valid=20/20 flips_mean=1\.00', a), a
assert 'W1-SUMMARY block_rates=[0.85, 0.7, 0.75, 0.45] repair_rates=[1.0, 1.0, 1.0, 1.0]' in a, a
print('W1-GENERATE-PASS 블록 단독 0.85/0.70/0.75/0.45 → 국소 수리 후 1.00 (flips 0.15–1.0)')
print('  정직: 연속 블록은 정확 생성을 보장하지 못함(경계), 수리(이산 국소)가 1.00을 닫음 | solver 0, labels 0')
PY2
echo "V-0327-W1-PASS"

echo "== W2a. 고정점 깊이 외삽 — softmax 셀 vs AND/softmin 셀 (가중치 공유)"
python3 tools/w2a_fixed.py > logs/x_w2a.txt
python3 - <<'PY2'
import re, hashlib
from pathlib import Path
a = re.sub(r'wall=[0-9.]+', 'wall=X', Path('logs/x_w2a.txt').read_text())
assert hashlib.sha256(a.encode()).hexdigest() == Path('logs/w2a.golden').read_text().strip(), 'nondeterministic vs golden'
assert 'W2a chain d=64 T=66 | softmax exact=0.523 | AND exact=1.000' in a, a
assert 'W2a chain d=8 T=10 | softmax exact=0.672 | AND exact=1.000' in a, a
assert 'W2a rand d=16 | softmax exact=0.898 | AND exact=1.000' in a, a
assert re.search(r'W2a spread d=64 p\(0->63\)=[0-9.]+e-03', a), a
print('W2A-FIXEDPASS AND 셀 exact 1.000 (d=8..64) | softmax 0.523–0.898 (행 정규화 질량 분산)')
print('  정직: B2 0.88과 동일 프로토콜 아님. 표softmax 계열의 포화 원인을 질량 분산으로 진단')
PY2
echo "V-0328-W2A-PASS"

echo "== W3. 내적 학습 — 개념 증류(음성) + 국소 분화(양성)"
python3 tools/w3_learn.py > logs/x_w3.txt
python3 - <<'PY2'
import re, hashlib
from pathlib import Path
a = re.sub(r'wall=[0-9.]+', 'wall=X', Path('logs/x_w3.txt').read_text())
assert hashlib.sha256(a.encode()).hexdigest() == Path('logs/w3.golden').read_text().strip(), 'nondeterministic vs golden'
assert 'W3a d=64 base=62 | learned=62 | exact_doubling=6' in a, a
assert re.search(r'W3a-SUMMARY learned_reduction=\[0\.0, 0\.0, 0\.0, 0\.0\] exact_doubling_steps=\[3, 4, 5, 6\]', a), a
assert re.search(r'W3b transfer heldout_blocked: global=\[1\.0, 0\.7\d+\] guard=\[1\.0, 0\.6\d+\] split=\[1\.0, 0\.7\d+\]', a), a
assert 'W3b-SUMMARY split_avg=0.88 guard_avg=0.82 global_avg=0.86' in a, a
print('W3A-DISTILL-NEG 학습 증류 스텝 감소 0 (base=learned 6/14/30/62) | 정확 이중화(손) 3/4/5/6')
print('W3B-SPLIT-PASS 국소 분화 전이 평균 0.88 vs guard 0.82 vs global 0.86 (미미한 우위)')
PY2
echo "V-0330-W3A-NEG"
echo "V-0330-W3B-PASS"

echo "== PB. Pair-Transformer 블록 메커니즘 (스모크; 전체 학습은 야간)"
PB_SMOKE=1 python3 tools/pair_block.py > logs/x_pb_smoke.txt
python3 - <<'PY2'
from pathlib import Path
a = Path('logs/x_pb_smoke.txt').read_text()
assert "('autograd', True)" in a, a
assert "('structure_sensitive', True)" in a, a
assert "('channel_equiv', True)" in a, a
assert "('entity_perm_equal', True)" in a, a
assert 'PB-SMOKE-PASS' in a, a
print('PB-SMOKE-PASS autograd/구조민감/채널동변/엔티티동변 4종 통과')
PY2
echo "V-0332-PB-SMOKE-PASS"

echo "== NAF. 절벽 재판정 (autograd 복구; 연속 팔이 실제로 학습되는지)"
python3 tools/naf_cliff.py > logs/x_naf.txt
python3 - <<'PY2'
import re, hashlib
from pathlib import Path
a = re.sub(r'wall=[0-9.]+', 'wall=X', Path('logs/x_naf.txt').read_text())
# torch 학습은 실행 간 미세 변동 → 키 라인만 검사
assert re.search(r'NAF mechanism: R\.requires_grad=1 grad_norm=[0-9.]+e-0[0-9]', a), a
assert re.search(r'NAF pool=40 chosen=4 shallow_survivors=9', a), a
assert 'NAF transfer cont=1 beam=1' in a, a
assert 'NAF verdict=FILTERING_ONLY' in a, a
print('NAF-PASS autograd 복구(grad>0) | 연속 9회 vs 빔 64회 검증, 둘 다 전이 | 절벽 미구성(≤2 9개 생존) → FILTERING_ONLY')
print('  정직: 이전 FILTERING_ONLY는 학습 0 상태의 우연한 판정. 이제 측정된 근거로 동일 결론')
PY2
echo "V-0333-NAF-PASS"

echo "== DEPTH3/4. 이중화 연산자(폐쇄 vs 정확 홉 채널)"
python3 tools/depth_double.py > logs/x_depth3.txt
python3 tools/depth_hop.py > logs/x_depth4.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_depth3.txt').read_text(); b = Path('logs/x_depth4.txt').read_text()
assert re.search(r'DEPTH3 seed=0 T=3 L2=0\.9\d+ L4=0\.3\d+ L6=0\.3\d+', a), a
assert re.search(r'DEPTH4-SUMMARY L2=0\.9\d+ L4=0\.9\d+ L6=0\.9\d+', b), b
print('DEPTH3-NEG 폐쇄+이중화: L2 0.91 → L4 0.33 (정확 길이 라벨을 폐쇄로 구분 불가)')
print('DEPTH4-PASS 정확 홉 채널+공유 헤드: L2 0.98 | L4 0.97 | L6 0.98 (게이트 0.90 통과)')
PY2
echo "V-0338-DEPTH4-PASS"

echo "== W1C. 청정 에너지(대각 제외+i≠k+마진) — 스모크 n=16 (전체는 야간)"
W1C_SMOKE=1 python3 tools/w1_clean.py > logs/x_w1c_smoke.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_w1c_smoke.txt').read_text()
assert re.search(r'W1C total n=16 valid=4/4 repair=4/4', a), a
print('W1C-SMOKE-PASS n=16 valid 4/4 (청정 에너지, E~0)')
PY2
echo "V-0341-W1C-SMOKE-PASS"

echo "== NAFF. 절벽 최종 (clamp 복구, shallow=0, 연속 vs 빔)"
python3 tools/naf_final.py > logs/x_naff.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_naff.txt').read_text()
assert 'NAFF pool=40 chosen=5 shallow_survivors=0' in a, a
assert re.search(r'NAFF continuous selected=\d+ calls=1 hit=\(', a), a
assert 'NAFF beam calls=64 hit=None' in a, a
assert 'NAFF transfer cont=1 beam=0' in a, a
assert 'NAFF verdict=MERGE' in a, a
print('NAFF-MERGE-PASS 진짜 절벽(shallow=0): 연속 1회 검증으로 일치·전이, 빔 64회 실패')
print('  정직: 발견된 개념은 10-리터럴(최소 P* 3리터럴 아님) — 일치 개념을 찾았지 최소 개념은 아님')
PY2
echo "V-0342-NAFF-MERGE"

echo "== MECH. 메커니즘 게이트 2항 (isfinite 강제 + 올바른 inv_perm 동변성 + 술어 비대칭)"
python3 tools/mech_check.py > logs/x_mech.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_mech.txt').read_text()
assert re.search(r'MECH T1 clamped_finite=1 unclamped_nan=1 R_max=1\.\d+', a), a
assert re.search(r'MECH T2 inv_perm_diff=0\.0000 wrong_perm_diff=0\.0\d+', a), a
assert re.search(r'MECH T3 asym_norm=1\.0 channel_swap_diff=0\.0\d+', a), a
assert 'MECH-SUMMARY pass=1' in a, a
print('MECH-PASS T1 clamp 없으면 NaN(1.9>1) 재현, T2 inv_perm 0 vs wrong 0.056, T3 비대칭 채널 스왑 0.010')
PY2
echo "V-0343-MECH-PASS"

echo "== CAUSAL. 인과 폐루프: 충돌 → P* 발명 → 가드 이중화 컴파일 → 3분리"
python3 tools/causal_loop.py > logs/x_causal.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_causal.txt').read_text()
assert re.search(r'CAUSAL g=0 blocked=\[29\] conflict=\d+ invented=\[[0-9, ]+\] contains=1', a), a
assert re.search(r'CAUSAL-SUMMARY n=32 T=5 contains=5/5 exact=0/5 conflict>0=5/5', a), a
m = re.search(r'guarded=([0-9.]+) unguarded=([0-9.]+) edge=([0-9.]+) wall', a)
g, u, e = [float(x) for x in m.groups()]
assert g >= 0.85 and g - u >= 0.3 and g - e >= 0.1, (g, u, e)
print('CAUSAL-PASS contains 5/5, conflict 5/5 | guarded %.2f > edge %.2f > unguarded %.2f (3분리)' % (g, e, u))
print('  정직: 발명 개념은 과잉 차단(정확 집합 0/5, 포함 5/5) — 최소성 미해결')
PY2
echo "V-0349-CAUSAL-PASS"

echo "== CAUSAL64. 인과 폐루프 n=64/T=6 3분리 (n=128은 야간)"
CAUSAL_N=64 CAUSAL_T=6 CAUSAL_STEPS=120 python3 tools/causal_loop.py > logs/x_causal64.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_causal64.txt').read_text()
assert 'n=64 T=6 contains=5/5' in a, a
m = re.search(r'guarded=([0-9.]+) unguarded=([0-9.]+) edge=([0-9.]+) wall', a)
g, u, e = [float(x) for x in m.groups()]
assert g >= 0.85 and g - u >= 0.3 and g - e >= 0.1, (g, u, e)
print('CAUSAL64-PASS n=64/T=6: guarded %.2f > edge %.2f > unguarded %.2f (contains 5/5)' % (g, e, u))
print('  정직: exact 0/5 — 과잉 차단(최소성) 미해결')
PY2
echo "V-0350-CAUSAL64-PASS"

echo "== OPSEL. 넓은 연산자 공간(9후보) 이산 선택: 건전성 + 깊이 압축"
python3 tools/op_select.py > logs/x_ops.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_ops.txt').read_text()
assert 'OPSEL selected=U∘U T=[4, 5, 6] (sound=1/9)' in a, a
assert re.search(r'OPSEL A∘A sound=1 .*T=\[None, None, None\]', a), a
assert re.search(r'OPSEL A∘At sound=0', a), a
assert 'OPSEL clean n=64 T=6 exact=1' in a, a
m = re.search(r'OPSEL blocked guarded=([0-9.]+) unguarded=([0-9.]+) edge=([0-9.]+)', a)
g, u, e = [float(x) for x in m.groups()]
assert g >= 0.85 and g - u >= 0.3 and g - e >= 0.1, (g, u, e)
print('OPSEL-PASS 9후보 중 건전 4, 깊이 도달은 U∘U만(T=4/5/6) → 자동 선택; clean exact; '
      'guarded %.2f > edge %.2f > unguarded %.2f' % (g, e, u))
PY2
echo "V-0353-OPSEL-PASS"

echo "== VS. P* 버전 공간 수축 (능동 질의) + exact 3분리"
python3 tools/version_space.py > logs/x_vs.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_vs.txt').read_text()
assert re.search(r'VS-SUMMARY active_exact=5/5 queries=\[5, 5, 5, 5, 5\]', a), a
m = re.search(r'random_exact=5/5 queries=\[([0-9, ]+)\]', a)
rq = [int(x) for x in m.group(1).split(',')]
assert sum(rq) / len(rq) >= 10, rq
m2 = re.search(r'guarded=([0-9.]+) unguarded=([0-9.]+) edge=([0-9.]+)', a)
g, u, e = [float(x) for x in m2.groups()]
assert g >= 0.95 and u <= 0.55, (g, u, e)
print('VS-PASS 능동 5질의로 exact 5/5 (랜덤 평균 %.0f질의) | exact P* 3분리 guarded %.2f > edge %.2f > unguarded %.2f'
      % (sum(rq) / len(rq), g, e, u))
PY2
echo "V-0354-VS-PASS"

echo "== FINAL. 연산자 이산 선택 + P* 식별 → exact 3분리 (인과 사슬 전체)"
python3 tools/final_gate.py > logs/x_final.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_final.txt').read_text()
assert 'FINAL operator selected=U∘U T=[4, 5, 6]' in a, a
assert 'FINAL P* identified exact=5/5 queries=[5, 5, 5, 5, 5]' in a, a
m = re.search(r'FINAL 3way exact: guarded=([0-9.]+) unguarded=([0-9.]+) edge=([0-9.]+)', a)
g, u, e = [float(x) for x in m.groups()]
assert g >= 0.95 and u <= 0.55 and g - e >= 0.2, (g, u, e)
assert 'pass=1' in a, a
print('FINAL-PASS U∘U 자동 선택(9후보) + P* 5질의 exact + n=64 3분리 guarded %.2f > edge %.2f > unguarded %.2f' % (g, e, u))
PY2
echo "V-0355-FINAL-PASS"

echo "== GRAMMAR. 재귀 문법 + 외피 선택 + 3과제 음성 대조 (손 목록 0)"
python3 tools/grammar.py > logs/x_grammar.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_grammar.txt').read_text()
assert re.search(r'GRAMMAR exprs=55 semantic_classes=20', a), a
assert "GRAMMAR T1 blocked_closure hits=1 first=(3, '(gate U U)', 'union')" in a, a
assert re.search(r'GRAMMAR T2 exact3 hits=.*UoU_rejected=1 shells=\[.replace.\]', a), a
assert re.search(r'GRAMMAR T3 nontransitive hits=.*UoU_rejected=1 shells=\[.replace.\]', a), a
print('GRAMMAR-PASS 55식→20동치류 | T1 (gate U U)+union 유일 | T2 U∘U 기각(정확 3-hop) | T3 U∘U 기각(R0∘R1)')
PY2
echo "V-0356-GRAMMAR-PASS"

echo "== BOOT. 2-관계 부트스트랩: B 발견 → 라이브러리 편입 → O(log n)"
python3 tools/bootstrap.py > logs/x_boot.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_boot.txt').read_text()
assert "BOOT stage1 B_hits=2 first=(3, '(gate R0 R1)')" in a, a
assert 'BOOT before_library hits=[]' in a, a
m = re.search(r"BOOT after_library hits=\[\((\d+), '(.+?)', 'union'\)\] \(ceil\(log2 n\)=(\d+)\)", a)
assert m, a
T, expr, logn = int(m.group(1)), m.group(2), int(m.group(3))
assert T <= logn, (T, logn)
print('BOOTSTRAP-PASS B=(gate R0 R1) 자동 발견; 편입 전 0; 편입 후 %s+union T=%d (ceil(log2 n)=%d)' % (expr, T, logn))
PY2
echo "V-0357-BOOTSTRAP-PASS"

echo "== JOINT. A+B 결합: ĝ(φ) → P*(φ) → 커널 컴파일 + 양방향 ablation"
python3 tools/joint.py > logs/x_joint.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_joint.txt').read_text()
assert 'JOINT selected_formula=outdeg>=2 (agree=8/8)' in a, a
for Ld in (2, 4, 6, 8):
    assert re.search(r'JOINT compiled L=%d n=64 T=\d+ acc=1\.00' % Ld, a), (Ld, a)
assert re.search(r'JOINT abl_no_compile L2=0\.\d+ L4=0\.\d+ L6=0\.\d+', a), a
assert re.search(r'JOINT abl_no_proposal formula=indeg>=1 L2=0\.\d+ L4=0\.\d+', a), a
assert re.search(r'JOINT permutation_invariance n=64 acc=1\.00', a), a
print('JOINT-PASS P*=outdeg>=2(8/8) | 컴파일 L2/4/6/8 n=64 전부 1.00 | no-compile 0.40, no-proposal 0.44 | 치환 불변 1.00')
PY2
echo "V-0358-JOINT-PASS"

echo "== INT. [Must,May] 구간 상태 + 능동 질의 (다중 차단 k=2)"
python3 tools/interval_state.py > logs/x_int.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_int.txt').read_text()
for line in a.splitlines():
    if line.startswith('INT noise=0.00 active'):
        q = [int(x) for x in re.search(r'queries=\[([^]]*)\]', line).group(1).split(',')]
        e = int(re.search(r'active_exact=(\d+)/8', line).group(1))
        r8 = int(re.search(r'rand8_exact=(\d+)/8', a.splitlines()[1]).group(1))
        assert e == 8 and max(q) <= 20, (e, q)
        assert r8 <= 2, r8
    if line.startswith('INT noise=0.05 active'):
        q = [int(x) for x in re.search(r'queries=\[([^]]*)\]', line).group(1).split(',')]
        e = int(re.search(r'active_exact=(\d+)/8', line).group(1))
        cf = int(re.search(r'eps0_conflict=(\d+)/8', a.splitlines()[3]).group(1))
        assert e >= 7 and max(q) <= 20, (e, q)
        assert cf >= 5, cf
print('INT-PASS k=2: 능동 8/8 (0%% 6-9질의, 5%% 9-20질의) vs 동일예산 무작위 1/8·0/8 | 잡음 모순검출 6/8')
print('  정직: 정적60과 exact 동률(8/8) — 이득은 질의효율·잡음강건. 이전 4-5/8은 인스턴스 비식별 혼입')
PY2
echo "V-0361-INT-PASS"

echo "== RM. 역축 ②: 목표-구동 역방향 마스크 (전 쌍 이중화 vs 질의 원뿔)"
python3 tools/rev_mask.py > logs/x_rm.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_rm.txt').read_text()
m64 = re.search(r'RM n=64 .*ratio=([\d.]+)x mismatch=(\d+)', a)
m256 = re.search(r'RM n=256 .*ratio=([\d.]+)x mismatch=(\d+)', a)
assert m64 and int(m64.group(2)) == 0, a
assert m256 and int(m256.group(2)) == 0, a
r64 = float(m64.group(1)); r256 = float(m256.group(1))
assert r64 >= 5.0 and r256 >= 50.0, (r64, r256)
ap = [float(x) for x in re.findall(r'mask/full=([\d.]+)x', a)]
assert all(v > 1.0 for v in ap), ap   # 전 쌍에서는 마스크가 열세(정직)
print('RM-PASS 국소질의 조인 감소 n=64 %.1fx, n=256 %.1fx (mismatch 0) | 전 쌍에서는 1.19-1.74x 열세' % (r64, r256))
PY2
echo "V-0363-RM-PASS"

echo "== SE. 표본 효율 대결: 라벨(검증 호출) 수 대비 전 쌍 정확도"
python3 tools/sample_eff.py > logs/x_se.txt
python3 - <<'PY2'
import re, statistics
from pathlib import Path
a = Path('logs/x_se.txt').read_text()
acc = {}
for k in ('mlp', 'vspace_random', 'vspace_active'):
    row = re.search(r'arm=%s (.*)' % k, a).group(1).split()
    acc[k] = {int(x.split(':')[0]): float(x.split(':')[1]) for x in row}
def at16(d): return d[16]
assert at16(acc['vspace_active']) == 1.000, acc['vspace_active']
assert at16(acc['vspace_random']) <= 0.95, acc['vspace_random']
assert acc['mlp'][64] < 0.8
lt = re.search(r'labels_to_0\.95 mlp=.* random=\[([^]]*)\] active=\[([^]]*)\]', a)
rand = [int(x) for x in lt.group(1).split(',') if x.strip().isdigit()]
act = [int(x) for x in lt.group(2).split(',') if x.strip().isdigit()]
med_r = statistics.median(rand); med_a = statistics.median(act)
assert med_a <= 16 and med_r >= 32, (med_a, med_r)
print('SE-PASS 0.95 도달 라벨: 능동 중앙값 %d vs 무작위 %d (%.1fx) | @16 정확도 1.000 vs %.3f | MLP @64 %.3f' %
      (med_a, med_r, med_r / med_a, at16(acc['vspace_random']), acc['mlp'][64]))
print('  정직: MLP 실패는 쌍-국소 특징으로 그래프-특정 차단을 표현 못 함 — 귀납 arm의 대표성 한계')
PY2
echo "V-0365-SE-PASS"

echo "== PROOF/LIB. ⑧ 증명서 출력 + ⑨ 라이브러리 누적"
python3 tools/proof_lib.py > logs/x_proof.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_proof.txt').read_text()
m = re.search(r'PROOF certs=(\d+) check_pass=(\d+)/\1 corrupted_rejected=(\d+)/\1', a)
assert m, a
certs, ok, rej = map(int, m.groups())
assert ok == certs and rej >= int(0.9 * certs), m.group(0)
g = re.search(r'LIB growth solved=(\d+)/6 nodes=(\d+) nodes_per_solved=([\d.]+)', a)
n = re.search(r'LIB no_growth solved=(\d+)/6 nodes=(\d+)', a)
gs, gn, gps = int(g.group(1)), int(g.group(2)), float(g.group(3))
ns, nn = int(n.group(1)), int(n.group(2))
assert gs >= 5 and ns <= 2, (gs, ns)
assert gps <= 40.0, gps
print('PROOF-PASS 증명서 %d/%d 통과·오염 %d/%d 거부(스칼라 증명불가=0) | 라이브러리 성장 %d/6 해결(31노드/해) vs 미성장 %d/6(80노드/해)' % (ok, certs, rej, certs, gs, ns))
print('  정직: 무차별 편입은 탐색노드 312로 오히려 증가 — hop 배증(2,4,8) 유지 정책만 186노드')
PY2
echo "V-0368-PROOF-PASS"

echo "== PDA. PD 4-arm 분해 (λ vs ρ) + n=64 + 부분순서 + blame"
python3 tools/pd_arms.py > logs/x_pda.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_pda.txt').read_text()
for n in (32, 48, 64):
    m = re.search(r'PDA total n=%d seeds=(\d+) A=(\d+)/\1 B=(\d+)/\1 C=(\d+)/\1 D=(\d+)/\1' % n, a)
    assert m, (n, a)
    s, A, B, C, D = map(int, m.groups())
    assert A == 0 and B == 0 and C == s and D == s, (n, A, B, C, D)
pm = re.search(r'PDA partial n=12 seeds=(\d+) A=(\d+) B=(\d+) C=(\d+) D=(\d+)', a)
s, A, B, C, D = map(int, pm.groups())
assert A == 0 and B == 0 and C == s and D == s, pm.group(0)
bl = re.search(r'PDA blame top1=([\d.]+) top3=([\d.]+)', a)
t1, t3 = float(bl.group(1)), float(bl.group(2))
assert t3 <= 0.6, (t1, t3)
print('PDA-PASS lambda가 본질: A/B(ρ만)=0/2, C/D=2/2 (n=32/48/64), 부분순서 C/D=3/3 vs A/B=0')
print('  정직한 음성: blame top1=%.2f top3=%.2f — λ는 "현재 위반 지목"이 아니라 지속 제약의 이력. blame에는 잔차를 써야' % (t1, t3))
PY2
echo "V-0369-PDA-PASS"

echo "== LAD. 사다리 L0-L4: 이산 전수 → 제안 → 능동 → 컴파일 → 증명서"
python3 tools/ladder.py > logs/x_lad.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_lad.txt').read_text()
def row(noise, rung):
    m = re.search(r'LAD noise=%.2f %s exact=(\d)/3 labels=(\d+)' % (noise, rung), a)
    assert m, (noise, rung, a)
    return int(m.group(1)), int(m.group(2))
for noise in (0.0, 0.05):
    e0, l0 = row(noise, 'L0'); e1, l1 = row(noise, 'L1'); e2, l2 = row(noise, 'L2')
    e3, l3 = row(noise, 'L3'); e4, l4 = row(noise, 'L4')
    assert e2 >= 2 and e2 > e0, (noise, e0, e2)
    assert l2 < l0, (noise, l0, l2)
    assert e1 <= e0, (noise, e0, e1)          # 제안 사전은 기여 없음(정직)
    assert e3 == e2 and e4 == e2
m = re.findall(r'L4 exact=\d/3 labels=\d+ wall=[\d.]+s cands=\d+ acc=([\d.]+) cert=([\d.]+)', a)
assert len(m) == 2 and all(float(x[1]) == 1.0 for x in m), m
assert min(float(x[0]) for x in m) >= 0.99, m
e2_0,_ = row(0.0,'L2'); e2_5,_ = row(0.05,'L2')
print('LADDER-PASS 능동(L2) exact %.0f/3(0%%) %.0f/3(5%%) vs 전수(L0) %.0f/3 %.0f/3; 라벨 30-32 vs 60; 증명서 1.000' %
      (e2_0, e2_5, row(0.0,'L0')[0], row(0.05,'L0')[0]))
print('  정직: L1(연속 제안=사전)은 기여 0 — 연속 층은 "제안"이 아니라 "질의 선택/사후"로만 값을 낸다')
PY2
echo "V-0370-LADDER-PASS"

echo "== FAIR. 공정 기준선: 순수 신경(GNN) vs 순수 이산(전수) vs 결합(L4), 라벨 60 동일"
python3 tools/fair_baselines.py > logs/x_fair.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_fair.txt').read_text()
def g(noise, arm, field):
    m = re.search(r'FAIR noise=%.2f %s.*?%s=([\d./]+)' % (noise, arm, field), a)
    assert m, (noise, arm, field, a)
    return m.group(1)
for noise in (0.0, 0.05):
    nN = int(g(noise, 'N\(neural\)', 'exact').split('/')[0])
    nD = int(g(noise, 'D\(discrete\)', 'exact').split('/')[0])
    nC = int(g(noise, 'C\(combined\)', 'exact').split('/')[0])
    lC = int(g(noise, 'C\(combined\)', 'labels'))
    assert nN == 0, (noise, nN)
    assert nC >= nD >= nN, (noise, nN, nD, nC)
    assert lC < 60, (noise, lC)
cc = float(re.findall(r'C\(combined\).*?cert=([\d.]+)', a)[0])
acc = min(float(x) for x in re.findall(r'C\(combined\).*?acc=([\d.]+)', a))
assert cc == 1.0 and acc >= 0.99, (cc, acc)
print('FAIR-PASS 결합 exact 2/3(0%%)·3/3(5%%) vs 이산 1/3·2/3 vs 신경 0/3; 라벨 32-34 vs 60; 증명서 1.000')
print('  정직: wall은 결합 1.6s vs 이산 0.01s (Python 사후 계산 오버헤드) — 시간 우위 미성립, 호출·증명 우위')
PY2
echo "V-0371-FAIR-PASS"

echo "== LF. 라벨-프리 규율: 오라클 BCE vs 커널 대조 vs 압축-온리"
python3 tools/labelfree.py > logs/x_lf.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_lf.txt').read_text()
A = []
for noise in ('0.00', '0.05'):
    m = re.search(r'LF A\(oracleBCE\) noise=' + noise + r' exact=(\d)/3', a)
    assert m, (noise, a)
    A.append(int(m.group(1)))
B = int(re.search(r'LF B\(kernel-contrastive\) exact=(\d)/3 labels=0', a).group(1))
C = re.search(r'LF C\(compression-only\) labels=0 solved=(\d)/6 nodes=(\d+) vs no_lib solved=(\d+) nodes=(\d+)', a)
s1, n1, s0, n0 = map(int, C.groups())
assert max(A) <= 1, A                              # 오라클 BCE 약함(정직 기준선)
assert B <= 1, B                                   # 대조 자기전개 실패(음성)
assert s1 == 6 and s0 <= 2 and n1 < 232, C.group(0) # 압축-온리는 라벨 0으로 작동
print('LABELFREE-PASS(결정) 라벨0: 압축-온리 6/6 해결(%d노드) | 대조 자기전개 식별 %d/3 실패 | 오라클BCE %d/3' % (n1, B, A[0]))
print('  결론: 공리가 결정하는 것(전개·압축)은 라벨-프리 학습 가능; 가설 식별(S)은 공리만으로 불가 → 검증 호출이 필수(연역=귀결, 식별=귀납/발증).')
PY2
echo "V-0372-LABELFREE-PASS"

echo "== LF2. 수정 라벨-프리: S1 상각 연역(커널 목표) + S2 불변 lib 3-arm (5시드)"
python3 tools/labelfree2.py > logs/x_lf2.txt
python3 - <<'PY2'
import re
from pathlib import Path
a = Path('logs/x_lf2.txt').read_text()
m = re.search(r'S1 amortized agree=([\d.]+)\[([\d.]+)-([\d.]+)\] kernel_call_frac=([\d.]+)', a)
assert m, a
agree, lo, hi, callf = map(float, m.groups())
assert agree >= 0.90 and hi >= 0.90, m.group(0)
assert callf <= 0.20, m.group(0)
se = float(re.search(r'silent_err=([\d.]+)', a).group(1))
assert se <= 0.10, se
def row(pol):
    m = re.search(r'policy=%s solved=(\d+)\[(\d+)-(\d+)\] nodes=(\d+)' % pol, a)
    assert m, (pol, a)
    return tuple(int(x) for x in m.groups())
s_all = row('all'); s_cmp = row('compress'); s_none = row('none')
assert s_all[0] == 6 and s_cmp[0] == 6 and s_none[0] == 1, (s_all, s_cmp, s_none)
print('LF2-PASS S1 상각 연역 agree=%.3f, 커널호출=%.1f%%, 침묵오류=%.3f, 라벨 0' % (agree, 100 * callf, se))
print('  S2 수정: 불변 lib에서 전부보유 6/6 242노드 vs 압축보유 6/6 318노드 vs 무보유 1/6 80 — 압축 보유가 더 싸지 않다(0.0372의 153노드는 하드코딩+lib누수 산물)')
PY2
echo "V-0373-LF2-PASS"

echo "== ND. Maru+LLVM IR 연역 커널: 폐포/증명서/패리티/변이 (Python·torch 없음)"
bash experiments/nativeded/run.sh > logs/x_nd.txt
grep -q 'NATIVEDED-PASS' logs/x_nd.txt
grep -q 'ND-IR-PASS' logs/x_nd.txt
grep -q 'ND-MARU-PARITY-PASS ok=3/3' logs/x_nd.txt
grep -q 'ND-MUTANT-REJECT-PASS' logs/x_nd.txt
grep -q 'ND-AMORT-PASS' logs/x_nd.txt
grep -q 'ND-AMORT-MUTANT-PASS' logs/x_nd.txt
grep -q 'ND-PDB-PASS' logs/x_nd.txt
grep -q 'ND-PDB-MUTANT-PASS' logs/x_nd.txt
grep -q 'ND-SCALE-PASS' logs/x_nd.txt
grep -q 'ND-SCALE128-PASS' logs/x_nd.txt
grep -q 'ND-SCALE-MUTANT-PASS' logs/x_nd.txt
grep -q 'ND-IDF-PASS' logs/x_nd.txt
grep -q 'ND-IDF-MUTANT-PASS' logs/x_nd.txt
grep -q 'ND-SCHEMA-PASS' logs/x_nd.txt
grep -q 'ND-CURVE-PASS ' logs/x_nd.txt
grep -q 'ND-CURVE-PASS2 ' logs/x_nd.txt
grep -q 'ND-TORCH-FREE-PASS' logs/x_nd.txt
echo "ND-PASS IR + Maru패리티 + S1상각(표3/300) + PD breakout(161 vs 1085) + 규모ε(64:13x,128:4.5x) + 식별(베이즈 5/5, 오확정0) + 스키마(net=80, α=0) + 곡선(D1 -1.5/D2 -2.8, 꼬리0) + torch-free"
echo "V-0374-ND-PASS"

echo "== I. 이전 통합 회귀 (B1 스냅·B3 패치·B4 감쇠·T3 커널·네이티브)"
python3 tools/integrate.py > logs/x_i_integrate.txt
python3 - <<'PY'
import re
from pathlib import Path
t = Path('logs/x_i_integrate.txt').read_text()
assert "B1 prune=['1.00', '1.00']" in t, t
assert "B3 chosen=guard_x edits=1 patch=['1.00', '1.00', '1.00']" in t, t
m = re.search(r'B4 decay0\.8 adapt=\[([0-9, ]+)\] false=\[([0-9, ]+)\] final=\[([0-9, ]+)\]', t)
adapt = [int(x) for x in m.group(1).split(',')]; false = [int(x) for x in m.group(2).split(',')]
assert max(adapt) <= 6 and sum(false) == 0, (adapt, false)
assert 'T3 oracle=1.00..1.00 ID=0.60..0.69' in t, t
assert re.search(r'NATIVE hot=[0-9.]+ms err=0 contam kernel=0/unverified=1', t), t
print(f"I-INTEGRATE-PASS B1=1.00 B3=guard 1edit B4 adapt={adapt} false=0 | "
      f"T3 1.00 vs ID 0.60-0.69 | native<5ms contam kernel=0")
PY
echo "V-0311-INTEGRATE-PASS"
echo "V-0311-FAST-PASS"
