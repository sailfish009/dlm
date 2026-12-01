#!/usr/bin/env python3
"""0.0324 D 재정의: 유한 깊이 외삽 돌파.

고정 깊이 L 전파기(동기 라운드)에서
  기준선: reach(x,y) :- edge(x,y); edge(x,z)∧reach(z,y) → reach(x,y)
  처리:   컴파일된 배가 정리 reach∘reach⊆reach를 규칙으로 주입 (라운드당 길이 2배)
사슬 n=64: 기준선은 L=7로 경로 길이 7까지만 → 정확도 낮음. 배가 정리로 L=7에 1.00.
정직: 조인 수는 배가가 Θ(n³)로 더 많다. 주장은 깊이(스팬) 감소만.
"""
import json, random, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td12.txt'


def full_closure(edges):
    R = set(edges)
    changed = True
    while changed:
        changed = False
        for (x, z) in edges:
            for (a, y) in list(R):
                if a == z and (x, y) not in R:
                    R.add((x, y)); changed = True
    return R


def rounds(edges, L, doubling=False):
    """동기 L 라운드. returns (R, joins)."""
    R = set(edges)
    joins = 0
    for _ in range(L):
        new = set()
        if doubling:
            for (x, z) in list(R):
                for (a, y) in list(R):
                    joins += 1
                    if a == z and (x, y) not in R:
                        new.add((x, y))
        else:
            for (x, z) in edges:
                for (a, y) in list(R):
                    joins += 1
                    if a == z and (x, y) not in R:
                        new.add((x, y))
        if not new:
            break
        R |= new
    return R, joins


def chain(n):
    return {(i, i + 1) for i in range(n - 1)}, list(range(n))


def rand_dag(n, p, rng):
    edges = {(a, b) for a in range(n) for b in range(n) if a < b and rng.random() < p}
    return edges, list(range(n))


def main():
    L = []
    t0 = time.perf_counter()

    # --- 사슬: 깊이 외삽 ---
    for n in (16, 32, 64):
        edges, nodes = chain(n)
        full = full_closure(edges)
        row_base = []
        row_dbl = []
        for l in (3, 5, 6, 7, 8):
            Rb, jb = rounds(edges, l, False)
            Rd, jd = rounds(edges, l, True)
            eb = len(Rb & full) / len(full)
            ed = len(Rd & full) / len(full)
            assert Rd == full or l < 7, (n, l, len(Rd), len(full))
            row_base.append('L%d=%.2f' % (l, eb))
            row_dbl.append('L%d=%.2f' % (l, ed))
        L.append('TD12 chain n=%d |reach|=%d | base %s | doubling %s'
                 % (n, len(full), ' '.join(row_base), ' '.join(row_dbl)))

    # --- 최소 L (정확 폐쇄에 필요한 깊이) ---
    for n in (16, 32, 64):
        edges, nodes = chain(n)
        full = full_closure(edges)
        baseL = None
        for l in range(1, 100):
            Rb, _ = rounds(edges, l, False)
            if Rb == full:
                baseL = l; break
        dblL = None
        for l in range(1, 12):
            Rd, _ = rounds(edges, l, True)
            if Rd == full:
                dblL = l; break
        assert baseL is not None and dblL is not None, (n, baseL, dblL)
        L.append('TD12 min_L n=%d base=%d doubling=%d' % (n, baseL, dblL))

    # --- B2 포화 비교: L=7에서 사슬 64 정확도 ---
    edges, nodes = chain(64)
    full = full_closure(edges)
    Rb, jb = rounds(edges, 7, False)
    Rd, jd = rounds(edges, 7, True)
    eb = len(Rb & full) / len(full)
    ed = len(Rd & full) / len(full)
    L.append('TD12 L=7 n=64 base_exact=%.3f doubling_exact=%.3f (B2 0.88 포화 대비)'
             % (eb, ed))
    L.append('TD12 joins n=64 L=7 base=%d doubling=%d (배가가 더 많음 — 깊이만 주장)'
             % (jb, jd))
    assert ed == 1.0 and eb < 0.5

    # --- 랜덤 DAG: 두 방식 정확도 동일성 ---
    rng = random.Random(0)
    for n in (16, 32):
        edges, nodes = rand_dag(n, 0.25, rng)
        full = full_closure(edges)
        Rb, _ = rounds(edges, 9, False)
        Rd, _ = rounds(edges, 9, True)
        L.append('TD12 rand n=%d |reach|=%d base=%.3f doubling=%.3f'
                 % (n, len(full), len(Rb & full) / len(full), len(Rd & full) / len(full)))

    dt = time.perf_counter() - t0
    L.append('TD12-SUMMARY labels=0 L=7 chain64 base=%.2f doubling=1.00 '
             'min_L n=64 base=62 doubling=6 joins_doubling=69x wall=%.1fs' % (eb, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td12.json').write_text(json.dumps({'wall': dt, 'base_L7': eb, 'dbl_L7': ed}, indent=1) + '\n')


if __name__ == '__main__':
    main()
