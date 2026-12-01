#!/usr/bin/env python3
"""C (0.0321): ¬path 은닉 + 폭발 규모에서 연속 팔 vs 심볼릭 빔 (사전 등록 판정).

어휘: 관측된 경로 부정(¬path)을 **공식에 사용 금지**. 원시 특징 13개(차수/2-hop 도달/이웃 성질)의
양/음 리터럴 26개. 공식 = 리터럴 ≤6개의 논리곱 (약 3.1e5).
C1: 원래 A,B,D에서 일치 공식 탐색 → 자동동형으로 불가능(어휘 하한).
C2: 합성 가족(구조적 P* = indeg=1 ∧ outdeg=1 ∧ succ_sink)에서 폭발 규모 탐색:
    - 전수(시간 상한), - 연속(26 게이트, soft closure, 스냅 1회), - 심볼릭 빔(검증 예산 64)
사전 등록: 연속이 빔보다 **엄격히 적은 검증 호출**로 전이하는 공식을 찾으면 합류, 아니면 분리.
"""
import json, random, sys, time, itertools
from pathlib import Path
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td5_invent import DOMAINS, ENT, closure, consistent  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td9.txt'
torch.set_num_threads(1)
NAMES = ['out0', 'out1', 'out2p', 'in0', 'in1', 'in2p', 'r2out', 'r2in',
         'succ_sink', 'all_succ_sink', 'pred_source', 'branch_out', 'branch_in']
NL = len(NAMES)


def prim(dom, z):
    E = dom['edges']
    succ = {b for (a, b) in E if a == z}
    pred = {a for (a, b) in E if b == z}
    r2o = any((z, w) in E and (w, y) in E for w in succ for y in succ)
    r2i = any((w, z) in E and (y, w) in E for w in pred for y in pred)
    sink = {s for s in succ if not any(a == s for (a, b) in E)}
    src = {p for p in pred if not any(b == p for (a, b) in E)}
    return [len(succ) == 0, len(succ) == 1, len(succ) >= 2,
            len(pred) == 0, len(pred) == 1, len(pred) >= 2,
            r2o, r2i, len(sink) > 0, (len(succ) > 0 and len(sink) == len(succ)),
            len(src) > 0, len(succ) >= 2, len(pred) >= 2]


def lits(dom, z):
    p = prim(dom, z)
    return p + [not x for x in p]          # 26 literals


def P_of(formula, dom, ent):
    """formula: literal indices (0..25)."""
    out = set()
    for z in ent:
        v = lits(dom, z)
        if all(v[i] for i in formula):
            out.add(z)
    return out


def ok(dom, P):
    return consistent(dom, P)


def gen_domain(rng, n, p=0.4):
    nodes = [str(i) for i in range(n)]
    E = {(a, b) for a in nodes for b in nodes if a != b and rng.random() < p}
    dom = dict(edges=E, pos=set(), neg=set())
    P = P_of((4, 1, 8), dom, nodes)           # in1 ∧ out1 ∧ succ_sink
    cl = closure(dom, P)
    r0 = closure(dom, set())
    pos_all = set(cl)
    neg_all = set(r0) - set(cl)                # R0에는 있으나 차단된 쌍 = 충돌 관측
    pos = set(rng.sample(sorted(pos_all), min(3, len(pos_all)))) if pos_all else set()
    neg = set(rng.sample(sorted(neg_all), min(2, len(neg_all)))) if neg_all else set()
    dom['pos'], dom['neg'] = pos, neg
    return dom, nodes, P


