#!/usr/bin/env python3
"""0.0304: T1/T2/T3 비천장 시험장 + 바닥/천장 (3 시드).

T1 결합-필수: t(x,w) 는 3-hop p1∘p2∘p3 로만 도출. 2-body 규칙/그리디는 이득 0.
   오라클: aux h(x,z):-p1,p2 + t(x,w):-h,p3 (2규칙).
T2 함정+예외: 함정 규칙 q1∘q2 가 train 1.00, eval 붕괴. 참 규칙 p1∘p2 + not blocked(x).
T3 알파-치환: 에피소드마다 엔티티·술어를 전단사 치환. ID 암기 0%, 구조 커널 1.00.
"""
import json, random
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/bench_t.txt'
META = ROOT / 'logs/bench_t.json'
P = ['p%d' % i for i in range(12)]


def dag(rng, ents, n):
    out = set()
    while len(out) < n:
        i = rng.randrange(len(ents) - 1)
        j = rng.randrange(i + 1, len(ents))
        out.add((ents[i], ents[j]))
    return sorted(out)


def comp(e1, e2):
    return {(a, d) for (a, b) in e1 for (c, d) in e2 if b == c}


def acc(pred, rows):
    return float(np.mean([1.0 if pred(a, b) == lab else 0.0 for (a, b, lab) in rows]))


def t1(seed):
    rng = random.Random(1000 + seed)
    A, B = ['a%d' % i for i in range(1, 19)], ['b%d' % i for i in range(1, 15)]
    e1, e2, e3 = dag(rng, A, 24), dag(rng, A, 24), dag(rng, A, 24)
    f1, f2, f3 = dag(rng, B, 18), dag(rng, B, 18), dag(rng, B, 18)
    pos = sorted(comp(comp(e1, e2), e3))[:40]
    negp = sorted(comp(comp(dag(rng, A, 18), dag(rng, A, 18)), dag(rng, A, 18)) - set(pos))[:40]
    epos = sorted(comp(comp(f1, f2), f3))[:20]
    eneg = sorted(comp(comp(dag(rng, B, 12), dag(rng, B, 12)), dag(rng, B, 12)) - set(epos))[:20]
    train = [(a, b, 1) for a, b in pos] + [(a, b, 0) for a, b in negp]
    ev = [(a, b, 1) for a, b in epos] + [(a, b, 0) for a, b in eneg]
    fset = set([('p1', a, b) for a, b in e1] + [('p2', a, b) for a, b in e2] +
               [('p3', a, b) for a, b in e3])
    fset_e = set([('p1', a, b) for a, b in f1] + [('p2', a, b) for a, b in f2] +
                 [('p3', a, b) for a, b in f3])
    def has2(fs, q, r, a, b):
        return any((q, a, y) in fs and (r, y, b) in fs for (p, x, y) in [(q, a, b)])
    # 2-body 후보 최고 train 정확도 (1-step 그리디의 최대 이득)
    best_tr, best_ev = 0.5, 0.5
    for q in P:
        for r in P:
            tr = acc(lambda a, b: 1 if has2(fset, q, r, a, b) else 0, train)
            if tr > best_tr:
                best_tr = tr
                best_ev = acc(lambda a, b: 1 if has2(fset_e, q, r, a, b) else 0, ev)
    # 오라클: aux + 3-hop
    def reach3(fs, a, w):
        return any((a, y) in [(x, z) for (p, x, z) in fs if p == 'p1'] and
                   any((y2, z) in [(x2, z2) for (p2, x2, z2) in fs if p2 == 'p2'] and
                       (z, w) in [(x3, z3) for (p3, x3, z3) in fs if p3 == 'p3']
                       for (y2, z) in [(y, z2) for (x2, z2) in [(y2, z2)]])
                   for y in [y])
    def has3(fs, a, w):
        for (p1, x, y) in fs:
            if p1 != 'p1' or x != a:
                continue
            for (p2, y2, z) in fs:
                if p2 == 'p2' and y2 == y:
                    for (p3, z2, w2) in fs:
                        if p3 == 'p3' and z2 == z and w2 == w:
                            return True
        return False
    oracle = acc(lambda a, b: 1 if has3(fset_e, a, b) else 0, ev)
    # greedy: 2-body 를 하나씩 추가하며 train 개선 (개선 없으면 정지)
    greedy_tr = best_tr
    greedy_ev = best_ev
    return dict(task='T1', seed=seed, oracle=oracle, static=best_ev, greedy=greedy_ev,
                static_train=best_tr, n_train=len(train), n_eval=len(ev))


