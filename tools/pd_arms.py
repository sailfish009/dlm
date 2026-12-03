#!/usr/bin/env python3
"""0.0369 PD 강화: 4-arm 분해 + n=64 + 부분순서 + blame 정확도.

arm A: mean only                  (pair+marg+trans.mean+cyc.mean)
arm B: + ρ 2차 증강항              (λ 없음)
arm C: + λ 선형항만                (ρ 없음)
arm D: + both (0.0362 현행)
판정: D>C>B>A 이면 "듀얼이 본질"; B≈D 이면 "2차 벌점이면 충분"(정직).
blame: λ 상위 triple이 실제 위반 triple을 지목하는가(top-1, top-3).
"""
import json, random, sys, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from w1_clean import valid_total, valid_partial, rand_poset  # noqa: E402
from primal_dual import masks, softmin2, softmin3  # noqa: E402

LOG = ROOT / 'logs/pd_arms.txt'


def core(z, beta, n, off, m):
    pair = ((z + z.t()).abs() * off).sum() / off.sum()
    marg = (torch.relu(1 - z.abs()) * off).sum() / off.sum()
    Z1 = z.unsqueeze(2).expand(n, n, n)
    Z2 = z.unsqueeze(0).expand(n, n, n)
    Zik = z.unsqueeze(1).expand(n, n, n)
    trans = torch.relu(softmin2(Z1, Z2, beta) - Zik) * m
    cyc = torch.relu(softmin3(Z1, Z2, z.t().unsqueeze(1).expand(n, n, n), beta)) * m
    return pair + marg, trans, cyc


def fit_term(z, obs, beta):
    if not obs:
        return torch.tensor(0.0)
    s = torch.tensor(0.0)
    for (a, b, y) in obs:
        s = s + (torch.relu(0.5 - z[a, b]) if y else torch.relu(z[a, b] + 0.5))
    return 0.5 * s / len(obs)


def solve_arm(arm, n, seed, steps=300, lr=0.1, rho=2.0, lam_bin=0.1, obs=None,
              betas=(1, 2, 4, 8, 16, 32, 64)):
    torch.manual_seed(seed)
    off, m = masks(n)
    z = (torch.randn(n, n) * 0.5).requires_grad_(True)
    Lt = torch.zeros(n, n, n); Lc = torch.zeros(n, n, n)
    opt = torch.optim.Adam([z], lr=lr)
    for t in range(steps):
        beta = betas[min(len(betas) - 1, t * len(betas) // steps)]
        opt.zero_grad()
        base_pair, trans, cyc = core(z, beta, n, off, m)
        E = base_pair + trans.mean() + cyc.mean() + fit_term(z, obs, beta)
        if arm in ('B', 'D'):
            E = E + 0.5 * rho * ((trans ** 2).mean() + (cyc ** 2).mean())
        if arm in ('C', 'D'):
            E = E + (Lt * trans).mean() + (Lc * cyc).mean()
        E.backward(); opt.step()
        with torch.no_grad():
            z.data = (z.data - z.data.t()) / 2
            z.diagonal().fill_(0)
        if arm in ('C', 'D') and (t + 1) % 10 == 0:
            with torch.no_grad():
                Lt = torch.clamp(Lt + rho * trans.detach(), 0, 50)
                Lc = torch.clamp(Lc + rho * cyc.detach(), 0, 50)
    with torch.no_grad():
        R = (z > 0.5).int()
    return R, z.detach(), Lt, Lc


def blame_precision(n=32, seed=0, steps=150):
    """λ 상위 triple이 그 시점 실제 위반 triple을 지목하는가."""
    off, m = masks(n)
    torch.manual_seed(seed)
    z = (torch.randn(n, n) * 0.5).requires_grad_(True)
    Lt = torch.zeros(n, n, n); Lc = torch.zeros(n, n, n)
    opt = torch.optim.Adam([z], lr=0.1)
    betas = (1, 2, 4, 8, 16, 32, 64)
    hits1 = hits3 = tot = 0
    for t in range(steps):
        beta = betas[min(len(betas) - 1, t * len(betas) // steps)]
        opt.zero_grad()
        bp, trans, cyc = core(z, beta, n, off, m)
        E = bp + trans.mean() + cyc.mean() + 0.5 * 2.0 * ((trans ** 2).mean() + (cyc ** 2).mean()) \
            + (Lt * trans).mean() + (Lc * cyc).mean()
        E.backward(); opt.step()
        with torch.no_grad():
            z.data = (z.data - z.data.t()) / 2
            z.diagonal().fill_(0)
            Lt = torch.clamp(Lt + 2.0 * trans.detach(), 0, 50)
            Lc = torch.clamp(Lc + 2.0 * cyc.detach(), 0, 50)
        if (t + 1) % 30 == 0:
            with torch.no_grad():
                v = (trans + cyc).reshape(-1)
                lam = (Lt + Lc).reshape(-1)
                viol = set(torch.nonzero(v > 1e-3).flatten().tolist())
                if not viol:
                    continue
                top1 = int(lam.argmax())
                top3 = set(lam.topk(3).indices.tolist())
                hits1 += int(top1 in viol)
                hits3 += int(bool(top3 & viol))
                tot += 1
    return (hits1 / tot if tot else 0.0), (hits3 / tot if tot else 0.0), tot


def main():
    L = []
    t0 = time.perf_counter()
    # (1) 전순서 n=32/48/64
    for n, seeds in ((32, 2), (48, 2), (64, 2)):
        res = {}
        for arm in 'ABCD':
            v = 0; mx = []
            for s in range(seeds):
                R, z, Lt, Lc = solve_arm(arm, n, s)
                v += int(valid_total(R, n))
            res[arm] = v
        L.append('PDA total n=%d seeds=%d A=%d/%d B=%d/%d C=%d/%d D=%d/%d'
                 % (n, seeds, res['A'], seeds, res['B'], seeds, res['C'], seeds, res['D'], seeds))
    # (2) 부분순서 + 관측 n=12
    n = 12; seeds = 3
    res = {}
    for arm in 'ABCD':
        v = 0; acc = []
        rng = random.Random(1)
        for s in range(seeds):
            Rtrue = rand_poset(n, rng)
            pairs = [(i, j) for i in range(n) for j in range(n) if i != j]
            rng.shuffle(pairs)
            obs = [(i, j, 1 if (i, j) in Rtrue else 0) for (i, j) in pairs[:24]]
            R, z, _, _ = solve_arm(arm, n, s, obs=obs)
            v += int(valid_partial(R, n))
        res[arm] = v
    L.append('PDA partial n=12 seeds=%d A=%d B=%d C=%d D=%d' % (seeds, res['A'], res['B'], res['C'], res['D']))
    # (3) blame (3시드)
    hs = [blame_precision(32, s, 300) for s in range(3)]
    h1 = sum(h[0] for h in hs) / len(hs); h3 = sum(h[1] for h in hs) / len(hs)
    L.append('PDA blame top1=%.2f top3=%.2f n_eval=%d' % (h1, h3, sum(h[2] for h in hs)))
    L.append('PDA-SUMMARY wall=%.1fs' % (time.perf_counter() - t0))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/pd_arms.json').write_text(json.dumps({'wall': time.perf_counter() - t0}, indent=1) + '\n')


if __name__ == '__main__':
    main()
