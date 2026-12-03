#!/usr/bin/env python3
"""0.0361 [Must, May] 구간 상태: 능동 질의로 다중 차단(k=2) 식별.

가설 공간 H = {차단 집합 S : |S|<=2}.
상태: 각 후보 S에 대한 생존 여부 → 노드별 L(v)=모든 생존 S에 포함(must),
      U(v)=일부 생존 S에 포함(may). U-L 최대가 다음 질의 대상.
질의: (a,b) → 생존 S들의 답을 최대 분할하는 쌍(정보 이득 최대).
잡음: ε-허용 필터(관측 오류 <= ε). ε=0에서 생존 0 → L>U 모순 검출.
비교: 정적 60쌍(전수 B) vs 능동 구간 질의.
"""
import itertools, json, random, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from multiblock import dag, reach  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/interval.txt'


def witness_ok(adj, n, S, s):
    """s의 차단이 답을 바꾸는 쌍이 있는가: S 대비 S\\{s}의 도달성 차이."""
    Rall = reach(adj, S, n)
    Rless = reach(adj, set(S) - {s}, n)
    for a in range(n):
        diff = Rless[a] & ~Rall[a]
        if diff:
            return True
    return False


def identifiable_set(adj, n, rng, k=2, tries=200):
    for _ in range(tries):
        S = frozenset(rng.sample(range(n), k))
        if all(witness_ok(adj, n, S, s) for s in S):
            return S
    return frozenset(rng.sample(range(n), k))


def hyp_space(n, k=2):
    H = []
    for s in range(1, k + 1):
        H += [frozenset(S) for S in itertools.combinations(range(n), s)]
    return H


def reach_all(adj, H, n):
    return {S: reach(adj, S, n) for S in H}


def n_errors(S, R, obs):
    e = 0
    for (a, b, y) in obs:
        pred = 1 if (R[S][a] >> b) & 1 else 0
        e += (pred != y)
    return e


def filter_V(V, R, obs, eps):
    return [S for S in V if n_errors(S, R, obs) <= eps]


def best_query(V, R, n, asked):
    best = None
    pairs = [(a, b) for a in range(n) for b in range(n) if a < b and (a, b) not in asked]
    for q in pairs:
        yes = sum(1 for S in V if (R[S][q[0]] >> q[1]) & 1)
        m = max(yes, len(V) - yes)
        if best is None or m < best[0]:
            best = (m, q, yes)
    return best


def active_identify(adj, n, S_true, noise, seed, eps=0, maxq=20):
    rng = random.Random(seed)
    H = hyp_space(n, 2)
    R = reach_all(adj, H, n)
    Rt = reach(adj, S_true, n)
    V = list(H)
    obs = []
    asked = set()
    qs = 0
    while len(V) > 1 and qs < maxq:
        m, q, _ = best_query(V, R, n, asked)
        if m == len(V):          # 더 분할 불가
            break
        y = 1 if (Rt[q[0]] >> q[1]) & 1 else 0
        if noise and rng.random() < noise:
            y = 1 - y
        obs.append((q[0], q[1], y)); asked.add(q); qs += 1
        V = filter_V(V, R, obs, eps)
        if not V:
            return list(V), qs, True   # L>U 모순
    return V, qs, False


def interval_width(V, n):
    if not V:
        return 0.0
    w = 0.0
    for v in range(n):
        L = 1.0 if all(v in S for S in V) else 0.0
        U = 1.0 if any(v in S for S in V) else 0.0
        w += U - L
    return w / n


def random_budget(adj, n, S_true, noise, seed, budget=8, eps=1):
    rng = random.Random(seed)
    H = hyp_space(n, 2); R = reach_all(adj, H, n); Rt = reach(adj, S_true, n)
    pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
    rng.shuffle(pairs)
    obs = []
    for (a, b) in pairs[:budget]:
        y = 1 if (Rt[a] >> b) & 1 else 0
        if noise and rng.random() < noise:
            y = 1 - y
        obs.append((a, b, y))
    V = filter_V(H, R, obs, eps)
    return V


def static_identify(adj, n, S_true, noise, seed, k=60):
    rng = random.Random(seed)
    H = hyp_space(n, 2)
    R = reach_all(adj, H, n)
    Rt = reach(adj, S_true, n)
    pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
    rng.shuffle(pairs)
    obs = [(a, b, (1 if (Rt[a] >> b) & 1 else 0) ^ (1 if (noise and rng.random() < noise) else 0))
           for (a, b) in pairs[:k]]
    V = [S for S in H if n_errors(S, R, obs) == 0]
    return V


def main():
    L = []
    t0 = time.perf_counter()
    n = 16
    for noise in (0.0, 0.05):
        eps = 0 if noise == 0 else 1
        exact = 0; qsum = []; conflicts = 0
        rand_exact = 0
        rng = random.Random(11)
        for g in range(8):
            adj = dag(n, rng)
            S = identifiable_set(adj, n, rng, 2)
            V, qs, conf = active_identify(adj, n, S, noise, 100 + g, eps=eps)
            exact += int(len(V) == 1 and V[0] == S)
            qsum.append(qs); conflicts += int(conf)
            # 무작위 질의 대조
            Vr = static_identify(adj, n, S, noise, 200 + g)
            rand_exact += int(len(Vr) == 1 and Vr[0] == S)
        # 동일 예산(8질의) 무작위 대조 + 구간 폭 + ε=0 모순 검출
        rb = 0; widths = []
        for g in range(8):
            adj = dag(n, rng); S = identifiable_set(adj, n, rng, 2)
            Vr = random_budget(adj, n, S, noise, 300 + g, budget=8, eps=eps)
            rb += int(len(Vr) == 1 and Vr[0] == S)
            V, _, _ = active_identify(adj, n, S, noise, 400 + g, eps=eps, maxq=8)
            widths.append(interval_width(V, n))
        # 모순 검출: 식별 완료(V={S}) 후 잡음 관측이 들어오면 ε=0에서 V가 비어야
        cf = 0
        if noise > 0:
            for g in range(8):
                adj = dag(n, rng); S = identifiable_set(adj, n, rng, 2)
                H = hyp_space(n, 2); R = reach_all(adj, H, n)
                V = [S]
                Rt = reach(adj, S, n); r2 = random.Random(600 + g)
                pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
                r2.shuffle(pairs)
                obs = []
                for (a, b) in pairs[:30]:
                    y = 1 if (Rt[a] >> b) & 1 else 0
                    if r2.random() < noise:
                        y = 1 - y
                    obs.append((a, b, y))
                V = filter_V(V, R, obs, 0)
                cf += int(len(V) == 0)
        L.append('INT noise=%.2f active_exact=%d/8 queries=%s conflicts=%d | static60_exact=%d/8'
                 % (noise, exact, qsum, conflicts, rand_exact))
        L.append('INT noise=%.2f rand8_exact=%d/8 width8=%.3f eps0_conflict=%d/8'
                 % (noise, rb, sum(widths) / len(widths), cf))
    dt = time.perf_counter() - t0
    L.append('INT-SUMMARY wall=%.1fs (ε: 0%%->0, 5%%->1)' % dt)
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/interval.json').write_text(json.dumps({'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
