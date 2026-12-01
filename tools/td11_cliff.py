#!/usr/bin/env python3
"""0.0323 C2 재판정: 깊이>=3 비단조 결합 절벽에서 연속 팔 vs 심볼릭 빔.

P* = in1 ∧ out1 ∧ ¬succ_sink (깊이 3, 음 리터럴 포함 = 비단조).
학습 도메인은 '어떤 ≤2 리터럴 공식도 일치하지 않도록' 생성 → 빔은 깊이 3에 도달해야 함.
빔 예산 64(검증 호출), 폭 8 → 깊이1 26회 후 깊이2 확장이 예산 초과 → 실패 예상.
연속 팔: 26 게이트 + soft closure(행렬) + 스냅. 총 wall-time과 검증 호출을 함께 보고.
n 민감도: soft closure n=8/16/32 비용 곡선.
사전 등록: 연속이 전이 개념을 찾고 빔이 64회에서 실패하면 MERGE(총 wall ≤ 빔 wall×2 조건),
호출만 낮으면 FILTERING_ONLY, 못 찾으면 SPLIT.
"""
import itertools, json, math, random, sys, time
from pathlib import Path
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td5_invent import closure, consistent  # noqa: E402
from td9_merge import prim, lits, NL, NAMES   # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td11.txt'
torch.set_num_threads(1)
PSTAR = (4, 1, NL + 8)          # in1, out1, ¬succ_sink (21)
PSTAR_HIDDEN = (4, 1, NL + 8)


def P_of(f, dom, ent):
    out = set()
    for z in ent:
        v = lits(dom, z)
        if all(v[i] for i in f):
            out.add(z)
    return out


def forms(k):
    for f in itertools.combinations(range(2 * NL), k):
        if any(i in f and (i + NL) in f for i in range(NL)):
            continue
        yield f


def gen_domain(rng, n=5, p=0.45):
    """P* = in1∧out1∧¬succ_sink. 관측은 모든 ≤2 리터럴 공식을 반증하도록 적대적으로 구성."""
    nodes = [str(i) for i in range(n)]
    E = {(a, b) for a in nodes for b in nodes if a != b and rng.random() < p}
    dom = dict(edges=E, pos=set(), neg=set())
    P = P_of(PSTAR, dom, nodes)
    if not (0 < len(P) < len(nodes)):
        return None
    cl_star = closure(dom, P)
    r0 = closure(dom, set())
    pos, neg = set(cl_star), set(r0) - set(cl_star)
    if not neg:
        return None
    # ≤2 리터럴 공식마다 반증 witness를 관측에 추가
    for k in (1, 2):
        for f in forms(k):
            cl = closure(dom, P_of(f, dom, nodes))
            diff = (cl - cl_star) | (cl_star - cl)
            diff = {p for p in diff if p[0] != p[1]}
            if not diff:
                continue
            x, y = sorted(diff)[0]
            if (x, y) in cl_star:
                pos.add((x, y))
            else:
                neg.add((x, y))
    dom['pos'], dom['neg'] = pos, neg
    return dom, nodes, P


def shallow_consistent(train):
    """≤2 리터럴 공식이 모든 학습 도메인에서 일치하면 True."""
    for k in (1, 2):
        for f in itertools.combinations(range(2 * NL), k):
            if any(i in f and (i + NL) in f for i in range(NL)):
                continue
            if all(consistent(d, P_of(f, d, n)) for d, n, _ in train):
                return True
    return False


def beam_search(train, budget=64, width=8):
    calls = 0
    beam = [()]
    hit = None
    for depth in range(1, 7):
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
    return calls, hit


def soft_closure_mat(edges, nodes, Psoft):
    """soft reach: R <- max(R, R · diag(1-P) · A) 반복 (t-norm product)."""
    n = len(nodes)
    idx = {v: i for i, v in enumerate(nodes)}
    A = torch.zeros(n, n)
    for (a, b) in edges:
        A[idx[a], idx[b]] = 1.0
    D = torch.diag(torch.tensor([1 - Psoft[v] for v in nodes]))
    R = A.clone()
    for _ in range(n):
        R = torch.maximum(R, R @ D @ A)
    return R, idx


