#!/usr/bin/env python3
"""0.0278: 논리식 조합의 '세기'를 EML로 압축해 순위로 쓸 수 있는가.

정정된 정의(design_20261118 §0 C2, §9):
  μ_l = 리터럴 지지율 ∈ [0,1]
  s_c = Π_l μ_l ∈ [0,1]                          (product t-norm)
  S(T) = Σ_{c∈T} log s_c − λ·cost(T) − γ·depthpen(T)      (≤ 0 + 벌점)
우선순위 4종: support(단일특징) / eml_multi(다특징 EML 적합) / eml_single(f(support)만) / oracle(커널 DP)
측정: 성공·스텝·채택률, 그리고 support 순위와 EML 순위가 실제로 달라지는지, DP 오라클과의 Spearman.
"""
import sys, os, io, contextlib, random
sys.path.insert(0, '/research/eml_20260524_v0.9')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import eml_domain, facade, lisp_core
import basis_exp as base

LAM, GAM = 0.30, 0.15      # cost / depth 벌점 (다특징이 되게 하는 항)

def build_world(natoms=30, nshared=24, nnoise=140, seed=3):
    rnd = random.Random(seed)
    rules = {0: (1, [0]), 1: (2, [1]), 2: (3, [2])}
    rid = 3
    for a in range(4, nshared + 2):
        if a - 1 == 3: continue
        rules[rid] = (a, [a - 1]); rid += 1
    shared = set(rules)
    g = 0
    while len(rules) < nshared + nnoise and g < 400000:
        g += 1
        b1 = rnd.randrange(natoms); h = rnd.randrange(natoms)
        if h in (3, b1): continue
        if rnd.random() < 0.5:
            rules[rid] = (h, [b1])
        else:
            b2 = rnd.randrange(natoms)
            if b2 in (b1, h): continue
            rules[rid] = (h, [b1, b2])
        rid += 1
    return rules, shared, natoms

def close(mask, rules, ids):
    m = mask; ch = True
    while ch:
        ch = False
        for r in ids:
            h, body = rules[r]
            if m & (1 << h): continue
            if all(m & (1 << b) for b in body): m |= 1 << h; ch = True
    return m

def proved(m, goals): return sum(1 for g in goals if (m >> g) & 1)

def dist_to_goal(r, rules, goals, pool, depth=4):
    """규칙 r에서 목표까지 남은 최소 단계(후보 그래프 근사)."""
    h = rules[r][0]
    if h in goals: return 0
    best = depth
    for rr in pool:
        if rules[rr][0] == h:
            best = min(best, 1 + depth)
    return min(best, depth)

def features(w, rules, committed, r):
    m = close(w['facts'], rules, committed)
    h, body = rules[r]
    mus = [1.0 if (m >> b) & 1 else 0.0 for b in body]
    mu_soft = [(sum(1 for e in range(1) if (m >> b) & 1) + 1) / 2.0 for b in body]  # Laplace(0.5)
    support = float(np.prod(mu_soft)) if body else 0.0
    cost = 0.5 + 0.75 * len(body)
    depth = dist_to_goal(r, rules, w['goals'], w['pool'])
    return {'support': support, 'cost': cost, 'depth': depth}

def S_of(feat):
    s = np.log(max(feat['support'], 1e-6))
    return float(s - LAM * feat['cost'] - GAM * feat['depth'])

# ---------- EML 적합 ----------
def eml_fit(rows, target, max_k=3):
    obs = [{k: float(v) for k, v in r.items()} | {'y': float(y)} for r, y in zip(rows, target)]
    keys = list(rows[0].keys())
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            accum = facade.learn(obs, eml_domain.PRIM, eml_domain.propose,
                                 feature_keys=keys, target_key='y',
                                 max_cycles=3, max_k=max_k, rtol=0.20, use_cv=False)
    except Exception:
        return None, keys
    return [t for t in accum if t is not None], keys

def eml_eval(terms, keys, feat):
    ctx = {'X': np.array([[float(feat[k]) for k in keys]]), 'n': 1}
    y = 0.0
    for coef, expr in terms:
        try:
            v = np.asarray(lisp_core.evaluate(expr, ctx, eml_domain.PRIM))
        except Exception:
            return None
        val = np.real(v).reshape(-1)[0]
        if not np.isfinite(val): return None
        y += float(coef) * float(val)
    return y

# ---------- 루프 ----------
def run_world(w, rules, ranker, budget=4):
    committed = []
    for _ in range(budget):
        m = close(w['facts'], rules, committed)
        if proved(m, w['goals']) == len(w['goals']): break
        cand = [r for r in w['pool'] if r not in committed]
        if not cand: break
        pick = ranker(w, rules, committed, cand)[0]
        before = bin(close(w['facts'], rules, committed)).count('1')
        committed.append(pick)
        after = bin(close(w['facts'], rules, committed)).count('1')
        if after > before: pass
    m = close(w['facts'], rules, committed)
    return proved(m, w['goals']) == len(w['goals']), len(committed)

