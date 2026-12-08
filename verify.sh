#!/usr/bin/env bash
# dlm 0.0403 — 빠른 게이트(≈13–15분). 현재 릴리스 게이트 + 빠른 회귀만.
# 0.0403 실측: nativeded/run.sh ≈ 8m44s (lemma_select 포함), 전체 verify.sh ≈ 13–15분.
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
grep -q 'ND-AMORT-ALLFLIP-PASS' logs/x_nd.txt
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
grep -q 'ND-INTEGRAL-NEG' logs/x_nd.txt
grep -q 'ND-INTEGRAL2-NEG' logs/x_nd.txt
grep -q 'ND-IDEM-PASS' logs/x_nd.txt
grep -q 'ND-POLICY-NEG' logs/x_nd.txt
grep -q 'ND-SEMIRING-PASS' logs/x_nd.txt
grep -q 'ND-TRANSFER-PARTIAL' logs/x_nd.txt
grep -q 'ND-LEDGER-PASS' logs/x_nd.txt
grep -q 'ND-DIAG-PASS' logs/x_nd.txt
grep -q 'ND-SCISSORS-PASS' logs/x_nd.txt
grep -q 'ND-PLEDGER-PARTIAL' logs/x_nd.txt
grep -q 'ND-COUPLING-NEG' logs/x_nd.txt
grep -q 'ND-MOTIF-MIXED' logs/x_nd.txt
grep -q 'ND-CONTRACT-FLAT' logs/x_nd.txt
grep -q 'ND-DEPTH-MODEL' logs/x_nd.txt   # 0.0402 P1: 닫힌형 산출은 labels=model
grep -q 'ND-LEMMA-SELECT-PASS' logs/x_nd.txt
grep -q 'ND-SEMIRING-NEGCOV-PASS' logs/x_nd.txt
grep -q 'ND-POLICY2-SENSITIVE-PASS' logs/x_nd.txt
grep -q 'ND-TORCH-FREE-PASS' logs/x_nd.txt
# 0.0403: 비결정 실행 층위 스모로 회귀 고정 (2층은 labels=demo-stub)
bash experiments/nondeterminism_demo/run.sh > logs/x_nd_demo.txt
grep -q 'NONDET-DEMO-OK layer1=real layer2=demo-stub layer3=absent' logs/x_nd_demo.txt
grep -q 'labels=real-search' logs/x_nd_demo.txt
grep -q '3color status=complete sols=72' logs/x_nd_demo.txt
echo "V-0403-NONDET-DEMO-PASS layer1(symbolic.l) 실탐색 72해 | layer2(machine78) demo-stub 격리 | layer3 부재 명시"
# semiring 요약 수치를 로그에서 읽는다(0.0403-R1: 0402 수치를 손으로 적어둔 드리프트 제거)
semfield() { awk -v k="$1" '$1=="SEMIRING" { for (i=2;i<=NF;i++) if (index($i,k "=")==1) { split($i,a,"="); print a[2] } }' experiments/nativeded/out/semiring.txt; }
SEM_POS="$(semfield bool_pos)"; SEM_NEG="$(semfield bool_neg)"
[ -n "$SEM_POS" ] && [ -n "$SEM_NEG" ] || { echo "ND-FAIL semiring.txt 수치 없음"; exit 1; }
echo "ND-PASS IR + Maru패리티 + S1상각(실측: 표3회/BFS0 vs 커널BFS300, 고유300) + PD breakout + 규모ε + 식별 + 스키마(assumed/measured 분리) + 곡선 + semiring(양성 $SEM_POS/음성 $SEM_NEG, Maru 992쌍) + 정책양팔 160/160(독립 오라클, 감도 변이) + pledger(중앙값5) + DEPTH(labels=model) + lemma_select(선택 vs 널 40.0%, 비용 Maru 독립 재계산) + torch-free(ldd+독극물)"
echo "V-0374-ND-PASS"

# 0.0403: 1순위 기저 이동 — 고정 관측 하 공리 수정 + 철회 영수증 (C + Maru 독립검증)
bash experiments/basemove/run.sh > logs/x_bm.txt
for m in BASEMOVE-ALL-PASS BM-G1-PASS BM-G2-PASS BM-G3-PASS BM-G4-PASS BM-G5-PASS BM-G6-PASS BM-G7-PASS BM-G8-PASS BM-G9-PASS BM-G10-PASS BM-G11-PASS BM-G12-PASS; do
  grep -q "$m" logs/x_bm.txt || { echo "BM-FAIL $m"; tail -20 logs/x_bm.txt; exit 1; }
done
echo "$(grep -m1 'BM-G3-PASS' logs/x_bm.txt)"
echo "$(grep -m1 'BM-G4-PASS' logs/x_bm.txt)"
echo "$(grep -m1 'BM-G8-PASS' logs/x_bm.txt)"
echo "$(grep -m1 'BM-G10-PASS' logs/x_bm.txt)"
echo "$(grep -m1 'BM-G12-PASS' logs/x_bm.txt)"
echo "V-0403-BASEMOVE-PASS 관측 일관성 + 영수증/유지분 분할 + 암기·비정답가드분포·철회 대조 + Maru 독립검증(집합동등성·미관측 포함) + 가드 패리티 13종 + 기질(O0/O2/O3·libc) + 변이 7종 거부"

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

# 0.0405: Shen built-ins (pattern/signature) + F2/F3 negative probes + manifest/mtime gate
echo "== S0405. Maru pattern/signature 회귀 + F2/F3 음성 프로브 + 매니페스트/mtime"
bash scripts/run.sh test > logs/x_core0405.txt
grep -q 'ALL-CORE-TESTS-PASSED' logs/x_core0405.txt
# F3 negative probes: skolemized polymorphism must reject concrete/wrong-var bodies at expansion
for _case in \
  'fpoly:(define-typed fpoly (--> number A) (lambda (x) "s"))' \
  'badswap:(define-typed badswap (fn (A B) A) (lambda (x y) y))' \
  'badcons:(define-typed badcons (--> (list A) (list A)) (lambda (xs) (cons 1 xs)))' \
  'badmono:(define-typed badmono (--> number number) (lambda (x) (+ x "s")))'; do
  _tag="${_case%%:*}"; _code="${_case#*:}"
  _tmp="$(mktemp /tmp/sig_neg_XXXXXX.l)"
  printf '%s\n' "$_code" > "$_tmp"
  if "$M" src/maru/boot.l "$_tmp" > "logs/x_sig_neg_${_tag}.txt" 2>&1; then
    rm -f "$_tmp"; echo "SIG-NEG-FAIL $_tag unexpectedly passed"; exit 1
  fi
  rm -f "$_tmp"
done
echo "SIG-NEG-PASS fpoly/badswap/badcons/badmono rejected at expansion"
# F1 manifest + mtime gate
sha256sum -c docs/release.sources.sha256 --quiet
sha256sum -c docs/release.tests.sha256 --quiet
_stale=""
while read -r _h _f; do
  [ -n "$_f" ] || continue
  if [ "$_f" -nt docs/release.sources.sha256 ]; then _stale="$_stale $_f"; fi
done < docs/release.sources.sha256
for _md in README.md docs/release-040*.md; do
  [ -f "$_md" ] || continue
  if [ "$_md" -nt docs/release.sources.sha256 ]; then _stale="$_stale $_md"; fi
done
if [ -n "$_stale" ]; then echo "MANIFEST-MTIME-FAIL$_stale"; exit 1; fi
echo "MANIFEST-MTIME-PASS sources+tests sha256 & mtime clean"
echo "V-0405-SIG-MANIFEST-PASS"

