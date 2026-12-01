#!/usr/bin/env python3
"""0.0327 W1: 하향 AND-블록 (개념→인스턴스) + 국소 수리.

블록: 관계 로짓 z (반대칭 투영), 제약 에너지 = |z+z^T| + 추이 + 삼각순환 페널티(softmin)
      가중치 공유 경사 하강 + beta 어닐링 → 반올림.
수리: 반올림된 토너먼트에서 3-순환을 찾아 한 간선을 뒤집는 국소 절차 (모델 열거/솔버 아님).
검증: 독립 체커(전순서 판정). labels=0.
"""
import json, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/w1.txt'


def energy(z, beta, n):
    pair = (z + z.t()).abs().sum() / (n * (n - 1))
    Z1 = z.unsqueeze(2).expand(n, n, n)
    Z2 = z.unsqueeze(0).expand(n, n, n)
    S2 = -torch.logsumexp(torch.stack([-beta * Z1, -beta * Z2]), 0) / beta
    S3 = -torch.logsumexp(torch.stack([-beta * Z1, -beta * Z2, -beta * z.t().unsqueeze(1).expand(n, n, n)]), 0) / beta
    target = z.unsqueeze(2).expand(n, n, n)
    idx = torch.arange(n)
    m = ((idx.view(n, 1, 1) != idx.view(1, n, 1)).float()
         * (idx.view(1, n, 1) != idx.view(1, 1, n)).float())
    trans = (torch.relu(target - S2) * m).sum() / m.sum()
    cyc = (torch.relu(S3) * m).sum() / m.sum()
    return pair + trans + cyc


def solve(n, seed, steps=400, lr=0.1, betas=(1, 2, 4, 8, 16, 32, 64)):
    torch.manual_seed(seed)
    z = (torch.randn(n, n) * 0.5).requires_grad_(True)
    opt = torch.optim.Adam([z], lr=lr)
    for t in range(steps):
        beta = betas[min(len(betas) - 1, t * len(betas) // steps)]
        opt.zero_grad()
        E = energy(z, beta, n)
        E.backward()
        opt.step()
        with torch.no_grad():
            z.data = (z.data - z.data.t()) / 2
            z.diagonal().fill_(-1e9)
    with torch.no_grad():
        return (z > 0).int()


def valid(h, n):
    R = h.tolist()
    if any(R[i][i] != 0 for i in range(n)):
        return False
    if any(R[i][j] + R[j][i] != 1 for i in range(n) for j in range(n) if i != j):
        return False
    return all(not (R[i][j] and R[j][k]) or R[i][k]
               for i in range(n) for j in range(n) for k in range(n))


def repair(h, n, maxit=80):
    R = h.tolist()
    flips = 0
    for _ in range(maxit):
        found = None
        for i in range(n):
            for j in range(n):
                for k in range(n):
                    if len({i, j, k}) == 3 and R[i][j] and R[j][k] and R[k][i]:
                        found = (i, j, k)
                        break
                if found:
                    break
            if found:
                break
        if not found:
            break
        i, j, k = found
        R[k][i], R[i][k] = 0, 1
        flips += 1
    return torch.tensor(R), flips


def main():
    import os
    off = int(os.environ.get('W1_SEED', '0'))
    L = []
    t0 = time.perf_counter()
    import random
    rng = random.Random(0)
    rows = []
    for n in (4, 5, 6, 8):
        okb = okr = 0
        flips = []
        for seed in range(off, off + 20):
            h = solve(n, seed)
            okb += int(valid(h, n))
            r, f = repair(h, n)
            okr += int(valid(r, n))
            flips.append(f)
        rand_ok = 0
        for _ in range(200):
            M = torch.zeros(n, n, dtype=torch.int)
            for i in range(n):
                for j in range(i + 1, n):
                    if rng.random() < 0.5:
                        M[i, j] = 1
                    else:
                        M[j, i] = 1
            rand_ok += int(valid(M, n))
        L.append('W1 n=%d block_valid=%d/20 repair_valid=%d/20 flips_mean=%.2f random=%d/200'
                 % (n, okb, okr, sum(flips) / len(flips), rand_ok))
        rows.append((n, okb / 20, okr / 20, sum(flips) / len(flips)))

    h = solve(4, 0)
    r, f = repair(h, 4)
    L.append('W1 sample n=4 block=%s repair_valid=%d flips=%d' % (h.tolist(), int(valid(r, 4)), f))

    dt = time.perf_counter() - t0
    L.append('W1-SUMMARY block_rates=%s repair_rates=%s solver_calls=0 labels=0 wall=%.1fs'
             % ([x[1] for x in rows], [x[2] for x in rows], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/w1.json').write_text(json.dumps({'rows': rows, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
