#!/usr/bin/env python3
"""REL-SCALE v1 (0.0299): 인덕티브 엔티티 분리 + 후보 10^3 + drift/노이즈.

- 엔티티: 훈련 A(a1..a8), 평가 B(b1..b6) — 교집합 없음.
- 참 규칙: p0(x,z) :- p1(x,y), p2(y,z)   (예외 없음)
- 후보: (q,r,exc) ∈ P×P×{none,not blocked(x)} → 20×20×2 = 800, +not blocked(z) = 1200
- 관측: A에서 양성/음성, 평가: B에서 양성/음성.
"""
import json, random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'experiments/relscale/fixture.l'
META = ROOT / 'experiments/relscale/meta.json'
P = 20
PRED = ['p%d' % i for i in range(P)]
A = ['a%d' % i for i in range(1, 31)]
B = ['b%d' % i for i in range(1, 25)]
EXC = [0, 1, 2]


def pairs(e1, e2):
    out = set()
    for (a, b) in e1:
        for (c, d) in e2:
            if c == b:
                out.add((a, d))
    return out


def rand_dag(rng, ents, n_edges):
    idx = {e: i for i, e in enumerate(ents)}
    out = set()
    guard = 0
    while len(out) < n_edges and guard < 5000:
        guard += 1
        i = rng.randrange(len(ents) - 1)
        j = rng.randrange(i + 1, len(ents))
        out.add((ents[i], ents[j]))
    return sorted(out)


def main():
    rng = random.Random(20261129)
    e1 = rand_dag(rng, A, 60)
    e2 = rand_dag(rng, A, 60)
    e3 = rand_dag(rng, A, 50)
    e4 = rand_dag(rng, A, 50)
    f1 = rand_dag(rng, B, 40)
    f2 = rand_dag(rng, B, 40)
    f3 = rand_dag(rng, B, 30)
    f4 = rand_dag(rng, B, 30)
    facts = ([('p1', a, b) for a, b in e1] + [('p2', a, b) for a, b in e2] +
             [('p3', a, b) for a, b in e3] + [('p4', a, b) for a, b in e4])
    ev = ([('p1', a, b) for a, b in f1] + [('p2', a, b) for a, b in f2] +
          [('p3', a, b) for a, b in f3] + [('p4', a, b) for a, b in f4])
    pos = pairs(e1, e2)
    neg = pairs(e3, e4) - pos
    epos = pairs(f1, f2)
    eneg = pairs(f3, f4) - epos
    pos = sorted(pos)[:40]
    neg = sorted(neg)[:40]
    epos = sorted(epos)[:20]
    eneg = sorted(eneg)[:20]
    train = [('p0', a, b, True) for (a, b) in pos]
    train += [('p0', a, b, False) for (a, b) in neg]
    evals = [('p0', a, b, True) for (a, b) in epos]
    evals += [('p0', a, b, False) for (a, b) in eneg]
    # drift: 두 번째 참 규칙 p5:-p6,p7 (같은 엔티티, 새 사실 추가)
    d1 = rand_dag(rng, A, 40)
    d2 = rand_dag(rng, A, 40)
    dpos = pairs(d1, d2)
    dneg = pairs(e3, e4) - dpos
    drift_facts = ([('p6', a, b) for a, b in d1] + [('p7', a, b) for a, b in d2])
    drift = [('p5', a, b, True) for (a, b) in sorted(dpos)[:30]]
    drift += [('p5', a, b, False) for (a, b) in sorted(dneg)[:30]]
    rng = random.Random(20261129)
    rng.shuffle(train)

    def atom(p, a, b):
        return "(l-atom '%s (list \"%s\" \"%s\"))" % (p, a, b)

    L = [';;; auto: tools/relscale.py', '(define *rs-arm* 0)']
    L.append('(define *rs-facts* (list %s))' % ' '.join(atom(*f) for f in facts))
    L.append('(define *rs-eval-facts* (list %s))' % ' '.join(atom(*f) for f in ev))
    L.append('(define *rs-train* (list')
    for (p, a, b, lab) in train:
        L.append('  (list %s "%s")' % (atom(p, a, b), 'yes' if lab else 'no'))
    L.append('))')
    L.append('(define *rs-eval* (list')
    for (p, a, b, lab) in evals:
        L.append('  (list %s "%s")' % (atom(p, a, b), 'yes' if lab else 'no'))
    L.append('))')
    L.append('(define *rs-cands* (list')
    for q in PRED:
        for r in PRED:
            for x in EXC:
                L.append("  (list '%s '%s %d)" % (q, r, x))
    L.append('))')
    L.append('(define *rs-drift-facts* (list %s))' % ' '.join(atom(*f) for f in drift_facts))
    L.append('(define *rs-drift* (list')
    for (p, a, b, lab) in drift:
        L.append('  (list %s "%s")' % (atom(p, a, b), 'yes' if lab else 'no'))
    L.append('))')
    for pct in (10, 20):
        step = max(1, round(100 / pct))
        fl = [(p, a, b, (not lab) if (i % step == 0) else lab)
              for i, (p, a, b, lab) in enumerate(train)]
        L.append('(define *rs-train-n%d* (list' % pct)
        for (p, a, b, lab) in fl:
            L.append('  (list %s "%s")' % (atom(p, a, b), 'yes' if lab else 'no'))
        L.append('))')
    L.append("(define *rs-true* (list 'p1 'p2 0))")
    L.append("(define *rs-wrong* (list 'p3 'p4 0))")
    L.append('')
    OUT.write_text('\n'.join(L) + '\n')
    META.write_text(json.dumps({'P': P, 'cands': len(PRED) * len(PRED) * len(EXC),
                                'train': len(train), 'eval': len(evals),
                                'A': len(A), 'B': len(B)}, indent=1) + '\n')
    print('cands=%d train=%d eval=%d' % (len(PRED) ** 2 * len(EXC), len(train), len(evals)))


if __name__ == '__main__':
    main()
