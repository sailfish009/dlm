#!/usr/bin/env python3
"""E2 (0.0316): 개념 발명 — tagged를 숨기고 관계 구조 공식 P(z)를 발명해 미지 도메인 C로 전이.

관측 어휘: edge/2, path/2 (관측된 양/음 사실). 숨은 개념(중간 노드 통과 불가)은 관측되지 않는다.
발명: 후보 공식 ∃vars. conj(atoms) — edge/path ±, 변수 z,x,y, 최대 3 원자.
선택: A,B 두 도메인에서 수정 이론이 관측과 완전 일치(일관성) + 최소 크기.
전이: 학습에 쓰지 않은 C에서 예측.
치트 방지: 외연 암기(P={b}) 금지 → C에서 공식으로 재계산해야 함.
대조: (a) 외연 암기, (b) guard 예외, (c) 무작위 공식, (d) edge-only 어휘(자동동형으로 불가 증명).
라벨 입력: 0.
"""
import itertools, json, random, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td5.txt'

DOMAINS = {
    'A': dict(edges={('a', 'b'), ('b', 'c'), ('a', 'd'), ('d', 'e')},
              pos={('a', 'b'), ('b', 'c'), ('a', 'e')}, neg={('a', 'c')}),
    'B': dict(edges={('r1', 'r2'), ('r2', 'r3'), ('r1', 'r4'), ('r4', 'r5')},
              pos={('r1', 'r2'), ('r1', 'r5')}, neg={('r1', 'r3')}),
    'D': dict(edges={('p1', 'p2'), ('p2', 'p3'), ('p3', 'p4'), ('p1', 'p5'), ('p5', 'p3')},
              pos={('p1', 'p2'), ('p2', 'p3'), ('p3', 'p4'), ('p1', 'p5'), ('p2', 'p4')},
              neg={('p1', 'p4'), ('p1', 'p3')}),
    'C': dict(edges={('s1', 's2'), ('s2', 's3'), ('s1', 's4')},
              pos={('s1', 's2'), ('s1', 's4')}, neg={('s1', 's3')}),
}
ENT = {k: sorted({x for e in v['edges'] for x in e}) for k, v in DOMAINS.items()}


def atom_true(atom, env, dom):
    sign, pred, a, b = atom
    x, y = env[a], env[b]
    if pred == 'edge':
        v = (x, y) in dom['edges']
    else:
        v = (x, y) in (dom['pos'] if sign > 0 else dom['neg'])
    return v if sign > 0 else (not v) if pred == 'path' else False


def base_closure(dom):
    E = dom['edges']
    P = set(E)
    for _ in range(len(E) + 3):
        new = {(x, y) for (x, z) in E for (z2, y) in P if z == z2}
        if not new - P:
            break
        P |= new
    return P


R0 = {k: base_closure(v) for k, v in DOMAINS.items()}
_R0C = {}


def r0_of(dom):
    key = frozenset(dom['edges'])
    if key not in _R0C:
        _R0C[key] = base_closure(dom)
    return _R0C[key]


def atom_true2(atom, env, dom, name):
    sign, pred, a, b = atom
    x, y = env[a], env[b]
    if pred == 'edge':
        val = (x, y) in dom['edges']
        return val if sign > 0 else not val
    if sign > 0:
        return (x, y) in r0_of(dom)
    return (x, y) in dom['neg']


def p_ext(formula, dom, ent, name):
    out = set()
    others = [v for v in ('x', 'y') if any(v in (a, b) for _, _, a, b in formula)]
    for z in ent:
        found = False
        for vals in itertools.product(ent, repeat=len(others)):
            env = {'z': z, **dict(zip(others, vals))}
            if all(atom_true2(a, env, dom, name) for a in formula):
                found = True
                break
        if found:
            out.add(z)
    return out


def closure(dom, P):
    E = dom['edges']
    path = set(E)
    for _ in range(len(E) + 3):
        new = {(x, y) for (x, z) in E for (z2, y) in path if z == z2 and z not in P}
        if not new - path:
            break
        path |= new
    return path


def consistent(dom, P):
    path = closure(dom, P)
    return all(p in path for p in dom['pos']) and all(n not in path for n in dom['neg'])


def atoms_for(vocab):
    out = []
    for pred in vocab:
        for sign in (1, -1):
            for a in ('z', 'x', 'y'):
                for b in ('z', 'x', 'y'):
                    if a != b:
                        out.append((sign, pred, a, b))
    return out


def formulas(vocab, max_size=3):
    A = atoms_for(vocab)
    seen = set()
    for k in range(1, max_size + 1):
        for combo in itertools.combinations(A, k):
            key = frozenset(combo)
            if key in seen:
                continue
            seen.add(key)
            if not any('z' in (a, b) for _, _, a, b in combo):
                continue
            yield combo


