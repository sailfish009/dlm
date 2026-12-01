#!/usr/bin/env python3
"""0.0333 NAF 절벽 재판정 (autograd 복구).

이전 td11 결함: torch.diag(torch.tensor([...]))가 autograd를 절단 → 연속 팔이 학습되지 않음.
수정: D = diag_embed(1 - Psoft) (텐서 유지) + 메커니즘 테스트(grad norm > 0).
절벽: P* = in1 ∧ out1 ∧ ¬succ_sink, 적대적 관측으로 ≤2 리터럴 반증. 생존 shallow 수를 최소화.
연속 팔: 26 게이트 + soft closure(행렬) + 스냅. 심볼릭 빔: 예산 64.
사전 등록: 연속이 전이 개념을 찾고 빔이 예산에서 실패하면 MERGE(총 wall 조건), 아니면 FILTERING_ONLY/SPLIT.
"""
import itertools, json, random, sys, time
from pathlib import Path
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td5_invent import consistent, closure  # noqa: E402
from td9_merge import lits, prim, NL  # noqa: E402
from td11_cliff import gen_domain, forms, P_of, PSTAR  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/naf.txt'
torch.set_num_threads(1)


def soft_closure(edges, nodes, Psoft):
    """autograd 유지: R <- max(R, R · diag(1-P) · A)."""
    n = len(nodes)
    idx = {v: i for i, v in enumerate(nodes)}
    A = torch.zeros(n, n)
    for (a, b) in edges:
        A[idx[a], idx[b]] = 1.0
    p = torch.stack([Psoft[v] for v in nodes])
    D = torch.diag_embed(1.0 - p)
    R = A.clone()
    for _ in range(n):
        R = torch.maximum(R, R @ D @ A)
    return R, idx


def main():
    L = []
    t0 = time.perf_counter()

    # ---- 도메인 풀: shallow 생존 최소화 ----
    rng = random.Random(1)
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
    chosen = []
    for g, bad in pool:
        if inter is None:
            inter = set(bad); chosen.append(g)
        else:
            ni = inter & bad
            if len(ni) < len(inter):
                inter = ni; chosen.append(g)
        if not inter or len(chosen) >= 4:
            break
    train = chosen[:4]
    L.append('NAF pool=%d chosen=%d shallow_survivors=%d' % (len(pool), len(train), len(inter)))
    assert len(train) >= 2

    # ---- 메커니즘: autograd 흐름 ----
    s = torch.zeros(2 * NL, requires_grad=True)
    dom0, nodes0, _ = train[0]
    lz = {z: torch.tensor([1.0 if x else 0.0 for x in lits(dom0, z)]) for z in nodes0}
    Ps = {z: torch.prod(1 - (1 - lz[z]) * torch.sigmoid(s)) for z in nodes0}
    R, idx = soft_closure(dom0['edges'], nodes0, Ps)
    loss0 = torch.tensor(0.0)
    for (x, y) in list(dom0['pos'])[:8]:
        loss0 = loss0 - torch.log(R[idx[x], idx[y]] + 1e-6)
    loss0.backward()
    gnorm = float(s.grad.norm())
    L.append('NAF mechanism: R.requires_grad=%d grad_norm=%.3e' % (int(R.requires_grad), gnorm))
    assert R.requires_grad and gnorm > 0

    # ---- 연속 팔 학습 ----
    s = torch.zeros(2 * NL, requires_grad=True)
    opt = torch.optim.Adam([s], lr=0.2)
    for it in range(400):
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
        loss.backward(); opt.step()

    import numpy as np
    sel = [int(i) for i in np.where(torch.sigmoid(s).detach().numpy() > 0.5)[0]]
    snaps = [tuple(sorted(sel))] if sel else []
    top = [int(i) for i in torch.topk(torch.sigmoid(s).detach(), 6).indices]
    snaps += [tuple(sorted(c)) for k in (2, 3) for c in itertools.combinations(top, k)]
    calls = 0
    cont_hit = None
    for f in snaps:
        calls += 1
        if f and all(consistent(d, P_of(f, d, n)) for d, n, _ in train):
            cont_hit = f
            break
    L.append('NAF continuous selected=%d calls=%d hit=%s' % (len(sel), calls, cont_hit))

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
    L.append('NAF beam calls=%d hit=%s' % (calls_b, hit_b))

    # ---- 전이 ----
    held = None
    for k in range(400):
        g = gen_domain(random.Random(700 + k), 5)
        if g is not None and g[2] and g[0]['neg']:
            held = g
            break
    dom_h, nodes_h, _ = held

    def tr(f):
        return f is not None and consistent(dom_h, P_of(f, dom_h, nodes_h))
    L.append('NAF transfer cont=%d beam=%d' % (int(tr(cont_hit)), int(tr(hit_b))))

    verdict = 'SPLIT'
    if tr(cont_hit) and hit_b is None:
        verdict = 'MERGE'
    elif tr(cont_hit):
        verdict = 'FILTERING_ONLY'
    L.append('NAF verdict=%s (cont_calls=%d beam_calls=%d beam_fail=%d shallow_left=%d)'
             % (verdict, calls, calls_b, int(hit_b is None), len(inter)))
    dt = time.perf_counter() - t0
    L.append('NAF-SUMMARY labels=0 autograd=1 grad_norm=%.2e verdict=%s wall=%.1fs'
             % (gnorm, verdict, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/naf.json').write_text(json.dumps({'verdict': verdict, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
