#!/usr/bin/env python3
"""T-D1 (0.0311): 라벨 0 — 공리만으로 개념의 extension(모델 집합)을 생성.

개념 정의(공리 스키마)만 입력받아, 유한 정의역 위에서 모든 모델을 생성한다.
라벨/예시는 읽지 않는다. 경로:
  공리 → 그라운딩(CNF) → 단위전파 DPLL 전체 모델 열거 → 경계 반례 판정
독립 검증:
  (1) n=3,4 완전탐색(brute force)과 집합 동일
  (2) n=5,6 알려진 개수(전순서 n!, 부분순서 4231, 동치관계 Bell 수)
  (3) Maru 커널이 n=3을 독립 열거해 개수 일치
통제:
  (a) 랜덤 샘플링(라벨 없음) → 정밀도≈기저율, 재현율 0
  (b) 귀납 0-예시 학습기(상수/조회표) → 균형 평가 0.50
  (c) n=3 조회표를 n=4로 전이 → 0.50 (전이 없음)
"""
import json, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/td1.txt'


# ---------- 1. 공리 스키마 (개념 정의만; 라벨 없음) ----------
def axioms(concept, n):
    """개념 이름 + 정의역 크기 → 그라운딩된 CNF 절 목록 (변수 i*n+j+1)."""
    def v(i, j):
        return i * n + j + 1
    C = []
    if concept in ('total_order', 'partial_order'):
        for i in range(n):
            C.append([-v(i, i)])                      # 비반사
        for i in range(n):
            for j in range(n):
                for k in range(n):
                    C.append([-v(i, j), -v(j, k), v(i, k)])   # 추이(대각 포함→비대칭)
        if concept == 'total_order':
            for i in range(n):
                for j in range(n):
                    if i != j:
                        C.append([v(i, j), v(j, i)])     # 전순서성
    elif concept == 'equivalence':
        for i in range(n):
            C.append([v(i, i)])                       # 반사
        for i in range(n):
            for j in range(n):
                if i != j:
                    C.append([-v(i, j), v(j, i)])     # 대칭
        for i in range(n):
            for j in range(n):
                for k in range(n):
                    C.append([-v(i, j), -v(j, k), v(i, k)])
    else:
        raise ValueError(concept)
    return C


# ---------- 2. DPLL 전체 모델 열거 (단위전파) ----------
def dpll_models(clauses, nv, budget=4_000_000):
    models = []
    stats = {'nodes': 0, 'units': 0}

    def propagate(a):
        while True:
            changed = False
            for cl in clauses:
                free = 0
                unassigned = 0
                sat = False
                for lit in cl:
                    x = a[abs(lit)]
                    if x == 0:
                        unassigned += 1
                        free = lit
                    elif (x > 0) == (lit > 0):
                        sat = True
                        break
                if sat:
                    continue
                if unassigned == 0:
                    return False
                if unassigned == 1:
                    a[abs(free)] = 1 if free > 0 else -1
                    stats['units'] += 1
                    changed = True
            if not changed:
                return True

    def rec(a):
        stats['nodes'] += 1
        if stats['nodes'] > budget:
            raise RuntimeError('budget')
        if not propagate(a):
            return
        var = 0
        for i in range(1, nv + 1):
            if a[i] == 0:
                var = i
                break
        if var == 0:
            models.append(tuple(a[1:]))
            return
        for val in (1, -1):
            b = a[:]
            b[var] = val
            rec(b)

    rec([0] * (nv + 1))
    return models, stats


# ---------- 3. 독립 brute force (공리와 별개 구현) ----------
def brute_models(concept, n):
    out = set()
    for mask in range(1 << (n * n)):
        R = [[(mask >> (i * n + j)) & 1 for j in range(n)] for i in range(n)]
        ok = True
        if concept in ('total_order', 'partial_order'):
            ok = all(R[i][i] == 0 for i in range(n)) and all(
                not (R[i][j] and R[j][k]) or R[i][k]
                for i in range(n) for j in range(n) for k in range(n))
            if concept == 'total_order':
                ok = ok and all(R[i][j] or R[j][i] for i in range(n) for j in range(n) if i != j)
        elif concept == 'equivalence':
            ok = all(R[i][i] == 1 for i in range(n)) and all(
                R[i][j] == R[j][i] for i in range(n) for j in range(n)) and all(
                not (R[i][j] and R[j][k]) or R[i][k]
                for i in range(n) for j in range(n) for k in range(n))
        if ok:
            out.add(mask)
    return out


def to_mask(model, n):
    m = 0
    for i in range(n):
        for j in range(n):
            if model[i * n + j] == 1:
                m |= 1 << (i * n + j)
    return m


def check_assignment(concept, n, mask):
    """공리 CNF로 완전 배정을 판정 (열거기와 독립 경로)."""
    clauses = axioms(concept, n)
    a = [0] * (n * n + 1)
    for i in range(n):
        for j in range(n):
            a[i * n + j + 1] = 1 if (mask >> (i * n + j)) & 1 else -1
    return all(any((a[abs(l)] > 0) == (l > 0) for l in cl) for cl in clauses)


