#!/usr/bin/env python3
"""0.0354 P* 버전 공간 수축: 능동 질의로 차단 노드를 유일 식별.

가설 공간: 차단 노드 1개 z' (사슬 n=32).
관측 모델(사슬/단일 차단): path(a,b) 참 iff z' ∉ (a,b) 내부.
버전 공간 V = 관측과 일치하는 z' 집합.
능동 선택: 질의 후보 풀에서 V를 가장 균등하게 분할하는 질의 선택(정보 이득 최대).
대조: 무작위 질의 선택.
목표: exact( |V|=1 ) 5/5, 질의 수 ≤8, 무작위 대조 열세.
"""
import json, math, random, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/version_space.txt'


def answer(z, q):
    a, b = q
    return not (a < z < b)


def split_size(V, q, true_first=True):
    yes = [z for z in V if answer(z, q)]
    no = [z for z in V if not answer(z, q)]
    return max(len(yes), len(no)), len(yes)


def active_queries(n, z, pool):
    V = list(range(n))
    qs = []
    while len(V) > 1:
        best = None
        for q in pool:
            m, ny = split_size(V, q)
            if best is None or m < best[0]:
                best = (m, q, ny)
        m, q, ny = best
        y = answer(z, q)
        V = [v for v in V if answer(v, q) == y]
        qs.append((q, y, len(V)))
        if len(qs) > 20:
            break
    return qs, V


def random_queries(n, z, pool, rng):
    V = list(range(n)); qs = []
    order = list(pool); rng.shuffle(order)
    for q in order:
        y = answer(z, q)
        V = [v for v in V if answer(v, q) == y]
        qs.append((q, y, len(V)))
        if len(V) == 1:
            break
    return qs, V


def main():
    L = []
    t0 = time.perf_counter()
    rng = random.Random(0)
    exact = 0; qcounts = []; rexact = 0; rcounts = []
    GG, UU, EE = [], [], []
    for g in range(5):
        n = 32
        z = rng.randrange(2, n - 2)
        pool = [(a, b) for a in range(n) for b in range(a + 1, n)]
        qs, V = active_queries(n, z, pool)
        rqs, rV = random_queries(n, z, pool, rng)
        exact += int(V == [z]); qcounts.append(len(qs))
        rexact += int(rV == [z]); rcounts.append(len(rqs))
        # 식별된 P*로 3분리(exact 기반)
        if V == [z]:
            import torch, random as _r
            sys.path.insert(0, str(ROOT / 'tools'))
            from causal_loop import chain, true_closure, acc, guarded_closure
            n2 = 64
            Ag = chain(n2)
            Cg = true_closure(Ag, {z}, 6)
            pairs = [(a, b) for a in range(n2) for b in range(n2) if a < b]
            pos = [p for p in pairs if Cg[p[0], p[1]] > 0.5]
            neg = [p for p in pairs if Cg[p[0], p[1]] < 0.5]
            rg = _r.Random(g); rg.shuffle(pos); rg.shuffle(neg)
            held = [(a, b, 1.0) for (a, b) in pos[:60]] + [(a, b, 0.0) for (a, b) in neg[:60]]
            pz = torch.zeros(n2); pz[z] = 1.0
            Rg = guarded_closure(Ag, pz, 6)
            Ru = guarded_closure(Ag, torch.zeros(n2), 6)
            Re = guarded_closure(Ag, torch.zeros(n2), 6, edge_only=True)
            GG.append(acc(Rg, held)); UU.append(acc(Ru, held)); EE.append(acc(Re, held))
        L.append('VS g=%d z=%d active_queries=%d V=%s exact=%d | random=%d exact=%d'
                 % (g, z, len(qs), V, int(V == [z]), len(rqs), int(rV == [z])))
    dt = time.perf_counter() - t0
    m = lambda xs: sum(xs) / max(1, len(xs))
    L.append('VS 3way exact-P*: guarded=%.2f unguarded=%.2f edge=%.2f (n=64 T=6)'
             % (m(GG), m(UU), m(EE)))
    L.append('VS-SUMMARY active_exact=%d/5 queries=%s | random_exact=%d/5 queries=%s | '
             'guarded=%.2f unguarded=%.2f edge=%.2f wall=%.1fs'
             % (exact, qcounts, rexact, rcounts, m(GG), m(UU), m(EE), dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/version_space.json').write_text(json.dumps(
        {'exact': exact, 'queries': qcounts, 'random_exact': rexact,
         'random_queries': rcounts, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
