#!/usr/bin/env python3
"""0.0298 픽스처: 후보 격자(P^3), 참 규칙 1개, 감점용 오답 후보, 오염 후보."""
import json, random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'experiments/two/fixture.l'
META = ROOT / 'experiments/two/meta.json'
P = 10
PRED = ['p%d' % i for i in range(P)]
NODES = [chr(97 + i) for i in range(10)]
rng = random.Random(20261129)


def main():
    # 사실: p1(소스 사슬), p2(다른 타깃), p3/p4(오답 후보가 음성을 도출)
    e1 = [('a','b'),('b','c'),('c','d'),('d','e')]
    e2 = [('b','u'),('c','v'),('d','w'),('e','x')]
    e3 = [('a','c'),('b','d')]
    e4 = [('c','y'),('d','y')]
    facts = ([('p1', a, b) for a, b in e1] + [('p2', a, b) for a, b in e2] +
             [('p3', a, b) for a, b in e3] + [('p4', a, b) for a, b in e4])
    pos = set()
    for (p1, a, b) in facts:
        if p1 != 'p1':
            continue
        for (p2, c, d) in facts:
            if p2 == 'p2' and c == b:
                pos.add(('p0', a, d))
    wrong = set()
    for (p3, a, b) in facts:
        if p3 != 'p3':
            continue
        for (p4, c, d) in facts:
            if p4 == 'p4' and c == b:
                wrong.add(('p0', a, d))
    neg = sorted(wrong - pos)
    obs = [('p0', a, b, True) for (p, a, b) in sorted(pos)]
    obs += [('p0', a, b, False) for (p, a, b) in neg]
    rng.shuffle(obs)
    obs = obs[:40]
    cands = [('p0', q, r) for q in PRED for r in PRED]
    def atom(p, a, b):
        return "(l-atom '%s (list \"%s\" \"%s\"))" % (p, a, b)
    L = [';;; auto: tools/two_oracle.py', '(define *tw-arm* 0)']
    L.append('(define *tw-facts* (list %s))' % ' '.join(atom(*f) for f in facts))
    L.append('(define *tw-obs* (list')
    for (p, a, b, lab) in obs:
        L.append('  (list %s "%s")' % (atom(p, a, b), 'yes' if lab else 'no'))
    L.append('))')
    L.append('(define *tw-cands* (list %s))' % ' '.join(
        "(list '%s '%s)" % (q, r) for (p, q, r) in cands))
    L.append("(define *tw-true* (list 'p1 'p2))")
    L.append("(define *tw-wrong* (list 'p3 'p4))")
    L.append('')
    OUT.write_text('\n'.join(L) + '\n')
    META.write_text(json.dumps({'cands': len(cands), 'obs': len(obs), 'pos': len(pos),
                                'neg': len(neg)}, indent=1) + '\n')
    print('cands=%d obs=%d pos=%d neg=%d' % (len(cands), len(obs), len(pos), len(neg)))


if __name__ == '__main__':
    main()
