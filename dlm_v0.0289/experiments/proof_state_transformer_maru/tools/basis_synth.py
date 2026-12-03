#!/usr/bin/env python3
"""프로브 타당성 통제: 알려진 작은 기저가 존재하는 합성 데이터에서
   growth/recognition이 그 기저를 회복하는지 확인한다 (기구 검증)."""
import itertools, random, statistics as st

def close(mask, rules, ids):
    m = mask; changed = True
    while changed:
        changed = False
        for rid in ids:
            head, body = rules[rid]
            if m & (1 << head): continue
            if all(m & (1 << b) for b in body): m |= (1 << head); changed = True
    return m

def goal_bits(goals, m):
    b = 0
    for i, a in enumerate(goals):
        if (m >> a) & 1: b |= 1 << i
    return b

def minimal_factor(mask, theory, rules, pool, goals, target, cap=4):
    for k in range(0, cap + 1):
        sols = sum(1 for S in itertools.combinations(pool, k)
                   if goal_bits(goals, close(mask, rules, theory + list(S))) == target)
        if sols: return k, sols
    return None, 0

def main():
    rnd = random.Random(7)
    # 진짜 기저: 6개 사슬 규칙 (0->1->2->3, 4->5->6->7 사슬 + 브리지 2개)
    chain = [(1,[0]),(2,[1]),(3,[2]),(5,[4]),(6,[5]),(7,[6])]
    basis = {i: r for i, r in enumerate(chain)}
    # 잡음 규칙: 기저에 없는 조합 (압축을 방해)
    noise = {100+i: r for i, r in enumerate([(4,[3]),(0,[7]),(3,[4]),(7,[0])])}
    rules = {**basis, **noise}
    goals = [3, 7]

    def make_world():
        k = rnd.randint(3, 5)
        chosen = rnd.sample(sorted(basis), k)
        pool = chosen + rnd.sample(sorted(noise), rnd.randint(1, 3))
        mask = 1 << 0 | 1 << 4          # 시작 사실
        target, best = 0, -1
        for kk in range(0, 5):
            for S in itertools.combinations(pool, kk):
                b = goal_bits(goals, close(mask, rules, list(S)))
                if bin(b).count('1') > best: target, best = b, bin(b).count('1')
        return {'mask': mask, 'theory': [], 'pool': pool, 'target': target}

    train = [make_world() for _ in range(12)]
    held  = [make_world() for _ in range(20)]

    B, ok = [], 0
    for w in train:
        k, _ = minimal_factor(w['mask'], w['theory'], rules, [r for r in w['pool'] if r in B], goals, w['target'])
        if k is not None: ok += 1; continue
        kw, _ = minimal_factor(w['mask'], w['theory'], rules, w['pool'], goals, w['target'])
        for S in itertools.combinations(w['pool'], kw):
            if goal_bits(goals, close(w['mask'], rules, w['theory'] + list(S))) == w['target']:
                B += [r for r in S if r not in B]; break
    exact, sizes = 0, []
    for w in held:
        k, _ = minimal_factor(w['mask'], w['theory'], rules, [r for r in w['pool'] if r in B], goals, w['target'])
        if k is not None: exact += 1; sizes.append(k)
    print(f"SYNTH true_basis={len(basis)} grown|B|={len(B)} "
          f"recovered={len(set(B) & set(basis))}/{len(basis)} "
          f"noise_in_B={len(set(B) - set(basis))} "
          f"recognition={exact}/{len(held)} |S|mean={st.mean(sizes) if sizes else 0:.2f}")

if __name__ == '__main__':
    main()
