#!/usr/bin/env python3
"""0.0349 인과 폐루프 (v2): 충돌 → P* 발명 → 가드 연산자 컴파일 → 3분리.

관측: path(0,k) 프로브 6개 (차단 노드 위치를 식별 가능하게).
평가: 균형 held-out (긍정 60 + 부정 60), n=32 T=5.
3분리: edge-only(깊이 부족) / 무가드 이중화(차단 무시) / 가드 이중화(발명 반영).
"""
import json, random, sys, time
from pathlib import Path
import torch
import torch.nn.functional as F

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/causal.txt'


def chain(n):
    A = torch.zeros(n, n)
    for i in range(n - 1):
        A[i, i + 1] = 1.0
    return A


def minmax3(X, Y, p):
    n = X.shape[0]
    M = torch.min(torch.min(X.unsqueeze(2), Y.unsqueeze(0)), (1 - p).view(1, n, 1))
    return M.amax(dim=1)


def guarded_closure(A, p, T, edge_only=False):
    R = A.clone()
    for _ in range(T):
        if edge_only:
            R = torch.maximum(R, minmax3(A, R, torch.zeros_like(p)))
        else:
            R = torch.maximum(R, minmax3(R, R, p))
    return R


def true_closure(A, blocked, T):
    p = torch.zeros(A.shape[0])
    for z in blocked:
        p[z] = 1.0
    return guarded_closure(A, p, T)


def make_data(n, T, rng):
    A = chain(n)
    z = rng.randrange(2, n - 2)
    blocked = {z}
    C = true_closure(A, blocked, T)
    # 관측: path(0,k) 프로브 (k 샘플) + 몇 개 음성
    ks = sorted(set([1, 2, 3, n // 4, n // 2, 3 * n // 4, n - 1] + [rng.randrange(1, n) for _ in range(3)]))
    obs = [(0, k, float(C[0, k] > 0.5)) for k in ks[:5] if k < n]
    if (0, n - 1) not in {(a, b) for (a, b, _) in obs}:
        obs.append((0, n - 1, float(C[0, n - 1] > 0.5)))
    # 다양한 source의 균형 관측 (과잉 차단 억제)
    allp = [(a, b) for a in range(n) for b in range(n) if a < b]
    rng.shuffle(allp)
    for (a, b) in allp[:12]:
        obs.append((a, b, float(C[a, b] > 0.5)))
    # 균형 held-out
    pos = [(a, b) for a in range(n) for b in range(n) if a < b and C[a, b] > 0.5]
    neg = [(a, b) for a in range(n) for b in range(n) if a < b and C[a, b] < 0.5]
    rng.shuffle(pos); rng.shuffle(neg)
    held = [(a, b, 1.0) for (a, b) in pos[:60]] + [(a, b, 0.0) for (a, b) in neg[:60]]
    rng.shuffle(held)
    return A, blocked, obs, held, C


def base_conflict(A, obs):
    C0 = A.clone()
    for _ in range(A.shape[0]):
        C0 = torch.maximum(C0, (C0 @ A).clamp(max=1))
    return sum(1 for (a, b, y) in obs if float(C0[a, b] > 0.5) != bool(y))


def obs_fit(A, P, T, obs):
    p = torch.zeros(A.shape[0])
    for z in P:
        p[z] = 1.0
    R = guarded_closure(A, p, T)
    return sum(1 for (a, b, y) in obs if float(R[a, b] > 0.5) == bool(y))


def prune(A, P, T, obs, max_calls=40):
    P = set(P); calls = 0
    improved = True
    while improved and len(P) > 1:
        improved = False
        for z in sorted(P):
            calls += 1
            cand = P - {z}
            if cand and obs_fit(A, cand, T, obs) == len(obs):
                P = cand; improved = True
                break
            if calls >= max_calls:
                return P, calls
    return P, calls


def invent(A, obs, T, steps=200, lr=0.2, seed=0, lam_mdl=0.0, prune_calls=0):
    torch.manual_seed(seed)
    z = torch.zeros(A.shape[0], requires_grad=True)
    opt = torch.optim.Adam([z], lr=lr)
    for it in range(steps):
        opt.zero_grad()
        p = torch.sigmoid(z)
        R = guarded_closure(A, p, T)
        loss = torch.tensor(0.0)
        for (a, b, y) in obs:
            loss = loss + F.binary_cross_entropy(R[a, b].clamp(1e-4, 1 - 1e-4), torch.tensor(y))
        loss = loss / len(obs) + lam_mdl * p.mean()
        assert torch.isfinite(loss)
        loss.backward(); opt.step()
    with torch.no_grad():
        P = set(int(i) for i in torch.where(torch.sigmoid(z) > 0.5)[0])
    if prune_calls <= 0:
        return P, 0
    P, calls = prune(A, P, T, obs, max_calls=prune_calls)
    return P, calls


def acc(R, held):
    return sum(1 for (a, b, y) in held if float(R[a, b] > 0.5) == bool(y)) / len(held)


def main():
    L = []
    t0 = time.perf_counter()
    rng = random.Random(0)
    import os
    n = int(os.environ.get('CAUSAL_N', '32'))
    T = int(os.environ.get('CAUSAL_T', '5'))
    steps = int(os.environ.get('CAUSAL_STEPS', '200'))
    G, U, E, REC, CONF, EX = [], [], [], [], [], []
    for g in range(5):
        A, blocked, obs, held, C = make_data(n, T, rng)
        conf = base_conflict(A, obs)
        P, pcalls = invent(A, obs, T, seed=g, steps=steps)
        p_hat = torch.zeros(n)
        for zz in P:
            p_hat[zz] = 1.0
        CONF.append(conf); REC.append(int(blocked <= P)); EX.append(int(P == blocked))
        Rg = guarded_closure(A, p_hat, T)
        Ru = guarded_closure(A, torch.zeros(n), T)
        Re = guarded_closure(A, torch.zeros(n), T, edge_only=True)
        G.append(acc(Rg, held)); U.append(acc(Ru, held)); E.append(acc(Re, held))
        L.append('CAUSAL g=%d blocked=%s conflict=%d invented=%s contains=%d exact=%d pcalls=%d '
                 'guarded=%.2f unguarded=%.2f edge=%.2f'
                 % (g, sorted(blocked), conf, sorted(P), int(blocked <= P), int(P == blocked),
                    pcalls, G[-1], U[-1], E[-1]))
    dt = time.perf_counter() - t0
    m = lambda xs: sum(xs) / len(xs)
    L.append('CAUSAL-SUMMARY n=%d T=%d contains=%d/5 exact=%d/5 conflict>0=%d/5 '
             'guarded=%.2f unguarded=%.2f edge=%.2f wall=%.1fs'
             % (n, T, sum(REC), sum(EX), sum(1 for c in CONF if c > 0), m(G), m(U), m(E), dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/causal.json').write_text(json.dumps(
        {'recovered': REC, 'guarded': G, 'unguarded': U, 'edge': E, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
