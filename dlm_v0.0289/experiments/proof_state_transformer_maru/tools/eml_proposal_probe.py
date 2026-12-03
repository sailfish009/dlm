#!/usr/bin/env python3
"""0.0277: EML 신뢰도를 제안 루프에 연결 — 후보 폭이 클 때만 이득인가.

구조:
  축적된 사실(closure support) → 규칙별 신뢰도 → 후보 순위 → 커널(폐포) 채택/거부
우선순위 3종:
  support : 몸체 지지율(커널 계산, 학습 없음)      [기준선]
  eml     : support → Laplace 신뢰도 곡선을 EML로 적합해 예측
  random  : 고정 순열(동일 후보 수 통제)
측정: 목표 도달률, 사용 스텝, 채택률(커밋한 규칙 중 폐포를 늘린 비율),
      첫 유용 규칙의 순위. 후보 폭 24 vs 120 두 조건.
사전등록: 120에서 eml > random, 24에서는 차이 없음, support가 eml 이상일 가능성.
"""
import sys, os, io, contextlib, random, itertools
sys.path.insert(0, '/research/eml_20260524_v0.9')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import eml_domain, facade, lisp_core
import basis_exp as base

# ---------- 세계 구성 ----------
def build_world(natoms, nshared, nnoise, rnd_seed, steps=4):
    """목표 원자 3은 사슬 1←0, 2←1, 3←2 로만 도달한다(잡음 규칙은 3을 만들지 않음)."""
    rnd = random.Random(rnd_seed)
    rules = {0: (1, [0]), 1: (2, [1]), 2: (3, [2])}
    goal_atom = 3
    rid = 3
    for a in range(4, nshared + 2):                # 사슬 연장(다른 원자)
        if a - 1 == goal_atom: continue
        rules[rid] = (a, [a - 1]); rid += 1
    shared = set(rules)
    guard = 0
    while len(rules) < nshared + nnoise and guard < 400000:
        guard += 1
        b1 = rnd.randrange(natoms); h = rnd.randrange(natoms)
        if h in (goal_atom, b1): continue
        if rnd.random() < 0.5:
            rules[rid] = (h, [b1])
        else:
            b2 = rnd.randrange(natoms)
            if b2 in (b1, h): continue
            rules[rid] = (h, [b1, b2])
        rid += 1
    return rules, shared, natoms

def make_world(rules, shared, natoms, rnd, pool_size):
    """목표는 사슬 3단계(1←0, 2←1, 3←2)로만 도달. need = [0,1,2]."""
    need = [0, 1, 2]
    pool = need + rnd.sample(sorted(set(rules) - set(need)), pool_size - len(need))
    return {'pool': pool, 'facts': 1 << 0, 'goals': [3], 'need': need}

def close(mask, rules, ids):
    m = mask; changed = True
    while changed:
        changed = False
        for r in ids:
            h, body = rules[r]
            if m & (1 << h): continue
            if all(m & (1 << b) for b in body): m |= 1 << h; changed = True
    return m

def proved(mask, goals):
    return sum(1 for g in goals if (mask >> g) & 1)

# ---------- 우선순위 ----------
def support_frac(w, rules, committed):
    m = close(w['facts'], rules, committed)
    out = {}
    for r in w['pool']:
        if r in committed: continue
        h, body = rules[r]
        n = sum(1 for a in body if (m >> a) & 1)
        out[r] = n / max(1, len(body))
    return out

def eml_fit_curve(xs, ys):
    obs = [{'x': float(x), 'y': float(y)} for x, y in zip(xs, ys)]
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            accum = facade.learn(obs, eml_domain.PRIM, eml_domain.propose,
                                 feature_keys=['x'], target_key='y',
                                 max_cycles=3, max_k=3, rtol=0.20, use_cv=False)
    except Exception:
        return None
    return [t for t in accum if t is not None]