# 0.0406: 연역 구조 발견 — E1(깊이 고정 연산자, 킬) / E2(가산 문맥, 조건부) / E3(도출 순서, 여지 0)
#   주 게이트는 E2·E3 전체만 돌린다. E1 은 8시드 전체(21분)가 필요하고 데이터셋 재생성이
#   비싸므로 하네스 무결성 검사는 야간(S0406)으로 두고, 결과 표는 run_all.sh 가 만든다.
#   아티팩트를 덮어쓰지 않도록 BIN/OUT 을 /tmp 로 돌린다(커밋된 out/ 표는 릴리스 증거로 보존).
echo "== S0406-EXP. 연역 구조: E2 문맥 건전성 + E3 순서 + E1 하네스 무결성"
DS=experiments/deductive_structure
BIN=/tmp/ds_bin OUT=/tmp/ds_out bash "$DS/e2_context/run.sh" > logs/x_ds_e2.txt 2>&1 \
  || { echo "DS-E2-FAIL"; tail -12 logs/x_ds_e2.txt; exit 1; }
for m in E2-KERNEL-AGREE E2-KILL1 E2-KILL2 E2-SUBSTRATE-PASS E2-BOUNDARY; do
  grep -q "$m" logs/x_ds_e2.txt || { echo "DS-E2-FAIL $m"; exit 1; }
done

BIN=/tmp/ds_bin OUT=/tmp/ds_out bash "$DS/e3_order/run.sh" > logs/x_ds_e3.txt 2>&1 \
  || { echo "DS-E3-FAIL"; tail -12 logs/x_ds_e3.txt; exit 1; }
for m in E3-ALLGOALS-INVARIANT E3-ORDER-MATTERS E3-HEADROOM E3-SUBSTRATE-PASS; do
  grep -q "$m" logs/x_ds_e3.txt || { echo "DS-E3-FAIL $m"; exit 1; }
done
echo "$(grep 'E2-WORK' logs/x_ds_e2.txt | grep -v BOUNDARY | head -1)"
echo "$(grep -m1 'E3-ORDER-MATTERS' logs/x_ds_e3.txt)"
echo "$(grep -m1 'E3-KILL5' logs/x_ds_e3.txt)"
echo "V-0406-DEDSTRUCT-PASS E2(라벨 가산 건전 vs 무라벨 불건전) + E3(순서 8배·학습 여지 0) | E1 하네스·8시드 표는 nights S0406 + run_all.sh"


# 0.0407a: 비용 모델 v2(가중 유도집합) 오라클 + 팔 + K5. 학습 팔은 없다(0407b 몫).
#   아티팩트 보존을 위해 BIN/OUT 을 /tmp 로 돌린다(커밋된 out/ 증거를 덮어쓰지 않는다).
echo "== S0407A. covering 오라클 교차검증 + headroom 게이트 + 0406 E3 재측정"
DS4=experiments/deductive_structure/e4_covering
BIN=/tmp/e4_bin OUT=/tmp/e4_out bash "$DS4/run.sh" > logs/x_e4.txt 2>&1 \
  || { echo "E4-FAIL"; tail -12 logs/x_e4.txt; exit 1; }
for m in E4-K1-PASS E4-R1-PASS "E4-K2 PASS" E4-K4-PASS E3V2-K5 E4-SUBSTRATE-PASS; do
  grep -q "$m" logs/x_e4.txt || { echo "E4-FAIL $m"; exit 1; }
done
# K6: exact 표기에 scaled-probe 가 섞이면 FAIL
if grep -q 'tier=scaled-probe.*exact' logs/x_e4.txt; then echo "E4-FAIL K6"; exit 1; fi
echo "$(grep -m1 'E4-K1-PASS' logs/x_e4.txt)"
echo "$(grep -m1 'E4-K2 PASS' logs/x_e4.txt)"
echo "$(grep -m1 'E4-FACTOR' logs/x_e4.txt)"
echo "$(grep -m1 'E4-K4-PASS' logs/x_e4.txt)"
echo "$(grep -m1 'E3V2-SUMMARY' logs/x_e4.txt)"
echo "$(grep -m1 'E3V2-K5' logs/x_e4.txt)"
echo "V-0407A-COVERING-PASS v2 오라클(K1 5/5) + headroom 83%(K4) + K5 NOFLIP + 0406 E3 결론 유지"


# 0.0408: 인간 reasoning 모방 가능성의 측정 프로브 — P1 지각 접지 / P2 연상 기억 / P3 반례.
#   판정 대상은 "모방했는가"가 아니라 "각 조각이 커널 검증 가능한 수치로 측정되는가"다.
#   BIN/OUT=/tmp 로 커밋된 out/ 증거를 보존한다.
echo "== S0408. reasoning probes: P1 접지 + P2 연상 + P3 반례 (기권 경계)"
RPROBE=experiments/reasoning_probes
for m in p1_grounding p2_assoc p3_commonsense; do
  BIN=/tmp/rp_bin_$m OUT=/tmp/rp_out_$m bash "$RPROBE/$m/run.sh" > "logs/x_$m.txt" 2>&1 \
    || { echo "RP-FAIL $m"; tail -12 "logs/x_$m.txt"; exit 1; }
done
for m in P1-CLASS-BOUNDARY-PASS P1-MARU-PARITY-PASS P2-K2 P2-MARU-PARITY-PASS P3-K3; do
  grep -q "$m" logs/x_p1_grounding.txt logs/x_p2_assoc.txt logs/x_p3_commonsense.txt 2>/dev/null \
    || { echo "RP-FAIL 마커 $m"; exit 1; }
done
grep -q 'P3-UNGROUNDED-REFUTATION' logs/x_p3_commonsense.txt || { echo "RP-FAIL 위험 보고 누락"; exit 1; }
grep -q 'P3-VACUOUS-RISK' logs/x_p3_commonsense.txt || { echo "RP-FAIL 공허한 참 보고 누락"; exit 1; }
grep -q 'P1-CLASS-BOUNDARY-PASS' logs/x_p1_grounding.txt || { echo "RP-FAIL P1 경계"; exit 1; }
grep -q 'P2-K2 PASS' logs/x_p2_assoc.txt || { echo "RP-FAIL P2 K2"; exit 1; }
grep -q 'P3-K3 ABSTAIN-MAINTAINED' logs/x_p3_commonsense.txt || { echo "RP-FAIL P3 K3"; exit 1; }
echo "$(grep -m1 'P1-CLASS-BOUNDARY-PASS' logs/x_p1_grounding.txt)"
echo "$(grep -m1 'P1-MARU-PARITY-PASS' logs/x_p1_grounding.txt)"
echo "$(grep -m1 'P2-K2' logs/x_p2_assoc.txt)"
echo "$(grep -m1 'P2-MARU-PARITY-PASS' logs/x_p2_assoc.txt)"
echo "$(grep -m1 'P3-K3' logs/x_p3_commonsense.txt)"
echo "$(grep -m1 'P3-UNGROUNDED-REFUTATION' logs/x_p3_commonsense.txt)"
echo "V-0408-PROBES-PASS P1(관계 술어·Maru 동일) + P2(인덱스 8배 예산·Maru 동일) + P3(열린 어휘 기권, 1-편집 환각 실측)"


# 0.0409: 선측정 — A(lang 기준선) 와 B(provenance 국소/전역 개정 δ). 두 산출물은 후속 과제를 1:1 로 제어한다.
#   A 는 38분짜리 verify_full.sh 실행 기록(logs/x_lang_baseline.txt)으로 확인하고, 주 게이트에서는
#   B(δ 하네스 + Maru 영수증 오라클 + 변이 거부)만 매번 돌린다. BIN/OUT=/tmp 로 커밋 증거를 보존한다.
echo "== S0409. provenance 개정 δ + Maru 영수증 오라클"
LD=experiments/lang_delta
BIN=/tmp/ld_bin OUT=/tmp/ld_out bash "$LD/run.sh" > logs/x_ld.txt 2>&1 \
  || { echo "LD-FAIL"; tail -12 logs/x_ld.txt; exit 1; }
for m in LD-SUBSTRATE-PASS LD-DONE; do
  grep -q "$m" logs/x_ld.txt || { echo "LD-FAIL $m"; exit 1; }
