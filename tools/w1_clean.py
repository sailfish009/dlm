#!/usr/bin/env python3
"""0.0341 W1 청정 에너지: 대각 제외 + i≠k + 이진화 마진, 전순서/부분순서.

에너지 = Σ_{i≠j} |z_ij+z_ji|/Np
       + Σ_{i≠j≠k, i≠k} relu(softmin(z_ij,z_jk) − z_ik)/Nt
       + Σ_{i≠j≠k} relu(softmin(z_ij,z_jk,z_ki))/Nt
       + λ·Σ_{i≠j} relu(1−|z_ij|)/Np        (이진화 마진; z=0 자명해 회피)
부분순서: 관측 쌍 fit 항 추가 (pos: relu(0.5−z), neg: relu(z+0.5))
검증: 추이성·반대칭·(전순서) 정확히 한 방향.
"""
import json, random, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/w1clean.txt'


def energy(z, beta, n, lam=0.1, obs=None):
    idx = torch.arange(n)
    off = (idx.view(n, 1) != idx.view(1, n)).float()
    pair = ((z + z.t()).abs() * off).sum() / off.sum()
    Z1 = z.unsqueeze(2).expand(n, n, n)
    Z2 = z.unsqueeze(0).expand(n, n, n)
    Zik = z.unsqueeze(1).expand(n, n, n)
    S2 = -torch.logsumexp(torch.stack([-beta * Z1, -beta * Z2]), 0) / beta
    S3 = -torch.logsumexp(torch.stack([-beta * Z1, -beta * Z2,
                                       -beta * z.t().unsqueeze(1).expand(n, n, n)]), 0) / beta
    m = ((idx.view(n, 1, 1) != idx.view(1, n, 1)).float()
         * (idx.view(1, n, 1) != idx.view(1, 1, n)).float()
         * (idx.view(n, 1, 1) != idx.view(1, 1, n)).float())   # i≠k 포함
    trans = (torch.relu(S2 - Zik) * m).sum() / m.sum()
    cyc = (torch.relu(S3) * m).sum() / m.sum()
    marg = (torch.relu(1 - z.abs()) * off).sum() / off.sum()
    E = pair + trans + cyc + lam * marg
    if obs:
        fit = torch.tensor(0.0)
        for (a, b, y) in obs:
            fit = fit + (torch.relu(0.5 - z[a, b]) if y else torch.relu(z[a, b] + 0.5))
        E = E + 0.5 * fit / len(obs)
    return E


def solve(n, seed, steps=250, lr=0.1, lam=0.1, obs=None, betas=(1, 2, 4, 8, 16, 32, 64)):
    torch.manual_seed(seed)
    z = (torch.randn(n, n) * 0.5).requires_grad_(True)
    opt = torch.optim.Adam([z], lr=lr)
    E = torch.tensor(0.0)
    for t in range(steps):
        beta = betas[min(len(betas) - 1, t * len(betas) // steps)]
        opt.zero_grad()
        E = energy(z, beta, n, lam, obs)
        E.backward()
        opt.step()
        with torch.no_grad():
            z.data = (z.data - z.data.t()) / 2
            z.diagonal().fill_(0)
    with torch.no_grad():
        return (z > 0.5).int(), float(E.detach()), z.detach()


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
    A = {(i, j) for i in range(n) for j in range(i + 1, n) if rng.random() < 0.3}
    R = set(A)
    for _ in range(n):
        R |= {(a, d) for (a, b) in R for (c, d) in R if b == c}
    return R


def main():
    import os
    L = []
    t0 = time.perf_counter()
    smoke = os.environ.get('W1C_SMOKE') == '1'

    # 전순서 청정 스케일링 + 수리 + tie 진단
    from w1_scale import repair
    for n in ((16,) if smoke else (16, 32, 48)):
        ok = okr = 0
        es = []; fl = []; ties = []
        for seed in range(4 if smoke else 10):
            R, E, z = solve(n, seed)
            ok += int(valid_total(R, n))
            es.append(E)
            rr, f = repair(R, n, maxit=500)
            okr += int(valid_total(rr, n)); fl.append(f)
            off = ~torch.eye(n, dtype=torch.bool)
            ties.append(float(((z.abs() < 0.5) & off).float().sum() / off.sum()))
        L.append('W1C total n=%d valid=%d/%d repair=%d/%d E_mean=%.3f ties=%.3f flips=%.1f'
                 % (n, ok, len(es), okr, len(es), sum(es) / len(es),
                    sum(ties) / len(ties), sum(fl) / len(fl)))

    if smoke:
        print('\n'.join(L)); return
    # 부분순서: 관측 쌍 fit + 청정 에너지
    for n in (8, 12):
        ok = 0; acc = 0
        for seed in range(10):
            rng = random.Random(seed)
            Rtrue = rand_poset(n, rng)
            obs, held = [], []
            for (a, b) in sorted(Rtrue):
                obs.append((a, b, 1))
            for _ in range(len(obs)):
                a, b = rng.randrange(n), rng.randrange(n)
                if a != b and (a, b) not in Rtrue:
                    obs.append((a, b, 0))
            rng.shuffle(obs)
            held = obs[:8]; obs = obs[8:]
            R, E, z = solve(n, seed, obs=obs)
            ok += int(valid_partial(R, n))
            acc += sum(1 for (a, b, y) in held if bool(R[a][b]) == bool(y)) / len(held)
        L.append('W1C partial n=%d valid=%d/10 held_acc=%.2f' % (n, ok, acc / 10))

    dt = time.perf_counter() - t0
    L.append('W1C-SUMMARY total_valid=%s partial_valid=%s wall=%.1fs'
             % ([l.split('valid=')[1].split()[0] for l in L if 'total' in l],
                [l.split('valid=')[1].split()[0] for l in L if 'partial' in l], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/w1clean.json').write_text(json.dumps({'lines': L, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