def eml_eval(terms, x):
    ctx = {'X': np.array([[float(x)]]), 'n': 1}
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

# ---------- 제안 루프 (커널 채택) ----------
def run_world(w, rules, priority, budget=4):
    committed, adopted, proposed = [], 0, 0
    first_rank = None
    for step in range(budget):
        m = close(w['facts'], rules, committed)
        if proved(m, w['goals']) == len(w['goals']): break
        cand = [r for r in w['pool'] if r not in committed]
        if not cand: break
        order = priority(w, rules, committed, cand)
        pick = order[0]
        proposed += 1
        before = bin(m).count('1')
        committed.append(pick)
        after = bin(close(w['facts'], rules, committed)).count('1')
        if after > before:
            adopted += 1
            if first_rank is None: first_rank = 1
    m = close(w['facts'], rules, committed)
    return {'success': proved(m, w['goals']) == len(w['goals']),
            'steps': len(committed), 'adopted': adopted, 'proposed': proposed,
            'first_rank': first_rank}

def make_priority(kind, conf_terms=None, perm=None):
    def prio(w, rules, committed, cand):
        if kind == 'random':
            return sorted(cand, key=lambda r: perm[r])
        sf = support_frac(w, rules, committed)
        if kind == 'support':
            return sorted(cand, key=lambda r: -sf[r])
        # eml: support → 신뢰도 예측
        sc = {}
        for r in cand:
            v = eml_eval(conf_terms, sf[r]) if conf_terms else sf[r]
            sc[r] = v if v is not None else sf[r]
        return sorted(cand, key=lambda r: -sc[r])
    return prio

def eval_arm(worlds, rules, kind, conf_terms=None, perm=None):
    prio = make_priority(kind, conf_terms, perm)
    res = [run_world(w, rules, prio) for w in worlds]
    n = len(res)
    return {'success': sum(r['success'] for r in res) / n,
            'steps': sum(r['steps'] for r in res) / n,
            'adopt': sum(r['adopted'] for r in res) / max(1, sum(r['proposed'] for r in res))}

def main():
    # (1) 학습 데이터: 규칙별 (support, 성공) 증거 → Laplace 신뢰도 → EML 적합
    rules, shared, natoms = build_world(natoms=30, nshared=24, nnoise=140, rnd_seed=3)
    rnd = random.Random(11)
    train = [make_world(rules, shared, natoms, rnd, 120) for _ in range(60)]
    buckets = {}
    for w in train:
        m = close(w['facts'], rules, [])
        for r in w['pool']:
            h, body = rules[r]
            sup = sum(1 for a in body if (m >> a) & 1) / max(1, len(body))
            on_path = 1 if r in w['need'] else 0
            b = round(sup, 1)
            k, n = buckets.get(b, (0, 0))
            buckets[b] = (k + on_path, n + 1)
    bx = sorted(buckets)
    by = [(buckets[b][0] + 1) / (buckets[b][1] + 2) for b in bx]
    # support 값별로 묶어 곡선 구성(EML 적합용)
    terms = eml_fit_curve(bx, by) if len(bx) >= 3 else None
    print(f"== EML 신뢰도 적합: points={len(bx)} terms={len(terms) if terms else 0}")

    # (2) 후보 폭 비교
    for pool_size in (24, 120):
        rnd = random.Random(21)
        test = [make_world(rules, shared, natoms, rnd, pool_size) for _ in range(80)]
        ids = sorted(rules); random.Random(99).shuffle(ids)
        perm = {r: i for i, r in enumerate(ids)}
        out = {}
        for kind in ('support', 'eml', 'random'):
            out[kind] = eval_arm(test, rules, kind, terms, perm)
        print(f"POOL {pool_size:3d} " + " ".join(
            f"{k}:succ={v['success']:.3f},steps={v['steps']:.2f},adopt={v['adopt']:.3f}"
            for k, v in out.items()))

if __name__ == '__main__':
    main()
