#!/usr/bin/env python3
"""기저공리 실험 2: 스키마 반복 세계에서 성장 곡선 + 인식 + abstain.

세계 생성:
  - 진짜 기저 B* = 8 규칙 (사슬 3개 + 브리지 2개) → 목표는 2~3 단계 합성 필요
  - 각 월드: B*에서 2~4개를 뽑아 규칙 풀에 넣고, 잡음 규칙 4~8개를 더한다
  - 목표: 사슬 끝 원자들. target = 예산 4 이내 도달 가능 목표(정확 열거)
  - in-span held-out: 필요한 규칙이 전부 B* 안
  - out-of-span held-out: B*에 없는 '제3의 사슬' 규칙이 목표에 필요 (abstain 대상)
"""
import itertools, random, statistics as st

def close(mask, rules, ids):
    m = mask; changed = True
    while changed:
        changed = False
        for rid in ids:
            head, body = rules[rid]
            if m & (1 << head): continue
            if all(m & (1 << b) for b in body): m |= 1 << head; changed = True
    return m

def gbits(goals, m):
    b = 0
    for i, a in enumerate(goals):
        if (m >> a) & 1: b |= 1 << i
    return b

def target_of(w, rules, goals, cap=4):
    best, bn = 0, -1
    for k in range(0, cap + 1):
        for S in itertools.combinations(w['pool'], k):
            b = gbits(goals, close(w['mask'], rules, w['theory'] + list(S)))
            n = bin(b).count('1')
            if n > bn: best, bn = b, n
    return best

def factor(w, rules, goals, pool, target, cap=4):
    goals = w.get('goals', goals)
    for k in range(0, cap + 1):
        sols = sum(1 for S in itertools.combinations(pool, k)
                   if gbits(goals, close(w['mask'], rules, w['theory'] + list(S))) == target)
        if sols: return k, sols
    return None, 0

GOALS_SPAN = [3, 7, 12]

def build_worlds(rnd, rules, goals, src, n, noise_pool, shortcut=None):
    """목표가 최소 1개 도달 가능한 월드만 채택. 지름길 월드는 지름길이 실제로
       필요할 때만 채택(=기저 밖 규칙이 없으면 목표 달성 불가)."""
    ws = []
    guard = 0
    while len(ws) < n:
        guard += 1
        if guard > 20000: raise RuntimeError("world generation failed")
        k = rnd.randint(2, 4)
        chosen = rnd.sample(sorted(src), k)
        use_short = shortcut is not None and rnd.random() < 0.5
        if use_short: chosen = chosen + [shortcut]
        pool = chosen + rnd.sample(noise_pool, rnd.randint(4, 8))
        g = GOALS_SPAN if use_short else goals
        w = {'mask': (1 << 0) | (1 << 4), 'theory': [], 'pool': pool, 'goals': g}
        w['target'] = target_of(w, rules, g, cap=4)
        if bin(w['target']).count('1') < 1: continue          # 비자명 목표만
        if use_short:                                          # 지름길이 필요해야 함
            alt = {'mask': w['mask'], 'theory': [], 'pool': [r for r in pool if r != shortcut]}
            if target_of(alt, rules, GOALS_SPAN, cap=4) == w['target']: continue
        ws.append(w)
    return ws

def grow(train, rules, goals):
    B = []
    for w in train:
        k, _ = factor(w, rules, goals, [r for r in w['pool'] if r in B], w['target'])
        if k is not None: continue
        kw, _ = factor(w, rules, goals, w['pool'], w['target'])
        bestS, bestnew = None, 10**9
        for S in itertools.combinations(w['pool'], kw):
            if gbits(w['goals'], close(w['mask'], rules, w['theory'] + list(S))) == w['target']:
                newn = len([r for r in S if r not in B])
                if newn < bestnew: bestS, bestnew = S, newn
        if bestS is None: continue
        for r in bestS:
            if r not in B: B.append(r)
    return B

def minimize(train, rules, goals, B):
    B = list(B)
    for r in sorted(B, reverse=True):
        cand = [x for x in B if x != r]
        ok = all(factor(w, rules, goals, [x for x in w['pool'] if x in cand], w['target'])[0] is not None
                 for w in train)
        if ok: B = cand
    return B

def recognize(ws, rules, goals, B):
    ok, sizes, amb = 0, [], []
    for w in ws:
        k, nsol = factor(w, rules, goals, [r for r in w['pool'] if r in B], w['target'])
        if k is not None: ok += 1; sizes.append(k); amb.append(nsol)
    return ok, sizes, amb

def main():
    rnd = random.Random(11)
    chain_a = [(1,[0]),(2,[1]),(3,[2])]
    chain_b = [(5,[4]),(6,[5]),(7,[6])]
    bridges = [(4,[3]),(0,[7])]
    shared = {100+i: r for i, r in enumerate(chain_a + chain_b + bridges)}
    shortcut = 900                                  # (12,[7,3]) 지름길: 기저 밖 목표 원자 생성
    noise = {200+i: r for i, r in enumerate(
        [(1,[5]),(2,[6]),(9,[8]),(10,[9]),(11,[10]),(5,[1]),(6,[2]),(8,[9]),
         (9,[10]),(10,[11]),(2,[8]),(6,[9]),(9,[1]),(10,[5]),(11,[6]),(1,[9]),
         (5,[10]),(2,[10]),(6,[11]),(9,[2]),(10,[1]),(11,[5]),(1,[2]),(5,[6]),
         (8,[1]),(9,[5]),(10,[6]),(11,[2]),(2,[5]),(6,[1]),(8,[10]),(9,[11])])}
    rules = {**shared, shortcut: (12, [3]), **noise}
    goals = [3, 7]          # in-span 목표

    noise_pool = sorted(noise)

    print("== 성장 곡선 (스키마 반복 세계)")
    for n in (4, 8, 16, 32):
        tr = build_worlds(rnd, rules, goals, shared, n, noise_pool)
        ho = build_worlds(rnd, rules, goals, shared, 20, noise_pool)
        B = minimize(tr, rules, goals, grow(tr, rules, goals))
        ok, sizes, _ = recognize(ho, rules, goals, B)
        rec = len(set(B) & set(shared)); nz = len(set(B) - set(shared))
        print(f"GROWTH n={n:2d} |B|={len(B):2d} recovered={rec}/8 noise={nz} "
              f"held_recognized={ok}/20 |S|mean={st.mean(sizes) if sizes else 0:.2f}")

    print("== held-out 인식: in-span vs out-of-span (abstain)")
    tr = build_worlds(rnd, rules, goals, shared, 32, noise_pool)
    B = minimize(tr, rules, goals, grow(tr, rules, goals))
    hi = build_worlds(rnd, rules, goals, shared, 50, noise_pool)
    ho = build_worlds(rnd, rules, goals, shared, 50, noise_pool, shortcut=shortcut)
    oki, si, _ = recognize(hi, rules, goals, B)
    oko, so, _ = recognize(ho, rules, GOALS_SPAN, B)
    print(f"IN-SPAN  recognized={oki}/50 |S|mean={st.mean(si) if si else 0:.2f}")
    print(f"OUT-SPAN recognized={oko}/50 (낮아야 정상 = abstain)")
    print(f"BASIS recovered={len(set(B)&set(shared))}/8 |B|={len(B)}")

if __name__ == '__main__':
    main()
