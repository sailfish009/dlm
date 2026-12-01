#!/usr/bin/env python3
"""A (0.0319): 과소결정 해소 — 후보 동치 판정 + 능동 분별 도메인 생성.

E2의 생존 후보(4개)만 사용한다. 숨은 정답(tagged/정답 공식)은 선택에 쓰지 않는다.
1) 동치 판정: 후보 쌍 (Fi,Fj)를 가르는 최소 도메인(엣지 수, 관측 음성 수)을 extend로 탐색.
2) 능동 분별: 최소 엣지 + 최대 분할 도메인 E를 선택 → 관측에 추가 → 생존 후보 재계산.
3) 대조: 같은 크기의 무작위 도메인 추가 → 생존 감소와 비교.
모든 판정 labels=0.
"""
import itertools, json, random, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td5_invent import (DOMAINS, ENT, p_ext, consistent, formulas, fmt,
                        closure, R0)  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td7.txt'


def survivors(train, max_atoms=3, require_nonempty=True):
    out = []
    for f in formulas(('edge', 'path'), max_atoms):
        Ps = {d: p_ext(f, DOMAINS[d], ENT[d], d) for d in train}
        ok = all(consistent(DOMAINS[d], Ps[d]) for d in train)
        if require_nonempty:
            ok = ok and all(Ps[d] for d in train)
        if ok:
            out.append(f)
    return out


def r0_of(edges, nodes):
    P = set(edges)
    for _ in range(len(edges) + 3):
        new = {(x, y) for (x, z) in edges for (z2, y) in P if z == z2}
        if not new - P:
            break
        P |= new
    return P


def domain(n, edges, neg, nodes):
    # 관측: 양성 = R0 \ 음성, 음성 = 임의(기저 이론과 충돌 가능 — 그 충돌이 개념의 대상)
    r0 = r0_of(edges, nodes)
    return dict(edges=set(edges), pos=r0 - set(neg), neg=set(neg))


def canon(f):
    """변수 이름 정규화(첫 등장 순). α-동치는 같은 정규형."""
    m = {}
    out = []
    for sign, pred, a, b in f:
        na = m.setdefault(a, 'v%d' % len(m))
        nb = m.setdefault(b, 'v%d' % len(m))
        out.append((sign, pred, na, nb))
    return tuple(sorted(out))


def n_classes(surv):
    return len({canon(f) for f in surv})


def sep_domains(pairs, n, nodes, max_edges=2, max_neg=2):
    """최소 엣지/음성으로 후보를 가르는 '유효한' 도메인만. (엣지, 음성, 분할수, 도메인, P)"""
    allpairs = [(a, b) for a in nodes for b in nodes if a != b]
    out = []
    for k in range(1, max_edges + 1):
        for edges in itertools.combinations(allpairs, k):
            for m in range(0, min(max_neg, len(allpairs)) + 1):
                for neg in itertools.combinations(allpairs, m):
                    dom = domain(n, set(edges), set(neg), nodes)
                    P = {f: p_ext(f, dom, nodes, 'X') for f in pairs}
                    # 도메인은 최소 한 후보가 설명해야 (그렇지 않으면 가설류 반박)
                    if not any(consistent(dom, P[f]) for f in pairs):
                        continue
                    fs = list(pairs)
                    s = sum(1 for i in range(len(fs)) for j in range(i + 1, len(fs))
                            if P[fs[i]] != P[fs[j]])
                    if s:
                        out.append((len(edges), len(neg), s, dom, P))
        if out:
            break
    return out


def best_elim_domain(cur, spaces):
    """관측과 일치하는 후보 수를 최소화하는 도메인(최소 엣지 우선). 최소 1개는 남아야."""
    best = None
    for (n, nodes, max_edges, max_neg) in spaces:
        allpairs = [(a, b) for a in nodes for b in nodes if a != b]
        for k in range(1, max_edges + 1):
            for edges in itertools.combinations(allpairs, k):
                for m in range(0, min(max_neg, len(allpairs)) + 1):
                    for neg in itertools.combinations(allpairs, m):
                        dom = domain(n, set(edges), set(neg), nodes)
                        Ps = {f: p_ext(f, dom, nodes, 'X') for f in cur}
                        keep = [f for f in cur if consistent(dom, Ps[f])]
                        if not keep or len(keep) >= len(cur):
                            continue
                        score = (len(keep), k, m)
                        if best is None or score < best[0]:
                            best = (score, dom, keep, n, nodes)
    return best


