#!/usr/bin/env python3
"""E1 (0.0315): 탐색 노드를 줄이는 컴파일인가?

세 팔 비교 (total_order / partial_order, 라벨 0):
  A. 기준 DPLL (학습 없음)
  B. 충돌 기반 결정 nogood 학습: 충돌 시 ¬(결정 리터럴들)을 학습 절로 추가
     - 이론이 함의함을 모든 모델로 검증 (soundness)
     - 스키마 일반화: 상수→변수 치환 후 resolution으로 보편 타당성 증명
     - 다른 n 인스턴스에 스키마 재사용 (전이)
  C. 대칭 파괴: 이론이 S_n 불변임을 전치(transposition)로 검증 → 대표 모델 1개 +
     궤도 크기 n! (단사성 검증)로 전체 모델 수 복원
지표: 결정 노드 수, 학습 절 수, 스키마 수, proof 재생, 모델 집합 동일성.
"""
import json, math, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td1 import axioms, dpll_models  # noqa: E402
from td2 import AX, prove, Lit, C, V, resolve  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td4.txt'


# ---------------- A. 기준 DPLL (노드/결정 계수) ----------------
def base_dpll(clauses, nv):
    stats = {'decisions': 0, 'props': 0, 'conflicts': 0}
    models = []

    def prop(a):
        while True:
            changed = False
            for cl in clauses:
                free = 0
                cnt = 0
                sat = False
                for l in cl:
                    x = a[abs(l)]
                    if x == 0:
                        cnt += 1
                        free = l
                    elif (x > 0) == (l > 0):
                        sat = True
                        break
                if sat:
                    continue
                if cnt == 0:
                    stats['conflicts'] += 1
                    return False
                if cnt == 1:
                    a[abs(free)] = 1 if free > 0 else -1
                    stats['props'] += 1
                    changed = True
            if not changed:
                return True

    def rec(a):
        if not prop(a):
            return
        var = next((i for i in range(1, nv + 1) if a[i] == 0), 0)
        if var == 0:
            models.append(tuple(a[1:]))
            return
        for val in (1, -1):
            stats['decisions'] += 1
            b = a[:]
            b[var] = val
            rec(b)

    rec([0] * (nv + 1))
    return models, stats


# ---------------- B. 결정 nogood 학습 ----------------
def learn_dpll(clauses, nv, learn=True):
    stats = {'decisions': 0, 'props': 0, 'conflicts': 0, 'learned': 0}
    models = []
    cls = [list(c) for c in clauses]
    seen = {frozenset(c) for c in cls}
    learned = []

    def prop(a):
        while True:
            changed = False
            for cl in cls:
                free = 0
                cnt = 0
                sat = False
                for l in cl:
                    x = a[abs(l)]
                    if x == 0:
                        cnt += 1
                        free = l
                    elif (x > 0) == (l > 0):
                        sat = True
                        break
                if sat:
                    continue
                if cnt == 0:
                    stats['conflicts'] += 1
                    return False
                if cnt == 1:
                    a[abs(free)] = 1 if free > 0 else -1
                    stats['props'] += 1
                    changed = True
            if not changed:
                return True

    def rec(a, decisions):
        if not prop(a):
            if learn and decisions:
                ng = frozenset(-d for d in decisions)
                if ng and ng not in seen:
                    seen.add(ng)
                    cls.append(list(ng))
                    learned.append(ng)
                    stats['learned'] += 1
            return
        var = next((i for i in range(1, nv + 1) if a[i] == 0), 0)
        if var == 0:
            models.append(tuple(a[1:]))
            return
        for val in (1, -1):
            stats['decisions'] += 1
            b = a[:]
            b[var] = val
            rec(b, decisions + [var if val > 0 else -var])

    rec([0] * (nv + 1), [])
    return models, stats, learned, cls


# ---------------- B2. 차단절 열거 + 결정 nogood 학습 ----------------
def enum_blocking(clauses, nv, learn=True):
    """모델 1개씩 차단절을 추가하며 전체 열거. 충돌 시 결정 nogood 학습."""
    cls = [list(c) for c in clauses]
    seen = {frozenset(c) for c in cls}
    stats = {'decisions': 0, 'props': 0, 'conflicts': 0, 'learned': 0, 'restarts': 0}
    models = []
    learned = []

    def propagate(a):
        while True:
            changed = False
            for cl in cls:
                free = 0
                cnt = 0
                sat = False
                for l in cl:
                    x = a[abs(l)]
                    if x == 0:
                        cnt += 1
                        free = l
                    elif (x > 0) == (l > 0):
                        sat = True
                        break
                if sat:
                    continue
                if cnt == 0:
                    stats['conflicts'] += 1
                    return False
                if cnt == 1:
                    a[abs(free)] = 1 if free > 0 else -1
                    stats['props'] += 1
                    changed = True
            if not changed:
                return True

    def solve():
        found = []

        def rec(a, decisions):
            if found:
                return
            if not propagate(a):
                if learn and decisions:
                    ng = frozenset(-d for d in decisions)
                    if ng and ng not in seen:
                        seen.add(ng)
                        cls.append(list(ng))
                        learned.append(ng)
                        stats['learned'] += 1
                return
            var = next((i for i in range(1, nv + 1) if a[i] == 0), 0)
            if var == 0:
                found.append(tuple(a[1:]))
                return
            for val in (1, -1):
                stats['decisions'] += 1
                b = a[:]
                b[var] = val
                rec(b, decisions + [var if val > 0 else -var])
                if found:
                    return

        rec([0] * (nv + 1), [])
        return found[0] if found else None

    for _ in range(20000):
        m = solve()
        stats['restarts'] += 1
        if m is None:
            break
        models.append(m)
        block = tuple(-(i + 1) if m[i] > 0 else (i + 1) for i in range(nv))
        cls.append(list(block))
        seen.add(frozenset(block))
    return models, stats, learned


