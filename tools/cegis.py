#!/usr/bin/env python3
"""0.0366 ⑥ CEGIS 위조자: 평균 손실 E[ℓ] → 최대 위반 max_x viol(x).

arm A: 평균 프라이멀 (w1_clean 관행)          — 0.0362 기준 1/10, 0/10
arm B: CEGIS 최악 triple top-M 국소 벌점 (듀얼 없음)
arm C: 듀얼 승수 (0.0362)                     — 10/10, 10/10
판정: B가 A를 이기고 C에 근접하면 "핵심은 최대 집계"임이 증명된다.
지표: valid, 위반 0 도달 스텝, 스텝당 비용.
"""
import json, sys, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from w1_clean import valid_total, valid_partial, solve  # noqa: E402
from primal_dual import masks, softmin2, softmin3, solve_dual  # noqa: E402

LOG = ROOT / 'logs/cegis.txt'


def viols(z, beta, n, off, m):
    Z1 = z.unsqueeze(2).expand(n, n, n)
    Z2 = z.unsqueeze(0).expand(n, n, n)
    Zik = z.unsqueeze(1).expand(n, n, n)
    trans = torch.relu(softmin2(Z1, Z2, beta) - Zik) * m
    cyc = torch.relu(softmin3(Z1, Z2, z.t().unsqueeze(1).expand(n, n, n), beta)) * m
    return trans, cyc


def solve_cegis(n, seed, steps=300, lr=0.1, M=32, wmax=5.0,
                betas=(1, 2, 4, 8, 16, 32, 64), lam_bin=0.1):
    torch.manual_seed(seed)
    off, m = masks(n)
    z = (torch.randn(n, n) * 0.5).requires_grad_(True)
    opt = torch.optim.Adam([z], lr=lr)
    zero_at = None
    R_zero = None
    for t in range(steps):
        beta = betas[min(len(betas) - 1, t * len(betas) // steps)]
        opt.zero_grad()
        pair = ((z + z.t()).abs() * off).sum() / off.sum()
        marg = (torch.relu(1 - z.abs()) * off).sum() / off.sum()
        trans, cyc = viols(z, beta, n, off, m)
        # 위조자: 최악 위반 top-M (평균 아님)
        tc = trans.reshape(-1).topk(M).values.mean()
        cc = cyc.reshape(-1).topk(M).values.mean()
        E = pair + lam_bin * marg + wmax * (tc + cc)
        E.backward(); opt.step()
        with torch.no_grad():
            z.data = (z.data - z.data.t()) / 2
            z.diagonal().fill_(0)
        if (t + 1) % 10 == 0 and zero_at is None:
            R = (z > 0.5).int()
            tr, cy = hard_viol(R, n)
            if tr + cy == 0 and valid_partial(R, n):
                zero_at = t + 1
                R_zero = R.clone()
                break
    with torch.no_grad():
        R = R_zero if R_zero is not None else (z > 0.5).int()
    return R, zero_at


def hard_viol(R, n):
    Rl = R.tolist()
    tr = cy = 0
    for i in range(n):
        for j in range(n):
            if i != j and Rl[i][j]:
                for k in range(n):
                    if k in (i, j):
                        continue
                    if Rl[j][k] and not Rl[i][k]:
                        tr += 1
    for i in range(n):
        for j in range(n):
            for k in range(n):
                if Rl[i][j] and Rl[j][k] and Rl[k][i]:
                    cy += 1
    return tr, cy


def extend_total(R, n):
    """부분순서 → 선형확장(결정적 위상정렬)."""
    Rl = R.tolist()
    rem = set(range(n)); order = []
    while rem:
        cand = [v for v in rem if all(not Rl[u][v] for u in rem if u != v)]
        if not cand:
            return None
        v = min(cand); order.append(v); rem.remove(v)
    T = torch.zeros(n, n, dtype=torch.int32)
    for i in range(n):
        for j in range(i + 1, n):
            T[order[i], order[j]] = 1
    return T


def main():
    L = []
    t0 = time.perf_counter()
    for n in (32, 48):
        a_v = b_v = c_v = b_partial = b_ext = 0
        a_steps = []; b_steps = []; a_bad = []; b_bad = []
        for seed in range(10):
            Ra, _, _ = solve(n, seed)
            a_v += int(valid_total(Ra, n))
            Rb, zs = solve_cegis(n, seed)
            bp = int(valid_partial(Rb, n))
            b_v += int(valid_total(Rb, n))
            b_partial += bp
            T = extend_total(Rb, n)
            b_ext += int(T is not None and valid_total(T, n))
            b_steps.append(zs)
            Rc, _, _, _, _ = solve_dual(n, seed)
            c_v += int(valid_total(Rc, n))
            a_bad.append(sum(hard_viol(Ra, n)))
            b_bad.append(sum(hard_viol(Rb, n)))
        okb = [s for s in b_steps if s]
        L.append('CEGIS n=%d A(mean total)=%d/10 B(max total)=%d/10 B_partial=%d/10 B_ext=%d/10 C(dual)=%d/10'
                 % (n, a_v, b_v, b_partial, b_ext, c_v))
        L.append('CEGIS n=%d hardviol A_mean=%.1f B_mean=%.1f | B zero_at=%s'
                 % (n, sum(a_bad) / len(a_bad), sum(b_bad) / len(b_bad), b_steps))
    dt = time.perf_counter() - t0
    L.append('CEGIS-SUMMARY wall=%.1fs' % dt)
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/cegis.json').write_text(json.dumps({'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
