#!/usr/bin/env python3
"""0.0340 진짜 깊이 외삽: 단조 도달성(≤L), 길이/인덱스 비공개.

훈련: n=8 DAG, T=3 (이중화가 없으면 경로 3까지만).
평가: n=32/64, T=6/7, L이나 채널 인덱스를 주지 않음.
Arm: A 학습 게이트(이중화 선택), B 이중화 없음, C 이중화 고정(g=1, 참조).
게이트: A가 n=32/64에서 ≥0.90, A > B.
"""
import json, random, sys, time
from pathlib import Path
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/deep_reach.txt'


def dag(n, rng, p=0.0):
    """긴 지름: 체인 i->i+1 보장 + 드문 지름길."""
    A = torch.zeros(n, n)
    for i in range(n - 1):
        A[i, i + 1] = 1.0
    for i in range(n):
        for j in range(i + 2, n):
            if rng.random() < p:
                A[i, j] = 1.0
    return A


def closure(A):
    R = A.clone()
    for _ in range(A.shape[0]):
        R = torch.maximum(R, (R @ A).clamp(max=1))
    return R


def episode(n, rng, p=0.0):
    A = dag(n, rng, p)
    C = closure(A)
    pairs = [(a, b) for a in range(n) for b in range(n) if a != b]
    rng.shuffle(pairs)
    pos = [q for q in pairs if C[q[0], q[1]] > 0.5][:1]
    neg = [q for q in pairs if C[q[0], q[1]] < 0.5][:1]
    if not pos or not neg:
        return None
    q = pos[0] if rng.random() < 0.5 else neg[0]
    y = 1.0 if q in pos else 0.0
    return A, q, y


def minmax(X, Y):
    return torch.min(X.unsqueeze(2), Y.unsqueeze(0)).amax(1)


class ReachBlock(nn.Module):
    def __init__(self, T=3, mode='learned', h=32):
        super().__init__()
        self.T = T
        self.mode = mode
        self.g = nn.Parameter(torch.zeros(1))
        self.head = nn.Sequential(nn.Linear(1, h), nn.ReLU(), nn.Linear(h, 1))

    def forward(self, A, q):
        n = A.shape[0]
        U = A.clone()
        for _ in range(self.T):
            if self.mode == 'none':
                U = torch.maximum(U, minmax(A, U))
            else:
                g = torch.sigmoid(self.g) if self.mode == 'learned' else torch.ones(1)
                U = torch.maximum(torch.maximum(U, minmax(A, U)), g * minmax(U, U))
        feats = U[q[0], q[1]].view(1)
        return self.head(feats).squeeze(-1), U, float(torch.sigmoid(self.g))


def train(mode='learned', steps=700, seed=0, n=8, T=3):
    torch.manual_seed(seed); rng = random.Random(seed)
    m = ReachBlock(T=T, mode=mode)
    opt = torch.optim.Adam(m.parameters(), lr=3e-3)
    for it in range(steps):
        ep = episode(n, rng)
        if ep is None:
            continue
        A, q, y = ep
        lo, U, _ = m(A, q)
        loss = F.binary_cross_entropy_with_logits(lo, torch.tensor(y))
        assert torch.isfinite(loss), 'non-finite loss'
        opt.zero_grad(); loss.backward(); opt.step()
    return m


def eval_acc(m, n, N=80, seed=900, T=None):
    rng = random.Random(seed)
    if T is not None:
        m.T = T
    ok = 0; got = 0
    with torch.no_grad():
        for _ in range(N):
            ep = episode(n, rng)
            if ep is None:
                continue
            got += 1
            A, q, y = ep
            lo, _, _ = m(A, q)
            ok += int((torch.sigmoid(lo) > 0.5).item() == bool(y))
    return ok / max(1, got)


def main():
    L = []
    t0 = time.perf_counter()
    rows = {}
    for mode in ('learned', 'none', 'fixed'):
        m = train(mode)
        a32 = eval_acc(m, 32, T=6)
        a64 = eval_acc(m, 64, T=7)
        rows[mode] = (a32, a64, m.g.item() if mode == 'learned' else None)
        L.append('REACH mode=%s n32=%.2f n64=%.2f gate=%s'
                 % (mode, a32, a64, rows[mode][2]))
    dt = time.perf_counter() - t0
    L.append('REACH-SUMMARY learned32=%.2f learned64=%.2f none32=%.2f fixed32=%.2f wall=%.1fs'
             % (rows['learned'][0], rows['learned'][1], rows['none'][0], rows['fixed'][0], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/deep_reach.json').write_text(json.dumps(
        {k: [v[0], v[1]] for k, v in rows.items()} | {'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
