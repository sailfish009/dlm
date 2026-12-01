#!/usr/bin/env python3
"""0.0325 A horizon: 약화 관측(A만)에서 12/6클래스 정지 원인 분리.

- 다라운드 능동 루프(최대 6) + n=5 도메인 확장 (e<=2, m<=1)
- 각 라운드: 후보 수/α클래스/사용 n 기록
- 정지 시: 남은 클래스 쌍이 n<=4에서 정말 분리 불가인지 쌍별 탐색으로 확인
- separating horizon = witness가 처음 등장한 최소 n
labels=0, 정답 비참조.
"""
import itertools, json, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from td7_discriminate import (DOMAINS, ENT, survivors, best_elim_domain,
                              n_classes, canon, fmt)  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td13.txt'


def main():
    L = []
    t0 = time.perf_counter()
    train = ('A',)
    cur = survivors(train, require_nonempty=False)
    c0 = n_classes(cur)
    L.append('TD13 start survivors=%d alpha_classes=%d' % (len(cur), c0))

    import os
    smoke = os.environ.get('TD13_SMOKE') == '1'
    if smoke:
        spaces = [(3, ['0', '1', '2'], 2, 2), (4, ['0', '1', '2', '3'], 2, 2)]
    else:
        spaces = [(3, ['0', '1', '2'], 2, 2),
                  (4, ['0', '1', '2', '3'], 3, 2),
                  (5, ['0', '1', '2', '3', '4'], 2, 1)]
    horizon = None
    used = []
    rnd = 0
    while n_classes(cur) > 1 and rnd < (1 if smoke else 6):
        best = best_elim_domain(cur, spaces)
        if best is None:
            L.append('TD13 round%d no eliminating domain (n<=5, e<=2, m<=1)' % rnd)
            break
        (nk, k, m), dom, keep, n_used, nodes_used = best
        name = 'H%d' % rnd
        DOMAINS[name] = dom
        ENT[name] = nodes_used
        used.append(name)
        cur2 = survivors(train + tuple(used), require_nonempty=False)
        if horizon is None:
            horizon = n_used
        L.append('TD13 round%d n=%d edges=%d neg=%d kept=%d %d->%d classes=%d'
                 % (rnd, n_used, k, m, nk, len(cur), len(cur2), n_classes(cur2)))
        if len(cur2) == 0 or n_classes(cur2) >= n_classes(cur):
            break
        cur = cur2
        rnd += 1

    L.append('TD13 final survivors=%d alpha_classes=%d horizon_n=%s'
             % (len(cur), n_classes(cur), horizon))

    if smoke:
        L.append('TD13 smoke: pair/control 생략')
        dt = time.perf_counter() - t0
        L.append('TD13-SUMMARY labels=0 start_classes=%d final_classes=%d horizon=%s '
                 'rounds=%d smoke=1 wall=%.1fs' % (c0, n_classes(cur), horizon, rnd, dt))
        print('\n'.join(L))
        LOG.write_text('\n'.join(L) + '\n')
        return

    # 남은 클래스 쌍이 n<=4에서 분리 불가인지 (쌍별 탐색)
    reps = {}
    for f in cur:
        reps.setdefault(canon(f), []).append(f)
    pairs = list(itertools.combinations(reps.keys(), 2))
    L.append('TD13 remaining alpha classes=%d pairs=%d' % (len(reps), len(pairs)))

    def sep_search(f1, f2, n, nodes, ke, kn):
        from td7_discriminate import sep_domains
        c = sep_domains((f1, f2), n, nodes, max_edges=ke, max_neg=kn)
        return c

    sep_n4 = 0
    for k1, k2 in pairs[:5]:
        f1, f2 = reps[k1][0], reps[k2][0]
        c = sep_search(f1, f2, 4, ['0', '1', '2', '3'], 3, 2)
        sep_n4 += int(len(c) > 0)
    L.append('TD13 pair separation n=4 (e<=3,m<=2): %d/%d pairs separable'
             % (sep_n4, min(5, len(pairs))))

    # 대조: 무작위 도메인 n=5
    import random
    rng = random.Random(0)
    nodes = ['0', '1', '2', '3', '4']
    allpairs = [(a, b) for a in nodes for b in nodes if a != b]
    zero = 0
    nz = []
    for _ in range(60):
        ed = set(rng.sample(allpairs, 2))
        ng = set(rng.sample(allpairs, 1))
        DOMAINS['R'] = dict(edges=ed, pos=set(), neg=ng)
        DOMAINS['R']['pos'] = {p for p in ed} - ng
        ENT['R'] = nodes
        s = len(survivors(('A', 'R'), require_nonempty=False))
        if s == 0:
            zero += 1
        else:
            nz.append(s)
    L.append('TD13 control random n=5: zero=%d/60 mean_valid=%.2f'
             % (zero, (sum(nz) / len(nz)) if nz else float('nan')))

    dt = time.perf_counter() - t0
    L.append('TD13-SUMMARY labels=%d start_classes=%d final_classes=%d horizon=%s '
             'rounds=%d wall=%.1fs' % (0, c0, n_classes(cur), horizon, rnd, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td13.json').write_text(json.dumps(
        {'start_classes': c0, 'final_classes': n_classes(cur), 'horizon': horizon,
         'rounds': rnd, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
