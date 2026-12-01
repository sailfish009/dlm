#!/usr/bin/env python3
"""A1 (0.0305): softmax(OR) 단독 vs softmin(AND)+softmax(OR) 이중 연산자.

T1(3-hop 결합)을 미분가능 규칙공간으로 학습:
  S[h] = max(S[h], Σ_{q,r} softmax_{(q,r)}(score[h]) * AND(S[q], S[r]))
  AND: product t-norm (미분가능) / softmin(-logsumexp) 대조
  표준 attention 팔: A[h] = Σ_q softmax_q(score[h]) * S[q]  (본문 AND 없음)
평가: 미학습 엔티티 B 정확도, 수렴 epoch, 파라미터 수.
"""
import json, random
from pathlib import Path
import numpy as np
import torch
import torch.nn.functional as F
torch.set_num_threads(1)

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/a1.txt'
torch.manual_seed(0)


def dag(rng, ents, n):
    out = set()
    while len(out) < n:
        i = rng.randrange(len(ents) - 1)
        j = rng.randrange(i + 1, len(ents))
        out.add((ents[i], ents[j]))
    return sorted(out)


def comp(e1, e2):
    return {(a, d) for (a, b) in e1 for (c, d) in e2 if b == c}


def make(seed):
    rng = random.Random(1000 + seed)
    A = ['a%d' % i for i in range(1, 19)]
    B = ['b%d' % i for i in range(1, 15)]
    e1, e2, e3 = dag(rng, A, 24), dag(rng, A, 24), dag(rng, A, 24)
    f1, f2, f3 = dag(rng, B, 18), dag(rng, B, 18), dag(rng, B, 18)
    posA = sorted(comp(comp(e1, e2), e3))[:40]
    negA = [x for x in sorted(comp(comp(dag(rng, A, 18), dag(rng, A, 18)), dag(rng, A, 18)))
            if x not in set(posA)][:40]
    posB = sorted(comp(comp(f1, f2), f3))[:20]
    negB = [x for x in sorted(comp(comp(dag(rng, B, 12), dag(rng, B, 12)), dag(rng, B, 12)))
            if x not in set(posB)][:20]
    def mats(ents, g1, g2, g3):
        n = len(ents)
        idx = {e: i for i, e in enumerate(ents)}
        P = 5  # p1,p2,p3,t,aux
        S = torch.zeros(n, n, P)
        for (name, edges) in (('p1', g1), ('p2', g2), ('p3', g3)):
            k = {'p1': 0, 'p2': 1, 'p3': 2}[name]
            for a, b in edges:
                S[idx[a], idx[b], k] = 1.0
        return S, idx
    SA, iA = mats(A, e1, e2, e3)
    SB, iB = mats(B, f1, f2, f3)
    tr = [(iA[a], iA[b], 1.0) for a, b in posA] + [(iA[a], iA[b], 0.0) for a, b in negA]
    ev = [(iB[a], iB[b], 1.0) for a, b in posB] + [(iB[a], iB[b], 0.0) for a, b in negB]
    return SA, tr, SB, ev


class RuleSpace(torch.nn.Module):
    def __init__(self, P=5, T=4):
        super().__init__()
        self.P = P; self.T = T
        self.score = torch.nn.Parameter(torch.zeros(P, P, P))
        self.aux = torch.nn.Parameter(torch.zeros(1))

    def closure(self, S0, mode):
        S = S0.clone()
        for _ in range(self.T):
            new = torch.zeros_like(S)
            for h in range(self.P):
                if mode == 'attn':
                    w = torch.softmax(self.score[h].mean(-1), dim=-1)
                    agg = torch.einsum('p,ijp->ij', w, S)
                else:
                    w = torch.softmax(self.score[h].view(-1), dim=-1).view(self.P, self.P)
                    parts = []
                    for q in range(self.P):
                        for r in range(self.P):
                            if mode == 'dual':
                                andp = torch.einsum('xy,yz->xz', S[:, :, q], S[:, :, r])
                            elif mode == 'softmin':
                                beta = 8.0
                                m = torch.minimum(S[:, :, q].unsqueeze(2), S[:, :, r].unsqueeze(0))
                                andp = -torch.logsumexp(-beta * m, dim=1) / beta
                            else:  # prod
                                andp = torch.einsum('xy,yz->xz', S[:, :, q], S[:, :, r])
                            parts.append(andp)
                    A = torch.stack(parts).view(self.P, self.P, *S.shape[:2])
                    agg = (w.unsqueeze(-1).unsqueeze(-1) * A).sum(0).sum(0)
                new[:, :, h] = agg
            S = torch.maximum(S, new)
        return S


def run(mode, seed, steps=600):
    SA, tr, SB, ev = make(seed)
    net = RuleSpace()
    opt = torch.optim.Adam(net.parameters(), lr=0.2)
    hist = []
    for it in range(steps):
        S = net.closure(SA, mode)
        idx = torch.tensor([a for a, b, y in tr]); jdx = torch.tensor([b for a, b, y in tr])
        y = torch.tensor([y for a, b, y in tr])
        p = S[idx, jdx, 3]
        loss = F.binary_cross_entropy(p.clamp(1e-4, 1 - 1e-4), y) + 1e-4 * net.score.abs().mean()
        opt.zero_grad(); loss.backward(); opt.step()
        if it % 100 == 0 or it == steps - 1:
            with torch.no_grad():
                Se = net.closure(SB, mode)
                ei = torch.tensor([a for a, b, y in ev]); ej = torch.tensor([b for a, b, y in ev])
                ey = torch.tensor([y for a, b, y in ev])
                acc = ((Se[ei, ej, 3] > 0.5).float() == ey).float().mean().item()
                hist.append((it, acc))
    return hist[-1][1], hist, net


def main():
    out = []
    for mode in ('attn', 'prod', 'dual'):
        accs = []
        for seed in range(2):
            acc, hist, net = run(mode, seed)
            accs.append(acc)
        out.append((mode, float(np.mean(accs)), float(np.min(accs)), float(np.max(accs))))
    L = ['A1 operator comparison (T1 eval B, 2 seeds, params score=125)']
    for (m, mean, lo, hi) in out:
        L.append('ARM %s mean=%.2f min=%.2f max=%.2f' % (m, mean, lo, hi))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/a1.json').write_text(json.dumps(out, indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
