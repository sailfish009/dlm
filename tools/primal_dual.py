#!/usr/bin/env python3
"""0.0362 역축 ①: 프라이멀-듀얼 잔차 (R, λ). W1 16<n<32 벽.

프라이멀 z (n×n) + 듀얼 승수 λ_trans, λ_cyc (n×n×n, >=0).
E = pair + trans + cyc + marg + Σλ·viol + (ρ/2)Σviol²   (viol은 합; n³ 평균은 위반을 희석)
λ ← max(0, λ + ρ·viol)  (10스텝마다)
비교: 프라이멀 단독(w1_clean.solve) vs 프라이멀-듀얼. 지표: valid, 최대 위반.
"""
import json, random, sys, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from w1_clean import valid_total  # noqa: E402


def masks(n):
    idx = torch.arange(n)
    off = (idx.view(n, 1) != idx.view(1, n)).float()
    m = ((idx.view(n, 1, 1) != idx.view(1, n, 1)).float()
         * (idx.view(1, n, 1) != idx.view(1, 1, n)).float()
         * (idx.view(n, 1, 1) != idx.view(1, 1, n)).float())
    return off, m


def softmin2(a, b, beta):
    return -torch.logsumexp(torch.stack([-beta * a, -beta * b]), 0) / beta


def softmin3(a, b, c, beta):
    return -torch.logsumexp(torch.stack([-beta * a, -beta * b, -beta * c]), 0) / beta


def primal_energy(z, beta, n, off, m, lam_bin=0.1):
    pair = ((z + z.t()).abs() * off).sum() / off.sum()
    Z1 = z.unsqueeze(2).expand(n, n, n)
    Z2 = z.unsqueeze(0).expand(n, n, n)
    Zik = z.unsqueeze(1).expand(n, n, n)
    trans = torch.relu(softmin2(Z1, Z2, beta) - Zik) * m
    cyc = torch.relu(softmin3(Z1, Z2, z.t().unsqueeze(1).expand(n, n, n), beta)) * m
    marg = (torch.relu(1 - z.abs()) * off).sum() / off.sum()
    return pair + trans.sum() / m.sum() + cyc.sum() / m.sum() + lam_bin * marg, trans, cyc


def solve_dual(n, seed, steps=300, lr=0.05, rho=2.0, dual_every=10,
               betas=(1, 2, 4, 8, 16, 32, 64), lam_bin=0.1):
    torch.manual_seed(seed)
    off, m = masks(n)
    z = (torch.randn(n, n) * 0.5).requires_grad_(True)
    Lt = torch.zeros(n, n, n); Lc = torch.zeros(n, n, n)
    opt = torch.optim.Adam([z], lr=lr)
    hist = []
    for t in range(steps):
        beta = betas[min(len(betas) - 1, t * len(betas) // steps)]
        opt.zero_grad()
        Ep, trans, cyc = primal_energy(z, beta, n, off, m, lam_bin)
        dual = (Lt * trans).mean() + (Lc * cyc).mean() \
            + 0.5 * rho * ((trans ** 2).mean() + (cyc ** 2).mean())
        E = Ep + dual
        E.backward(); opt.step()
        with torch.no_grad():
            z.data = (z.data - z.data.t()) / 2
            z.diagonal().fill_(0)
        if (t + 1) % dual_every == 0:
            with torch.no_grad():
                Lt = torch.clamp(Lt + rho * trans.detach(), min=0, max=50.0)
                Lc = torch.clamp(Lc + rho * cyc.detach(), min=0, max=50.0)
                hist.append((float(trans.detach().max()), float(cyc.detach().max()),
                             float(Lt.max()), float(Lc.max())))
    with torch.no_grad():
        R = (z > 0.5).int()
        mx = max(float(trans.detach().max()), float(cyc.detach().max()))
        return R, float(E.detach()), mx, hist, z.detach()


def violations_hard(R, n):
    """이진 R에서 실제 위반 triple 수."""
    tr = cy = 0
    Rl = R.tolist()
    for i in range(n):
        for j in range(n):
            if i == j or not Rl[i][j]:
                continue
            for k in range(n):
                if k in (i, j):
                    continue
                if Rl[j][k] and not Rl[i][k]:
                    tr += 1
                if Rl[k][i] and not Rl[k][j]:
                    tr += 1
    for i in range(n):
        for j in range(n):
            for k in range(n):
                if Rl[i][j] and Rl[j][k] and Rl[k][i]:
                    cy += 1
    return tr, cy


def main():
    from w1_clean import solve
    L = []
    t0 = time.perf_counter()
    for n in (16, 32, 48):
        base_v = dual_v = 0
        bmax = []; dmax = []; lam = []; fin = 0
        for seed in range(10):
            Rb, Eb, zb = solve(n, seed)
            base_v += int(valid_total(Rb, n))
            btr, bcy = violations_hard(Rb, n); bmax.append(max(btr, bcy))
            Rd, Ed, mx, hist, zd = solve_dual(n, seed)
            dual_v += int(valid_total(Rd, n))
            dtr, dcy = violations_hard(Rd, n); dmax.append(max(dtr, dcy))
            fin += int(torch.isfinite(zd).all())
            lam.append(hist[-1][2] if hist else 0.0)
        L.append('PD n=%d base_valid=%d/10 dual_valid=%d/10 base_maxviol=%.0f dual_maxviol=%.0f lam_max=%.2f finite=%d/10'
                 % (n, base_v, dual_v, sum(bmax) / len(bmax), sum(dmax) / len(dmax),
                    sum(lam) / len(lam), fin))
    dt = time.perf_counter() - t0
    L.append('PD-SUMMARY wall=%.1fs' % dt)
    print('\n'.join(L))
    (ROOT / 'logs/primal_dual.txt').write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/primal_dual.json').write_text(json.dumps({'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
