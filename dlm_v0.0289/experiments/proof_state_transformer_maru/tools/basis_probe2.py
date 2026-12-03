#!/usr/bin/env python3
"""기저공리 프로브 v3: 목표를 '예산 4 이내로 도달 가능한 목표 원자'로 정의.
   각 월드에서 그 목표를 만드는 최소 규칙 부분집합(분해)을 greedy로 찾고,
   분해에 등장한 규칙 집합 B로 held-out 월드를 인식할 수 있는지 본다."""
import statistics as st
exec(open('tools/basis_probe.py').read().split("def minimal_subset")[0])

def goal_atoms(world, mask):
    g = 0
    for gs in world['goals']:
        pred, ent = map(int, gs.split(':'))
        if (mask >> pred) & 1: g |= 1 << pred
    return g

def reachable_goals(w, rules, budget=4):
    """greedy: 예산 내에서 목표를 최대화하는 규칙 순서(간단 휴리스틱 = 완전탐색 축소)."""
    best, best_n = 0, -1
    def rec(chosen, depth):
        nonlocal best, best_n
        m = closure(w['facts'], rules, w['theory'] + chosen)
        n = bin(goal_atoms(w, m)).count('1')
        if n > best_n: best, best_n = list(chosen), n
        if depth == budget: return
        for r in w['pool']:
            if r in chosen: continue
            rec(chosen + [r], depth + 1)
    rec([], 0)
    return best, best_n

def main():
    rules = load_rules('out/rel_rules.txt')
    worlds = load_worlds('out/rel_worlds.txt')
    # 목표 파싱 추가
    cur = None
    for line in open('out/rel_worlds.txt'):
        f = line.split()
        if not f: continue
        if f[0] == 'W':
            cur = {'split': int(f[1]), 'idx': int(f[2]), 'goals': []}
            worlds_by_key[(cur['split'], cur['idx'])] = cur
        elif f[0] == 'G' and cur is not None:
            cur['goals'] = f[1:]
    for w in worlds:
        w['goals'] = worlds_by_key[(w['split'], w['idx'])]['goals']
    for w in worlds:
        w['pool'] = w['theory'] + w['cands']
    train = [w for w in worlds if w['split'] == 0]
    held  = [w for w in worlds if w['split'] != 0]

    used, sizes = set(), []
    for w in train[:10]:
        S, n = reachable_goals(w, rules)
        used |= set(S); sizes.append(len(S))
    print(f"train 샘플 10개 분해: |S| mean={st.mean(sizes):.2f} 사용규칙={len(used)}")
    B = sorted(used)
    ok = 0
    for w in held[:20]:
        S, n = reachable_goals(w, rules)
        if all(r in B for r in S): ok += 1
    print(f"held-out 20개 중 기저 B만으로 같은 분해 가능 = {ok}")

worlds_by_key = {}
if __name__ == '__main__':
    main()