def make_rankers(terms_multi, keys_multi, terms_single):
    def support_rank(w, rules, committed, cand):
        return sorted(cand, key=lambda r: -features(w, rules, committed, r)['support'])
    def eml_multi_rank(w, rules, committed, cand):
        sc = {}
        for r in cand:
            v = eml_eval(terms_multi, keys_multi, features(w, rules, committed, r))
            sc[r] = v if v is not None else S_of(features(w, rules, committed, r))
        return sorted(cand, key=lambda r: -sc[r])
    def eml_single_rank(w, rules, committed, cand):
        sc = {}
        for r in cand:
            f = features(w, rules, committed, r)
            v = eml_eval(terms_single, ['support'], {'support': f['support']})
            sc[r] = v if v is not None else f['support']
        return sorted(cand, key=lambda r: -sc[r])
    def oracle_rank(w, rules, committed, cand):
        """커널 DP만 사용: 커밋 후 도달 가능한 최대 목표 수. 동점은 id 순서(canonical).
        S(완화 점수)는 오라클에 쓰지 않는다 — 순환을 피하기 위함."""
        best = {}
        for r in cand:
            m1 = close(w['facts'], rules, committed + [r])
            v = proved(m1, w['goals'])
            # 남은 예산으로 1~2수 더 확장해 최선값(작은 탐색)
            for r2 in cand:
                if r2 == r: continue
                m2 = close(w['facts'], rules, committed + [r, r2])
                v = max(v, proved(m2, w['goals']))
            best[r] = v
        return sorted(cand, key=lambda r: (-best[r], r))
    return {'support': support_rank, 'eml_multi': eml_multi_rank,
            'eml_single': eml_single_rank, 'oracle': oracle_rank}

def main():
    rules, shared, natoms = build_world()
    rnd = random.Random(21)
    worlds = []
    for _ in range(80):
        need = [0, 1, 2]
        pool = need + rnd.sample(sorted(set(rules) - set(need)), 24 - 3)
        worlds.append({'pool': pool, 'facts': 1 << 0, 'goals': [3], 'need': need})

    # 학습 데이터: (특징 → S) 를 world×candidate 에서 수집
    rows, ys = [], []
    for w in worlds[:40]:
        for r in w['pool'][:12]:
            f = features(w, rules, [], r)
            rows.append(f); ys.append(S_of(f))
    terms_multi, keys_multi = eml_fit(rows, ys, max_k=3)
    single_rows = [{'support': f['support']} for f in rows]
    terms_single, keys_single = eml_fit(single_rows, ys, max_k=3)
    print(f"== EML 적합 multi: features={keys_multi} terms={len(terms_multi) if terms_multi else 0}")
    print(f"== EML 적합 single: terms={len(terms_single) if terms_single else 0}")

    R = make_rankers(terms_multi, keys_multi, terms_single)
    res = {}
    for k, rk in R.items():
        succ = steps = 0
        for w in worlds:
            ok, st = run_world(w, rules, rk)
            succ += ok; steps += st
        res[k] = (succ / len(worlds), steps / len(worlds))
    print("RESULT " + " ".join(f"{k}:succ={v[0]:.3f},steps={v[1]:.2f}" for k, v in res.items()))

    # 순위 비교: support vs eml_multi vs oracle (월드 20개, 첫 상태)
    from collections import Counter
    def ranks(rk, w):
        order = rk(w, rules, [], [r for r in w['pool']])
        return {r: i for i, r in enumerate(order)}
    diff = 0; tot = 0; agree = Counter()
    for w in worlds[40:60]:
        rs, re, ro = ranks(R['support'], w), ranks(R['eml_multi'], w), ranks(R['oracle'], w)
        for r in w['pool']:
            tot += 1
            if rs[r] != re[r]: diff += 1
        agree['support=' + ('ok' if rs == ro else 'diff')] += 1
        agree['eml=' + ('ok' if re == ro else 'diff')] += 1
    print(f"RANKDIFF support-vs-eml_multi: {diff}/{tot} ({100*diff/max(1,tot):.1f}%) 순위가 다름")
    print(f"RANKAGREE oracle와 완전일치 월드수: {dict(agree)}")

    # 오라클 근접도: top-1 일치율과 평균 순위변위
    top1 = {'support': 0, 'eml_multi': 0, 'eml_single': 0}; disp = {'support': [], 'eml_multi': [], 'eml_single': []}
    n = 0
    for w in worlds[40:80]:
        ro = ranks(R['oracle'], w)
        for k in ('support', 'eml_multi', 'eml_single'):
            rk = ranks(R[k], w)
            if min(ro, key=ro.get) == min(rk, key=rk.get): top1[k] += 1
        for k in ('support', 'eml_multi', 'eml_single'):
            rk = ranks(R[k], w)
            disp[k].append(sum(abs(rk[r] - ro[r]) for r in w['pool']) / len(w['pool']))
        n += 1
    print("ORACLE-CLOSE " + " ".join(
        f"{k}:top1={top1[k]}/{n},meandisp={sum(disp[k])/n:.2f}" for k in ('support', 'eml_multi', 'eml_single')))

if __name__ == '__main__':
    main()
