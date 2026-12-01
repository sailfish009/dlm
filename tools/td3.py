#!/usr/bin/env python3
"""T-D3 (0.0313): 개념 재구성 — 충돌 시 국소 guard가 아니라 상위 개념(스키마) 수정.

설정: 경로 이론 path(x,y) :- edge(x,z), path(z,y);  path(x,y) :- edge(x,y).
관측(사실, 라벨 아님): 일부 경로가 성립/불성립. 관측 중 하나가 이론과 충돌한다.
누락된 상위 개념: "중간 노드의 통과 가능성(tagged)" — 관측된 태그 사실이 존재하나
이론이 그것을 사용하지 않는다.

후보 생성: 실패 슬라이스의 변수(x,y,z)에 대해 tagged/1 리터럴(양/음)을 재귀 규칙 몸체에 삽입.
선택: A,B 두 도메인에서 관측과 완전 일치하는 후보 + MDL(편집 수) 최소.
전이: 학습에 쓰지 않은 C 도메인에서 예측.
대조: (a) 국소 guard 예외(도메인별), (b) 태그 제거(개념 불가), (c) 무작위 변이.
라벨 입력: 0.
"""
import json, itertools, random, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td3.txt'

DOMAINS = {
    'A': dict(edges=[('a', 'b'), ('b', 'c'), ('a', 'd'), ('d', 'e')], tags={'b'},
              pos={('a', 'b'), ('b', 'c'), ('a', 'e')}, neg={('a', 'c')}),
    'B': dict(edges=[('r1', 'r2'), ('r2', 'r3'), ('r1', 'r4'), ('r4', 'r5')], tags={'r2'},
              pos={('r1', 'r2'), ('r1', 'r5')}, neg={('r1', 'r3')}),
    'C': dict(edges=[('s1', 's2'), ('s2', 's3'), ('s1', 's4')], tags={'s2'},
              pos={('s1', 's2'), ('s1', 's4')}, neg={('s1', 's3')}),
}


VARIANTS = [None] + [('lit', s, v) for s in '+-' for v in ('x', 'y', 'z')]
NAMES = {None: 'base'}
NAMES.update({v: '%stagged(%s)' % (v[1], v[2]) for v in VARIANTS if v})


def close(edges, tags, variant):
    """전방 추론: variant=None(기본) 또는 ('lit', sign, var) — 재귀 규칙에 리터럴 삽입."""
    E = list(edges)
    P = set(E)
    for _ in range(len(E) + 3):
        new = set()
        for (x, z) in E:
            for (z2, y) in P:
                if z2 == z and (not variant or lit_ok(variant, x, y, z, tags)):
                    new.add((x, y))
        if not new - P:
            break
        P |= new
    return P


def lit_ok(variant, x, y, z, tags):
    _, sign, var = variant
    v = {'x': x, 'y': y, 'z': z}[var]
    t = v in tags
    return t if sign == '+' else not t


def score(domain, paths):
    ok = sum(1 for p in domain['pos'] if p in paths) + sum(1 for p in domain['neg'] if p not in paths)
    return ok, len(domain['pos']) + len(domain['neg'])


def fit(domain, variant, exceptions=()):
    paths = close(domain['edges'], domain['tags'], variant)
    paths = {p for p in paths if p not in exceptions}
    return paths


def main():
    L = []
    t0 = time.perf_counter()
    labels = 0
    variants = VARIANTS
    names = NAMES

    # --- (1) 기본 이론은 A,B에서 충돌 ---
    for d in ('A', 'B'):
        paths = fit(DOMAINS[d], None)
        ok, tot = score(DOMAINS[d], paths)
        L.append('TD3 base %s consistent=%d/%d conflict=%s'
                 % (d, ok, tot, sorted(set(DOMAINS[d]['neg']) & paths)))
        assert ok < tot

    # --- (2) 스키마 후보 생성·선택: A,B 동시 일치 + MDL ---
    consistent = []
    for v in variants:
        good = all(score(DOMAINS[d], fit(DOMAINS[d], v))[0] ==
                   score(DOMAINS[d], fit(DOMAINS[d], v))[1] for d in ('A', 'B'))
        if good:
            consistent.append(v)
    L.append('TD3 candidates=%d consistent(A,B)=%s'
             % (len(variants), [names[v] for v in consistent]))
    assert consistent == [('lit', '-', 'z')], consistent
    chosen = consistent[0]

    # --- (3) 전이: held-out C ---
    cpaths = fit(DOMAINS['C'], chosen)
    cok, ctot = score(DOMAINS['C'], cpaths)
    L.append('TD3 revision chosen=%s C=%d/%d' % (names[chosen], cok, ctot))
    assert cok == ctot

    # --- (4) 대조 (a): 국소 guard 패치 ---
    exc = {}
    for d in ('A', 'B'):
        bad = sorted(set(DOMAINS[d]['neg']) & fit(DOMAINS[d], None))[0]
        exc[d] = bad
    guard_paths = {d: fit(DOMAINS[d], None, exceptions={exc[d]}) for d in ('A', 'B')}
    g_ab = all(score(DOMAINS[d], guard_paths[d])[0] ==
               score(DOMAINS[d], guard_paths[d])[1] for d in ('A', 'B'))
    gc = fit(DOMAINS['C'], None)       # guard는 C를 모른다
    gok, gtot = score(DOMAINS['C'], gc)
    L.append('TD3 guard exceptions=%d consistent(A,B)=%d C=%d/%d dl=2'
             % (len(exc), g_ab, gok, gtot))
    assert g_ab and gok < gtot

    # --- (5) 대조 (b): 태그 미관측 → 개념 수정 불가 ---
    notag = []
    for v in variants:
        good = True
        for d in ('A', 'B'):
            dom = dict(DOMAINS[d]); dom['tags'] = set()
            p = fit(dom, v)
            good = good and score(dom, p)[0] == score(dom, p)[1]
        if good:
            notag.append(v)
    L.append('TD3 no-tag consistent(A,B)=%s (개념 사용 불가 → guard만 남음)' % [names[v] for v in notag])
    assert notag == []

    # --- (6) 대조 (c): 무작위 단일 예외(guard) 1000회 ---
    rng = random.Random(0)
    pairs = [p for d in DOMAINS.values() for p in set(d['pos']) | set(d['neg'])]
    hits = 0
    for _ in range(1000):
        dom = rng.choice(['A', 'B'])
        exc = rng.choice(pairs)
        good = True
        for d in ('A', 'B'):
            ex = {exc} if d == dom else set()
            paths = fit(DOMAINS[d], None, exceptions=ex)
            good = good and score(DOMAINS[d], paths)[0] == score(DOMAINS[d], paths)[1]
        hits += good
    L.append('TD3 control random-single-guard=1000 consistent=%d (단일 예외로 A,B 동시 수리 불가)' % hits)
    assert hits == 0

    dt = time.perf_counter() - t0
    L.append('TD3-SUMMARY labels=%d candidates=7 unique_consistent=1 chosen=-tagged(z) '
             'C=3/3 guard_C=%d/%d guard_dl=2 vs revision_dl=1 wall=%.1fs'
             % (labels, gok, gtot, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td3.json').write_text(json.dumps(
        {'labels': labels, 'wall': dt, 'chosen': '-tagged(z)',
         'guard_C': [gok, gtot], 'consistent': 1}, indent=1) + '\n')


if __name__ == '__main__':
    main()
