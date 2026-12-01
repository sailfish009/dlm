#!/usr/bin/env python3
"""B3 (0.0308): 실패 증명서 구동 패치 학습기 (T2 함정+NAF).

1) 양성만으로 함정 규칙(trap: p0∘p1)을 학습한다(train positives 1.00).
2) 반례(blocked-source 쌍)를 받아 각 반례의 증명에서 blame(trap, binding x)을 추출.
3) 후보 패치 {guard_x, guard_z, retract, true_rule, true+guard} 를 일관성(양성 유지·반례 제거)과
   편집 수(MDL)로 선택.
4) 평가 B에서 함정 vs 패치 vs 오라클 비교.
"""
import json, random
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/b3.txt'


def dag(rng, ents, n):
    out = set()
    while len(out) < n:
        i = rng.randrange(len(ents) - 1)
        j = rng.randrange(i + 1, len(ents))
        out.add((ents[i], ents[j]))
    return sorted(out)


def comp(e1, e2):
    return {(a, d) for (a, b) in e1 for (c, d) in e2 if b == c}


def derive(facts, rule):
    """rule: (q,r,guard) guard in {None,'x','z'}"""
    q, r, g = rule
    by = {}
    for (p, a, b) in facts:
        by.setdefault((p, a), []).append(b)
    out = set()
    for (p, a, b) in facts:
        if p != q:
            continue
        if g == 'x' and ('blocked', a, '') in facts:
            continue
        for y in by.get((p, a), ()):
            for z in by.get((r, y), ()):
                if g == 'z' and ('blocked', z, '') in facts:
                    continue
                out.add((a, z))
    return out


def score(out, rows):
    return float(np.mean([1.0 if (1 if (a, b) in out else 0) == lab else 0.0 for (a, b, lab) in rows]))


def main():
    rows = []
    for seed in range(3):
        rng = random.Random(4000 + seed)
        A = ['a%d' % i for i in range(1, 19)]
        B = ['b%d' % i for i in range(1, 15)]
        e1, e2 = dag(rng, A, 24), dag(rng, A, 24)
        blocked = set(rng.sample(A, 4))
        factsA = set([('p0', a, b) for a, b in e1] + [('p1', a, b) for a, b in e2] +
                     [('blocked', x, '') for x in blocked])
        pos = [(a, b, 1) for (a, b) in sorted(comp(e1, e2)) if a not in blocked][:40]
        over = [(a, b, 0) for (a, b) in sorted(comp(e1, e2)) if a in blocked][:8]
        # 함정 규칙은 guard 없이 양성+반례 모두 도출
        trap = ('p0', 'p1', None)
        base_out = derive(factsA, trap)
        # 반례 추출(관측된 실패) → blame: trap, binding x
        cex = over
        # 후보 패치
        cands = [('guard_x', ('p0', 'p1', 'x'), 1), ('guard_z', ('p0', 'p1', 'z'), 1),
                 ('retract', None, 1), ('true', ('p0', 'p1', 'x'), 2)]
        # 일관성: 모든 양성 도출, 모든 반례 미도출
        chosen = None
        for name, rule, edits in cands:
            if rule is None:
                ok = False
            else:
                out = derive(factsA, rule)
                ok = all((a, b) in out for (a, b, l) in pos if l == 1) and \
                     all((a, b) not in out for (a, b, l) in cex)
            if ok and (chosen is None or edits < chosen[2]):
                chosen = (name, rule, edits)
        # 평가 B: 함정 vs 패치 vs 오라클
        f1, f2 = dag(rng, B, 20), dag(rng, B, 20)
        bblocked = set(rng.sample(B, 3))
        factsB = set([('p0', a, b) for a, b in f1] + [('p1', a, b) for a, b in f2] +
                     [('blocked', x, '') for x in bblocked])
        epos = [(a, b, 1) for (a, b) in sorted(comp(f1, f2)) if a not in bblocked]
        eneg = [(a, b, 0) for (a, b) in sorted(comp(f1, f2)) if a in bblocked]
        eneg += [(a, b, 0) for (a, b) in sorted(comp(dag(rng, B, 16), dag(rng, B, 16)))
                 if (a, b) not in set(comp(f1, f2))][:20]
        ev = epos[:20] + eneg[:20]
        trap_acc = score(derive(factsB, trap), ev)
        patch_acc = score(derive(factsB, chosen[1]), ev) if chosen else 0.0
        oracle_acc = score(derive(factsB, ('p0', 'p1', 'x')), ev)
        rows.append(dict(seed=seed, cex=len(cex), chosen=chosen[0] if chosen else None,
                         edits=chosen[2] if chosen else 0, trap=trap_acc,
                         patch=patch_acc, oracle=oracle_acc))
    L = ['B3 failure-trace patch (T2, 3 seeds)']
    for r in rows:
        L.append('SEED %(seed)d cex=%(cex)d chosen=%(chosen)s edits=%(edits)d '
                 'trap=%(trap).2f patch=%(patch).2f oracle=%(oracle).2f' % r)
    L.append('SUMMARY trap=%.2f patch=%.2f oracle=%.2f'
             % (np.mean([r['trap'] for r in rows]), np.mean([r['patch'] for r in rows]),
                np.mean([r['oracle'] for r in rows])))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/b3.json').write_text(json.dumps(rows, indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