def fmt(f):
    s = []
    for sign, pred, a, b in f:
        s.append(('' if sign > 0 else '¬') + '%s(%s,%s)' % (pred, a, b))
    return '∃vars. ' + ' ∧ '.join(s)


def main():
    L = []
    t0 = time.perf_counter()
    labels = 0

    # --- (1) edge-only 어휘: 불가능 (자동동형 + 열거) ---
    perm = None
    for cand in itertools.permutations(ENT['B']):
        pi = dict(zip(ENT['B'], cand))
        if all((pi[x], pi[y]) in DOMAINS['B']['edges'] for (x, y) in DOMAINS['B']['edges']):
            if pi['r2'] == 'r4' and pi['r4'] == 'r2':
                perm = pi
                break
    L.append('TD5 automorphism B: swap(r2,r4)=%d (edge 보존)' % int(perm is not None))
    assert perm is not None
    # edge-only 공식은 π-불변 → P(r2)=P(r4). 일관성은 P(r2)=1,P(r4)=0을 요구 → 모순
    edge_consistent = 0
    edge_seen = 0
    for f in formulas(('edge',), 3):
        edge_seen += 1
        PA = p_ext(f, DOMAINS['A'], ENT['A'], 'A')
        PB = p_ext(f, DOMAINS['B'], ENT['B'], 'B')
        if consistent(DOMAINS['A'], PA) and consistent(DOMAINS['B'], PB):
            edge_consistent += 1
    L.append('TD5 edge-only formulas=%d consistent=%d (자동동형이 불가능을 강제)'
             % (edge_seen, edge_consistent))
    assert edge_consistent == 0

    # --- (2) edge+path 발명 ---
    cons = []
    total = 0
    train = ('A', 'B', 'D')
    for f in formulas(('edge', 'path'), 3):
        total += 1
        Ps = {d: p_ext(f, DOMAINS[d], ENT[d], d) for d in train}
        if all(Ps[d] and consistent(DOMAINS[d], Ps[d]) for d in train):
            cons.append((len(f), f, Ps))
    cons.sort(key=lambda t: (t[0], fmt(t[1])))
    L.append('TD5 invented formulas tested=%d consistent(A,B,D)=%d' % (total, len(cons)))
    assert cons

    # 전이: 일관 후보 전체를 C에서 평가
    rows = []
    for k, f, Ps in cons:
        PC = p_ext(f, DOMAINS['C'], ENT['C'], 'C')
        ok = consistent(DOMAINS['C'], PC)
        rows.append((k, fmt(f), sorted(PC), int(ok)))
    nC = sum(r[3] for r in rows)
    L.append('TD5 transfer C: consistent=%d/%d formulas' % (nC, len(rows)))
    # 최소 크기 선택
    best = rows[0]
    L.append('TD5 chosen(size %d) %s | C=%d' % (best[0], best[1], best[3]))
    assert nC >= 1

    # --- (3) 통제 (a): 외연 암기 ---
    def extensional_C():
        return set()
    L.append('TD5 control extensional C_consistent=%d (C에서 공식 재계산 불가)'
             % int(consistent(DOMAINS['C'], extensional_C())))
    assert not consistent(DOMAINS['C'], extensional_C())

    # --- (4) 통제 (b): guard (A/B 예외, C 미적용) ---
    guard_ok_C = consistent(DOMAINS['C'], set())
    L.append('TD5 control guard C_consistent=%d (예외는 C를 덮지 못함)' % int(guard_ok_C))

    # --- (5) 통제 (c): 무작위 공식 ---
    rng = random.Random(0)
    allf = [f for f in formulas(('edge', 'path'), 3)]
    hits = 0
    for _ in range(1000):
        f = rng.choice(allf)
        Ps = {d: p_ext(f, DOMAINS[d], ENT[d], d) for d in train}
        if all(Ps[d] and consistent(DOMAINS[d], Ps[d]) for d in train):
            hits += 1
    L.append('TD5 control random formulas=1000 consistent=%d' % hits)

    dt = time.perf_counter() - t0
    L.append('TD5-SUMMARY labels=%d tested=%d consistent_train=%d transfer_C=%d/%d '
             'edge_only=0 extensional_C=0 guard_C=0 wall=%.1fs'
             % (labels, total, len(cons), nC, len(rows), dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td5.json').write_text(json.dumps(
        {'labels': labels, 'tested': total, 'consistent_AB': len(cons),
         'transfer_C': [nC, len(rows)], 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
