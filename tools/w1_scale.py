#!/usr/bin/env python3
"""0.0334 W1 스케일링: 수정된 하향 블록 vs 버그 블록, n=4..16.

수정: 추이 항 target = z[i,k] (기존 버그: z[i,j]).
측정: 블록 단독 성공률, 수리 후 성공률, 평균 flip, wall-time.
메커니즘: 두 변형이 실제로 다른 결과를 내는지, 경사가 흐르는지 확인.
"""
import json, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/w1scale.txt'


def energy(z, beta, n, buggy=False):
    pair = (z + z.t()).abs().sum() / (n * (n - 1))
    Z1 = z.unsqueeze(2).expand(n, n, n)          # z[i,j]
    Z2 = z.unsqueeze(0).expand(n, n, n)          # z[j,k]
    S2 = -torch.logsumexp(torch.stack([-beta * Z1, -beta * Z2]), 0) / beta
    S3 = -torch.logsumexp(torch.stack([-beta * Z1, -beta * Z2,
                                       -beta * z.t().unsqueeze(1).expand(n, n, n)]), 0) / beta
    idx = torch.arange(n)
    m = ((idx.view(n, 1, 1) != idx.view(1, n, 1)).float()
         * (idx.view(1, n, 1) != idx.view(1, 1, n)).float())
    if buggy:
        # 기존 버그: relu(z[i,j] - softmin)  (추이 위반 부호/인덱스 오류)
        target = z.unsqueeze(2).expand(n, n, n)
        trans = (torch.relu(target - S2) * m).sum() / m.sum()
    else:
        # 수정: relu(softmin(z[i,j], z[j,k]) - z[i,k])
        Zik = z.unsqueeze(1).expand(n, n, n)
        trans = (torch.relu(S2 - Zik) * m).sum() / m.sum()
    cyc = (torch.relu(S3) * m).sum() / m.sum()
    return pair + trans + cyc


def solve(n, seed, steps=250, lr=0.1, buggy=False, betas=(1, 2, 4, 8, 16, 32, 64)):
    torch.manual_seed(seed)
    z = (torch.randn(n, n) * 0.5).requires_grad_(True)
    opt = torch.optim.Adam([z], lr=lr)
    for t in range(steps):
        beta = betas[min(len(betas) - 1, t * len(betas) // steps)]
        opt.zero_grad()
        E = energy(z, beta, n, buggy=buggy)
        E.backward()
        opt.step()
        with torch.no_grad():
            z.data = (z.data - z.data.t()) / 2
            z.diagonal().fill_(-1e9)
    with torch.no_grad():
        return (z > 0).int(), float(E.detach())


def valid(h, n):
    R = h.tolist()
    if any(R[i][i] != 0 for i in range(n)):
        return False
    if any(R[i][j] + R[j][i] != 1 for i in range(n) for j in range(n) if i != j):
        return False
    return all(not (R[i][j] and R[j][k]) or R[i][k]
               for i in range(n) for j in range(n) for k in range(n))


def repair(h, n, maxit=200):
    R = h.tolist()
    flips = 0
    for _ in range(maxit):
        found = None
        for i in range(n):
            for j in range(n):
                for k in range(n):
                    if len({i, j, k}) == 3 and R[i][j] and R[j][k] and R[k][i]:
                        found = (i, j, k); break
                if found: break
            if found: break
        if not found:
            break
        i, j, k = found
        R[k][i], R[i][k] = 0, 1
        flips += 1
    return torch.tensor(R), flips


def main():
    import os
    L = []
    t0 = time.perf_counter()

    # 메커니즘: 경사 흐름 + 두 변형 차이
    torch.manual_seed(0)
    z = (torch.randn(6, 6) * 0.5).requires_grad_(True)
    E = energy(z, 4, 6)
    E.backward()
    g = float(z.grad.norm())
    L.append('W1S mechanism grad_norm=%.2e' % g)
    assert g > 0
    hf, _ = solve(6, 0)
    L.append('W1S fixed n=6 valid=%d' % int(valid(hf, 6)))
    assert valid(hf, 6)

    seeds = int(os.environ.get('W1S_SEEDS', '20'))
    rows = []
    # 대조: 버그 공식 성능 (n>=8에서 붕괴하는지)
    for n in (8, 12, 16):
        okb = sum(int(valid(solve(n, s, buggy=True)[0], n)) for s in range(seeds))
        L.append('W1S buggy n=%d valid=%.2f' % (n, okb / seeds))
    for n in (4, 6, 8, 12, 16):
        t = time.perf_counter()
        ok = okr = 0
        flips = []
        for seed in range(seeds):
            h, _ = solve(n, seed)
            ok += int(valid(h, n))
            r, f = repair(h, n)
            okr += int(valid(r, n))
            flips.append(f)
        dt = time.perf_counter() - t
        rows.append((n, ok / seeds, okr / seeds, sum(flips) / seeds, dt))
        L.append('W1S n=%d block=%.2f repair=%.2f flips_mean=%.2f wall=%.1fs'
                 % (n, ok / seeds, okr / seeds, sum(flips) / seeds, dt))

    dt = time.perf_counter() - t0
    L.append('W1S-SUMMARY block=%s repair=%s flips=%s wall=%.1fs'
             % ([round(r[1], 2) for r in rows], [round(r[2], 2) for r in rows],
                [round(r[3], 2) for r in rows], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/w1scale.json').write_text(json.dumps({'rows': rows, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
