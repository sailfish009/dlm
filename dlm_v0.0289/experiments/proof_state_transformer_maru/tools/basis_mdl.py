#!/usr/bin/env python3
"""기저공리 실험 3 (0.0274): EML 부품 이식 — 부분집합 획득 + MDL + 재사용 승격 + 잔차 누적.

0273 진단(점별 신호로는 합성 불가)에 대한 처방. EML 원본에서 가져온 기계:
  lisp_core.py:231-305 search()   k=1..3 부분집합 열거 + complexity_penalty + 최소 k 우선
  lisp_core.py:196-227 _cv_score  fold 일반화로 선택 (여기서는 월드 2-fold)
  lisp_core.py:298-305 soft acceptance  부분 이득 허용, 이득 0이면 정지
  lisp_core.py:309+    learn()    잔차(아직 설명 안 된 월드)만 다시 적합
  facade.py:132-190    promote  재사용(≥2 월드)될 때만 기저로 승격
  facade.py:81-95      prior    승격된 B가 다음 사이클의 prior (B∩pool로 주입)

주의 (측정으로 확인된 경계):
  - 이 fixture의 사슬은 길이 3 → k=1,2 모두 이득 0. 획득은 k≤3 열거여야 출발한다.
  - 성장/인식 판정 통일: 이득·인식 모두 정확 폐포(close). greedy 근사 없음.
  - 논리적 채택은 커널(여기서는 정확 폐포 == 목표 비트)이 결정하고, 점수는 후보 순서만 정한다.

동일 fixture·동일 시드(11)·동일 생성 순서로 0272 기준과 직접 비교한다.
팔: A=0272 grow (기준), B=MDL+CV 획득, C=MDL+CV+재사용 승격, D=MDL 획득 CV 없음 (통제).
"""
import itertools, random, statistics as st
from collections import defaultdict
import basis_exp as base

close, gbits, factor = base.close, base.gbits, base.factor
build_worlds, minimize, recognize = base.build_worlds, base.minimize, base.recognize

MAX_K = 3          # EML max_k=3. 사슬 길이 3 → k=3 필수 (k≤2는 이득 0, 측정 확인)
LAM = 0.1          # complexity_penalty: score = gain − LAM*(|S| + |S\B|)
REUSE_MIN = 2      # promote: ≥2 월드에서 이득에 기여한 규칙만 승격
MAX_CYCLES = 40


def bits_of(w, rules, extra):
    ids = [r for r in w['pool'] if r in extra]
    return gbits(w['goals'], close(w['mask'], rules, w['theory'] + ids)) & w['target']


def acquire(train, rules, goals, lam=LAM, max_k=MAX_K, cv=True):
    """잔차 누적 루프. 매 사이클: 아직 설명 안 된 월드만 대상으로 부분집합 후보를
    열거하고, 전역 이득 − 복잡도 벌점으로 하나를 선택한다. 반환: (workingB, support, log)."""
    B, support, log = [], defaultdict(set), []
    poolset = {i: set(w['pool']) for i, w in enumerate(train)}
    for cycle in range(MAX_CYCLES):
        basebits = {i: bits_of(w, rules, B) for i, w in enumerate(train)}
        residual = [i for i, w in enumerate(train)
                    if factor(w, rules, goals, [r for r in w['pool'] if r in B], w['target'])[0] is None]
        if not residual:
            log.append((cycle, 'done', None, 0, 0.0)); break
        # 후보: 잔차 월드 풀의 k≤max_k 부분집합, exact identity(정렬 튜플)로 dedup
        cands = set()
        for i in residual:
            p = sorted(train[i]['pool'])
            for k in range(1, max_k + 1):
                cands.update(itertools.combinations(p, k))
        # 2-fold 월드 CV. EML _cv_score 폴백 규칙(n < n_folds*3)을 그대로 이식:
        # 잔차 < 6이면 전체로 점수화, 검증 생략 (소표본에서 fold 분할은 신호를 죽인다)
        use_cv = cv and len(residual) >= 6
        foldA = [i for j, i in enumerate(residual) if j % 2 == 0]
        foldB = [i for j, i in enumerate(residual) if j % 2 == 1]
        best = None
        for S in cands:
            gainA = gainB = 0; hit = []
            for i in residual:
                if not set(S) <= poolset[i]: continue
                w = train[i]
                after = gbits(w['goals'], close(w['mask'], rules,
                              w['theory'] + [r for r in w['pool'] if r in B] + list(S))) & w['target']
                new = bin(after & ~basebits[i]).count('1')
                if new == 0: continue
                hit.append(i)
                if not use_cv or i in foldA: gainA += new
                if not use_cv or i in foldB: gainB += new
            if gainA == 0 or (use_cv and gainB == 0): continue   # soft acceptance: 이득 0 배제
            score = gainA - lam * (len(S) + len([r for r in S if r not in B]))
            if score <= 0: continue
            key = (score, -len(S), tuple(-r for r in S))          # 최소 k 우선, 결정적 타이브레이크
            if best is None or key > best[0]:
                best = (key, S, gainA + gainB if use_cv else gainA, score, hit)
        if best is None:
            log.append((cycle, 'no-positive-gain', None, len(residual), 0.0)); break
        _, S, gain, score, hit = best
        for r in S:
            if r not in B: B.append(r)
            support[r].update(hit)
        log.append((cycle, 'acquire', S, gain, score))
    return B, support, log