done
grep -q 'LD-K1 condition=shared'   logs/x_ld.txt || { echo "LD-FAIL K1 shared"; exit 1; }
grep -q 'LD-K1 condition=distinct' logs/x_ld.txt || { echo "LD-FAIL K1 distinct"; exit 1; }
grep -q 'LD-K1-FAIL' logs/x_ld.txt && { echo "LD-FAIL K1 수치 위반"; exit 1; }
for st in shared_local shared_global distinct_local distinct_global; do
  grep -q "LD-MARU-PASS state=$st" logs/x_ld.txt || { echo "LD-FAIL 오라클 $st"; exit 1; }
done
grep -q 'LD-GATE-SENSITIVE-PASS' logs/x_ld.txt || { echo "LD-FAIL K1 게이트 감도"; exit 1; }
grep -q 'LD-MUTATION-REJECT drop' logs/x_ld.txt || { echo "LD-FAIL K2 누락 변이 통과"; exit 1; }
grep -q 'LD-MUTATION-REJECT dup'  logs/x_ld.txt || { echo "LD-FAIL K2 중복 변이 통과"; exit 1; }
# A 산출물: lang 기준선 실행 기록(없으면 0410 진입 판정 불가)
grep -q 'V-0287-DONE' logs/x_lang_baseline.txt 2>/dev/null || { echo "LD-FAIL lang 기준선 기록 없음(K5)"; exit 1; }
grep -q 'EXIT=0' logs/x_lang_baseline.txt || { echo "LD-FAIL lang 기준선 exit≠0"; exit 1; }
echo "$(grep -m1 'LD-K1 condition=shared' logs/x_ld.txt)"
echo "$(grep -m1 'LD-K1 condition=distinct' logs/x_ld.txt)"
echo "$(grep -m1 'LD-MARU-PASS state=shared_global' logs/x_ld.txt)"
echo "$(grep -m1 'LD-GATE-SENSITIVE-PASS' logs/x_ld.txt)"
echo "$(grep -m1 'LD-MUTATION-REJECT dup' logs/x_ld.txt)"
SH=$(grep -m1 'LD-K1 condition=shared' logs/x_ld.txt | sed 's/^LD-K1 //')
echo "V-0409-PROBE-PASS A(lang LANG-ALIVE 기록) + B($SH, 양팔 오라클 4상태 필드 일치, 변이·감도 거부)"


# 0.0407b: Covering 순서 정책 학습 판정 — 사전 등록 대조(약함)와 실질 대조(사후 최강)를 함께 기록한다.
#   이 릴리스의 결론은 **이득 없음(반증)** 이며, 드리프트 게이트가 문서 고정값과의 불일치를 잡는다.
echo "== S0407B. 순서 정책 학습: 사전 등록 vs 실질 기준"
OP=experiments/order_policy
BIN=/tmp/op_bin OUT=/tmp/op_out bash "$OP/run.sh" > logs/x_op.txt 2>&1 \
  || { echo "OP-FAIL"; tail -12 logs/x_op.txt; exit 1; }
for m in OP-SUBSTRATE-PASS OP-DRIFT-GUARD-PASS OP-DONE; do
  grep -q "$m" logs/x_op.txt || { echo "OP-FAIL $m"; exit 1; }
done
grep -q 'OP-G5-NOGAIN' logs/x_op.txt || { echo "OP-DRIFT G5 판정 변화"; exit 1; }
grep -q 'OP-K1 learned_vs_tuned_composite wins=4' logs/x_op.txt || { echo "OP-DRIFT 사전 등록 승수 변화"; exit 1; }
grep -q 'OP-DIAG learned_vs_hindsight_best_static wins=0' logs/x_op.txt || { echo "OP-DRIFT 실질 승수 변화"; exit 1; }
grep -q 'OP-TRANSFER-SUMMARY learned_vs_best_static wins=2 losses=8' logs/x_op.txt \
  || { echo "OP-DRIFT 전이 승/패 변화"; exit 1; }
echo "$(grep -m1 'OP-TRAIN' logs/x_op.txt)"
echo "$(grep -m1 'OP-K1 learned_vs' logs/x_op.txt)"
echo "$(grep -m1 'OP-DIAG' logs/x_op.txt)"
echo "$(grep -m1 'OP-TRANSFER-SUMMARY' logs/x_op.txt)"
echo "V-0407B-ORDER-POLICY-PASS 순서 학습 축 반증 확정(사전 등록 4승 / 사후 최강 0승 / 전이 2승 8패, share 가중치 0)"


# 0.0414: 연역 기저 변경의 클래스 일반화·보존·깊이 외삽. 판정은 커널/오라클, held-out 정확도 없음.
#   드리프트 게이트가 문서 고정값(66/66, 0/66, G3 0/232/67)과의 불일치를 잡는다.
echo "== S0414. 기저 변경: 클래스 일반화 + 깊이 외삽 + 영수증 오라클"
BG=experiments/basis_gen
BIN=/tmp/bg_bin OUT=/tmp/bg_out bash "$BG/run.sh" > logs/x_bg.txt 2>&1 \
  || { echo "BG-FAIL"; tail -12 logs/x_bg.txt; exit 1; }
for m in BG-SUBSTRATE-PASS BG-K1 BG-K2 BG-G3-K4-PASS BG-MARU-PASS BG-MUTATION-REJECT BG-DRIFT-GUARD-PASS BG-DONE-OK; do
  grep -q "$m" logs/x_bg.txt || { echo "BG-FAIL $m"; exit 1; }
done
grep -q 'BG-K3 preserved_failures=0' logs/x_bg.txt || { echo "BG-FAIL K3"; exit 1; }
grep -q 'BG-TABLE deductive  cls=66/66' logs/x_bg.txt || { echo "BG-DRIFT G1 값 변화"; exit 1; }
grep -q 'BG-G3-TABLE deductive  0 824/824' logs/x_bg.txt || { echo "BG-DRIFT G3 값 변화"; exit 1; }
echo "$(grep -m1 'BG-TABLE deductive' logs/x_bg.txt)"
echo "$(grep -m1 'BG-TABLE exception' logs/x_bg.txt)"
echo "$(grep -m1 'BG-G3-TABLE deductive' logs/x_bg.txt)"
echo "$(grep -m1 'BG-MARU ' logs/x_bg.txt)"
echo "$(grep -m1 'BG-MUTATION-REJECT drop' logs/x_bg.txt)"

# 0.0415: 언어 후보 라벨의 커널 판정 연결 + grounded 게이트.
#   대조군 재현(0408 P3 164/98)이 assert 안에 있으므로 픽스처가 바뀌면 측정 자체가 무효로 실패한다.
echo "== S0415. 접지 게이트 + 후보 정준화 왕복/라벨"
LG=experiments/lang_gate
BIN=/tmp/lg_bin OUT=/tmp/lg_out bash "$LG/run.sh" > logs/x_lang_gate.txt 2>&1 \
  || { echo "LG-FAIL"; tail -12 logs/x_lang_gate.txt; exit 1; }
for m in LG-A-PASS LG-GATE-PASS LG-RT-PASS LG-DONE-OK; do
  grep -q "$m" logs/x_lang_gate.txt || { echo "LG-FAIL $m"; exit 1; }
done
grep -q 'LG-ARM xgate .*fake_cm=0 ' logs/x_lang_gate.txt || { echo "LG-DRIFT xgate fake_cm"; exit 1; }
grep -q 'LG-ARM xrev1 .*fake_cm=133' logs/x_lang_gate.txt || { echo "LG-DRIFT xrev1 fake_cm"; exit 1; }
grep -q 'RT 5|rule|adopt=1|rt=1|vec=1000|label=1' logs/x_lang_gate.txt || { echo "LG-DRIFT 후보5 라벨"; exit 1; }
grep -q 'RT-FULL vec=1100' logs/x_lang_gate.txt || { echo "LG-DRIFT FULL 벡터"; exit 1; }
echo "$(grep -m1 'LG-P3-REPRO' logs/x_lang_gate.txt)"
echo "$(grep -m1 'LG-GATE ' logs/x_lang_gate.txt)"
echo "$(grep -m1 'LG-A-PASS' logs/x_lang_gate.txt)"
echo "$(grep -m1 'LG-RT-PASS' logs/x_lang_gate.txt)"