def main():
    L = []
    t0 = time.perf_counter()
    labels = 0
    train = ('A', 'B', 'D')
    surv = survivors(train)
    L.append('TD7 survivors=%d' % len(surv))
    for f in surv:
        L.append('TD7 survivor %s' % fmt(f))
    assert len(surv) == 4

    # --- (1) 동치 판정: 넓은 공간에서 분리 도메인 탐색 ---
    spaces = [(3, ['0', '1', '2'], 3, 2), (4, ['0', '1', '2', '3'], 2, 2)]
    wit = None
    for (n, nodes, ke, kn) in spaces:
        cands = sep_domains(surv, n, nodes, max_edges=ke, max_neg=kn)
        if cands:
            cands.sort(key=lambda t: (-t[2], t[0], t[1]))
            wit = (n, nodes, cands[0])
            break
    if wit is None:
        L.append('TD7 equivalence: no separating domain found (n=3 k<=3 m<=2; n=4 k<=2 m<=2)')
        L.append('TD7 -> 동치류 1개로 판정(탐색 한계 내). 약화 관측 케이스로 분별 기전 검증')
        # --- (2) 약화 관측: A만 학습 → 비동치 생존자 ---
        train2 = ('A',)
        cur = survivors(train2, require_nonempty=False)
        L.append('TD7 weakened(A only) survivors=%d' % len(cur))
        rounds = 0
        used = []
        while n_classes(cur) > 1 and rounds < 4:
            best = best_elim_domain(cur, [(3, ['0', '1', '2'], 2, 2),
                                          (4, ['0', '1', '2', '3'], 2, 2)])
            if best is None:
                L.append('TD7 weakened round%d no eliminating domain' % rounds)
                break
            (nk, k, m), dom, keep, n_used, nodes_used = best
            name = 'W%d' % rounds
            DOMAINS[name] = dom
            ENT[name] = nodes_used
            used.append(name)
            cur2 = survivors(train2 + tuple(used), require_nonempty=False)
            L.append('TD7 weakened round%d witness n=%d edges=%d neg=%d kept=%d %d->%d classes=%d'
                     % (rounds, n_used, k, m, nk, len(cur), len(cur2), n_classes(cur2)))
            if len(cur2) == 0 or n_classes(cur2) >= n_classes(cur):
                break
            cur = cur2
            rounds += 1
        L.append('TD7 weakened after: survivors=%d alpha_classes=%d %s'
                 % (len(cur), n_classes(cur), [fmt(f) for f in cur]))
        assert n_classes(cur) < n_classes(survivors(train2, require_nonempty=False)) \
            or n_classes(survivors(train2, require_nonempty=False)) == 1

    # --- (3) 대조: 같은 크기 무작위 도메인 (n=3, k=1..2, m=1..2) ---
    rng = random.Random(0)
    nodes = ['0', '1', '2']
    allpairs = [(a, b) for a in nodes for b in nodes if a != b]
    nz = []
    zero = 0
    base_train = train if wit is not None else ('A',)
    for _ in range(100):
        k0 = rng.choice([1, 2]); m0 = rng.choice([1, 2])
        ed = set(rng.sample(allpairs, k0))
        ng = set(rng.sample(allpairs, m0))
        DOMAINS['R'] = domain(3, ed, ng, nodes)
        ENT['R'] = nodes
        n_s = len(survivors(base_train + ('R',), require_nonempty=False))
        if n_s == 0:
            zero += 1
        else:
            nz.append(n_s)
    L.append('TD7 control random=100 zero_survivors=%d mean_among_valid=%.2f'
             % (zero, (sum(nz) / len(nz)) if nz else float('nan')))

    dt = time.perf_counter() - t0
    L.append('TD7-SUMMARY labels=%d survivors=4 witness_found=%d after_survivors=%d '
             'alpha_classes=%d wall=%.1fs'
             % (labels, int(wit is not None), len(cur), n_classes(cur), dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td7.json').write_text(json.dumps(
        {'labels': labels, 'survivors': len(surv), 'separating': len(cands), 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
