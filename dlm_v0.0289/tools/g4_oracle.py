#!/usr/bin/env python3
"""G4 오라클: 형태 규칙·동치 결합 기대 출력을 생성한다(독립 구현).

픽스처(쌍/대조/구)도 이 파일이 정의하고 experiments/g4/fixture.l 로 쓴다.
verify.sh 는 expected.txt 와 Maru 출력을 바이트 비교한다.
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUTF = ROOT / 'experiments/g4/fixture.l'
OUTE = ROOT / 'experiments/g4/expected.txt'

PAIRS = [
    ('cats', 'cat'), ('dogs', 'dog'), ('boxes', 'box'), ('buses', 'bus'),
    ('gases', 'gas'), ('classes', 'class'), ('dishes', 'dish'), ('churches', 'church'),
    ('cities', 'city'), ('babies', 'baby'), ('stories', 'story'), ('parties', 'party'),
    ('leaves', 'leaf'), ('knives', 'knife'), ('lives', 'life'), ('wives', 'wife'),
    ('wolves', 'wolf'), ('halves', 'half'), ('shelves', 'shelf'), ('potatoes', 'potato'),
    ('tomatoes', 'tomato'), ('heroes', 'hero'), ('echoes', 'echo'), ('mice', 'mouse'),
    ('teeth', 'tooth'), ('feet', 'foot'), ('children', 'child'), ('people', 'person'),
    ('men', 'man'), ('women', 'woman'), ('days', 'day'), ('keys', 'key'),
    ('boys', 'boy'), ('toys', 'toy'), ('monkeys', 'monkey'), ('names', 'name'),
    ('tables', 'table'), ('books', 'book'), ('chairs', 'chair'), ('bowls', 'bowl'),
]
CONTROLS = ['bus', 'gas', 'lens', 'news', 'glass', 'class', 'address', 'boss', 'kiss',
            'series', 'species', 'means', 'physics', 'mathematics',
            'activity', 'advantage', 'affection', 'answer', 'attention', 'bag']
PHRASES = [
    ('cats', 'dogs'), ('boxes', 'books'), ('cities', 'babies'), ('leaves', 'mice'),
    ('teeth', 'children'), ('buses', 'stories'), ('wolves', 'keys'), ('knives', 'boys'),
    ('potatoes', 'monkeys'), ('dishes', 'names'), ('shelves', 'tables'), ('gases', 'chairs'),
]

IRR = {
    'mice': 'mouse', 'teeth': 'tooth', 'feet': 'foot', 'children': 'child',
    'people': 'person', 'men': 'man', 'women': 'woman', 'leaves': 'leaf',
    'knives': 'knife', 'lives': 'life', 'wives': 'wife', 'wolves': 'wolf',
    'halves': 'half', 'shelves': 'shelf', 'potatoes': 'potato', 'tomatoes': 'tomato',
    'heroes': 'hero', 'echoes': 'echo', 'buses': 'bus', 'gases': 'gas', 'lenses': 'lens',
}
SINGULARS = {'news', 'means', 'series', 'species', 'physics', 'mathematics', 'lens'}


def morph(w):
    if w in IRR:
        return IRR[w]
    if w in SINGULARS:
        return ''
    n = len(w)
    if w.endswith('ies') and n > 3:
        return w[:-3] + 'y'
    if w.endswith('ves') and n > 3:
        return w[:-3] + 'f'
    if w.endswith('es') and n > 3:
        b2 = w[:-2]
        if b2.endswith(('s', 'x', 'z', 'h', 'o')):
            return b2
        return w[:-1]
    if w.endswith('s') and n > 3 and not w.endswith('ss') and not w.endswith('us') and not w.endswith('is'):
        return w[:-1]
    return ''


def hand(w):
    return {'cats': 'cat', 'dogs': 'dog', 'boxes': 'box'}.get(w, w)


def naive(w):
    return w[:-1] if w.endswith('s') and len(w) > 3 else ''


def collapse(w):
    return '' if morph(w) == '' else 'thing'


def main():
    m = [morph(p) for p, _ in PAIRS]
    h = [hand(p) for p, _ in PAIRS]
    n = [naive(p) for p, _ in PAIRS]
    c = [collapse(p) for p, _ in PAIRS]
    mc = [morph(w) for w in CONTROLS]
    hc = [hand(w) for w in CONTROLS]
    nc = [naive(w) for w in CONTROLS]
    cc = [collapse(w) for w in CONTROLS]
    acc = lambda got, exp: sum(1 for g, e in zip(got, exp) if g == e)
    cacc = lambda got: sum(1 for g in got if g == '')

    L = ['MORPH pairs=%d controls=%d' % (len(PAIRS), len(CONTROLS))]
    for i, ((p, sg), got) in enumerate(zip(PAIRS, m)):
        L.append('MGP %d|%s|%s|%d' % (i, got, sg, int(got == sg)))
    for i, (w, got) in enumerate(zip(CONTROLS, mc)):
        L.append('MGC %d|%s|%d' % (i, got, int(got == '')))
    L.append('ARMS pairs hand=%d morph=%d naive=%d collapse=%d' % (
        acc(h, [s for _, s in PAIRS]), acc(m, [s for _, s in PAIRS]), acc(n, [s for _, s in PAIRS]),
        acc(c, [s for _, s in PAIRS])))
    L.append('ARMS controls hand=%d morph=%d naive=%d collapse=%d' % (
        cacc(hc), cacc(mc), cacc(nc), cacc(cc)))
    L.append('END')
    (ROOT / 'experiments/g4/expected_pairs.txt').write_text('\n'.join(L) + '\n')

    SING = dict(PAIRS)
    def eq_arm(mapping):
        ok = 0
        for s, o in PHRASES:
            got = (mapping.get(s, s), mapping.get(o, o))
            ok += int(got == (SING[s], SING[o]))
        return ok
    arms = [
        ({'cats': 'cat', 'dogs': 'dog', 'boxes': 'box'}, 'hand'),
        (SING, 'morph'),
        ({}, 'none'),
        ({'cats': 'thing', 'dogs': 'thing', 'boxes': 'thing'}, 'collapse'),
    ]
    for k, (mapping, name) in enumerate(arms):
        E = []
        if k == 1:
            E += ['EQP %s|%s|1' % (s, o) for s, o in PHRASES]
        E.append('EQ %d %d/%d' % (k, eq_arm(mapping), len(PHRASES)))
        E.append('END')
        (ROOT / ('experiments/g4/expected_eq%d.txt' % k)).write_text('\n'.join(E) + '\n')
    LL = ['LIFT animal eligible=1 lifted=1 derived=1 proof=1',
          'LIFT machine eligible=0 lifted=0 derived=0 proof=0',
          'LIFT plant eligible=0 lifted=0 derived=0 proof=0',
          'LIFT-SUM lifted=1/3',
          'CONTROL machine-force-fp=1 plant-force-fp=0',
          'END']
    (ROOT / 'experiments/g4/expected_lift.txt').write_text('\n'.join(LL) + '\n')
    print('\n'.join(L))
    print('EQ arms:', [ (n, eq_arm(mp)) for mp, n in arms ])


if __name__ == '__main__':
    main()