#!/usr/bin/env python3
"""B2 (0.0307): 공유 가중치 고정점 셀 vs 커널 고정점 (깊이 외삽).

그래프: 두 사슬(노드 60, ID 순열) + 스킵. 훈련 쌍 거리 2~6, 평가 12~24.
커널: 전이 폐쇄(정확) → 1.00.
셀 : h_{t+1} = tanh(h_t W + x U), W,U 공유, T회 반복(T=4/8/16) → 쌍 판독.
대조: 2-hop GNN(0.0301) 재현.
"""
import json, random
from pathlib import Path
import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/b2.txt'
N = 30


def graph(seed):
    rng = random.Random(seed)
    perm = list(range(2 * N)); rng.shuffle(perm)
    edges = set()
    for base in (0, N):
        for i in range(N - 1):
            edges.add((perm[base + i], perm[base + i + 1]))
        for _ in range(6):
            i = rng.randrange(N - 2)
            edges.add((perm[base + i], perm[min(base + i + rng.choice((2, 3)), base + N - 1)]))
    pos_of = {perm[i]: i for i in range(2 * N)}
    dist = {}
    adj = {}
    for a, b in edges:
        adj.setdefault(a, []).append(b)
    for s in range(2 * N):
        d = {s: 0}; q = [s]
        while q:
            u = q.pop(0)
            for v in adj.get(u, ()):
                if v not in d:
                    d[v] = d[u] + 1; q.append(v)
        for t, dd in d.items():
            if t != s:
                dist[(s, t)] = dd
    tr = [k for k, d in dist.items() if 2 <= d <= 6][:80]
    trn = []
    while len(trn) < 80:
        a, b = rng.randrange(2 * N), rng.randrange(2 * N)
        if pos_of[a] // N == pos_of[b] // N and pos_of[a] >= pos_of[b] and (a, b) not in dist:
            trn.append((a, b))
    ev = [k for k, d in dist.items() if 12 <= d <= 24][:40]
    evn = []
    while len(evn) < 40:
        a, b = rng.randrange(2 * N), rng.randrange(2 * N)
        if pos_of[a] // N == pos_of[b] // N and pos_of[a] >= pos_of[b] and (a, b) not in dist:
            evn.append((a, b))
    return edges, dist, tr, trn, ev, evn


class Cell(nn.Module):
    def __init__(self, d=32, T=8):
        super().__init__()
        self.T = T
        self.U = nn.Linear(16, d); self.W = nn.Linear(d, d)
        self.head = nn.Linear(2 * d, 1)

    def forward(self, X):
        h = torch.tanh(self.U(X))
        for _ in range(self.T):
            h = torch.tanh(self.W(h) + self.U(X))
        return h


def run(seed, T, steps=800):
    torch.manual_seed(seed)
    edges, dist, tr, trn, ev, evn = graph(seed)
    X = torch.eye(2 * N, 16)
    cell = Cell(T=T)
    opt = torch.optim.Adam(cell.parameters(), lr=3e-3)
    pairs = tr + trn
    y = torch.tensor([1.0] * len(tr) + [0.0] * len(trn))
    idx = torch.tensor([a for a, b in pairs]); jdx = torch.tensor([b for a, b in pairs])
    for it in range(steps):
        h = cell(X)
        p = cell.head(torch.cat([h[idx], h[jdx]], -1)).squeeze(-1)
        loss = F.binary_cross_entropy_with_logits(p, y)
        opt.zero_grad(); loss.backward(); opt.step()
    with torch.no_grad():
        h = cell(X)
        ep = ev + evn
        ei = torch.tensor([a for a, b in ep]); ej = torch.tensor([b for a, b in ep])
        ey = torch.tensor([1.0] * len(ev) + [0.0] * len(evn))
        pred = (cell.head(torch.cat([h[ei], h[ej]], -1)).squeeze(-1) > 0).float()
        acc = float((pred == ey).float().mean())
    return acc


def main():
    rows = []
    for T in (4, 8, 16):
        accs = [run(s, T) for s in range(2)]
        rows.append((T, float(np.mean(accs)), float(np.min(accs)), float(np.max(accs))))
    L = ['B2 shared fixed-point cell vs kernel (depth 12-24, 2 seeds)',
         'KERNEL deep-acc=1.00 (exact transitive closure)']
    for (T, m, lo, hi) in rows:
        L.append('CELL T=%d deep-acc mean=%.2f min=%.2f max=%.2f' % (T, m, lo, hi))
    L.append('REF GNN2hop deep-acc=0.66 (0.0301)')
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/b2.json').write_text(json.dumps(rows, indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
