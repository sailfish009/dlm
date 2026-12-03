#!/usr/bin/env python3
"""0.0344 W1 활성 위반 에너지 + 진짜 부분순서.

처방: trans/cyc를 전체 n³ 평균 대신 **최대 위반**(희석 제거), 임계 z>0.
전순서: 반대칭 투영 유지.
부분순서: 반대칭 투영/마진 제거, 비대칭성만 relu(softmin(z_ij,z_ji)) + 추이 + 관측 fit, 0 허용.
"""
import json, random, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/w1active.txt'


def viols(z, beta, n):
    idx = torch.arange(n)
    Z1 = z.unsqueeze(2).expand(n, n, n)
    Z2 = z.unsqueeze(0).expand(n, n, n)
    Zik = z.unsqueeze(1).expand(n, n, n)
    S2 = -torch.logsumexp(torch.stack([-beta * Z1, -beta * Z2]), 0) / beta
    S3 = -torch.logsumexp(torch.stack([-beta * Z1, -beta * Z2,
                                       -beta * z.t().unsqueeze(1).expand(n, n, n)]), 0) / beta
    m = ((idx.view(n, 1, 1) != idx.view(1, n, 1)).float()
         * (idx.view(1, n, 1) != idx.view(1, 1, n)).float()
         * (idx.view(n, 1, 1) != idx.view(1, 1, n)).float())
    trans = (torch.relu(S2 - Zik) * m).max()
    cyc = (torch.relu(S3) * m).max()
    return trans, cyc


def solve_total(n, seed, steps=300, lr=0.1, betas=(1, 2, 4, 8, 16, 32, 64)):
    torch.manual_seed(seed)
    z = (torch.randn(n, n) * 0.5).requires_grad_(True)
    opt = torch.optim.Adam([z], lr=lr)
    for t in range(steps):
        beta = betas[min(len(betas) - 1, t * len(betas) // steps)]
        opt.zero_grad()
        off = ~torch.eye(n, dtype=torch.bool)
        pair = ((z + z.t()).abs() * off).sum() / off.sum()
        tr, cy = viols(z, beta, n)
        E = pair + tr + cy
        E.backward(); opt.step()
        with torch.no_grad():
            z.data = (z.data - z.data.t()) / 2
            z.diagonal().fill_(0)
    with torch.no_grad():
        return (z > 0).int(), float(E.detach())


def valid_total(R, n):
    if any(R[i][i] != 0 for i in range(n)):
        return False
    if any(R[i][j] + R[j][i] != 1 for i in range(n) for j in range(n) if i != j):
        return False
    return all(not (R[i][j] and R[j][k]) or R[i][k]
               for i in range(n) for j in range(n) for k in range(n))


def valid_partial(R, n):
    if any(R[i][i] != 0 for i in range(n)):
        return False
    if any(R[i][j] and R[j][i] for i in range(n) for j in range(n) if i != j):
        return False
    return all(not (R[i][j] and R[j][k]) or R[i][k]
               for i in range(n) for j in range(n) for k in range(n))


def rand_poset(n, rng):
    A = {(i, j) for i in range(n) for j in range(i + 1, n) if rng.random() < 0.35}
    R = set(A)
    for _ in range(n):
        R |= {(a, d) for (a, b) in R for (c, d) in R if b == c}
    return R


def solve_partial(n, seed, obs, steps=300, lr=0.1, lam=0.05,
                  betas=(1, 2, 4, 8, 16, 32, 64)):
    torch.manual_seed(seed)
    z = (torch.randn(n, n) * 0.5).requires_grad_(True)
    opt = torch.optim.Adam([z], lr=lr)
    idx = torch.arange(n)
    m2 = (idx.view(n, 1) != idx.view(1, n)).float()
    for t in range(steps):
        beta = betas[min(len(betas) - 1, t * len(betas) // steps)]
        opt.zero_grad()
        tr, cy = viols(z, beta, n)
        Sasym = -torch.logsumexp(torch.stack([-beta * z, -beta * z.t()]), 0) / beta
        asym = (torch.relu(Sasym) * m2).max()
        fit = torch.tensor(0.0)
        for (a, b, y) in obs:
            fit = fit + (torch.relu(0.5 - z[a, b]) if y else torch.relu(z[a, b] + 0.5))
        sparse = (torch.relu(z) * m2).sum() / m2.sum()      # 최소 폐쇄 희소성
        E = tr + cy + asym + 0.5 * fit / len(obs) + lam * sparse
        E.backward(); opt.step()
        with torch.no_grad():
            z.diagonal().fill_(0)
    with torch.no_grad():
        return (z > 0).int()


def main():
    L = []
    t0 = time.perf_counter()
    for n in (16, 32, 48):
        ok = 0
        for seed in range(10):
            R, E = solve_total(n, seed)
            ok += int(valid_total(R, n))
        L.append('W1A total n=%d valid=%d/10 (max-viol)' % (n, ok))
    for n in (8, 12):
        ok = 0; match = 0; fitr = 0; extra = 0
        for seed in range(8):
            rng = random.Random(seed)
            Rtrue = rand_poset(n, rng)
            obs = [(a, b, 1) for (a, b) in Rtrue]
            for _ in range(len(obs)):
                a, b = rng.randrange(n), rng.randrange(n)
                if a != b and (a, b) not in Rtrue:
                    obs.append((a, b, 0))
            rng.shuffle(obs)
            R = solve_partial(n, seed, obs)
            ok += int(valid_partial(R, n))
            match += int(int(R.sum()) == len(Rtrue))
            fitr += sum(1 for (a, b, y) in obs if bool(R[a][b]) == bool(y)) / len(obs)
            extra += int(R.sum()) - len(Rtrue)
        L.append('W1A partial n=%d valid=%d/8 edge_count_match=%d/8 fit=%.3f extra_edges=%.1f'
                 % (n, ok, match, fitr / 8, extra / 8))
    dt = time.perf_counter() - t0
    L.append('W1A-SUMMARY total=%s partial=%s wall=%.1fs'
             % ([l.split('valid=')[1].split()[0] for l in L if 'total' in l],
                [l.split('valid=')[1].split()[0] for l in L if 'partial' in l], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/w1active.json').write_text(json.dumps({'lines': L, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
