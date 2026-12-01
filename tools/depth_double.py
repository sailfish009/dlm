#!/usr/bin/env python3
"""0.0338 명시적 이중화 연산자: U <- max(U, U∘U)로 최종 상태를 깊이-불변하게.

2-hop 학습 → 4/6-hop 평가. 이중화 T스텝이면 최종 U는 길이 <= 2^T 경로를 포함 →
readout이 동일 분포에서 판독(분포 이동 제거). 학습 게이트 g로 이중화 세기 조절.
게이트: L4 >= 0.90, L2 >= 0.95.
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
LOG = ROOT / 'logs/depth3.txt'


def minmax(A, B):
    """(A∘B)[i,k] = max_j min(A[i,j], B[j,k])"""
    return torch.min(A.unsqueeze(2), B.unsqueeze(0)).amax(dim=1)


class DoubleBlock(nn.Module):
    def __init__(self, T=3, h=32):
        super().__init__()
        self.T = T
        self.gate = nn.Parameter(torch.zeros(1))     # 이중화 세기
        self.read = nn.Sequential(nn.Linear(9, h), nn.ReLU(), nn.Linear(h, 1))

    def forward(self, R, q):
        n = R.shape[0]
        U = R.max(dim=-1).values
        g = torch.sigmoid(self.gate)
        for _ in range(self.T):
            U2 = minmax(U, U)
            U = torch.maximum(U, g * U2)
        feats = torch.zeros(n, 4)
        feats[q[0], 0] = 1; feats[q[1], 1] = 1
        feats[:, 2] = U[q[0]].mean(); feats[:, 3] = U[:, q[1]].mean()
        x = torch.cat([U[q[0], q[1]].view(1), feats[q[0]], feats[q[1]]])
        return self.read(x).squeeze(-1), U, float(g)


def train(steps=900, seed=0):
    torch.manual_seed(seed); rng = random.Random(seed)
    m = DoubleBlock()
    opt = torch.optim.Adam(m.parameters(), lr=2e-3)
    for it in range(steps):
        ep = episode_L(2, rng)
        if ep is None:
            continue
        lo, U, _ = m(ep['R'], ep['q'])
        loss = F.binary_cross_entropy_with_logits(lo, torch.tensor(float(ep['y'])))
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
            lo, _, _ = m(ep['R'], ep['q'])
            ok += int((torch.sigmoid(lo) > 0.5).item() == bool(ep['y']))
    return ok / max(1, got)


def main():
    L = []
    t0 = time.perf_counter()
    accs = {}
    for seed in (0, 1):
        m = train(seed=seed)
        _, _, g = m(episode_L(2, random.Random(0))['R'], (0, 1))
        acc = [eval_acc(m, l) for l in (2, 4, 6)]
        accs[seed] = acc
        L.append('DEPTH3 seed=%d T=3 L2=%.2f L4=%.2f L6=%.2f gate=%.2f'
                 % (seed, acc[0], acc[1], acc[2], g))
    L.append('DEPTH3-SUMMARY L2=%.2f L4=%.2f L6=%.2f (gate L4>=0.90)'
             % (min(accs[0][0], accs[1][0]), min(accs[0][1], accs[1][1]),
                min(accs[0][2], accs[1][2])))
    dt = time.perf_counter() - t0
    L.append('DEPTH3 wall=%.1fs' % dt)
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/depth3.json').write_text(json.dumps({'accs': accs, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
