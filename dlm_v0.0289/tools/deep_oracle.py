#!/usr/bin/env python3
"""0.0289 오라클: 통제 영어 조각 → 커널 구조 + NAF 폐쇄의 기대 출력을 만든다.

독립 구현: Maru deep_sem.l/neg.l 과 코드를 공유하지 않는다.
출력: 기대 stdout (experiments/deep/expected.txt). verify.sh 가 Maru 출력과 diff 한다.
"""
import sys
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / 'experiments/deep/expected.txt'

USERS = ['alice', 'bob', 'carol']
ACTS = ['read', 'write']
RES = ['report', 'summary', 'budget', 'archive']
STATES = {'blocked'}
SENTS = [
    ['alice', 'can', 'read', 'report'],
    ['bob', 'can', 'read', 'report'],
    ['carol', 'can', 'read', 'report'],
    ['alice', 'is', 'blocked'],
    ['bob', 'is', 'blocked'],
    ['if', 'someone', 'can', 'read', 'report', 'then', 'someone', 'can', 'read', 'summary'],
    ['if', 'someone', 'can', 'read', 'summary', 'then', 'someone', 'can', 'read', 'budget'],
    ['someone', 'can', 'read', 'budget', 'unless', 'someone', 'is', 'blocked'],
    ['no', 'one', 'can', 'write', 'report'],
    ['report', 'read', 'can', 'alice'],
]


def var(w):
    return 'X' if w == 'someone' else w


def clause(t):
    if len(t) == 3 and t[1] == 'is' and t[2] in STATES and (t[0] in USERS or t[0] == 'someone'):
        return ('blocked', (var(t[0]),)), 'state'
    if len(t) == 4 and t[1] == 'can' and (t[0] in USERS or t[0] == 'someone') \
            and t[2] in ACTS and t[3] in RES:
        return ('can', (var(t[0]), t[2], t[3])), 'fact'
    return None, None


def term(t):
    if 'then' in t and t[0] == 'if':
        i = t.index('then')
        b, bk = clause(t[1:i])
        h, hk = clause(t[i + 1:])
        if b and h:
            return ('rule', (h, (b,)), 'if-then', len(t))
        return ('abstain', (), 'if-then', 0)
    if 'unless' in t:
        i = t.index('unless')
        h, _ = clause(t[:i])
        e, _ = clause(t[i + 1:])
        if h and e:
            return ('guard', (h, e), 'unless', len(t))
        return ('abstain', (), 'unless', 0)
    if len(t) >= 5 and t[0] == 'no' and t[1] == 'one':
        c, _ = clause(['someone'] + t[2:])
        if c:
            return ('neg', c, 'noone', len(t))
        return ('abstain', (), 'noone', 0)
    c, k = clause(t)
    if c:
        return (k, c, k, len(t))
    return ('abstain', (), 'none', 0)


def atom_str(a):
    p, args = a
    return '(atom %s (%s))' % (p, ' '.join('(var x)' if x == 'X' else x for x in args))


def rule_str(h, body):
    return '(rule %s (%s))' % (atom_str(h), ' '.join(atom_str(b) for b in body))


def payload_str(kind, p):
    if kind in ('fact', 'state', 'neg'):
        return atom_str(p)
    if kind == 'rule':
        h, body = p
        return rule_str(h, tuple(body))
    if kind == 'guard':
        h, e = p
        return '(%s (not %s))' % (atom_str(h), atom_str(e))
    return '()'


def close(facts, rules, negs):
    got = set(facts)
    changed = True
    while changed:
        changed = False
        for h, body in rules:
            for bind in solve(body, frozenset(got)):
                a = (h[0], tuple(bind.get(x, x) for x in h[1]))
                if a not in got:
                    got.add(a)
                    changed = True
    conflicts = [n for n in negs if n in got]
    return got, conflicts


def solve(body, facts, sub=None):
    sub = dict(sub or {})
    if not body:
        yield dict(sub)
        return
    lit = body[0]
    if lit[0] == 'not':
        inner = lit[1]
        g = (inner[0], tuple(sub.get(x, x) for x in inner[1]))
        if all(x in sub for x in inner[1]) and g not in facts:
            yield from solve(body[1:], facts, sub)
        return
    for f in facts:
        if f[0] != lit[0] or len(f[1]) != len(lit[1]):
            continue
        s2 = dict(sub)
        ok = True
        for v, val in zip(lit[1], f[1]):
            if v == 'X':
                if 'X' in s2 and s2['X'] != val:
                    ok = False
                s2['X'] = val
            elif v != val:
                ok = False
        if ok:
            yield from solve(body[1:], facts, s2)


def main():
    terms = [term(t) for t in SENTS]
    facts, rules, guards, negs = set(), [], [], []
    for kind, p, _, _ in terms:
        if kind in ('fact', 'state'):
            facts.add(p)
        elif kind == 'rule':
            rules.append(p)
        elif kind == 'guard':
            guards.append(p)
        elif kind == 'neg':
            for u in USERS:
                negs.append((p[0], (u,) + p[1][1:]))
    rules2 = []
    for h, body in rules:
        g = [x for x in guards if x[0] == h]
        rules2.append((h, list(body) + ([('not', g[0][1])] if g else [])))
    got, conflicts = close(facts, rules2, negs)
    got_off, _ = close(facts, rules, negs)
    # 금지 충돌 대조: budget → write 규칙
    cand = (('can', ('X', 'write', 'report')), [('can', ('X', 'read', 'budget'))])
    got3, conf3 = close(facts, rules2 + [cand], negs)

    def has(gs, a):
        return '1' if a in gs else '0'
    L = []
    for i, (kind, p, tpl, n) in enumerate(terms):
        L.append('TERM %d|%s|%s|%s|%d' % (i, kind, payload_str(kind, p), tpl, n))
    L.append('ASSEMBLE facts=%d raw-rules=%d guards=%d rules=%d negs=%d'
             % (len(facts), len(rules), len(guards), len(rules2), len(negs)))
    L.append('CLOSE status=complete new=%d summary=%d budget=%d' % (
        len(got) - len(facts),
        sum(1 for a in got if a[0] == 'can' and a[1][1:] == ('read', 'summary')),
        sum(1 for a in got if a[0] == 'can' and a[1][1:] == ('read', 'budget'))))
    L.append('GOALS carol-budget=%s alice-budget=%s bob-budget=%s' % (
        has(got, ('can', ('carol', 'read', 'budget'))),
        has(got, ('can', ('alice', 'read', 'budget'))),
        has(got, ('can', ('bob', 'read', 'budget')))))
    L.append('CONFLICT n=%d' % len(conflicts))
    L.append('EXC-OFF budget=%s%s%s' % (
        has(got_off, ('can', ('alice', 'read', 'budget'))),
        has(got_off, ('can', ('bob', 'read', 'budget'))),
        has(got_off, ('can', ('carol', 'read', 'budget')))))
    L.append('UNSTRAT status=unstratified')
    L.append('FORBID n=%d' % len(conf3))
    L.append('END')
    OUT.write_text('\n'.join(L) + '\n')
    print('\n'.join(L))
    print(f'-- oracle: terms={len(terms)} facts={len(facts)} derived={len(got)-len(facts)}'
          f' conflicts={len(conflicts)} forbid={len(conf3)}', file=sys.stderr)


if __name__ == '__main__':
    main()