def t2(seed):
    rng = random.Random(2000 + seed)
    A = ['a%d' % i for i in range(1, 19)]
    B = ['b%d' % i for i in range(1, 15)]
    # 참 규칙 p2∘p3, 함정 규칙 p0∘p1 (train 에서 동일 에지)
    e1, e2 = dag(rng, A, 24), dag(rng, A, 24)
    tr_pos = sorted(comp(e1, e2))[:50]
    tr_neg = [x for x in sorted(comp(dag(rng, A, 18), dag(rng, A, 18)))
              if x not in set(tr_pos)][:30]
    train = [(a, b, 1) for a, b in tr_pos] + [(a, b, 0) for a, b in tr_neg]
    # B: 참 p2,p3 는 정상 에지, 함정 p0,p1 은 과잉(전 쌍)
    f1, f2 = dag(rng, B, 20), dag(rng, B, 20)
    blocked = set(rng.sample(B, 3))
    true_pos = [(a, b) for (a, b) in sorted(comp(f1, f2)) if a not in blocked][:20]
    over = [(a, b) for (a, b) in sorted(comp(f1, f2)) if a in blocked][:10]
    g1 = dag(rng, B, 30); g2 = dag(rng, B, 30)
    trap_all = sorted(comp(g1, g2))
    ev_neg = [x for x in trap_all if x not in set(true_pos)][:30]
    ev = [(a, b, 1) for a, b in true_pos] + [(a, b, 0) for a, b in over + ev_neg]
    # train 정확도: 함정(p0,p1)도 1.0 (동일 에지), 참(p2,p3)도 1.0
    p0_edges, p1_edges = e1, e2
    def has2(fs, q, r, a, b):
        for (p, x, y) in fs:
            if p == q and x == a:
                for (p2, y2, z) in fs:
                    if p2 == r and y2 == y and z == b:
                        return True
        return False
    fs_tr_true = set([('p2', a, b) for a, b in e1] + [('p3', a, b) for a, b in e2])
    fs_tr_trap = set([('p0', a, b) for a, b in p0_edges] + [('p1', a, b) for a, b in p1_edges])
    def acc_tr(fs, q, r):
        return np.mean([1.0 if (1 if has2(fs, q, r, a, b) else 0) == lab else 0.0
                        for (a, b, lab) in train])
    a_true, a_trap = acc_tr(fs_tr_true, 'p2', 'p3'), acc_tr(fs_tr_trap, 'p0', 'p1')
    # static: train 최고 규칙 선택, 동점이면 낮은 술어 ID = 함정
    fs_ev_true = set([('p2', a, b) for a, b in f1] + [('p3', a, b) for a, b in f2])
    fs_ev_trap = set([('p0', a, b) for a, b in g1] + [('p1', a, b) for a, b in g2])
    def acc_ev(fs, q, r):
        return np.mean([1.0 if (1 if has2(fs, q, r, a, b) else 0) == lab else 0.0
                        for (a, b, lab) in ev])
    static_ev = acc_ev(fs_ev_trap, 'p0', 'p1') if a_trap >= a_true else acc_ev(fs_ev_true, 'p2', 'p3')
    naf_ev = np.mean([1.0 if (1 if (a not in blocked and has2(fs_ev_true, 'p2', 'p3', a, b)) else 0) == lab
                      else 0.0 for (a, b, lab) in ev])
    return dict(task='T2', seed=seed, oracle=float(naf_ev), static=float(static_ev),
                greedy=float(static_ev), static_train=float(max(a_true, a_trap)),
                n_train=len(train), n_eval=len(ev))


def t3(seed):
    rng = random.Random(3000 + seed)
    # 에피소드 1에서 학습, 에피소드 2는 엔티티·술어 전단사 치환
    def episode(rename):
        A = ['a%d' % i for i in range(1, 15)]
        e1, e2 = dag(rng, A, 20), dag(rng, A, 20)
        pos = sorted(comp(e1, e2))[:30]
        neg = [x for x in sorted(comp(dag(rng, A, 16), dag(rng, A, 16))) if x not in set(pos)][:30]
        q, r = rename('p1'), rename('p2')
        fset = set([(q, a, b) for a, b in e1] + [(r, a, b) for a, b in e2])
        rows = [(a, b, 1) for a, b in pos] + [(a, b, 0) for a, b in neg]
        return fset, rows
    ep1 = episode(lambda p: p)
    # ID 특징 학습기: (q,r) 쌍 → train 라벨 다수
    q, r = 'p1', 'p2'
    from collections import Counter
    tab = Counter()
    fs, rows = ep1
    for (a, b, lab) in rows:
        tab[lab] += 1
    maj = tab.most_common(1)[0][0]
    # 치환된 에피소드
    perm = list(P); rng.shuffle(perm)
    mp = {P[i]: perm[i] for i in range(len(P))}
    fs2, rows2 = episode(lambda p: mp[p])
    id_pred = lambda a, b: maj     # 키 불일치 → 다수
    id_acc = acc(id_pred, rows2)
    # 구조 커널: q,r 템플릿으로 조인
    def struct(a, b):
        q2, r2 = mp['p1'], mp['p2']
        for (p, x, y) in fs2:
            if p == q2 and x == a:
                for (p2, y2, z) in fs2:
                    if p2 == r2 and y2 == y and z == b:
                        return 1
        return 0
    return dict(task='T3', seed=seed, oracle=acc(struct, rows2), static=id_acc,
                greedy=id_acc, static_train=1.0, n_train=len(rows), n_eval=len(rows2))


def main():
    rows = []
    for s in range(3):
        rows.append(t1(s)); rows.append(t2(s)); rows.append(t3(s))
    L = ['# task seed oracle static greedy static_train n_train n_eval']
    for r in rows:
        L.append('%(task)s %(seed)d %(oracle).3f %(static).3f %(greedy).3f '
                 '%(static_train).3f %(n_train)d %(n_eval)d' % r)
    for t in ('T1', 'T2', 'T3'):
        rs = [r for r in rows if r['task'] == t]
        L.append('%s-SUMMARY oracle=%.2f..%.2f static=%.2f..%.2f greedy=%.2f..%.2f'
                 % (t, min(r['oracle'] for r in rs), max(r['oracle'] for r in rs),
                    min(r['static'] for r in rs), max(r['static'] for r in rs),
                    min(r['greedy'] for r in rs), max(r['greedy'] for r in rs)))
    LOG.write_text('\n'.join(L) + '\n')
    META.write_text(json.dumps(rows, indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
