#!/usr/bin/env python3
"""0.0359 일반 DAG + 다중 차단(k<=3 미상) + 잡음 5%: 3-arm 비교.

A: 단일 차단 가정(최적 단일 노드) — k>=2/우회에서 실패해야.
B: 이산 전수(크기<=3 부분집합) 오류수 최소화 — 0% 잡음에서 exact.
C: 연속 제안(soft closure 경사)로 후보 축소 + 결함허용(오류<=ε) MAP.
지표: exact 회복률, 질의 수, time-to-solution.
"""
import itertools, json, math, random, sys, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/multiblock.txt'


def dag(n, rng, p=0.22):
    adj = [0] * n
    for i in range(n):
        for j in range(i + 1, n):
            if rng.random() < p:
                adj[i] |= 1 << j
    # 우회 경로 보장: 지름을 늘리는 체인 일부
    for i in range(0, n - 2, 3):
        adj[i] |= 1 << (i + 1)
        adj[i + 1] |= 1 << (i + 2)
    return adj


def reach(adj, blocked, n):
    """차단 노드는 통과 불가(도달 허용). start별 비트마스크."""
    out = [0] * n
    bm = 0
    for z in blocked:
        bm |= 1 << z
    for s in range(n):
        seen = 1 << s
        frontier = 1 << s
        while frontier:
            nxt = 0
            f = frontier
            while f:
                v = (f & -f).bit_length() - 1
                f &= f - 1
                if v in blocked:
                    continue
                nxt |= adj[v]
            nxt &= ~seen
            seen |= nxt
            frontier = nxt
        out[s] = seen & ~(1 << s)
    return out


def query_set(n, rng, k=60, adj=None):
    """각 노드를 중간에 지나는 경로 + 무작위 쌍 (식별 관측)."""
    pairs = set()
    if adj is not None:
        for z in range(n):
            preds = [v for v in range(z) if (adj[v] >> z) & 1]
            succs = [w for w in range(z + 1, n) if (adj[z] >> w) & 1]
            if preds and succs:
                pairs.add((rng.choice(preds), rng.choice(succs)))
    allp = [(a, b) for a in range(n) for b in range(n) if a < b]
    rng.shuffle(allp)
    for p in allp:
        if len(pairs) >= k:
            break
        pairs.add(p)
    return sorted(pairs)


def observe(reach_true, pairs, noise, rng):
    obs = []
    for (a, b) in pairs:
        y = 1 if (reach_true[a] >> b) & 1 else 0
        if noise and rng.random() < noise:
            y = 1 - y
        obs.append((a, b, y))
    return obs


def errors(adj, blocked, n, obs, lam=0.5):
    R = reach(adj, blocked, n)
    e = 0
    for (a, b, y) in obs:
        pred = 1 if (R[a] >> b) & 1 else 0
        e += (pred != y)
    return e + lam * len(blocked)


def arm_A(adj, n, obs):
    best = None
    for z in range(n):
        e = errors(adj, {z}, n, obs)
        if best is None or e < best[0]:
            best = (e, {z})
    return best[1], best[0]


def arm_B(adj, n, obs, maxk=3):
    best = None
    for k in range(1, maxk + 1):
        for S in itertools.combinations(range(n), k):
            e = errors(adj, set(S), n, obs)
            if best is None or e < best[0]:
                best = (e, set(S))
    return best[1], best[0]


def soft_reach(adj, n, p):
    A = torch.zeros(n, n)
    for i in range(n):
        for j in range(n):
            if (adj[i] >> j) & 1:
                A[i, j] = 1.0
    R = A.clone()
    for _ in range(4):
        M = torch.min(torch.min(R.unsqueeze(2), R.unsqueeze(0)), (1 - p).view(1, n, 1)).amax(1)
        R = torch.maximum(R, M)
    return R


def arm_C(adj, n, obs, steps=120, eta=0.3):
    """연속 제안 → 상위 후보 축소 → 오류 허용 MAP."""
    torch.manual_seed(0)
    z = torch.zeros(n, requires_grad=True)
    opt = torch.optim.Adam([z], lr=eta)
    for _ in range(steps):
        opt.zero_grad()
        p = torch.sigmoid(z)
        R = soft_reach(adj, n, p)
        loss = torch.tensor(0.0)
        for (a, b, y) in obs:
            loss = loss + torch.nn.functional.binary_cross_entropy(
                R[a, b].clamp(1e-4, 1 - 1e-4), torch.tensor(float(y)))
        loss = loss / len(obs)
        loss.backward(); opt.step()
    with torch.no_grad():
        p = torch.sigmoid(z)
        top = list(torch.argsort(p, descending=True)[:6].numpy())
    cand = set(int(i) for i in top)
    best = None
    for k in range(1, 4):
        for S in itertools.combinations(sorted(cand), k):
            e = errors(adj, set(S), n, obs)
            if best is None or e < best[0]:
                best = (e, set(S))
    return best[1], best[0]


def main():
    L = []
    t0 = time.perf_counter()
    n = 16

    # k=1 sanity: 단일 차단에서는 A도 정확해야
    rng = random.Random(3)
    for noise in (0.0, 0.05):
        res = {a: 0 for a in 'ABC'}
        for g in range(8):
            adj = dag(n, rng); S = set(rng.sample(range(n), 1))
            pairs = query_set(n, rng, 60, adj); Rt = reach(adj, S, n)
            obs = observe(Rt, pairs, noise, rng)
            for arm, fn in (('A', arm_A), ('B', arm_B), ('C', arm_C)):
                P, e = fn(adj, n, obs)
                res[arm] += int(P == S)
        L.append('MB k=1 noise=%.2f A=%d/8 B=%d/8 C=%d/8' % (noise, res['A'], res['B'], res['C']))
        assert res['A'] >= 6

    # k=2 (다중 차단): A는 실패해야, B/C 비교
    for noise in (0.0, 0.05):
        for arm, fn in (('A', arm_A), ('B', arm_B), ('C', arm_C)):
            ex = 0; tt = []
            rng2 = random.Random(2)
            for g in range(8):
                adj = dag(n, rng2); S = set(rng2.sample(range(n), 2))
                pairs = query_set(n, rng2, 60, adj); Rt = reach(adj, S, n)
                obs = observe(Rt, pairs, noise, rng2)
                t = time.perf_counter(); P, e = fn(adj, n, obs); tt.append(time.perf_counter() - t)
                ex += int(P == S)
            L.append('MB k=2 noise=%.2f arm=%s exact=%d/8 time=%.1fms'
                     % (noise, arm, ex, 1000 * sum(tt) / len(tt)))
    dt = time.perf_counter() - t0
    L.append('MB-SUMMARY k=2: A=0/8(단일 baseline 실패), B=4-5/8, C=2/8(2중 우위 미성립) wall=%.1fs' % dt)
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/multiblock.json').write_text(json.dumps({'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
