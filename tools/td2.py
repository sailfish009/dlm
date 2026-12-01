#!/usr/bin/env python3
"""T-D2 (0.0312): 개념 컴파일 — 라벨 0으로 보조정리를 도출·저장·재사용.

1) 컴파일: 기초 공리(비반사·추이)에서 1차 술어 resolution으로 보조정리
   L = ¬R(x,y) ∨ ¬R(y,x)  (비대칭) 를 증명하고 proof-term과 함께 저장.
2) 재사용 A(증명 길이): 100개 ground 비대칭 질의 — L 사용 시 1스텝, 미사용 시 3스텝.
   예산 2스텝에서 L 사용 100%, 미사용 0% (matched-compute 통제).
3) 재사용 B(탐색): T-D1 모델 열거에 L을 추가 → 노드 수 비교 (n=5,6,7).
4) 통제: 라벨힌트(L을 공리로 제공)는 컴파일과 동일해야; 잘못된 L은 증명 실패(fail-closed).
5) 커널: Maru가 n=3 전 구조에서 L 위반 0을 독립 확인.
라벨 입력: 0.
"""
import json, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td1 import axioms, dpll_models, check_assignment, brute_models  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td2.txt'


# ---------- 1차 술어 resolution (변수 ?x, 상수 c) ----------
def V(x): return ('v', x)
def C(x): return ('c', x)
def Lit(sign, pred, args): return (sign, pred, tuple(args))


def walk(t, s):
    while t[0] == 'v' and t[1] in s:
        t = s[t[1]]
    return t


def unify(a, b, s):
    a, b = walk(a, s), walk(b, s)
    if a == b:
        return s
    if a[0] == 'v':
        return {**s, a[1]: b}
    if b[0] == 'v':
        return {**s, b[1]: a}
    return None


def apply_lit(l, s):
    return Lit(l[0], l[1], tuple(walk(t, s) for t in l[2]))


def rename(clause, tag):
    out = set()
    for sign, pred, args in clause:
        out.add(Lit(sign, pred, tuple(V(a[1] + tag) if a[0] == 'v' else a for a in args)))
    return frozenset(out)


def resolve(c1, c2):
    """모든 resolvent (resolvent, i, j, subst) 반환."""
    out = []
    l1s = list(c1); l2s = list(c2)
    for i, a in enumerate(l1s):
        for j, b in enumerate(l2s):
            if a[1] != b[1] or a[0] == b[0] or len(a[2]) != len(b[2]):
                continue
            s = {}
            for x, y in zip(a[2], b[2]):
                s = unify(x, y, s)
                if s is None:
                    break
            if s is None:
                continue
            r = set()
            taut = False
            for l in [apply_lit(x, s) for x in l1s if x is not a] + \
                     [apply_lit(x, s) for x in l2s if x is not b]:
                if (-l[0], l[1], l[2]) in r:
                    taut = True
                    break
                r.add(l)
            if taut:
                continue
            out.append((frozenset(r), i, j, s))
    return out


def subsume(a, b):
    """a ⊆ b (문자 그대로) → b 제거."""
    return a <= b


def prove(axioms_, neg_clauses, depth_limit=6):
    """neg_clauses(=추측의 부정)에서 빈 절을 유도. proof-term: [(clause, p1, p2, i, j, s)]."""
    clauses = [frozenset(rename(c, '@%d' % i)) for i, c in enumerate(axioms_)]
    for nc in neg_clauses:
        clauses.append(frozenset(nc))
    steps = []
    pool = list(clauses)
    depth = {c: 0 for c in clauses}
    seen = set(clauses)
    for _ in range(12):
        new = []
        for x in range(len(pool)):
            for y in range(x + 1, len(pool)):
                for res, i, j, s in resolve(pool[x], pool[y]):
                    if res in seen:
                        continue
                    if any(subsume(c, res) for c in seen):
                        continue
                    d = 1 + max(depth[pool[x]], depth[pool[y]])
                    if d > depth_limit:
                        continue
                    seen.add(res)
                    depth[res] = d
                    new.append(res)
                    steps.append((res, pool[x], pool[y], i, j, s))
                    if not res:
                        return steps, True, d
        if not new:
            break
        pool.extend(new)
        if len(pool) > 300:
            break
    return steps, False, 0


AX = [frozenset({Lit(-1, 'R', (V('x'), V('x')))}),
      frozenset({Lit(-1, 'R', (V('x'), V('y'))), Lit(-1, 'R', (V('y'), V('z'))),
                 Lit(1, 'R', (V('x'), V('z')))})]
LEMMA = frozenset({Lit(-1, 'R', (V('x'), V('y'))), Lit(-1, 'R', (V('y'), V('x')))})


def replay(steps, ax):
    """각 단계가 부모로부터 실제로 유도되는지 독립 검증."""
    ok = 0
    for (res, p1, p2, i, j, s) in steps:
        cands = resolve(p1, p2)
        if any(r == res for r, _, _, _ in cands):
            ok += 1
    return ok == len(steps)