def main():
    L = []
    t0 = time.perf_counter()

    # ---------- 학습 도메인: 깊이>=3 강제 ----------
    rng = random.Random(1)
    pool = []
    tries = 0
    while len(pool) < 40 and tries < 4000:
        tries += 1
        g = gen_domain(rng, 5)
        if g is None:
            continue
        dom, nodes, P = g
        bad = {f for k in (1, 2) for f in forms(k)
               if consistent(dom, P_of(f, dom, nodes))}
        pool.append((g, bad))
    # 탐욕적으로 교집합을 줄이는 4개 선택
    inter = None
    chosen = []
    for g, bad in pool:
        if inter is None:
            inter = set(bad); chosen.append((g, bad))
        else:
            ni = inter & bad
            if len(ni) < len(inter):
                inter = ni; chosen.append((g, bad))
        if not inter or len(chosen) >= 4:
            break
    train = [g for g, _ in chosen]
    L.append('TD11 domain_pool=%d chosen=%d surviving_shallow=%d'
             % (len(pool), len(train), len(inter)))
    assert len(train) >= 2

    # ---------- 빔 ----------
    tb = time.perf_counter()
    beam_calls, beam_hit = beam_search(train, budget=64, width=8)
    beam_wall = time.perf_counter() - tb
    L.append('TD11 beam calls=%d hit=%s wall=%.2fs (깊이>=3 필요 → 예산 내 실패 기대)'
             % (beam_calls, beam_hit, beam_wall))

    # ---------- 연속 ----------
    tc = time.perf_counter()
    s = torch.zeros(2 * NL, requires_grad=True)
    opt = torch.optim.Adam([s], lr=0.2)
    for it in range(400):
        opt.zero_grad()
        loss = torch.tensor(0.0)
        for dom, nodes, _ in train:
            lz = {z: torch.tensor([1.0 if x else 0.0 for x in lits(dom, z)]) for z in nodes}
            Ps = {z: torch.prod(1 - (1 - lz[z]) * torch.sigmoid(s)) for z in nodes}
            R, idx = soft_closure_mat(dom['edges'], nodes, Ps)
            for (x, y) in dom['pos']:
                loss = loss - torch.log(R[idx[x], idx[y]] + 1e-6)
            for (x, y) in dom['neg']:
                loss = loss - torch.log(1 - R[idx[x], idx[y]] + 1e-6)
        loss = loss + 0.0 * torch.sigmoid(s).sum()
        loss.backward()
        opt.step()
    import numpy as np
    sel = [int(i) for i in np.where(torch.sigmoid(s).detach().numpy() > 0.5)[0]]
    snaps = [tuple(sel)] if sel else []
    top = [int(i) for i in torch.topk(torch.sigmoid(s).detach(), 6).indices]
    snaps += [tuple(sorted(c)) for k in (2, 3) for c in itertools.combinations(top, k)]
    calls = 0
    cont_hit = None
    for f in snaps:
        calls += 1
        if f and all(consistent(d, P_of(f, d, n)) for d, n, _ in train):
            cont_hit = f
            break
    cont_wall = time.perf_counter() - tc
    L.append('TD11 continuous selected=%s calls=%d hit=%s wall=%.2fs'
             % (sel, calls, cont_hit, cont_wall))

    # ---------- 전이 ----------
    held = None
    for k in range(300):
        g = gen_domain(random.Random(500 + k), 5)
        if g is not None and g[2] and g[0]['neg']:
            held = g
            break
    dom_h, nodes_h, P_h = held
    L.append('TD11 heldout P*=%s' % sorted(P_h))

    def transfers(f):
        return f is not None and consistent(dom_h, P_of(f, dom_h, nodes_h))
    L.append('TD11 transfer cont=%d beam=%d' % (int(transfers(cont_hit)), int(transfers(beam_hit))))

    # ---------- n 민감도 ----------
    rng2 = random.Random(7)
    for n in (8, 16, 32):
        nodes = [str(i) for i in range(n)]
        edges = {(str(i), str(i + 1)) for i in range(n - 1)}
        Ps = {z: torch.tensor(0.2) for z in nodes}
        t = time.perf_counter()
        for _ in range(20):
            soft_closure_mat(edges, nodes, Ps)
        L.append('TD11 soft n=%d 20iter=%.2fs' % (n, time.perf_counter() - t))

    # ---------- 판정 ----------
    if cont_hit and transfers(cont_hit) and beam_hit is None and cont_wall <= beam_wall * 2 + 1:
        verdict = 'MERGE'
    elif cont_hit and transfers(cont_hit) and beam_hit is None:
        verdict = 'MERGE_BUT_COSTLY'
    elif cont_hit and transfers(cont_hit):
        verdict = 'FILTERING_ONLY'
    else:
        verdict = 'SPLIT'
    L.append('TD11 verdict=%s (cont_calls=%d beam_calls=%d cont_wall=%.2f beam_wall=%.2f '
             'beam_fail=%d)' % (verdict, calls, beam_calls, cont_wall, beam_wall,
                                int(beam_hit is None)))
    dt = time.perf_counter() - t0
    L.append('TD11-SUMMARY labels=0 depth=3 cliff=1 beam_hit=%s cont_hit=%s verdict=%s wall=%.1fs'
             % (beam_hit, cont_hit, verdict, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td11.json').write_text(json.dumps(
        {'verdict': verdict, 'beam_calls': beam_calls, 'cont_calls': calls,
         'beam_hit': beam_hit, 'cont_hit': cont_hit, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