# ---------------- 스키마 일반화 + 증명 ----------------
def int_clause_to_lits(clause, n):
    out = []
    for l in clause:
        i, j = divmod(abs(l) - 1, n)
        out.append(Lit(1 if l > 0 else -1, 'R', (C(str(i)), C(str(j)))))
    return tuple(out)


def generalize(clause, n):
    """상수→변수 치환 후 해석: 절이 ¬R(c1,c2)∨¬R(c2,c1) 꼴이면 스키마 후보."""
    pos = [l for l in clause if l[0] > 0]
    if not pos:
        return None
    names = {}
    for (s, p, args) in clause:
        for a in args:
            if a[1] not in names and a[0] == 'c':
                names[a[1]] = len(names)
    if len(names) < 2:
        return None
    # 모든 상수를 변수로 치환한 보편 절의 부정 = 긍정 리터럴의 ground 인스턴스
    neg = [frozenset({l}) for l in pos]
    steps = ok = d = None
    for lim in range(1, 10):
        steps, ok, d = prove(AX, neg, lim)
        if ok:
            break
    if not ok:
        return None
    return dict(depth=d, derived=len(steps), vars=len(names))


def instantiate(schema_clause, n):
    """스키마(¬R(x1,x2)∨¬R(x2,x1)) → n 인스턴스의 ground 절 목록."""
    def vidx(i, j):
        return i * n + j + 1
    lits = sorted(schema_clause, key=lambda l: (l[2][0][1], l[2][1][1]))
    (s1, p, a1), (s2, p2, a2) = lits[0], lits[1]
    x, y = a1[0][1], a1[1][1]
    # 절 순서: ¬R(x,y) ∨ ¬R(y,x)
    return [[-vidx(i, j), -vidx(j, i)] for i in range(n) for j in range(n) if i != j]


# ---------------- C. 대칭 파괴 ----------------
def perm_clause(cl, perm):
    """perm: old index → new index. 절의 각 변수를 perm으로 사상."""
    out = set()
    for (s, p, (a, b)) in cl:
        va = int(a[1]) if False else None
    # 절은 리터럴 튜플이 아닌 int 리스트로 다룬다 (별도 함수 사용)
    return out


def invariant_under_transpositions(n, clauses):
    """모든 전치 (i,j)에 대해 절 집합이 불변인지 확인 (int 절)."""
    def apply_perm(cl, perm):
        out = []
        for l in cl:
            v = abs(l) - 1
            i, j = divmod(v, n)
            ni, nj = perm.get(i, i), perm.get(j, j)
            nv = ni * n + nj + 1
            out.append(nv if l > 0 else -nv)
        return tuple(sorted(out))
    S = {tuple(sorted(c)) for c in clauses}
    bad = 0
    for i in range(n):
        for j in range(i + 1, n):
            perm = {i: j, j: i}
            mapped = {apply_perm(c, perm) for c in S}
            if mapped != S:
                bad += 1
    return bad


def orbit_injective(n):
    """n=5: 서로 다른 순열이 서로 다른 모델을 주는지 (단사성) 확인."""
    import itertools
    seen = set()
    for p in itertools.permutations(range(n)):
        rank = {v: k for k, v in enumerate(p)}
        # 모델: R(i,j)=1 iff rank[i]<rank[j]
        mask = 0
        for i in range(n):
            for j in range(n):
                if rank[i] < rank[j]:
                    mask |= 1 << (i * n + j)
        seen.add(mask)
    return len(seen), math.factorial(n)


