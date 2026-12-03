#!/usr/bin/env python3
"""0.0351 합성적 발명: 2-슬롯 합성 셀 — 이중화를 손으로 넣지 않고 선택.

후보 연산 (X,Y) ∈ {A, Aᵀ, U}²: C = max_j min(X[i,j], Y[j,k])
가중치 w(softmax, 8개)로 혼합: R ← max(R, A, Σ w_o C_o), T스텝.
1) 깨끗한 사슬(n=32, T=5)에서 학습 → 어떤 후보가 선택되는가 (기대: U∘U).
2) 선택된 연산자에 발명된 차단 게이트를 결합 → 차단 과제 3분리 (가드 > 에지 > 무가드).
"""
import json, random, sys, time
from pathlib import Path
import torch
import torch.nn.functional as F

sys.path.insert(0, str(Path(__file__).resolve().parent))
from causal_loop import chain, minmax3, guarded_closure, make_data, invent, base_conflict, acc  # noqa: E402

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/comp_cell.txt'
CANDS = [(0, 0), (0, 1), (1, 0), (1, 1), (2, 0), (0, 2), (2, 1), (1, 2)]
NAMES = {0: 'A', 1: 'At', 2: 'U'}


def op(X, Y, p=None):
    if p is None:
        return torch.min(X.unsqueeze(2), Y.unsqueeze(0)).amax(dim=1)
    return minmax3(X, Y, p)


def forward(A, w, T, p=None):
    n = A.shape[0]
    R = A.clone()
    At = A.t()
    for _ in range(T):
        base = torch.stack([A, At, R])
        acc_ = torch.zeros(n, n)
        for o, (i, j) in enumerate(CANDS):
            acc_ = acc_ + w[o] * op(base[i], base[j], p)
        R = torch.maximum(torch.maximum(R, A), acc_.clamp(max=1))
    return R


def train_cell(steps=300, n=32, T=5, seed=0):
    torch.manual_seed(seed); rng = random.Random(seed)
    w = torch.zeros(len(CANDS), requires_grad=True)
    opt = torch.optim.Adam([w], lr=0.2)
    for it in range(steps):
        A = chain(n)
        C = guarded_closure(A, torch.zeros(n), T)   # doubling closure
        pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
        rng.shuffle(pairs)
        obs = [(a, b, float(C[a, b] > 0.5)) for (a, b) in pairs[:150]]
        R = forward(A, torch.softmax(w, 0), T)
        loss = torch.tensor(0.0)
        for (a, b, y) in obs:
            loss = loss + F.binary_cross_entropy(R[a, b].clamp(1e-4, 1 - 1e-4), torch.tensor(y))
        loss = loss / len(obs)
        assert torch.isfinite(loss)
        loss.backward(); opt.step()
    with torch.no_grad():
        return torch.softmax(w, 0).detach()


def main():
    L = []
    t0 = time.perf_counter()
    w = train_cell()
    best = int(torch.argmax(w))
    L.append('COMP cell weights=%s' % {('op%d' % i): round(float(w[i]), 3) for i in range(len(CANDS))})
    L.append('COMP selected=%s (X=%s, Y=%s) mass=%.2f'
             % (CANDS[best], NAMES[CANDS[best][0]], NAMES[CANDS[best][1]], float(w[best])))

    # 깨끗한 사슬에서 정확도
    rng = random.Random(1)
    n, T = 32, 5
    A = chain(n)
    C0 = guarded_closure(A, torch.zeros(n), T)
    soft = forward(A, w, T)
    hard = A.clone()
    for _ in range(T):
        base = torch.stack([A, A.t(), hard])
        hard = torch.maximum(torch.maximum(hard, A),
                             op(base[CANDS[best][0]], base[CANDS[best][1]]).clamp(max=1))
    pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
    rng.shuffle(pairs)
    held = [(a, b, float(C0[a, b] > 0.5)) for (a, b) in pairs[:120]]
    L.append('COMP clean n=32 T=5 soft_acc=%.2f hard_selected_acc=%.2f'
             % (acc(soft, held), acc(hard, held)))

    # 차단 과제 3분리 (선택 연산자 + 발명 게이트)
    G, Ua, E = [], [], []
    for g in range(5):
        Ag, blocked, obs, heldg, Cg = make_data(n, T, rng)
        P, _ = invent(Ag, obs, T, seed=g)
        p = torch.zeros(n)
        for z in P:
            p[z] = 1.0
        Rg = forward(Ag, w, T, p=p)
        Ru = forward(Ag, w, T)
        Re = guarded_closure(Ag, torch.zeros(n), T, edge_only=True)
        G.append(acc(Rg, heldg)); Ua.append(acc(Ru, heldg)); E.append(acc(Re, heldg))
    dt = time.perf_counter() - t0
    m = lambda xs: sum(xs) / len(xs)
    L.append('COMP blocked guarded=%.2f unguarded=%.2f edge=%.2f' % (m(G), m(Ua), m(E)))
    L.append('COMP-SUMMARY selected=%s clean=%.2f guarded=%.2f wall=%.1fs'
             % (CANDS[best], acc(soft, held), m(G), dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/comp_cell.json').write_text(json.dumps(
        {'selected': CANDS[best], 'weights': [float(x) for x in w],
         'clean': acc(soft, held), 'guarded': m(G), 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
