#!/usr/bin/env python3
"""0.0338b 홉 인덱스 정확 채널 + 공유 readout.

문제 재정의: episode_L의 라벨은 '정확히 L-hop'이다. 폐쇄(U) 표현으로는 길이 구분 불가.
해법: 정확 홉 채널 R2=R1∘R1, R4=R2∘R2, R6=R4∘R2 (min-max), 공유 readout 헤드.
L=2만 학습 → L=4/6에 같은 헤드 적용.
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
LOG = ROOT / 'logs/depth4.txt'


def mm(A, B):
    return torch.min(A.unsqueeze(2), B.unsqueeze(0)).amax(dim=1)


class HopHead(nn.Module):
    def __init__(self, h=32):
        super().__init__()
        self.net = nn.Sequential(nn.Linear(9, h), nn.ReLU(), nn.Linear(h, 1))

    def forward(self, R1, q):
        n = R1.shape[0]
        R2 = mm(R1, R1)
        R4 = mm(R2, R2)
        R6 = mm(R4, R2)
        feats = torch.zeros(n, 4)
        feats[q[0], 0] = 1; feats[q[1], 1] = 1
        feats[:, 2] = R1[q[0]].mean(); feats[:, 3] = R1[:, q[1]].mean()
        outs = []
        for RL in (R2, R4, R6):
            x = torch.cat([RL[q[0], q[1]].view(1), feats[q[0]], feats[q[1]]])
            outs.append(self.net(x).squeeze(-1))
        return outs, (R2, R4, R6)


def train(steps=600, seed=0):
    torch.manual_seed(seed); rng = random.Random(seed)
    m = HopHead()
    opt = torch.optim.Adam(m.parameters(), lr=2e-3)
    for it in range(steps):
        ep = episode_L(2, rng)
        if ep is None:
            continue
        outs, _ = m(ep['R'].max(-1).values, ep['q'])
        loss = F.binary_cross_entropy_with_logits(outs[0], torch.tensor(float(ep['y'])))
        opt.zero_grad(); loss.backward(); opt.step()
    return m


def eval_acc(m, L, idx, N=120, seed=500):
    rng = random.Random(seed); ok = 0; got = 0
    with torch.no_grad():
        for _ in range(N):
            ep = episode_L(L, rng)
            if ep is None:
                continue
            got += 1
            outs, _ = m(ep['R'].max(-1).values, ep['q'])
            lo = outs[idx]
            ok += int((torch.sigmoid(lo) > 0.5).item() == bool(ep['y']))
    return ok / max(1, got)


def main():
    L = []
    t0 = time.perf_counter()
    accs = {}
    for seed in (0, 1):
        m = train(seed=seed)
        a2 = eval_acc(m, 2, 0); a4 = eval_acc(m, 4, 1); a6 = eval_acc(m, 6, 2)
        accs[seed] = [a2, a4, a6]
        L.append('DEPTH4 seed=%d exact_channels L2=%.2f L4=%.2f L6=%.2f' % (seed, a2, a4, a6))
    L.append('DEPTH4-SUMMARY L2=%.2f L4=%.2f L6=%.2f (gate L4>=0.90)'
             % (min(accs[0][0], accs[1][0]), min(accs[0][1], accs[1][1]),
                min(accs[0][2], accs[1][2])))
    dt = time.perf_counter() - t0
    L.append('DEPTH4 wall=%.1fs' % dt)
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/depth4.json').write_text(json.dumps({'accs': accs, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