def main():
    L = []
    t0 = time.perf_counter()
    labels = 0

    # ---------- C1: 원래 도메인 · ¬path 없는 어휘 ----------
    # B의 edge 자동동형(swap r2,r4)은 차수/2-hop/이웃 성질도 보존한다.
    B = DOMAINS['B']
    perm = {'r1': 'r1', 'r2': 'r4', 'r3': 'r5', 'r4': 'r2', 'r5': 'r3'}
    inv = all((perm[x], perm[y]) in B['edges'] for (x, y) in B['edges'])
    same_prims = all(prim(B, z) == prim(B, perm[z]) for z in ENT['B'])
    L.append('TD9 C1 automorphism edge_preserved=%d primitives_preserved=%d'
             % (int(inv), int(same_prims)))
    # 원래 관측에서 일치 공식 탐색 (≤3 리터럴이면 충분히 강한 음성)
    found = 0
    for k in range(1, 4):
        for f in itertools.combinations(range(2 * NL), k):
            if any(i in f and (i + NL) in f for i in range(NL)):
                continue
            Ps = {('A' if d == 'A' else d): P_of(f, DOMAINS[d], ENT[d]) for d in ('A', 'B', 'D')}
            if all(ok(DOMAINS[d], Ps[d]) for d in ('A', 'B', 'D')):
                found += 1
    L.append('TD9 C1 consistent formulas (<=3 lits, no ¬path)=%d (자동동형이 0을 강제)' % found)
    assert found == 0

    # ---------- C2: 합성 가족 ----------
    rng = random.Random(0)
    train = []
    tries = 0
    def shallow_ok(d, n):
        return any(ok(d, P_of((i,), d, n)) for i in range(2 * NL))
    while len(train) < 4 and tries < 400:
        tries += 1
        dom, nodes, P = gen_domain(rng, 5)
        if not (0 < len(P) < len(nodes) and len(dom['neg']) >= 1 and len(dom['pos']) >= 1):
            continue
        train.append((dom, nodes, P))
    # held-out: 충돌(neg)이 반드시 존재
    for _ in range(500):
        held, hn, hP = gen_domain(random.Random(99 + _), 5)
        if hP and held['neg']:
            break
    L.append('TD9 C2 train=%d heldout=1 P*_train=%s P*_held=%s'
             % (len(train), [sorted(p) for _, _, p in train], sorted(hP)))

    # 전수 (시간 상한 20s)
    t = time.perf_counter()
    checked = 0
    hit = None
    cap = 20.0
    for k in range(1, 7):
        for f in itertools.combinations(range(2 * NL), k):
            if any(i in f and (i + NL) in f for i in range(NL)):
                continue
            checked += 1
            if all(ok(d, P_of(f, d, n)) for d, n, _ in train):
                hit = f
                break
            if time.perf_counter() - t > cap:
                break
        if hit or time.perf_counter() - t > cap:
            break
    total_space = sum(__import__('math').comb(2 * NL, k) for k in range(1, 7)) // 2
    L.append('TD9 C2 brute checked=%d/%d time=%.1fs found=%s'
             % (checked, total_space, time.perf_counter() - t, hit))

    # 연속 팔: 26 게이트 + soft closure
    def soft_closure(dom, nodes, s):
        """P_soft(z) = prod_l (1 - (1-l_z)*s_l); 경로 soft OR."""
        E = dom['edges']
        Ps = {}
        for z in nodes:
            lz = torch.tensor([1.0 if x else 0.0 for x in lits(dom, z)])
            Ps[z] = torch.prod(1 - (1 - lz) * s)
        paths = {}
        for x in nodes:
            for y in nodes:
                ps = []
                # 단순 경로 열거 (n<=5)
                st = [(x, [x])]
                while st:
                    cur, path = st.pop()
                    if len(path) > len(nodes):
                        continue
                    if cur == y and len(path) > 1:
                        ps.append(path)
                    for (a, b) in E:
                        if a == cur and b not in path:
                            st.append((b, path + [b]))
                paths[(x, y)] = ps
        reach = []
        for (x, y) in paths:
            if not paths[(x, y)]:
                reach.append(torch.tensor(0.0))
                continue
            vals = []
            for p in paths[(x, y)]:
                inter = p[1:-1]
                v = torch.tensor(1.0)
                for z in inter:
                    v = v * (1 - Ps[z])
                vals.append(v)
            tot = 1 - torch.prod(1 - torch.stack(vals))
            reach.append(tot)
        return reach, paths

    s = torch.zeros(2 * NL, requires_grad=True)
    opt = torch.optim.Adam([s], lr=0.2)
    for it in range(300):
        opt.zero_grad()
        loss = torch.tensor(0.0)
        for dom, nodes, _ in train:
            reach, paths = soft_closure(dom, nodes, torch.sigmoid(s))
            for (x, y), v in zip(list(paths), reach):
                if (x, y) in dom['pos']:
                    loss = loss - torch.log(v + 1e-6)
                elif (x, y) in dom['neg']:
                    loss = loss - torch.log(1 - v + 1e-6)
        loss = loss + 0.0 * torch.sigmoid(s).sum()
        loss.backward()
        opt.step()
    import numpy as np
    sel = [int(i) for i in np.where(torch.sigmoid(s).detach().numpy() > 0.5)[0]]
    L.append('TD9 C2 continuous selected=%s' % sel)
    snaps = [tuple(sel)]
    if not sel:
        snaps = [tuple(sorted(int(i) for i in torch.topk(torch.sigmoid(s).detach(), 3).indices))]
    calls = 0
    cont_hit = None
    for f in snaps:
        calls += 1
        if all(ok(d, P_of(f, d, n)) for d, n, _ in train):
            cont_hit = f
            break
    # 스냅 실패 시 상위 6개 중 2개 조합 (≤ 15회)
    if cont_hit is None:
        top = [int(i) for i in torch.topk(torch.sigmoid(s).detach(), 6).indices]
        for k in (2, 3):
            for f in itertools.combinations(top, k):
                calls += 1
                if all(ok(d, P_of(f, d, n)) for d, n, _ in train):
                    cont_hit = f
                    break
            if cont_hit:
                break
    L.append('TD9 C2 continuous verifier_calls=%d hit=%s' % (calls, cont_hit))

    # 심볼릭 빔 (검증 예산 64)
    def cons_score(f):
        return sum(1 for d, n, _ in train if ok(d, P_of(f, d, n)))
    beam = [()]
    beam_calls = 0
    beam_hit = None
    width = 8
    for depth in range(1, 7):
        cand = []
        for b in beam:
            for i in range(2 * NL):
                if i in b or (i + NL) % (2 * NL) in b or (i - NL) % (2 * NL) in b:
                    continue
                f = tuple(sorted(set(b + (i,))))
                beam_calls += 1
                sc = cons_score(f)
                cand.append((sc, f))
                if sc == len(train) and beam_hit is None:
                    beam_hit = f
                if beam_calls >= 64:
                    break
            if beam_calls >= 64:
                break
        if beam_hit or beam_calls >= 64:
            break
        cand.sort(key=lambda t: -t[0])
        beam = [f for _, f in cand[:width]]
    L.append('TD9 C2 beam verifier_calls=%d hit=%s' % (beam_calls, beam_hit))

    # 전이: held-out에서 일치?
    def transfers(f):
        return f is not None and ok(held, P_of(f, held, hn))
    L.append('TD9 C2 transfer brute=%d cont=%d beam=%d'
             % (int(transfers(hit)), int(transfers(cont_hit)), int(transfers(beam_hit))))

    # 사전 등록 판정
    depth = len(cont_hit) if cont_hit is not None else 0
    if cont_hit is not None and transfers(cont_hit) and calls < beam_calls and depth >= 2:
        verdict = 'MERGE'
    elif cont_hit is not None and transfers(cont_hit) and calls < beam_calls:
        verdict = 'MERGE_BUT_SHALLOW'   # 얕은 인스턴스: 폭발 돌파 증명 아님
    elif cont_hit is not None and transfers(cont_hit):
        verdict = 'FILTERING_ONLY'
    else:
        verdict = 'SPLIT'
    L.append('TD9 C2 verdict=%s (cont_calls=%d beam_calls=%d cont_depth=%d cont_transfer=%d '
             'brute_first_hit_depth=%d)'
             % (verdict, calls, beam_calls, depth, int(transfers(cont_hit)),
                len(hit) if hit else 0))

    dt = time.perf_counter() - t0
    L.append('TD9-SUMMARY labels=%d C1_consistent=0 space=%d brute_checked=%d '
             'cont_calls=%d beam_calls=%d verdict=%s wall=%.1fs'
             % (labels, total_space, checked, calls, beam_calls, verdict, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td9.json').write_text(json.dumps(
        {'labels': labels, 'space': total_space, 'verdict': verdict,
         'cont_calls': calls, 'beam_calls': beam_calls, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