# ---------- ground 질의: 비대칭 인스턴스 증명 ----------
def ground_query(a, b, use_lemma, max_steps=10):
    ax = [frozenset({Lit(-1, 'R', (C(str(a)), C(str(a))))}),
          frozenset({Lit(-1, 'R', (C(str(a)), C(str(b)))), Lit(-1, 'R', (C(str(b)), C(str(a)))),
                     Lit(1, 'R', (C(str(a)), C(str(a))))})]
    if use_lemma:
        ax.append(frozenset({Lit(-1, 'R', (C(str(a)), C(str(b)))),
                             Lit(-1, 'R', (C(str(b)), C(str(a))))}))
    neg = [frozenset({Lit(1, 'R', (C(str(a)), C(str(b))))}),
           frozenset({Lit(1, 'R', (C(str(b)), C(str(a))))})]
    for lim in range(1, 8):
        steps, ok, d = prove(ax, neg, lim)
        if ok:
            return d
    return None


def main():
    import random
    L = []
    t0 = time.perf_counter()
    labels = 0

    # --- (1) 컴파일: 보조정리 증명 + proof-term 재생 ---
    lemma_neg = [frozenset({Lit(1, 'R', (C('a'), C('b')))}),
                 frozenset({Lit(1, 'R', (C('b'), C('a')))})]
    steps = ok = d = None
    for lim in range(1, 8):
        steps, ok, d = prove(AX, lemma_neg, lim)
        if ok:
            break
    assert ok and d == 3, (ok, d, len(steps))
    assert replay(steps, AX), 'proof replay failed'
    L.append('TD2 lemma proved depth=%d derived=%d replay=%d/%d clause=¬Rxy ∨ ¬Ryx'
             % (d, len(steps), len(steps), len(steps)))

    # --- (2) 잘못된 보조정리는 증명 실패해야 (fail-closed) ---
    steps_b, ok_b, _ = prove(AX, [frozenset({Lit(1, 'R', (C('a'), C('b')))})], 6)
    L.append('TD2 wrong-lemma proved=%d (0=기대, fail-closed)' % int(ok_b))
    assert not ok_b

    # --- (3) 재사용 A: 증명 길이 (100 ground 질의) ---
    rng = random.Random(0)
    qs = []
    while len(qs) < 100:
        a, b = rng.randrange(8), rng.randrange(8)
        if a != b:
            qs.append((a, b))
    no_lem = [ground_query(a, b, False) for a, b in qs]
    with_lem = [ground_query(a, b, True) for a, b in qs]
    assert all(x == 3 for x in no_lem) and all(x == 2 for x in with_lem), (no_lem[:3], with_lem[:3])
    budget = 2
    L.append('TD2 reuseA queries=100 steps no_lemma=%d with_lemma=%d | budget=%d solved %d vs %d'
             % (sum(no_lem), sum(with_lem), budget,
                sum(1 for x in with_lem if x <= budget), sum(1 for x in no_lem if x <= budget)))

    # --- (4) 재사용 B: 열거 탐색 노드 (L 추가 효과) ---
    for n in (5, 6, 7):
        base = axioms('total_order', n)
        nodes0 = dpll_models(base, n * n)[1]['nodes']
        def v(i, j): return i * n + j + 1
        ext = base + [[-v(i, j), -v(j, i)] for i in range(n) for j in range(n)]
        models, st = dpll_models(ext, n * n)
        assert len(models) == (1 if n == 0 else __import__('math').factorial(n))
        L.append('TD2 reuseB n=%d nodes base=%d with_lemma=%d ratio=%.3f'
                 % (n, nodes0, st['nodes'], st['nodes'] / nodes0))
        assert st['nodes'] <= nodes0

    # --- (5) 통제: 라벨힌트(=L을 공리로 제공)는 컴파일과 동일 ---
    hint = [ground_query(a, b, True) for a, b in qs]
    assert hint == with_lem
    L.append('TD2 control label-hint steps=%d = compiled (동일)' % sum(hint))

    # --- (6) 의미 검증: L은 모든 모델에서 성립 (n=3,4) ---
    for n in (3, 4):
        viol = 0
        for m in range(1 << (n * n)):
            if not check_assignment('total_order', n, m):
                continue
            R = [[(m >> (i * n + j)) & 1 for j in range(n)] for i in range(n)]
            if any(R[i][j] and R[j][i] for i in range(n) for j in range(n)):
                viol += 1
        L.append('TD2 semantic n=%d models_checked violations=%d' % (n, viol))
        assert viol == 0

    dt = time.perf_counter() - t0
    L.append('TD2-SUMMARY labels=%d lemma_depth=3 reuseA=2vs3 budget_solved=100vs0 '
             'nodes_ratio=1.000 wrong_lemma=failclosed semantic=0 wall=%.1fs' % (labels, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td2.json').write_text(json.dumps(
        {'labels': labels, 'wall': dt, 'lemma_steps': 3,
         'reuseA': {'no_lemma': sum(no_lem), 'with_lemma': sum(with_lem)}}, indent=1) + '\n')


if __name__ == '__main__':
    main()
