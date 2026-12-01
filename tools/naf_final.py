#!/usr/bin/env python3
"""0.0342 NAF 절벽 최종: clamp 복구 + isfinite + shallow_survivors=0.

수정: soft_closure에서 R@D@A를 clamp(max=1), 학습 중 loss isfinite assert.
절벽: 도메인 풀을 늘려 (1,2)-리터럴 생존 교집합 = 0까지 축소 (greedy, ≤8 도메인).
연속: 26 게이트 + soft closure + 스냅. 빔: 예산 64.
판정: 연속이 찾고 빔 실패 → MERGE, 둘 다 → FILTERING_ONLY, 연속 실패 → SPLIT.
"""
import itertools, json, random, sys, time
from pathlib import Path
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td5_invent import consistent  # noqa: E402
from td9_merge import lits, NL  # noqa: E402
from td11_cliff import gen_domain, forms, P_of  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/naf_final.txt'
torch.set_num_threads(1)


def soft_closure(edges, nodes, Psoft):
    n = len(nodes)
    idx = {v: i for i, v in enumerate(nodes)}
    A = torch.zeros(n, n)
    for (a, b) in edges:
        A[idx[a], idx[b]] = 1.0
    p = torch.stack([Psoft[v] for v in nodes])
    D = torch.diag_embed(1.0 - p)
    R = A.clone()
    for _ in range(n):
        R = torch.maximum(R, (R @ D @ A).clamp(max=1.0))
    return R, idx


def main():
    import os
    seed = int(os.environ.get('NAF_SEED', '0'))
    torch.manual_seed(seed)
    L = []
    t0 = time.perf_counter()

    # ---- 도메인 풀 + greedy로 shallow 교집합 0 ----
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
    L.append('NAFF pool=%d chosen=%d shallow_survivors=%d' % (len(pool), len(train), len(inter)))
    assert len(inter) == 0, 'cliff not reached'

    # ---- 연속 팔 ----
    s = torch.zeros(2 * NL, requires_grad=True)
    opt = torch.optim.Adam([s], lr=0.2)
    for it in range(500):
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
        loss = loss + 0.0 * torch.sigmoid(s).sum()
        assert torch.isfinite(loss), 'non-finite loss'
        loss.backward(); opt.step()

    import numpy as np
    sel = [int(i) for i in np.where(torch.sigmoid(s).detach().numpy() > 0.5)[0]]
    snaps = [tuple(sorted(sel))] if sel else []
    top = [int(i) for i in torch.topk(torch.sigmoid(s).detach(), 6).indices]
    snaps += [tuple(sorted(c)) for k in (2, 3, 4) for c in itertools.combinations(top, k)]
    calls = 0
    cont_hit = None
    for f in snaps:
        calls += 1
        if f and all(consistent(d, P_of(f, d, n)) for d, n, _ in train):
            cont_hit = f
            break
    L.append('NAFF continuous selected=%d calls=%d hit=%s gate=%s'
             % (len(sel), calls, cont_hit, 'finite'))

    # ---- 빔 ----
    def score(f):
        return sum(1 for d, n, _ in train if consistent(d, P_of(f, d, n)))
    beam, calls_b, hit_b = [()], 0, None
    for depth in range(1, 7):
        cand = []
        for b in beam:
            for i in range(2 * NL):
                if i in b or ((i + NL) % (2 * NL)) in b or ((i - NL) % (2 * NL)) in b:
                    continue
                f = tuple(sorted(set(b + (i,))))
                calls_b += 1
                sc = score(f)
                cand.append((sc, f))
                if sc == len(train) and hit_b is None:
                    hit_b = f
                if calls_b >= 64:
                    break
            if calls_b >= 64:
                break
        if hit_b or calls_b >= 64:
            break
        cand.sort(key=lambda t: -t[0])
        beam = [f for _, f in cand[:8]]
    L.append('NAFF beam calls=%d hit=%s' % (calls_b, hit_b))

    # ---- 전이 ----
    held = None
    for k in range(500):
        g = gen_domain(random.Random(900 + k), 5)
        if g is not None and g[2] and g[0]['neg']:
            held = g
            break
    dom_h, nodes_h, _ = held

    def tr(f):
        return f is not None and consistent(dom_h, P_of(f, dom_h, nodes_h))
    L.append('NAFF transfer cont=%d beam=%d' % (int(tr(cont_hit)), int(tr(hit_b))))

    verdict = 'SPLIT'
    if tr(cont_hit) and hit_b is None:
        verdict = 'MERGE'
    elif tr(cont_hit):
        verdict = 'FILTERING_ONLY'
    L.append('NAFF verdict=%s (cont_calls=%d beam_calls=%d beam_fail=%d)'
             % (verdict, calls, calls_b, int(hit_b is None)))
    dt = time.perf_counter() - t0
    L.append('NAFF-SUMMARY labels=0 finite=1 shallow=0 verdict=%s wall=%.1fs' % (verdict, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/naf_final.json').write_text(json.dumps({'verdict': verdict, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