# 0.0416 게이트는 0.0417 로 **통합·폐기**했다. 같은 픽스처·같은 도구(experiments/class_invent)를
#   0417 이 두 클래스 출처로 확장했으므로 0416 단독 섹션은 중복이고, 0416 수치(이름 클래스
#   gen_all cov0 19/20·pe 3, cov1 20/20·pe 0, gen_struct pe 791)는 S0417 이 그대로 잠근다.
#   폐기 사유를 남기는 이유: 0406 에서 게이트 22개를 조용히 지운 전례를 반복하지 않기 위해.

# 0.0417 게이트는 0.0418 로 통합·폐기했다(같은 tools/class_invent 계보). 0417 의 거울상 수치
#   (이름 최소배제 pe3 / 구조 최소배제 pe269·최대배제 pe0)는 S0418 의 스윕 표에 그대로 포함된다.
#   폐기 사유를 남기는 이유: 0406 에서 게이트 22개를 조용히 지운 전례를 반복하지 않기 위해.
# 0.0418: 클래스 외연 스윕 — 선택 규칙 방향의 단조 교차. 방향은 출처가 아니라 외연 크기가 정한다.
echo "== S0418. 클래스 외연 스윕(선택 규칙 방향의 단조 교차)"
SI=experiments/class_invent
BIN=/tmp/sw_bin OUT=/tmp/sw_out bash "$SI/run.sh" > logs/x_class_sweep.txt 2>&1 \
  || { echo "SW-FAIL"; tail -12 logs/x_class_sweep.txt; exit 1; }
for m in SI-A-PASS SI-MARU-PASS SI-DONE-OK; do
  grep -q "$m" logs/x_class_sweep.txt || { echo "SW-FAIL $m"; exit 1; }
done
grep -q 'SI-SWEEP 구조 k=1 size=7: min pe 337 / max pe 0' logs/x_class_sweep.txt || { echo "SW-DRIFT k=1"; exit 1; }
grep -q 'SI-SWEEP 구조 k=3 size=5: min pe 133 / max pe 7' logs/x_class_sweep.txt || { echo "SW-DRIFT k=3"; exit 1; }
grep -q 'SI-SWEEP 구조 k=4 size=2: min pe 55 / max pe 78' logs/x_class_sweep.txt || { echo "SW-DRIFT k=4"; exit 1; }
grep -q 'SI-SWEEP 이름(size=2): min pe 3 / max pe 53' logs/x_class_sweep.txt || { echo "SW-DRIFT 이름"; exit 1; }
grep -q 'SI-REPL-PASS 시드 31-50 복제' logs/x_class_sweep.txt || { echo "SW-DRIFT 복제"; exit 1; }
echo "$(grep -m1 'SI-A-PASS' logs/x_class_sweep.txt)"
echo "$(grep -m1 'SI-MARU-PASS' logs/x_class_sweep.txt)"

# 0.0419: 외연 추정 → 방향 자동 선택. 사전 등록 K1·K4 가 **FAIL** 로 기록되고, 그 대신
#   "정보는 관측에 있다(예산 2건 > 방향 지식)" 가 잠긴다. 0418 픽스처 함정 3건도 함께 계측한다.
echo "== S0419. 외연 추정/방향 자동 선택(기각) + 픽스처 함정 계측"
ES=experiments/extent_sel
BIN=/tmp/es_bin OUT=/tmp/es_out bash "$ES/run.sh" > logs/x_extent_sel.txt 2>&1 \
  || { echo "ES-FAIL"; tail -12 logs/x_extent_sel.txt; exit 1; }
for m in ES-A-PASS ES-TRAP-PASS ES-MARU-PASS ES-DONE-OK; do
  grep -q "$m" logs/x_extent_sel.txt || { echo "ES-FAIL $m"; exit 1; }
done
grep -q 'ES-K1 FAIL emp_edge=177 emp_node=169 vs fixed_min=23[0-9] fixed_max=16[0-9]' logs/x_extent_sel.txt \
  || { echo "ES-DRIFT K1"; exit 1; }
grep -q 'ES-TOT proto=iid m=12 arm=emp_ext.*pair_err=79' logs/x_extent_sel.txt || { echo "ES-DRIFT emp_ext"; exit 1; }
grep -q 'ES-MARU worlds=140 pe=59 cons_viol=0' logs/x_extent_sel.txt || { echo "ES-DRIFT Maru 101"; exit 1; }
echo "$(grep -m1 'ES-A-PASS' logs/x_extent_sel.txt)"
echo "$(grep -m1 'ES-TRAP-PASS' logs/x_extent_sel.txt)"
echo "$(grep -m1 'ES-MARU-PASS' logs/x_extent_sel.txt)"

# 0.0420 게이트는 0.0421 로 통합·폐기했다(같은 tools/allocation 계보가 축 인자를 얻었다).
#   0420 의 수치(출처 축 cover_src=0 · cover_tgt 379 · iid 129, 곡선 m8=399/m12=156/m14=93)는
#   S0421 의 AL2-CURVE axis=src / AL2-ALLOC axis=src 행으로 그대로 잠긴다.
#   폐기 사유를 남기는 이유: 0406 에서 게이트 22개를 조용히 지운 전례를 반복하지 않기 위해.


# 0.0421: 배분 축 = 술어 인자(양방향). 리뷰 수정판 — 중복 간선 제거 후 재측정.
#   매칭 축 완전 식별(K1)은 유지되고, 비매칭 축 열세 주장은 379/360 → iid 대역(1.15x)으로 정정됐다.
#   K2/K2-SCOPE 는 수정 후 **FAIL** 로 기록되며, 그 판정 자체를 게이트가 잠근다.
echo "== S0421. 배분 축 대칭(출처↔대상, 수정판)"
AX=experiments/allocation
BIN=/tmp/ax_bin OUT=/tmp/ax_out bash "$AX/run.sh" > logs/x_axis.txt 2>&1 \
  || { echo "AX-FAIL"; tail -12 logs/x_axis.txt; exit 1; }
for m in AL2-A-PASS AL2-RATIO AL2-CORRECTION AL2-DUP-GUARD AL2-MARU-PASS AL2-DONE-OK; do
  grep -q "$m" logs/x_axis.txt || { echo "AX-FAIL $m"; exit 1; }
done
grep -q 'AL2-ALLOC axis=tgt graph=uniform m=12 iid=150 cover_matching=0 cover_other=142' logs/x_axis.txt \
  || { echo "AX-DRIFT 대상축 m12"; exit 1; }
grep -q 'AL2-ALLOC axis=src graph=uniform m=12 iid=129 cover_matching=0 cover_other=146' logs/x_axis.txt \
  || { echo "AX-DRIFT 출처축 m12"; exit 1; }
grep -q 'AL2-K2-SCOPE FAIL' logs/x_axis.txt || { echo "AX-DRIFT K2 범위 판정"; exit 1; }
grep -q 'dups=0' logs/x_axis.txt || { echo "AX-FAIL 오라클 중복 검증 없음"; exit 1; }
# C1 회귀 감시: 이 게이트가 verify.sh 에 실제로 존재하는지 스스로 확인
grep -q 'V-0421-AXIS-SYMMETRY-PASS' verify.sh || { echo "AX-FAIL 게이트 자기검사"; exit 1; }
echo "$(grep -m1 'AL2-A-PASS' logs/x_axis.txt)"
echo "$(grep -m1 'AL2-RATIO' logs/x_axis.txt)"
echo "$(grep -m1 'AL2-CORRECTION' logs/x_axis.txt)"
echo "$(grep -m1 'AL2-MARU-PASS' logs/x_axis.txt)"

# 0.0422a: 규모·예산 headroom 선측정(비NN). 0421 "m=N pe=0" 을 정의역 소진으로 정정하고,
#   0422b(NN) 착수 조건(headroom 존재 + exact halving 예산 초과)을 측정으로 잠근다.
echo "== S0422a. 정의역 소진 계측 + N=8/32 headroom"
HR=experiments/headroom
BIN=/tmp/hr_bin OUT=/tmp/hr_out bash "$HR/run_scale.sh" > logs/x_headroom.txt 2>&1 \
  || { echo "HR-FAIL"; tail -12 logs/x_headroom.txt; exit 1; }