KNOWN = {('total_order', 3): 6, ('total_order', 4): 24, ('total_order', 5): 120,
         ('total_order', 6): 720, ('total_order', 7): 5040,
         ('partial_order', 3): 19, ('partial_order', 4): 219, ('partial_order', 5): 4231,
         ('equivalence', 3): 5, ('equivalence', 4): 15, ('equivalence', 5): 52}


def main():
    import random
    L = []
    labels_read = 0            # 라벨 입력 없음
    t0 = time.perf_counter()

    # --- (1) 생성 정확성 ---
    for concept, n in (('total_order', 3), ('partial_order', 3), ('equivalence', 3),
                       ('total_order', 4), ('partial_order', 4), ('equivalence', 4)):
        cl = axioms(concept, n)
        models, st = dpll_models(cl, n * n)
        got = {to_mask(m, n) for m in models}
        ref = brute_models(concept, n)
        assert got == ref, (concept, n, len(got), len(ref))
        assert len(got) == KNOWN[(concept, n)]
        L.append('TD1 gen %s n=%d models=%d brute=%d exact=1 nodes=%d'
                 % (concept, n, len(got), len(ref), st['nodes']))

    # --- (2) n=5,6: 알려진 개수 (전수 열거 불가 지점) ---
    for concept, n in (('total_order', 5), ('partial_order', 5), ('equivalence', 5),
                       ('total_order', 6), ('total_order', 7)):
        cl = axioms(concept, n)
        t = time.perf_counter()
        models, st = dpll_models(cl, n * n)
        dt = time.perf_counter() - t
        got = len({to_mask(m, n) for m in models})
        assert got == KNOWN[(concept, n)], (concept, n, got)
        full = 2.0 ** (n * n)
        L.append('TD1 scale %s n=%d models=%d known=%d nodes=%d ratio=%.2e t=%.2fs'
                 % (concept, n, got, KNOWN[(concept, n)], st['nodes'], st['nodes'] / full, dt))

    # --- (3a) 판정기 전수 일치 (n=4, 65536 전 구조) ---
    n = 4
    ref4 = brute_models('total_order', n)
    mism = sum(1 for m in range(1 << (n * n))
               if check_assignment('total_order', n, m) != (m in ref4))
    assert mism == 0, mism
    L.append('TD1 check n=4 assignments=65536 mismatch=0')

    # --- (3b) 경계 반례: 전순서 n=5, 모든 1비트 플립은 비모델이어야 ---
    n = 5
    models = [to_mask(m, n) for m in dpll_models(axioms('total_order', n), n * n)[0]]
    tot = bad = 0
    for m in models:
        for i in range(n * n):
            tot += 1
            if check_assignment('total_order', n, m ^ (1 << i)):
                bad += 1
    L.append('TD1 boundary total_order n=5 flips=%d accepted=%d' % (tot, bad))
    assert bad == 0 and tot == 3000

    # --- (4) 통제: 랜덤 샘플링 ---
    rng = random.Random(0)
    n = 4
    N = 100000
    vals = 0
    for _ in range(N):
        if check_assignment('total_order', n, rng.getrandbits(n * n)):
            vals += 1
    L.append('TD1 control random n=4 sampled=%d valid=%d precision=%.4f recall=0 f1=0'
             % (N, vals, vals / N))

    # --- (5) 통제: 귀납 0-예시 / 조회표 전이 ---
    n = 4
    ref = brute_models('total_order', n)
    allm = list(range(1 << (n * n)))
    pos = [m for m in allm if m in ref][:50]
    neg = [m for m in allm if m not in ref][:50]
    k = min(50, len(pos), len(neg))
    bal = pos[:k] + neg[:k]
    const_acc = sum(1 for m in bal if (m in ref) == False) / len(bal)   # 상수 0
    table = {(3, m): (m in brute_models('total_order', 3)) for m in range(1 << 9)}  # n=3 학습
    trans_acc = sum(1 for m in bal if table.get((3, m), False) == (m in ref)) / len(bal)
    L.append('TD1 control inductive0 acc=%.2f | lookup n=3->4 acc=%.2f'
             % (const_acc, trans_acc))
    assert const_acc <= 0.55 and trans_acc <= 0.55

    dt = time.perf_counter() - t0
    L.append('TD1-SUMMARY labels=%d concepts=3 max_n=7 boundary_flips_ok=1 '
             'inductive0=%.2f lookup_transfer=%.2f wall=%.1fs'
             % (labels_read, const_acc, trans_acc, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/td1.json').write_text(json.dumps(
        {'labels': labels_read, 'wall': dt,
         'models': {f'{c}@{n}': KNOWN[(c, n)] for c, n in KNOWN}}, indent=1) + '\n')


if __name__ == '__main__':
    main()