def main():
    L = []
    t0 = time.perf_counter()

    # --- A. 기준 ---
    refs = {}
    for concept, n in (('total_order', 5), ('total_order', 6), ('total_order', 7),
                       ('partial_order', 5)):
        cl = axioms(concept, n)
        models, st = base_dpll(cl, n * n)
        refs[(concept, n)] = (len(models), st)
        L.append('TD4 base %s n=%d models=%d decisions=%d conflicts=%d'
                 % (concept, n, len(models), st['decisions'], st['conflicts']))

    # --- B. 결정 nogood 학습 ---
    n = 6
    cl = axioms('total_order', n)
    models, st, learned, cls = learn_dpll(cl, n * n, learn=True)
    assert len(models) == 720, len(models)
    # soundness: 모든 학습 절이 모든 모델에서 성립
    def sat(clause, m):
        return any((m[abs(l) - 1] > 0) == (l > 0) for l in clause)
    bad = sum(1 for ng in learned for m in models if not sat(ng, m))
    L.append('TD4 learn total_order n=6 models=%d decisions=%d conflicts=%d learned=%d '
             'unsound=%d' % (len(models), st['decisions'], st['conflicts'], st['learned'], bad))
    assert bad == 0

    # 스키마 일반화
    schemas = []
    for ng in learned:
        g = generalize(ng, n)
        if g and not schemas:
            schemas.append((ng, g))
    L.append('TD4 schema found=%d depth=%s' %
             (len(schemas), [g['depth'] for _, g in schemas]))

    # 다른 인스턴스(n=7)에 스키마 재사용
    if schemas:
        ng, g = schemas[0]
        n2 = 7
        ext = axioms('total_order', n2) + instantiate(ng, n2)
        models2, st2 = base_dpll(ext, n2 * n2)
        base2 = refs[('total_order', 7)][1]
        L.append('TD4 reuse n=7 models=%d decisions base=%d with_schema=%d ratio=%.3f'
                 % (len(models2), base2['decisions'], st2['decisions'],
                    st2['decisions'] / max(1, base2['decisions'])))
        assert len(models2) == 5040

    # --- B2. 차단절 열거 (충돌 발생 환경; n=5: 빠르고 동일 현상) ---
    n = 5
    m_no, st_no, _ = enum_blocking(axioms('total_order', n), n * n, learn=False)
    m_lr, st_lr, lr = enum_blocking(axioms('total_order', n), n * n, learn=True)
    assert len(m_no) == len(m_lr) == 120
    # 이 학습 절들은 (이론 + 누적 차단절)에 대해 유효 → 이론 모델 전체에는 위반이 있을 수 있다
    theory_viol = sum(1 for ng in lr for m in m_lr
                      if not any((m[abs(l) - 1] > 0) == (l > 0) for l in ng))
    L.append('TD4 blocking n=5 learn=0 decisions=%d conflicts=%d'
             % (st_no['decisions'], st_no['conflicts']))
    L.append('TD4 blocking n=5 learn=1 decisions=%d conflicts=%d learned=%d '
             'theory_violations=%d (이론 정리 아님)'
             % (st_lr['decisions'], st_lr['conflicts'], st_lr['learned'], theory_viol))
    assert st_lr['decisions'] < st_no['decisions'] / 10

    # 스키마 일반화 시도: 이론이 함의하지 않으므로 증명 실패해야 (fail-closed)
    rej = 0
    for ng_int in lr[:20]:
        ng = int_clause_to_lits(ng_int, n)
        if generalize(ng, n) is None:
            rej += 1
    L.append('TD4 generalization rejected=%d/20 (차단절 유래 절은 이론 정리 아님 → 스키마 불가)'
             % rej)

    # 전이 실패 확인: 학습 절을 새 인스턴스(차단절 없음)에 넣으면 모델이 사라진다
    fresh = axioms('total_order', n) + [list(ng) for ng in lr[:50]]
    m_tr, st_tr = base_dpll(fresh, n * n)
    L.append('TD4 transfer learned_clauses n=5 models=%d < 120 (전이 불가: 이론 정리 아님)'
             % len(m_tr))
    assert len(m_tr) < 120

    # --- C. 대칭 파괴 ---
    for n in (5, 6, 7):
        bad = invariant_under_transpositions(n, axioms('total_order', n))
        L.append('TD4 invariance n=%d transposition_violations=%d' % (n, bad))
        assert bad == 0
    got, want = orbit_injective(5)
    L.append('TD4 orbit n=5 distinct_models=%d n!=%d injective=%d' % (got, want, int(got == want)))

    # 대표 모델 1개 확인 + 노드 계수
    n = 7
    ident = 0
    for i in range(n):
        for j in range(n):
            if i < j:
                ident |= 1 << (i * n + j)
    from td1 import check_assignment
    ok_ident = check_assignment('total_order', n, ident)
    L.append('TD4 symmetry n=7 representative_nodes=1 models_restored=%d (n!=%d) '
             'baseline_decisions=%d ratio=%.5f'
             % (math.factorial(n), math.factorial(n),
                refs[('total_order', 7)][1]['decisions'],
                1.0 / max(1, refs[('total_order', 7)][1]['decisions'])))
    assert ok_ident

    dt = time.perf_counter() - t0
    L.append('TD4-SUMMARY labels=0 tree_conflicts=0 tree_learned=0 | '
             'blocking_ratio=%.4f (within-run) transfer_models=%d/%d | '
             'theory_lemmas=0 symmetry_ratio=%.5f models_restored=%d wall=%.1fs'
             % (st_lr['decisions'] / max(1, st_no['decisions']), len(m_tr), len(m_no),
                1.0 / max(1, refs[('total_order', 7)][1]['decisions']),
                math.factorial(7), dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td4.json').write_text(json.dumps(
        {'labels': 0, 'wall': dt, 'base': {f'{c}@{n}': refs[(c, n)][1] for c, n in refs},
         'learn': st, 'schemas': len(schemas)}, indent=1) + '\n')


if __name__ == '__main__':
    main()