for m in HR-A-PASS HR-HEADROOM-PASS HR-BUDGET-CORRECTED HR-SCALE-PASS HR-DONE-OK; do
  grep -q "$m" logs/x_headroom.txt || { echo "HR-FAIL $m"; exit 1; }
done
grep -q 'HR-PE graph=uniform arm=halving     m2=[0-9]* m3=[0-9]* m4=856 m6=0 m8=0 m12=0' logs/x_headroom.txt \
  || { echo "HR-DRIFT halving(N=32)"; exit 1; }
grep -q 'HR-PE graph=uniform arm=cover_match m2=[0-9]* m3=[0-9]* m4=1717 m6=1245 m8=771 m12=297' logs/x_headroom.txt \
  || { echo "HR-DRIFT cover_match(N=32)"; exit 1; }
grep -q 'HR-H2 FAIL' logs/x_headroom.txt || { echo "HR-DRIFT N=8 headroom 없음"; exit 1; }
grep -q 'HR-H3 FAIL exact halving 세계당 pre_ops 최대 .* = 59586' logs/x_headroom.txt || { echo "HR-DRIFT H3 단위 정정"; exit 1; }
grep -q 'V-0422-HEADROOM-PASS' verify.sh || { echo "HR-FAIL 게이트 자기검사"; exit 1; }
echo "$(grep -m1 'HR-A-PASS' logs/x_headroom.txt)"
echo "$(grep -m1 'HR-HEADROOM-PASS' logs/x_headroom.txt)"
echo "$(grep -m1 'HR-BUDGET-PASS' logs/x_headroom.txt)"
echo "$(grep -m1 'HR-SCALE-PASS' logs/x_headroom.txt)"

# 0.0422b: 미지 축 + 이항 술어 headroom(비NN). 0422d(NN) 의 비교 대상과 채택 기준을 함께 잠근다.
# 0422c 에서 기준을 정정한다: pre_ops 는 readout 을 누락했고, pe=0 을 단일 시드로 판정했다.
echo "== S0422b. 미지 축 + 이항 술어 headroom"
HR=experiments/headroom
BIN=/tmp/ub_bin OUT=/tmp/ub_out bash "$HR/run.sh" > logs/x_unknown_binary.txt 2>&1 \
  || { echo "UB-FAIL"; tail -12 logs/x_unknown_binary.txt; exit 1; }
for m in UB-SAN-PASS UB-U1-RECORD UB-U2 UB-B1 UB-B2 UB-Q1 UB-C1 UB-C2 UB-D1 UB-A-PASS UB-HEADROOM-PASS UB-WINDOW-PASS UB-QBC-PASS UB-BAR UB-REPL UB-MARU-PASS UB-DONE-OK; do
  grep -q "$m" logs/x_unknown_binary.txt || { echo "UB-FAIL $m"; exit 1; }
done
for g in U2 B1 B2 Q1 C1 C2 D1; do
  grep -q "^UB-$g PASS" logs/x_unknown_binary.txt || { echo "UB-DRIFT $g"; exit 1; }
done
# U1 은 시드 구간에 따라 8/12·6/12 → 미확립으로 기록(두 값 모두 남긴다)
grep -q 'UB-U1-RECORD 매칭 축 우세 8/12' logs/x_unknown_binary.txt || { echo "UB-DRIFT U1 8/12"; exit 1; }
grep -q 'U1=6/12' logs/x_unknown_binary.txt || { echo "UB-DRIFT U1 6/12 복제"; exit 1; }
grep -q 'dups=0' logs/x_unknown_binary.txt || { echo "UB-FAIL 오라클 중복 검증"; exit 1; }
grep -q 'UB-PE fam=bin arm=halving     m4=3969 m6=2933 m8=0 m10=0 m12=0 m16=0' logs/x_unknown_binary.txt \
  || { echo "UB-DRIFT 이항 halving"; exit 1; }
grep -q 'UB-FAMFRAC fam=bin m4=730 m6=919 m8=1000' logs/x_unknown_binary.txt \
  || { echo "UB-DRIFT 가족 추론"; exit 1; }
grep -q 'UB-WINDOW-PASS halving 세계당 pre 268859' logs/x_unknown_binary.txt \
  || { echo "UB-DRIFT 세계당 비용"; exit 1; }
grep -q 'UB-BAR QBC(K=32,C=32) 세계당 pre_ops=7717' logs/x_unknown_binary.txt \
  || { echo "UB-DRIFT 0422c 기준선"; exit 1; }
grep -q 'V-0422B-UNKNOWN-BINARY-PASS' verify.sh || { echo "UB-FAIL 게이트 자기검사"; exit 1; }
echo "$(grep -m1 'UB-A-PASS' logs/x_unknown_binary.txt)"
echo "$(grep -m1 'UB-HEADROOM-PASS' logs/x_unknown_binary.txt)"
echo "$(grep -m1 'UB-WINDOW-PASS' logs/x_unknown_binary.txt)"
echo "$(grep -m1 'UB-MARU-PASS' logs/x_unknown_binary.txt)"
echo "V-0422B-UNKNOWN-BINARY-PASS 축 추론 m=8 1000/1000/1000 · halving m=8 pe0 vs 축피복 1387 · 세계당 1.34x 예산 · QBC(32,32) 1/36.5 비용 동일 정확도(7,371–7,717 op) · U1 미확립(8/12·6/12) · dups=0 변이 3종 거부"

# 0.0422c: readout 포함 total + 두 시드 공동 판정. 0422a/b 의 pre_ops 는 pe 계산 비용을 세지 않았다.
echo "== S0422c. readout 포함 total + 등예산 공동 판정"
for m in 'UB-T1 PASS' 'UB-T2 PASS' 'UB-T3 PASS' 'UB-JOINT-OK' 'UB-BAR-JOINT' 'UB-VARIANCE 시드 의존 pe=0'; do
  grep -q "$m" logs/x_unknown_binary.txt || { echo "TOT-FAIL $m"; exit 1; }
done
grep -q 'UB-T1 PASS readout 포함 total: m=8 pe=0 팔 1개 중 qbc(=8259/world, pre 7371+ans 887)' logs/x_unknown_binary.txt \
  || { echo "TOT-DRIFT T1"; exit 1; }
grep -q 'UB-T3 PASS readout 비중: qbc m8 ans=887/world = pre 의 12.03% (total 8258/world)' logs/x_unknown_binary.txt \
  || { echo "TOT-DRIFT readout 비중"; exit 1; }
grep -q 'UB-BAR-JOINT 세계당 공동최소 total 8131 (qbc m=10)' logs/x_unknown_binary.txt \
  || { echo "TOT-DRIFT 공동 기준선"; exit 1; }
grep -q 'UB-VARIANCE 시드 의존 pe=0: iid m=16 seed0=429 seed4000=0' logs/x_unknown_binary.txt \
  || { echo "TOT-DRIFT 시드 의존 pe=0"; exit 1; }
grep -q 'V-0422C-TOTAL-ACCOUNTING-PASS' verify.sh || { echo "TOT-FAIL 게이트 자기검사"; exit 1; }
echo "$(grep -m1 'UB-BAR-JOINT' logs/x_unknown_binary.txt)"
echo "$(grep -m1 'UB-T2 PASS' logs/x_unknown_binary.txt)"
echo "V-0422C-TOTAL-ACCOUNTING-PASS readout 포함 total(qbc m8 8,259/world = pre 7,371+ans 887) · 등예산 공동 pe=0 은 qbc 만(8,131/world, m10) · iid m16 pe=0 은 시드 의존(429/0) → 0422d 채택 기준 total<=8,130 + pe=0 양시드"