def promote(B, support, reuse_min=REUSE_MIN):
    return [r for r in B if len(support[r]) >= reuse_min]


def arms(tr, rules, goals):
    """같은 월드에서 네 팔. A: 0272 기준, B: MDL+CV(필터 없음), C: MDL+CV+재사용 승격,
    D: MDL 획득 CV 없음(통제: 잡음 억제가 CV에서 오는지 부분집합 열거에서 오는지 분리)."""
    A = minimize(tr, rules, goals, base.grow(tr, rules, goals))
    wB, support, log = acquire(tr, rules, goals)
    Braw = minimize(tr, rules, goals, wB)
    C = minimize(tr, rules, goals, promote(wB, support))
    wD, _, _ = acquire(tr, rules, goals, cv=False)
    D = minimize(tr, rules, goals, wD)
    return A, Braw, C, D, log


def report(tag, B, ho, rules, goals, shared):
    ok, sizes, _ = recognize(ho, rules, goals, B)
    rec = len(set(B) & set(shared)); nz = len(set(B) - set(shared))
    print(f"{tag} |B|={len(B):2d} recovered={rec}/8 noise={nz:2d} "
          f"held_recognized={ok:2d}/20 |S|mean={st.mean(sizes) if sizes else 0:.2f}")
    return ok, nz


def main():
    rnd = random.Random(11)
    chain_a = [(1,[0]),(2,[1]),(3,[2])]
    chain_b = [(5,[4]),(6,[5]),(7,[6])]
    bridges = [(4,[3]),(0,[7])]
    shared = {100+i: r for i, r in enumerate(chain_a + chain_b + bridges)}
    shortcut = 900
    noise = {200+i: r for i, r in enumerate(
        [(1,[5]),(2,[6]),(9,[8]),(10,[9]),(11,[10]),(5,[1]),(6,[2]),(8,[9]),
         (9,[10]),(10,[11]),(2,[8]),(6,[9]),(9,[1]),(10,[5]),(11,[6]),(1,[9]),
         (5,[10]),(2,[10]),(6,[11]),(9,[2]),(10,[1]),(11,[5]),(1,[2]),(5,[6]),
         (8,[1]),(9,[5]),(10,[6]),(11,[2]),(2,[5]),(6,[1]),(8,[10]),(9,[11])])}
    rules = {**shared, shortcut: (12, [3]), **noise}
    goals = [3, 7]
    noise_pool = sorted(noise)

    print("== 출발 가능성 (0273 실패 1: 단일 규칙 이득 0)")
    m0 = (1 << 0) | (1 << 4)
    gains = []
    for k in (1, 2, 3):
        g = max(bin(gbits(goals, close(m0, rules, list(S)))).count('1')
                for S in itertools.combinations(sorted(shared), k))
        gains.append(f"k={k}:{g}")
    print("SUBSET-GAIN " + " ".join(gains) + " (마스크 {0,4}, 정확 폐포, 공유 규칙만)")

    print("== 성장 곡선: A=0272 기준 / B=MDL 획득 / C=MDL+재사용 승격")
    for n in (4, 8, 16, 32):
        tr = build_worlds(rnd, rules, goals, shared, n, noise_pool)
        ho = build_worlds(rnd, rules, goals, shared, 20, noise_pool)
        A, Braw, C, D, log = arms(tr, rules, goals)
        report(f"GROWTH n={n:2d} A", A, ho, rules, goals, shared)
        report(f"GROWTH n={n:2d} B", Braw, ho, rules, goals, shared)
        report(f"GROWTH n={n:2d} C", C, ho, rules, goals, shared)
        report(f"GROWTH n={n:2d} D", D, ho, rules, goals, shared)
        acq = [e for e in log if e[1] == 'acquire']
        halt = log[-1][1] if log else 'empty'
        oktB, _, _ = recognize(tr, rules, goals, Braw)
        oktC, _, _ = recognize(tr, rules, goals, C)
        print(f"CYCLES n={n:2d} acquisitions={len(acq)} halt={halt} "
              f"train_covered B={oktB}/{n} C={oktC}/{n}")

    print("== held-out 인식: in-span vs out-of-span (abstain)")
    tr = build_worlds(rnd, rules, goals, shared, 32, noise_pool)
    A, Braw, C, D, log = arms(tr, rules, goals)
    hi = build_worlds(rnd, rules, goals, shared, 50, noise_pool)
    ho = build_worlds(rnd, rules, goals, shared, 50, noise_pool, shortcut=shortcut)
    for tag, B in (('A', A), ('B', Braw), ('C', C), ('D', D)):
        oki, si, _ = recognize(hi, rules, goals, B)
        oko, so, _ = recognize(ho, rules, base.GOALS_SPAN, B)
        okt, _, _ = recognize(tr, rules, goals, B)
        acq = [e for e in log if e[1] == 'acquire']
        halt = log[-1][1] if log else 'empty'
        print(f"IN-SPAN  {tag} recognized={oki}/50 |S|mean={st.mean(si) if si else 0:.2f}")
        print(f"OUT-SPAN {tag} recognized={oko}/50 (낮아야 정상 = abstain)")
        print(f"BASIS    {tag} recovered={len(set(B)&set(shared))}/8 |B|={len(B)} "
              f"noise={len(set(B)-set(shared))} train_covered={okt}/32")
        if tag in ('B', 'C'):
            print(f"CYCLES   {tag} acquisitions={len(acq)} halt={halt}")

if __name__ == '__main__':
    main()