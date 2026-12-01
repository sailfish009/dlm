#!/usr/bin/env python3
"""0.0345 NAF 최소화 + 빔 예산 공정성.

1) 절벽 재구성(shallow=0) → 연속 학습(L1=1e-2 또는 없음) → 스냅 → 1-리터럴 탐욕 가지치기.
2) 최소 리터럴 수, exact P* 포함/일치, 50 held-out 일관성.
3) 빔 예산 64/256/512/1024: 성공 여부와 wall, 연속과의 교차점.
"""
import itertools, json, random, sys, time
from pathlib import Path
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td5_invent import consistent  # noqa: E402
from td9_merge import lits, NL  # noqa: E402
from td11_cliff import gen_domain, forms, P_of  # noqa: E402
from naf_final import soft_closure  # noqa: E402

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/naf_min.txt'
PSTAR = (1, 4, NL + 8)   # in1, out1, ¬succ_sink


def build_cliff(seed=0):
    rng = random.Random(1 + seed)
    pool = []
    tries = 0
    while len(pool) < 40 and tries < 3000:
        tries += 1
        g = gen_domain(rng, 5)
        if g is None:
            continue
        dom, nodes, P = g
        bad = {f for k in (1, 2) for f in forms(k) if consistent(dom, P_of(f, dom, nodes))}
        pool.append((g, bad))
    inter = None
    train = []
    for g, bad in pool:
        if inter is None:
            inter = set(bad); train.append(g)
        else:
            ni = inter & bad
            if len(ni) < len(inter):
                inter = ni; train.append(g)
        if not inter or len(train) >= 8:
            break
    return train, inter


def optimise(train, l1=0.0, seed=0, steps=500):
    torch.manual_seed(seed)
    s = torch.zeros(2 * NL, requires_grad=True)
    opt = torch.optim.Adam([s], lr=0.2)
    for it in range(steps):
        opt.zero_grad()
        loss = torch.tensor(0.0)
        for dom, nodes, _ in train:
            lz = {z: torch.tensor([1.0 if x else 0.0 for x in lits(dom, z)]) for z in nodes}
            Ps = {z: torch.prod(1 - (1 - lz[z]) * torch.sigmoid(s)) for z in nodes}
            R, idx = soft_closure(dom['edges'], nodes, Ps)
            for (x, y) in dom['pos']:
                loss = loss - torch.log(R[idx[x], idx[y]] + 1e-6)
            for (x, y) in dom['neg']:
                loss = loss - torch.log(1 - R[idx[x], idx[y]] + 1e-6)
        loss = loss + l1 * torch.sigmoid(s).sum()
        assert torch.isfinite(loss)
        loss.backward(); opt.step()
    import numpy as np
    return [int(i) for i in np.where(torch.sigmoid(s).detach().numpy() > 0.5)[0]]


def prune(f, train, max_calls=40):
    f = list(f); calls = 0
    changed = True
    while changed and len(f) > 1:
        changed = False
        for lit in list(f):
            calls += 1
            cand = tuple(sorted(set(f) - {lit}))
            if cand and all(consistent(d, P_of(cand, d, n)) for d, n, _ in train):
                f = list(cand); changed = True
                break
            if calls >= max_calls:
                break
        if calls >= max_calls:
            break
    return tuple(sorted(f)), calls


def eval_heldout(f, N=50):
    ok = 0; got = 0
    for k in range(N):
        g = gen_domain(random.Random(3000 + k), 5)
        if g is None:
            continue
        got += 1
        dom, nodes, _ = g
        ok += int(consistent(dom, P_of(f, dom, nodes)))
    return ok, got


def beam_until(train, budget, width=8):
    t0 = time.perf_counter()
    calls = 0; hit = None
    beam = [()]
    for depth in range(1, 8):
        cand = []
        for b in beam:
            for i in range(2 * NL):
                if i in b or ((i + NL) % (2 * NL)) in b or ((i - NL) % (2 * NL)) in b:
                    continue
                f = tuple(sorted(set(b + (i,))))
                calls += 1
                sc = sum(1 for d, n, _ in train if consistent(d, P_of(f, d, n)))
                cand.append((sc, f))
                if sc == len(train) and hit is None:
                    hit = f
                if calls >= budget:
                    break
            if calls >= budget:
                break
        if hit or calls >= budget:
            break
        cand.sort(key=lambda t: -t[0])
        beam = [f for _, f in cand[:width]]
    return hit, calls, time.perf_counter() - t0


def main():
    L = []
    t0 = time.perf_counter()
    train, inter = build_cliff(0)
    L.append('NAFM cliff chosen=%d shallow=%d' % (len(train), len(inter)))
    assert len(inter) == 0

    for l1 in (0.0, 1e-2):
        sel = optimise(train, l1=l1)
        snapped = tuple(sorted(sel))
        ok_snap = all(consistent(d, P_of(snapped, d, n)) for d, n, _ in train)
        pruned, pcalls = prune(sel, train)
        ok_prune = all(consistent(d, P_of(pruned, d, n)) for d, n, _ in train)
        h_ok, h_n = eval_heldout(pruned)
        hs_ok, _ = eval_heldout(snapped)
        L.append('NAFM l1=%.0e snapped=%d consistent=%d held=%d/%d P*_in=%d | pruned=%d '
                 'calls=%d consistent=%d P*_in=%d exactP*=%d held=%d/%d'
                 % (l1, len(sel), int(ok_snap), hs_ok, h_n, int(set(PSTAR) <= set(snapped)),
                    len(pruned), pcalls, int(ok_prune), int(set(PSTAR) <= set(pruned)),
                    int(set(pruned) == set(PSTAR)), h_ok, h_n))
        if l1 == 0.0:
            base = pruned

    # 빔 예산 곡선 + exact P* 전이
    cont_wall = time.perf_counter() - t0
    for budget in (64, 256, 512, 1024):
        hit, calls, wall = beam_until(train, budget)
        hh, hg = eval_heldout(hit) if hit else (-1, 0)
        L.append('NAFM beam budget=%d hit=%s calls=%d wall=%.2fs held=%d/%d'
                 % (budget, hit, calls, wall, hh, hg))
    L.append('NAFM continuous pruned=%d wall=%.2fs (최소화 포함)' % (len(base), cont_wall))
    dt = time.perf_counter() - t0
    L.append('NAFM-SUMMARY minimal=%d exactP*=%d wall=%.1fs'
             % (len(base), int(set(base) == set(PSTAR)), dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/naf_min.json').write_text(json.dumps({'minimal': len(base), 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
