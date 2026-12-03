#!/usr/bin/env python3
"""기저공리 실험 (0269 비전): 성장 → 인식 → 원자성 감사.

데이터: 0270 관계형 세계 덤프 (36 ground atoms, 규칙 63).
목표(target): 예산 4 이내로 도달 가능한 목표 원자 집합(정확 열거).
학습: 월드를 기저공리 B의 조합으로 인수분해. 안 되면 규칙을 B에 추가(성장).
인식: held-out 월드를 B만으로 인수분해(검증 포함).
감사: B의 원소가 2-체인으로 대체되면 '합성물'로 분류.
"""
import itertools, statistics as st

def load_rules(path):
    rules = {}
    for line in open(path):
        f = line.split()
        if f and f[0] == 'R':
            rid, head, b0, b1, blen = map(int, f[1:6])
            rules[rid] = (head, [b for b in (b0, b1) if b >= 0][:blen])
    return rules

def load_worlds(path):
    worlds, cur = [], None
    for line in open(path):
        f = line.split()
        if not f: continue
        if f[0] == 'W':
            if cur: worlds.append(cur)
            cur = {'split': int(f[1]), 'idx': int(f[2]), 'mask': 0,
                   'theory': [], 'cands': [], 'goals': []}
        elif f[0] == 'F' and cur is not None:
            for i, w in enumerate(f[1:7]): cur['mask'] |= int(w) << (8*i)
        elif f[0] == 'T' and cur is not None: cur['theory'] = [int(x) for x in f[1:]]
        elif f[0] == 'C' and cur is not None: cur['cands'] = [int(x) for x in f[1:]]
        elif f[0] == 'G' and cur is not None:
            for g in f[1:]:
                p, e = map(int, g.split(':'))
                cur['goals'].append(9 + p*9 + e)
    if cur: worlds.append(cur)
    for w in worlds: w['pool'] = w['theory'] + w['cands']
    return worlds

def close(mask, rules, ids):
    m = mask
    changed = True
    while changed:
        changed = False
        for rid in ids:
            head, body = rules[rid]
            hb = 1 << head
            if m & hb: continue
            if all(m & (1 << b) for b in body): m |= hb; changed = True
    return m

def goal_bits(w, m):
    bits = 0
    for i, a in enumerate(w['goals']):
        if (m >> a) & 1: bits |= 1 << i
    return bits

def best_target(w, rules, budget=4):
    """예산 budget 이내 최대 목표 집합(정확 열거)."""
    best, best_n = 0, -1
    cand = w['cands']
    for k in range(0, budget + 1):
        for S in itertools.combinations(cand, k):
            b = goal_bits(w, close(w['mask'], rules, w['theory'] + list(S)))
            n = bin(b).count('1')
            if n > best_n: best, best_n = b, n
    return best, best_n

def minimal_factor(w, rules, pool, target, cap=4):
    """pool 부분집합으로 target을 만드는 최소 크기와 해 개수(모호성)."""
    for k in range(0, cap + 1):
        sols = 0
        for S in itertools.combinations(pool, k):
            if goal_bits(w, close(w['mask'], rules, w['theory'] + list(S))) == target:
                sols += 1
        if sols: return k, sols
    return None, 0

def main():
    rules = load_rules('out/rel_rules.txt')
    worlds = load_worlds('out/rel_worlds.txt')
    train = [w for w in worlds if w['split'] == 0][:12]
    held  = [w for w in worlds if w['split'] != 0][:20]
    print(f"rules={len(rules)} train_sample={len(train)} held_sample={len(held)}")

    for w in train + held:
        w['target'], w['target_n'] = best_target(w, rules)

    # --- 성장: B로 인수분해되면 통과, 아니면 그 월드의 최소 분해를 새 원자로 추가
    B = []
    ok_train = 0
    for w in train:
        pool = [r for r in w['pool'] if r in B]
        k, _ = minimal_factor(w, rules, pool, w['target'])
        if k is not None:
            ok_train += 1; continue
        S, k2, _ = None, None, None
        kw, nsol = minimal_factor(w, rules, w['pool'], w['target'])
        # 최소 분해의 실제 규칙 집합을 다시 찾는다
        for S in itertools.combinations(w['pool'], kw):
            if goal_bits(w, close(w['mask'], rules, w['theory'] + list(S))) == w['target']:
                for r in S:
                    if r not in B: B.append(r)
                break
    print(f"GROWTH |B|={len(B)} (전역 규칙 {len(rules)}), train 인수분해 성공 {ok_train}/{len(train)}")

    # --- 인식: held-out을 B만으로
    exact, sizes, amb = 0, [], []
    for w in held:
        pool = [r for r in w['pool'] if r in B]
        k, nsol = minimal_factor(w, rules, pool, w['target'])
        if k is not None:
            exact += 1; sizes.append(k); amb.append(nsol)
    n = max(1, len(held))
    print(f"RECOGNITION exact={exact}/{len(held)} ({100*exact/n:.1f}%)"
          + (f" |S| mean={st.mean(sizes):.2f} ambiguity mean={st.mean(amb):.2f} max={max(amb)}" if sizes else ""))

    # --- 원자성: B 원소가 2-체인으로 대체되는가 (train 목표 기준)
    allrules = sorted(rules)
    reduc = 0
    for r in B:
        hit = False
        for r1, r2 in itertools.combinations([x for x in allrules if x != r], 2):
            ok = True
            for w in train:
                a = goal_bits(w, close(w['mask'], rules, w['theory'] + [r]))
                b = goal_bits(w, close(w['mask'], rules, w['theory'] + [r1, r2]))
                if a != b: ok = False; break
            if ok: hit = True; break
        reduc += 1 if hit else 0
    print(f"ATOMICITY |B|={len(B)} reducible_by_2chain={reduc} atomic={len(B)-reduc}")
    print(f"TARGET budget4 mean_goals={st.mean(w['target_n'] for w in train+held):.2f}")

if __name__ == '__main__':
    main()
