#!/usr/bin/env python3
"""0.0337 깊이-불변 readout + 집계 변경 (+커리큘럼 aux).

D1: max-pool readout(모든 T의 쌍 특징 최대) + Noisy-OR, L=2만 학습 → L=4/6 평가
D2: max-pool + max 집계 (과합성 억제)
D3: max-pool + aux(h=4,6 라벨을 같은 그래프에서 계산) — 커리큘럼(별도 표기)
게이트(순수 외삽): D1/D2 L4 ≥ 0.90.
"""
import json, random, sys, time
from pathlib import Path
import torch
import torch.nn as nn
import torch.nn.functional as F

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pair_block import episode_L  # noqa: E402

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/depth2.txt'


def reach_L(rel, L, ents):
    cur = {(x, x) for x in ents}
    for h in range(L):
        nxt = set()
        for (a, b) in cur:
            for (c, d) in rel[h % 2]:
                if b == c:
                    nxt.add((a, d))
        cur = nxt
    return cur


class BlockV2(nn.Module):
    def __init__(self, T=6, agg='noisyor', h=32):
        super().__init__()
        self.T = T
        self.agg = agg
        self.node = nn.Sequential(nn.Linear(4, h), nn.ReLU(), nn.Linear(h, 1))
        self.mix = nn.Linear(4, 2)
        self.self_gate = nn.Parameter(torch.zeros(2))
        self.read = nn.Sequential(nn.Linear(2 + 8, h), nn.ReLU(), nn.Linear(h, 1))

    def forward(self, R, q):
        n = R.shape[0]
        feats = torch.zeros(n, 4)
        feats[q[0], 0] = 1; feats[q[1], 1] = 1
        feats[:, 2] = R.sum(0).mean(-1) / max(1.0, n - 1)
        feats[:, 3] = R.sum(1).mean(-1) / max(1.0, n - 1)
        g = (1 - torch.sigmoid(self.node(feats))).squeeze(-1)
        R = R * 1.0
        pair_feats = []
        for _ in range(self.T):
            comps = []
            for p in range(2):
                for qq in range(2):
                    comps.append(torch.clamp(R[:, :, p] @ torch.diag(g) @ R[:, :, qq], 0, 1))
            C = torch.clamp(self.mix(torch.stack(comps, -1)), 0, 1)
            Cs = torch.clamp(R * torch.sigmoid(self.self_gate).view(1, 1, -1), 0, 1)
            if self.agg == 'max':
                R = torch.maximum(R, torch.maximum(C, Cs))
            else:
                R = 1 - (1 - R) * (1 - C) * (1 - Cs)
            R = torch.clamp(R, 0, 1)
            pair_feats.append(R[q[0], q[1]])
        pf = torch.stack(pair_feats)                    # (T, 2)
        pooled = pf.max(dim=0).values                   # 깊이-불변 max-pool
        x = torch.cat([pooled, feats[q[0]], feats[q[1]]])
        return self.read(x).squeeze(-1), pf


def train(arm, steps=900, seed=0):
    torch.manual_seed(seed); rng = random.Random(seed)
    agg = 'max' if arm == 'D2' else 'noisyor'
    m = BlockV2(T=6, agg=agg)
    opt = torch.optim.Adam(m.parameters(), lr=2e-3)
    for it in range(steps):
        L = 2
        ep = episode_L(L, rng)
        if ep is None:
            continue
        lo, pf = m(ep['R'], ep['q'])
        loss = F.binary_cross_entropy_with_logits(lo, torch.tensor(float(ep['y'])))
        if arm == 'D3':
            # 커리큘럼: 같은 그래프에서 h=4,6 라벨 계산 (별도 표기)
            ents = list(range(8))
            rel = [set(), set()]
            for a in range(8):
                for b in range(8):
                    if ep['R'][a, b, 0] > 0.5:
                        rel[0].add((a, b))
                    if ep['R'][a, b, 1] > 0.5:
                        rel[1].add((a, b))
            for idx, h in ((3, 4), (5, 6)):
                if idx < pf.shape[0]:
                    yh = float((ep['q'][0], ep['q'][1]) in reach_L(rel, h, ents))
                    loss = loss + 0.3 * F.binary_cross_entropy_with_logits(
                        pf[idx, 0] * 10, torch.tensor(yh))
        opt.zero_grad(); loss.backward(); opt.step()
    return m


def eval_acc(m, L, N=120, seed=500):
    rng = random.Random(seed); ok = 0; got = 0
    with torch.no_grad():
        for _ in range(N):
            ep = episode_L(L, rng)
            if ep is None:
                continue
            got += 1
            lo, _ = m(ep['R'], ep['q'])
            ok += int((torch.sigmoid(lo) > 0.5).item() == bool(ep['y']))
    return ok / max(1, got)


def main():
    L = []
    t0 = time.perf_counter()
    rows = {}
    for arm in ('D1', 'D2', 'D3'):
        m = train(arm)
        acc = [eval_acc(m, l) for l in (2, 4, 6)]
        rows[arm] = acc
        L.append('DEPTH2 arm=%s agg=%s L2=%.2f L4=%.2f L6=%.2f'
                 % (arm, 'max' if arm == 'D2' else 'noisyor', acc[0], acc[1], acc[2]))
    pure = max(rows['D1'][1], rows['D2'][1])
    L.append('DEPTH2 pure_extrap_best_L4=%.2f (gate 0.90) curriculum_L4=%.2f'
             % (pure, rows['D3'][1]))
    dt = time.perf_counter() - t0
    L.append('DEPTH2-SUMMARY D1=%.2f D2=%.2f D3=%.2f wall=%.1fs'
             % (rows['D1'][1], rows['D2'][1], rows['D3'][1], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/depth2.json').write_text(json.dumps({'rows': rows, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
