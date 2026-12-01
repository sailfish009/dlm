#!/usr/bin/env python3
"""knee 픽스처 생성: 사슬 사실 + 이행 규칙 R개. 규모/깊이/규칙 수를 인자로 받는다.

사용: python3 tools/knee_gen.py <tag> <rules> <chains> <depth>
사실 F = rules*chains*depth, 폐쇄 = rules*chains*depth*(depth+1)/2 (이행만).
"""
import sys
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / 'experiments/knee'


def main():
    tag, R, C, D = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
    facts = []
    for p in range(R):
        for c in range(C):
            for i in range(D):
                facts.append(('p%d' % p, 'x%d_%d_%d' % (p, c, i), 'x%d_%d_%d' % (p, c, i + 1)))
    queries = []
    for p in range(min(R, 4)):
        queries.append(('p%d' % p, 'x%d_0_0' % p, 'x%d_0_%d' % (p, D)))
        queries.append(('p%d' % p, 'x%d_0_0' % p, 'x%d_1_%d' % (p, D)))
    L = [';;; auto: tools/knee_gen.py tag=%s rules=%d chains=%d depth=%d' % (tag, R, C, D),
         '(define *kn-tag* "%s")' % tag,
         '(define *kn-stage* 0)',
         '(define *iv-mode* "eq")',
         '(define *d2-mode* 0)',
         '(define *kn-facts-n* %d)' % len(facts),
         '(define *kn-rules-n* %d)' % R,
         '(define *kn-depth* %d)' % D,
         '(define *kn-expect* %d)' % (R * C * D * (D + 1) // 2),
         '(define *kn-facts* (list']
    for p, a, b in facts:
        L.append("  (l-fact \"%s_%s_%s\" (l-atom '%s (list \"%s\" \"%s\")))" % (p, a, b, p, a, b))
    L.append('))')
    L.append('(define *kn-rules* (list')
    for p in range(R):
        h = "(l-atom 'p%d (list (l-var 'x) (l-var 'z)))" % p
        b1 = "(l-atom 'p%d (list (l-var 'x) (l-var 'y)))" % p
        b2 = "(l-atom 'p%d (list (l-var 'y) (l-var 'z)))" % p
        L.append('  (list "r%d" (l-rule %s (list %s %s)))' % (p, h, b1, b2))
    L.append('))')
    L.append('(define *kn-queries* (list')
    for p, a, b in queries:
        L.append("  (l-atom '%s (list \"%s\" \"%s\"))" % (p, a, b))
    L.append('))')
    (OUT / ('fixture_%s.l' % tag)).write_text('\n'.join(L) + '\n')
    print(f'{tag} facts={len(facts)} rules={R} depth={D} expect={R*C*D*(D+1)//2}')


if __name__ == '__main__':
    main()
