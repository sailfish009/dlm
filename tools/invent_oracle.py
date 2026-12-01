#!/usr/bin/env python3
"""0.0290 오라클/픽스처: 관측(문장+정답)만 준다. 후보 규칙·단어 목록은 없다.

독립 Python 폐쇄로 정답을 만들고, 라벨 셔플 대조도 같은 파일에 넣는다.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUTF = ROOT / 'experiments/invent/fixture.l'
LAB = ROOT / 'experiments/invent/labels.json'

ENT = ['pest', 'weed', 'flood', 'crop', 'damage', 'yield', 'growth', 'loss']
FACTS = [
    ('pos_edge', 'pest', 'damage'), ('pos_edge', 'weed', 'damage'),
    ('pos_edge', 'damage', 'loss'), ('neg_edge', 'damage', 'yield'),
    ('neg_edge', 'flood', 'yield'), ('neg_edge', 'flood', 'damage'),
    ('neg_edge', 'weed', 'loss'),
]
RULES = [
    ('pos_edge', [('pos_edge', 'x', 'y'), ('pos_edge', 'y', 'z')]),
    ('neg_edge', [('pos_edge', 'x', 'y'), ('neg_edge', 'y', 'z')]),
]
OBS = [
    (0, ['flood', 'harms', 'yield'], 'lang'),
    (1, ['pest', 'causes', 'loss'], 'domain'),
    (2, ['pest', 'boosts', 'damage'], 'lang'),
    (3, ['pest', 'decreases', 'loss'], 'ok'),
    (4, ['weed', 'decreases', 'yield'], 'domain'),
    (5, ['pests', 'decrease', 'yield'], 'lang'),
    (6, ['weed', 'causes', 'loss'], 'domain'),
    (7, ['flood', 'harms', 'damage'], 'lang'),
    (8, ['pest', 'causes', 'damage'], 'ok'), (9, ['flood', 'decreases', 'yield'], 'ok'),
    (10, ['loss', 'causes', 'pest'], 'ok'), (11, ['weed', 'causes', 'damage'], 'ok'),
    (12, ['damage', 'decreases', 'growth'], 'ok'), (13, ['pest', 'decreases', 'loss'], 'ok'),
    (14, ['growth', 'causes', 'loss'], 'ok'), (15, ['yield', 'decreases', 'pest'], 'ok'),
]
HELD = [
    (0, ['pest', 'causes', 'damage']), (1, ['pest', 'causes', 'loss']),
    (2, ['flood', 'decreases', 'yield']), (3, ['pest', 'decreases', 'yield']),
    (4, ['pest', 'decreases', 'loss']), (5, ['loss', 'causes', 'pest']),
    (6, ['flood', 'harms', 'yield']), (7, ['pest', 'boosts', 'damage']),
    (8, ['weed', 'causes', 'loss']), (9, ['weed', 'decreases', 'yield']),
    (10, ['pests', 'decrease', 'yield']),
]
NEGS = [('neg_edge', 'pest', 'loss'), ('pos_edge', 'pest', 'yield'),
        ('neg_edge', 'weed', 'growth'), ('pos_edge', 'flood', 'loss'),
        ('pos_edge', 'flood', 'yield')]


def close(facts, rules):
    got = set(facts)
    changed = True
    while changed:
        changed = False
        for head, body in rules:
            for a in list(got):
                for b in list(got):
                    sub, ok = {}, True
                    for pat, at in ((body[0], a), (body[1], b)):
                        if pat[0] != at[0]:
                            ok = False
                            break
                        for v, val in zip(pat[1:], at[1:]):
                            if v in ('x', 'y', 'z'):
                                if v in sub and sub[v] != val:
                                    ok = False
                                sub[v] = val
                            elif v != val:
                                ok = False
                    if ok and (head, sub['x'], sub['z']) not in got:
                        got.add((head, sub['x'], sub['z']))
                        changed = True
    return got


def atom_of(tokens):
    verb = tokens[1]
    if verb in ('harms', 'harm'):
        p = 'neg_edge'
    elif verb in ('boosts', 'boost'):
        p = 'pos_edge'
    elif verb in ('causes', 'cause', 'increases', 'increase'):
        p = 'pos_edge'
    elif verb in ('decreases', 'decrease', 'prevents', 'prevent'):
        p = 'neg_edge'
    else:
        return None
    s = tokens[0]
    s = {'pests': 'pest', 'crops': 'crop'}.get(s, s)
    if s not in ENT:
        return None
    return (p, s, tokens[2])


def main():
    th = close(FACTS, RULES)
    rows = [(i, t, 'yes' if atom_of(t) in th else 'no', k) for i, t, k in OBS]
    held = [(i, t, 'yes' if atom_of(t) in th else 'no') for i, t in HELD]
    labels = [a for _, _, a, _ in rows]
    # 셔플 대조: 라벨을 한 칸 회전
    shuf = labels[1:] + labels[:1]

    def q(t):
        return '(list ' + ' '.join('"%s"' % x for x in t) + ')'

    def fa(p, s, o):
        return "(l-atom '%s (list \"%s\" \"%s\"))" % (p, s, o)

    L = [';;; auto: tools/invent_oracle.py — 관측/정답만(후보 목록 없음).']
    L.append('(define *xr-facts* (list')
    L += ['  (l-fact "f%d" %s)' % (i + 1, fa(*f)) for i, f in enumerate(FACTS)]
    L.append('))')
    L.append('(define *xr-obs* (list')
    L += ['  (list %d %s "%s")' % (i, q(t), a) for i, t, a, _ in rows]
    L.append('))')
    L.append('(define *iv-shuf* (list %s))' % ' '.join('"%s"' % x for x in shuf))
    L.append('(define *xr-held* (list')
    L += ['  (list %d %s "%s")' % (i, q(t), a) for i, t, a in held]
    L.append('))')
    L.append('(define *xr-neg* (list %s))' % ' '.join(fa(*n) for n in NEGS))
    L.append('')
    OUTF.write_text('\n'.join(L) + '\n')
    LAB.write_text(json.dumps({
        'faults': {str(i): k for i, _, _, k in rows},
        'answers': {str(i): a for i, _, a, _ in rows},
        'shuffled': shuf,
    }, ensure_ascii=False, indent=1) + '\n')
    print(f'fixture obs={len(rows)} held={len(held)} derived={len(th)} '
          f'yes={labels.count("yes")} shuf-yes={shuf.count("yes")}')


if __name__ == '__main__':
    main()