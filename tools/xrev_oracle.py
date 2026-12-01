#!/usr/bin/env python3
"""xrev 오라클: 인과 소우주의 참 이론 + 자연어 관측/반례 픽스처를 생성한다.

독립성: Maru 코드(dlm logic/infer/proof, nm/pname)와 공유하지 않는 Python 폐쇄로 정답을 낸다.
픽스처에는 **라벨만** 쓴다. 참 규칙(*true*)은 이 파일 밖으로 나가지 않는다; Maru 쪽에는
후보 규칙 풀(*xr-cand-rules*)만 준다.

출력: experiments/xrev/fixture.l
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent  # /research/dlm_v0.0288
OUT = Path(__file__).resolve().parent.parent / 'experiments/xrev/fixture.l'

ENT = ['pest', 'weed', 'flood', 'crop', 'damage', 'yield', 'growth', 'loss']
FACTS = [
    ('pos_edge', 'pest', 'damage'),
    ('pos_edge', 'weed', 'damage'),
    ('pos_edge', 'damage', 'loss'),
    ('neg_edge', 'damage', 'yield'),
    ('neg_edge', 'flood', 'yield'),
    ('neg_edge', 'flood', 'damage'),
    ('neg_edge', 'weed', 'loss'),
]
RULES = [
    ('pos_edge', [('pos_edge', 'x', 'y'), ('pos_edge', 'y', 'z')]),          # R1 이행
    ('neg_edge', [('pos_edge', 'x', 'y'), ('neg_edge', 'y', 'z')]),          # R2 pos∘neg
]
# 초기 어휘: pest/weed/flood/crop/damage/yield/growth/loss, causes/cause, decreases/decrease, ...
# 없는 단어: harms(neg), boosts(pos), pests(복수).
TRUE_WORDS = {
    'harms': ('neg_edge', 'tr'),
    'harm': ('neg_edge', 'tr'),
    'boosts': ('pos_edge', 'tr'),
    'boost': ('pos_edge', 'tr'),
    'pests': ('N', 'plural'),
    'crops': ('N', 'plural'),
}
OBS = [
    # id, tokens, fault type(사전 등록: 시스템에게는 비공개)
    (0, ['flood', 'harms', 'yield'], 'lang'),
    (1, ['pest', 'causes', 'loss'], 'domain'),
    (2, ['pest', 'boosts', 'damage'], 'lang'),
    (3, ['pest', 'decreases', 'loss'], 'ok'),          # 음성 대조(개정 불필요)
    (4, ['weed', 'decreases', 'yield'], 'domain'),
    (5, ['pests', 'decrease', 'yield'], 'lang'),        # 복수 → 언어 개정 후 도메인
    (6, ['weed', 'causes', 'loss'], 'domain'),
    (7, ['flood', 'harms', 'damage'], 'lang'),
    # 정보 이득 0 인 관측(이미 일치). 능동은 건너뛰고 무작위는 질의를 낭비한다.
    (8, ['pest', 'causes', 'damage'], 'ok'),
    (9, ['flood', 'decreases', 'yield'], 'ok'),
    (10, ['loss', 'causes', 'pest'], 'ok'),
    (11, ['weed', 'causes', 'damage'], 'ok'),
    (12, ['damage', 'decreases', 'growth'], 'ok'),
    (13, ['pest', 'decreases', 'loss'], 'ok'),
    (14, ['growth', 'causes', 'loss'], 'ok'),
    (15, ['yield', 'decreases', 'pest'], 'ok'),
]
HELD = [
    (0, ['pest', 'causes', 'damage']),
    (1, ['pest', 'causes', 'loss']),
    (2, ['flood', 'decreases', 'yield']),
    (3, ['pest', 'decreases', 'yield']),
    (4, ['pest', 'decreases', 'loss']),          # no
    (5, ['loss', 'causes', 'pest']),             # no
    (6, ['flood', 'harms', 'yield']),
    (7, ['pest', 'boosts', 'damage']),
    (8, ['weed', 'causes', 'loss']),
    (9, ['weed', 'decreases', 'yield']),
    (10, ['pests', 'decrease', 'yield']),        # 복수 형태(언어 개정 필요)
]


def close(facts, rules):
    """전방향 폐쇄(고정점). 반환: 집합."""
    got = set(facts)
    changed = True
    while changed:
        changed = False
        for head, body in rules:
            for a in list(got):
                for b in list(got):
                    sub = {}
                    ok = True
                    for (pat, at) in ((body[0], a), (body[1], b)):
                        if pat[0] != at[0]:
                            ok = False
                            break
                        for v, val in zip(pat[1:], at[1:]):
                            if v in ('x', 'y', 'z'):
                                if v in sub and sub[v] != val:
                                    ok = False
                                sub[v] = val
                    if not ok:
                        continue
                    h = (head, sub['x'], sub['z'])
                    if h not in got:
                        got.add(h)
                        changed = True
    return got


def atom_of(tokens):
    """참 어휘로 문장 → 원자. 실현 불가면 None."""
    verb = tokens[1]
    if tokens[0] not in ENT and tokens[0] not in TRUE_WORDS:
        return None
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
    if s == 'pests':
        s = 'pest'
    if s == 'crops':
        s = 'crop'
    o = tokens[2]
    return (p, s, o)


def varexpr(a):
    return "(l-var '%s)" % a if a in ('x', 'y', 'z') else '"%s"' % a


def atomexpr(p, args):
    return "(l-atom '%s (list %s))" % (p, ' '.join(varexpr(a) for a in args))


def ruleexpr(head, body):
    return "(l-rule %s (list %s))" % (atomexpr(head, ['x', 'z']),
                                     ' '.join(atomexpr(b[0], b[1:]) for b in body))


def main():
    theory = close(FACTS, RULES)
    rows = []
    for i, toks, kind in OBS:
        a = atom_of(toks)
        rows.append((i, toks, 'yes' if a in theory else 'no', kind))
    held = []
    for i, toks in HELD:
        a = atom_of(toks)
        held.append((i, toks, 'yes' if a in theory else 'no'))

    def q(toks):
        return '(list ' + ' '.join('"%s"' % t for t in toks) + ')'

    def fatom(p, s, o):
        return "(l-atom '%s (list \"%s\" \"%s\"))" % (p, s, o)

    L = [';;; auto: tools/xrev_oracle.py — 관측/정답/후보만. 참 규칙은 여기 없다.']
    L.append('(define *xr-facts* (list')
    L += ['  (l-fact "f%d" %s)' % (i + 1, fatom(*f)) for i, f in enumerate(FACTS)]
    L.append('))')
    L.append('')
    L.append(';; 후보 규칙 풀 (참 2 + 거짓 2). 선택은 커널 증명·부정 보존으로만 한다.')
    L.append('(define *xr-cand-rules* (list')
    for head, body in RULES + [
            ('neg_edge', [('neg_edge', 'x', 'y'), ('pos_edge', 'y', 'z')]),
            ('pos_edge', [('neg_edge', 'x', 'y'), ('neg_edge', 'y', 'z')])]:
        L.append('  ' + ruleexpr(head, body))
    L.append('))')
    L.append('')
    L.append('(define *xr-obs* (list')
    L += ['  (list %d %s "%s")' % (i, q(t), ans) for i, t, ans, kind in rows]
    L.append('))')
    L.append('(define *xr-held* (list')
    L += ['  (list %d %s "%s")' % (i, q(t), ans) for i, t, ans in held]
    L.append('))')
    L.append(';; 개정 후에도 도출되면 안 되는 음성 원자(과잉 일반화 감시)')
    negs = [('neg_edge', 'pest', 'loss'), ('pos_edge', 'pest', 'yield'),
            ('neg_edge', 'weed', 'growth'), ('pos_edge', 'flood', 'loss'),
            ('pos_edge', 'flood', 'yield')]
    L.append('(define *xr-neg* (list %s))' % ' '.join(fatom(*n) for n in negs))
    L.append('')
    L.append(';; 단어 후보: (word cats lf pred p3 bare normpair)')
    def rec(w, cats, lf, pred, norm):
        return '(list "%s" (list %s) (list %s) %s () () %s)' % (
            w, ' '.join('"%s"' % c for c in cats),
            ' '.join(('"%s"' % x) if isinstance(x, str) else str(x) for x in lf),
            ("'%s" % pred) if pred else '()', norm)
    W = [
        ('harms', [rec('harms', ['V'], ['harms', 'V', 3, 0, -1, 'tr'], 'neg_edge', '()'),
                   rec('harms', ['V'], ['harms', 'V', 3, 0, -1, 'tr'], 'pos_edge', '()')]),
        ('boosts', [rec('boosts', ['V'], ['boosts', 'V', 3, 0, -1, 'tr'], 'pos_edge', '()'),
                    rec('boosts', ['V'], ['boosts', 'V', 3, 0, -1, 'tr'], 'neg_edge', '()')]),
        ('pests', [rec('pests', ['A', 'N'], ['pests', 'N', -1, 1, -1, 'noun'], None, '(list "pests" "pest")'),
                   rec('pests', ['V'], ['pests', 'V', -1, 0, -1, 'tr'], 'neg_edge', '()')]),
    ]
    L.append('(define *xr-word-cands* (list')
    for w, rs in W:
        L.append('  (list "%s"' % w)
        L.append('    (list %s))' % ' '.join(rs))
    L.append('))')
    L.append('')
    L.append('(define *xr-pool* (list')
    L += ['  (list %d %s "%s")' % (i, q(t), ans) for i, t, ans, _ in rows]
    L.append('))')
    L.append(';; 능동/무작위 팔: 무작위 순열 20개(시드 고정, 데이터 준비)')
    import random
    rng = random.Random(20261128)
    perms = []
    base = [i for i, _, _, _ in rows]
    for _ in range(20):
        order = base[:]
        rng.shuffle(order)
        perms.append(order)
    L.append('(define *xr-perms* (list')
    L += ['  (list %s)' % ' '.join(str(x) for x in order) for order in perms]
    L.append('))')
    L.append('(define *xr-qpool* (list')
    L += ['  (list %d %s "%s")' % (i, q(t), ans) for i, t, ans in held]
    L.append('))')
    L.append('')
    OUT.write_text('\n'.join(L) + '\n')
    import json
    labels = {'faults': {str(i): kind for i, _, _, kind in rows},
              'answers': {str(i): ans for i, _, ans, _ in rows}}
    (Path(__file__).resolve().parent.parent / 'experiments/xrev/labels.json').write_text(
        json.dumps(labels, ensure_ascii=False, indent=1) + '\n')
    d = len(theory)
    print(f'xrev-fixture facts={len(FACTS)} true-derived={d} obs={len(rows)} held={len(held)}')
    for i, toks, ans, kind in rows:
        print(f'  O{i} {" ".join(toks):40s} {ans:3s} {kind}')
    for i, toks, ans in held:
        print(f'  H{i} {" ".join(toks):40s} {ans:3s}')


if __name__ == '__main__':
    sys.exit(main())