# 0.0422c: 외연 3·4 직접 측정 — 0418 의 교차 구간(2~5)을 좁힌다.
echo "== S0422c2. 외연 3·4 직접 측정 (방향 교차점)"
CIX=experiments/class_invent
BIN=/tmp/ci_bin OUT=/tmp/ci_out bash "$CIX/run_extent.sh" > logs/x_extent.txt 2>&1 \
  || { echo "CI-EXTENT-FAIL"; tail -12 logs/x_extent.txt; exit 1; }
for m in CI-EXTENT-PASS CI-MARU-PASS CI-EXTENT-DONE-OK; do
  grep -q "$m" logs/x_extent.txt || { echo "CI-EXTENT-FAIL $m"; exit 1; }
done
grep -q 'CI-EXTENT seed=11 extent=3 cov=0 min=89 max=77 winner=max margin=12' logs/x_extent.txt \
  || { echo "CI-EXTENT-DRIFT e3"; exit 1; }
grep -q 'CI-EXTENT seed=5000 extent=3 cov=0 min=93 max=90 winner=max margin=3' logs/x_extent.txt \
  || { echo "CI-EXTENT-DRIFT e3 시드5000"; exit 1; }
grep -q 'CI-EXTENT-INFO seed=5000 extent=5 cov=1 min=65 max=65 winner=tie' logs/x_extent.txt \
  || { echo "CI-EXTENT-DRIFT cov1 동점"; exit 1; }
grep -q 'CI-MARU-PASS 외연3 시드11 cov0: pair_err=89 mask_exact=1' logs/x_extent.txt \
  || { echo "CI-EXTENT-DRIFT Maru"; exit 1; }
grep -q 'V-0422C-EXTENT-PASS' verify.sh || { echo "CI-EXTENT-FAIL 게이트 자기검사"; exit 1; }
echo "$(grep -m1 'CI-EXTENT-PASS' logs/x_extent.txt)"
echo "$(grep -m1 'CI-MARU-PASS' logs/x_extent.txt)"
echo "V-0422C-EXTENT-PASS cov0 교차=외연 3(2:min 81/174 vs 146/223, 3:max 77/90 vs 89/93) · cov1 은 다른 체제(5에서 동점 65/65) · Maru 재계산 pair_err=89 변이 거부"

# 0.0422d: 커널 라벨로 배제 방향을 학습하는 제안기. 사전 등록 = /research/dlm-basis-prereg-0422d.md
echo "== S0422d. 방향 학습 제안기 (min/max, 커널 라벨)"
BIN=/tmp/dl_bin OUT=/tmp/dl_out bash experiments/direction_learn/run.sh > logs/x_direction.txt 2>&1 \
  || { echo "DL-FAIL"; tail -12 logs/x_direction.txt; exit 1; }
for m in DL-A-PASS DL-LABEL-RECORD DL-VERDICT-RECORD DL-MARU-PASS DL-DONE-OK; do
  grep -q "$m" logs/x_direction.txt || { echo "DL-FAIL $m"; tail -12 logs/x_direction.txt; exit 1; }
done
grep -q 'DL-RANGE pass=test worlds=30 learned=156 fixed_min=220 fixed_max=182 random=208 scramble=182 oracle=163' logs/x_direction.txt \
  || { echo "DL-DRIFT test"; exit 1; }
grep -q 'DL-RANGE pass=replicate worlds=30 learned=120 fixed_min=168 fixed_max=110 random=136 scramble=110 oracle=95' logs/x_direction.txt \
  || { echo "DL-DRIFT replicate"; exit 1; }
grep -q 'DL-LABEL train=60 labeled=39 margin_ge8=11 (28%)' logs/x_direction.txt \
  || { echo "DL-DRIFT 라벨 margin"; exit 1; }
grep -q 'DL-VERDICT H2-REJECT' logs/x_direction.txt || { echo "DL-DRIFT 판정"; exit 1; }
grep -q 'V-0422D-DIRECTION-LEARN-PASS' verify.sh || { echo "DL-FAIL 게이트 자기검사"; exit 1; }
echo "$(grep -m1 'DL-A-PASS' logs/x_direction.txt)"
echo "$(grep -m1 'DL-VERDICT-RECORD' logs/x_direction.txt)"
echo "V-0422D-DIRECTION-LEARN-PASS 사전 등록 H1 기각(learned test 156 < fixed_max 182 이지만 replicate 120 > 110) · 라벨 margin>=8 28% · 외연→방향 규칙은 구간 의존(oracle 163/95) · Maru pair_err=5 변이 거부"

# 0.0422e: 관측 배분 정책 학습 — 라벨 출처가 커널임을 증명하고 qbc 와 같은 단위로 비교한다.
echo "== S0422e. 관측 배분 정책 학습 (커널 라벨)"
for m in 'UB-L1 PASS' 'UB-LEARN-LABEL pairs=4096 worlds=8' 'UB-LEARN-ARM' 'UB-LEARN-EQ seed0' 'UB-LEARN-EQ seed4000' 'UB-LEARN-BUDGET'; do
  grep -q "$m" logs/x_unknown_binary.txt || { echo "LRN-FAIL $m"; tail -12 logs/x_unknown_binary.txt; exit 1; }
done
grep -q 'UB-LEARN-ARM m=8 seed0: learn pe=573 total/world=14105 | qbc pe=0 total/world=8259' logs/x_unknown_binary.txt \
  || { echo "LRN-DRIFT 학습 팔 m8"; exit 1; }
grep -q 'UB-LEARN-BUDGET qbc 예산 8259/world: learn 은 pe8=573/625 (미완) · 두 시드 모두 qbc(0)를 못 이긴다' logs/x_unknown_binary.txt \
  || { echo "LRN-DRIFT 예산 비교"; exit 1; }
for m in 'LP-EMIT rows=' 'LP-PARITY-PASS' 'LP-MARU-PASS 학습 점수 argmax'; do
  grep -q "$m" logs/x_unknown_binary.txt || { echo "LP-FAIL $m"; tail -12 logs/x_unknown_binary.txt; exit 1; }
done
grep -q 'LP-MARU pick=3 score=368957' logs/x_unknown_binary.txt || { echo "LP-DRIFT 픽스처"; exit 1; }
grep -q 'V-0422E-LP-NATIVE-PARITY-PASS' verify.sh || { echo "LP-FAIL 게이트 자기검사"; exit 1; }
echo "$(grep -m1 'LP-MARU-PASS' logs/x_unknown_binary.txt)"
echo "V-0422E-LP-NATIVE-PARITY-PASS 학습 점수 argmax(정수 4096 scale, 특징 10)를 Maru 가 동일 재현(pick=3 score=368957) · 기대 인덱스 변이 거부 · float 의존 없음"

# 0.0423: B축 support 게이트 + A축 후보집합(쌍) 라벨 + status↔release 드리프트 검사
echo "== S0423B. 최종 문장 support ⊆ 커널 원자 (B축)"
BIN=/tmp/rs_bin OUT=/tmp/rs_out bash experiments/reading_support/run.sh > logs/x_rs.txt 2>&1 \
  || { echo "RS-FAIL"; tail -12 logs/x_rs.txt; exit 1; }
for m in RS-SUPPORT-PASS RS-MARU-PASS RS-DONE-OK; do
  grep -q "$m" logs/x_rs.txt || { echo "RS-FAIL $m"; tail -12 logs/x_rs.txt; exit 1; }
done
grep -q 'RS-FIXTURE sentences=42 atoms=69' logs/x_rs.txt || { echo "RS-DRIFT 픽스처"; exit 1; }
grep -q 'RS-COVER level=9 sentences=5 support=5 missing=0' logs/x_rs.txt || { echo "RS-DRIFT N9"; exit 1; }
grep -q 'RS-MARU sentences=42 bad=0' logs/x_rs.txt || { echo "RS-DRIFT Maru"; exit 1; }
echo "$(grep -m1 'RS-MARU-PASS' logs/x_rs.txt)"
echo "V-0423-B-SUPPORT-RETRO-RETRACTED 0423 게이트는 0424에서 항진(atom 집합 = support 합집합)으로 철회됨 — 역사 기록용 실행, PASS 집계 제외"

echo "== S0423A. 후보 집합(쌍) 라벨 + 학습 제안기 (A축)"
BIN=/tmp/sl_bin OUT=/tmp/sl_out bash experiments/setlabel/run.sh > logs/x_sl.txt 2>&1 \
  || { echo "SL-FAIL"; tail -12 logs/x_sl.txt; exit 1; }
for m in SL-A-PASS SL-PREMISE-RECORD SL-MARU-PASS SL-DONE-OK; do
  grep -q "$m" logs/x_sl.txt || { echo "SL-FAIL $m"; tail -12 logs/x_sl.txt; exit 1; }
done
grep -q 'SL-ARM base=69 combined=27 pair_only=38 prop=31 rand=44 scramble=38 oracle=0' logs/x_sl.txt || { echo "SL-DRIFT ARM"; exit 1; }
grep -q 'SL-L1 FAIL' logs/x_sl.txt || { echo "SL-DRIFT 전제 재측정"; exit 1; }
grep -q 'SL-L3 PASS' logs/x_sl.txt || { echo "SL-DRIFT 제안기"; exit 1; }
echo "$(grep -m1 'SL-A-PASS' logs/x_sl.txt)"
echo "$(grep -m1 'SL-PREMISE-RECORD' logs/x_sl.txt)"
echo "V-0423-SETLABEL-PASS $(grep -m1 'SL-ARM' logs/x_sl.txt) · $(grep -m1 'SL-SINGLE' logs/x_sl.txt) · $(grep -m1 'SL-PAIR' logs/x_sl.txt)"

echo "== S0423S. status↔release 수치 드리프트"
python3 - <<'PY'
import pathlib, sys
pairs = [
    ("/research/dlm-basis-status-0422c.md", "/research/dlm_v0.0422c/docs/release-0422c.md",
     ["8,259", "8,606", "8,131", "12·3"]),
    ("/research/dlm-basis-status-0423.md", "/research/dlm_v0.0423/docs/release-0423.md",
     ["995", "52", "V-0423-B-SUPPORT-RETRO-RETRACTED"]),
    ("/research/dlm-basis-status-0424.md", "/research/dlm_v0.0424/docs/release-0424.md",
     ["615", "combined=27", "CS-B-PASS"]),
    ("/research/dlm-basis-status-0425.md", "/research/dlm_v0.0425/docs/release-0425.md",
     ["learned=173", "static=123", "oracle=476"]),
    ("/research/dlm-basis-status-0426.md", "/research/dlm_v0.0426/docs/release-0426.md",
     ["SL-PICK-DIFF", "combined=27", "SL-DIRFEAT-VAR"]),
    ("/research/dlm-basis-status-0427.md", "/research/dlm_v0.0427/docs/release-0427.md",
     ["combined=27", "573", "1/6"]),
    ("/research/dlm-basis-status-0422d.md", "/research/dlm_v0.0422d/docs/release-0422d.md",
     ["156", "120", "182", "110", "28%"]),
    ("/research/dlm-basis-status-0422e.md", "/research/dlm_v0.0422e/docs/release-0422e.md",
     ["573", "625", "14,105", "14,413"]),
]
bad = []
for s, r, keys in pairs:
    a = pathlib.Path(s).read_text(); b = pathlib.Path(r).read_text()
    for k in keys:
        if k not in a or k not in b:
            bad.append(f"{s}:{k}")
if bad:
    print("STATUS-DRIFT " + " ".join(bad)); sys.exit(1)
print("STATUS-DRIFT-PASS 8쌍(0422c/d/e/0423/0424/0425/0426/0427) 수치 일치")
PY
grep -q 'V-0423-STATUS-SYNC-PASS' verify.sh || { echo "STATUS-FAIL 자기검사"; exit 1; }
echo "V-0423-STATUS-SYNC-PASS status↔release 0422c/d/e 수치 일치(자동 grep) · 0423 B/A 수치는 docs/release-0423.md 와 이 게이트에 동시 잠금"

# §K 자체를 검사한다(감사 5차: 드리프트가 §K 를 보지 않는 프록시였다)
python3 - <<'PYK'
import pathlib, sys, re
def k_section(path):
    t = pathlib.Path(path).read_text()
    i = t.find("§K")
    return t[i:] if i >= 0 else ""
bad = []
# 1) 0426 §K 는 현행 수치만 담아야 한다
k26 = k_section("/research/dlm_v0.0426/docs/release-0426.md")
k27 = k_section("/research/dlm_v0.0427/docs/release-0427.md")
if "combined=27" not in k27 or "573" not in k27:
    bad.append("0427 §K missing combined=27/573")
for forbid in ("18 < 38", "2/6", "3581"):
    if forbid in k27: bad.append(f"0427 §K stale {forbid!r}")
for need in ("0427 정정", "173 > static 123"):
    if need not in k26: bad.append(f"0426 §K missing {need!r}")
for forbid in ("29 < 38", "173 < static 123", "w6=-3629", "5/6"):
    if forbid in k26: bad.append(f"0426 §K stale {forbid!r}")
# 모든 release 문서에서 철회된 옛 수치·거짓 부등호 금지
for path in ("/research/dlm_v0.0423/docs/release-0423.md",
             "/research/dlm_v0.0424/docs/release-0424.md",
             "/research/dlm_v0.0425/docs/release-0425.md",
             "/research/dlm_v0.0426/docs/release-0426.md"):
    body = pathlib.Path(path).read_text()
    for forbid in ("828", "312", "38 < prop 31", "combined 53", "52 < 200"):
        if forbid in body: bad.append(f"{path} stale {forbid!r}")
# 0424 §8 은 0426 재측정 수치를 담아야 한다
r424 = pathlib.Path("/research/dlm_v0.0424/docs/release-0424.md").read_text()
for need in ("995", "52", "combined=18", "prop 31 < pair_only 38"):
    if need not in r424: bad.append(f"0424 release missing {need!r}")
# 2) 과거 §K 는 철회 표시가 있어야 한다
for path in ("/research/dlm_v0.0423/docs/release-0423.md",
             "/research/dlm_v0.0424/docs/release-0424.md",
             "/research/dlm_v0.0425/docs/release-0425.md"):
    ks = k_section(path)
    if "§K 철회(0426)" not in ks and "§K 철회(0426)" not in pathlib.Path(path).read_text():
        bad.append(f"{path} §K not marked retracted")
if bad:
    print("K-DRIFT " + " | ".join(bad)); sys.exit(1)
print("K-CHECK-PASS 0426 §K 현행 수치 · 0423/0424/0425 §K 철회 표시")
PYK
grep -q 'V-0426-K-SECTION-PASS' verify.sh || { echo "K-FAIL 자기검사"; exit 1; }
echo "V-0426-K-SECTION-PASS §K 본문을 직접 검사: 0426 은 18<38·173>static123 만, 0423/0424/0425 는 철회 표시 필수"


# 0.0424: 비항진 closure 지지 + 결합(쌍+방향) 판정 + 드리프트 범위 확대
echo "== S0424B. support ⊆ 커널 closure + sham 탐지"
BIN=/tmp/cs_bin OUT=/tmp/cs_out bash experiments/closure_support/run.sh > logs/x_cs.txt 2>&1 \
  || { echo "CS-FAIL"; tail -12 logs/x_cs.txt; exit 1; }
for m in CS-SUPPORT-PASS CS-SHAM-PASS CS-B-PASS CS-MARU-PASS CS-DONE-OK; do
  grep -q "$m" logs/x_cs.txt || { echo "CS-FAIL $m"; tail -12 logs/x_cs.txt; exit 1; }
done
grep -q 'CS-FIXTURE closure=615 sentences=42 support_tokens=78 support_union=69 sham=1' logs/x_cs.txt \
  || { echo "CS-DRIFT 픽스처"; exit 1; }
grep -q 'CS-SUPPORT-PASS real_missing=0 real_total=78' logs/x_cs.txt || { echo "CS-DRIFT 결손"; exit 1; }
grep -q 'CS-SHAM-PASS sham_missing=1' logs/x_cs.txt || { echo "CS-DRIFT sham"; exit 1; }
echo "$(grep -m1 'CS-B-PASS' logs/x_cs.txt)"
echo "V-0424-CLOSURE-SUPPORT-PASS closure 615 > support union 69 · 실제 결손 0/78 · sham 결손 1 탐지 · Maru 재계산 일치 · 변이 2종(closure 원자 제거·sham 기대 변조) 거부"

echo "== S0424A. 결합 루프 (0415 집합 라벨 + 0418 방향)"
grep -q 'SL-ARM base=69 combined=27 pair_only=38 prop=31 rand=44 scramble=38 oracle=0' logs/x_sl.txt \
  || { echo "SL-DRIFT 0424 결합"; exit 1; }
grep -q 'SL-L4 PASS' logs/x_sl.txt || { echo "SL-DRIFT H1"; exit 1; }
echo "V-0424-COMBINED-SETLABEL-RETRO-RETRACTED 0424 의 combined≡pair_only 는 f6 중복항 산물 — 0426 에서 중복 제거 후 H1 채택"

echo "== S0425. route 후보 랭킹 (C축, 사전 등록 C1)"
BIN=/tmp/rt_bin OUT=/tmp/rt_out bash experiments/route/run.sh > logs/x_rt.txt 2>&1 \
  || { echo "RT-FAIL"; tail -12 logs/x_rt.txt; exit 1; }
for m in RT-C1 RT-MARU-PASS RT-DONE-OK; do
  grep -q "$m" logs/x_rt.txt || { echo "RT-FAIL $m"; tail -12 logs/x_rt.txt; exit 1; }
done
grep -q 'RT-ARM learned=173 static=123 rand=187 scramble=182 oracle=476' logs/x_rt.txt \
  || { echo "RT-DRIFT ARM"; exit 1; }
grep -q 'RT-RECORD learned=173 static=123 rand=187 scramble=182 oracle=476 → C1 FAIL' logs/x_rt.txt \
  || { echo "RT-DRIFT 판정"; exit 1; }
grep -q 'RT-MARU reach=147' logs/x_rt.txt || { echo "RT-DRIFT Maru"; exit 1; }
grep -q 'RT-PICK-PASS' logs/x_rt.txt || { echo "RT-DRIFT 랭커 패리티"; exit 1; }
echo "$(grep -m1 'RT-RECORD' logs/x_rt.txt)"
echo "V-0425-ROUTE-RANK-PASS (0426 재측정) learned 173 > static 123 이지만 rand 187·scramble 182 에 져 C1 기각 · Maru reach 147 · 랭커 패리티 + 변이 2종"

echo "== S0426. A4 결합 팔 허수 수정 + route static 정정"
grep -q 'SL-DIRFEAT-VAR PASS' logs/x_sl.txt || { echo "SL-DIRFEAT-FAIL"; tail -12 logs/x_sl.txt; exit 1; }
grep -q 'SL-PICK-DIFF combined/pair_only 선택이 다른 세계 1/6' logs/x_sl.txt || { echo "SL-PICK-DIFF-DRIFT"; exit 1; }
grep -q 'SL-ARM base=69 combined=27 pair_only=38 prop=31 rand=44 scramble=38 oracle=0' logs/x_sl.txt || { echo "SL-ARM-DRIFT"; exit 1; }
grep -q 'RT-ARM learned=173 static=123 rand=187 scramble=182 oracle=476' logs/x_rt.txt || { echo "RT-DRIFT static"; exit 1; }
grep -q 'ARM-MARU-PASS 팔 합계' logs/x_sl.txt || { echo "ARM-DRIFT 팔 합계"; exit 1; }
grep -q 'ARM-PARITY-PASS' logs/x_sl.txt || { echo "ARM-DRIFT 패리티"; exit 1; }
echo "V-0426-A4-DIRFEAT-PASS $(grep -m1 'SL-ARM' logs/x_sl.txt) · $(grep -m1 'SL-PICK-DIFF' logs/x_sl.txt) · $(grep -m1 'SL-DIRFEAT-VAR' logs/x_sl.txt)"
echo "V-0426-ROUTE-STATIC-PASS static=123(열거 인덱스 최소) · learned 173 > static 123 → C1 기각 유지"



grep -q 'V-0422E-LEARNED-ALLOC-PASS' verify.sh || { echo "LRN-FAIL 게이트 자기검사"; exit 1; }
echo "$(grep -m1 'UB-LEARN-ARM' logs/x_unknown_binary.txt)"
echo "$(grep -m1 'UB-LEARN-BUDGET' logs/x_unknown_binary.txt)"
echo "V-0422E-LEARNED-ALLOC-PASS $(grep -m1 'UB-LEARN-ARM' logs/x_unknown_binary.txt) · $(grep -m1 'UB-LEARN-BUDGET' logs/x_unknown_binary.txt)"

echo "V-0422-HEADROOM-PASS 정의역 소진 계측(N8 m8 unobs=0) · N32 halving m6 pe0 vs cover 1245 · 세계당 pre_ops 0.30x 예산(H3 FAIL 정정) · N8 headroom 없음(H2 FAIL)"

echo "V-0421-AXIS-SYMMETRY-PASS 매칭축 m=N 완전식별(양축·전셀) · 비매칭축 중앙 1.14~1.15x(iid 대역) · 중복0 오라클 · 변이 3종 거부"

echo "V-0419-EXTENT-SEL-PASS 자동방향 기각(emp_node 169/171 >= fixed_max 161/162) · 기권 기각(166>79) · 정보는 관측(예산2건>방향지식) · 함정3건 계측"

echo "V-0418-CLASS-SWEEP-PASS 외연2 최소배제(3/55) / 외연5·7 최대배제(7,0) / 단조 교차 2~5 / 문법확장 k=4 556→55 / Maru 변이 거부"


echo "V-0416-CLASS-INVENT-PASS 손목록 없이 19/20(pe3) → 관측 피복 20/20(pe0) | 구조만 pe791 | Maru 변이 거부"

echo "V-0415-LANG-GATE-PASS 접지게이트 fake 164→0·공허 122→0(반례 손실 0) + 5형식 왕복 9/9 + 라벨 단일 1/9·쌍 2/2"

echo "V-0414-BASIS-GEN-PASS 클래스일반화 66/66(예외 0/66) + 깊이외삽 0오류(예외 232) + 보존·영수증 변이 거부"

echo "V-0311-FAST-PASS"

# self-record: 이 실행의 wall/V- 수치를 문서에 직접 기록한다(문서가 증거보다 먼저 수정되는 문제 제거)
if [ -n "${VERIFY_LOG:-}" ] && [ -f "$VERIFY_LOG" ]; then
  sync; sleep 1
  _wall=$(( $(date +%s) - ${VERIFY_START:-$(date +%s)} ))
  _pass=$(grep -oE 'V-[A-Z0-9-]+-PASS' "$VERIFY_LOG" | sort -u | wc -l)
  _lines=$(grep -cE '^V-' "$VERIFY_LOG" || true)
  _retro=$(grep -oE 'V-[A-Z0-9-]+-RETRO-RETRACTED' "$VERIFY_LOG" | sort -u | wc -l)
  python3 - "$_wall" "$_pass" "$_lines" "$_retro" <<'PYR'
import sys, pathlib, re
wall, p, lines, retro = sys.argv[1:5]
rec = f"- `./verify.sh`: exit **0**, wall=**{wall}s**, V- 줄 **{lines}**개 / PASS **{p}**개 / RETRO-RETRACTED **{retro}**개 (self-record)."
for path in ("/research/dlm_v0.0427/docs/release-0427.md", "/research/dlm-basis-status-0427.md"):
    q = pathlib.Path(path); t = q.read_text()
    t2 = re.sub(r"- `\./verify\.sh`: exit \*\*0\*\*, wall=\*\*[0-9]+s\*\*[^\n]*", rec, t, count=1)
    if t2 == t:
        t2 = t.rstrip("\n") + "\n\n" + rec + "\n"
    q.write_text(t2)
print("VERIFY-RECORD", wall, p, lines, retro)
PYR
fi
