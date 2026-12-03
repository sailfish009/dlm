#!/usr/bin/env python3
"""EML 압축 프로브: '공리/월드의 수치 그림자'를 EML로 적합할 수 있는가.

대상 프로파일(커널이 정확히 주는 수치):
  P1  예산 b → 도달 가능 목표 수 V(b)         (정수·단조 계단)
  P2  예산 b → 경로적분 가중치 w(b)=γ^b        (매끄러운 지수)
  P3  엔티티 수 n → 규칙 지지 원자 수 s(n)      (정수 계단)

각각에 대해 (a) EML 적합(노드/항 수, 학습 오차), (b) 학습 범위 밖 외삽 오차,
(c) 선형/상수 기준선과 비교. 사전등록 예측: P2는 잘 적합, P1/P3는 계단이라 나쁨.
"""
import sys, io, contextlib
sys.path.insert(0, '/research/eml_20260524_v0.9')
sys.path.insert(0, __import__('os').path.dirname(__file__))
import numpy as np
import eml_domain, facade
import basis_exp as base

def eml_fit(xs, ys, max_k=3, cycles=3):
    obs = [{'x': float(x), 'y': float(y)} for x, y in zip(xs, ys)]
    buf = io.StringIO()
    try:
        with contextlib.redirect_stdout(buf):
            accum = facade.learn(obs, eml_domain.PRIM, eml_domain.propose,
                                 feature_keys=['x'], target_key='y',
                                 max_cycles=cycles, max_k=max_k, rtol=0.20,
                                 use_cv=False)
    except Exception as e:
        return None, float('inf'), str(e)[:60]
    terms = [t for t in accum if t is not None]
    return terms, None, None

def eml_predict(terms, x):
    ctx = {'X': np.array([[float(x)]]), 'n': 1}
    y = 0.0
    for coef, expr in terms:
        v = base_ev(expr, ctx)
        if v is None: return None
        arr = np.asarray(v)
        val = np.real(arr).reshape(-1)[0]
        if not np.isfinite(val): return None
        y += float(coef) * float(val)
    return y

def base_ev(expr, ctx):
    import lisp_core
    try:
        return lisp_core.evaluate(expr, ctx, eml_domain.PRIM)
    except Exception:
        return None

def rmse(pred, true):
    if pred is None: return float('inf')
    return float(np.sqrt(np.mean((np.array(pred) - np.array(true)) ** 2)))

def linear_fit(xs, ys):
    A = np.column_stack([np.ones(len(xs)), xs])
    coef, *_ = np.linalg.lstsq(A, ys, rcond=None)
    return lambda x: coef[0] + coef[1] * x

def report(name, xs, ys, xs_out, ys_out, pred_rule=None):
    terms, _, err = eml_fit(xs, ys)
    if terms is None:
        print(f"{name}: EML-FIT-ERROR {err}"); return
    fit = [eml_predict(terms, x) for x in xs]
    out = [eml_predict(terms, x) for x in xs_out]
    lin = linear_fit(xs, ys)
    print(f"{name}: terms={len(terms)} train_rmse={rmse(fit, ys):.4f} "
          f"extrap_rmse={rmse(out, ys_out):.4f} "
          f"| linear extrap={rmse([lin(x) for x in xs_out], ys_out):.4f} "
          f"| const extrap={rmse([float(np.mean(ys))]*len(xs_out), ys_out):.4f}")
    for coef, expr in terms:
        print(f"    term coef={coef} expr={expr}")

def main():
    # P2: 경로적분 감쇠 (매끄러운 지수)
    g = 0.7
    xs = list(range(1, 7)); ys = [g ** b for b in xs]
    xo = [7, 8]; yo = [g ** b for b in xo]
    report("P2 decay g^b", xs, ys, xo, yo)

    # P3: 규칙 지지 계단 (합성 규칙의 지지 원자 수)
    chain = [(1, [0]), (2, [1]), (3, [2])]
    rules = {100 + i: r for i, r in enumerate(chain)}
    ns = list(range(1, 7)); sn = []
    for n in ns:
        mask = 0
        for e in range(n): mask |= 1 << e
        m = base.close(mask, rules, list(rules))
        sn.append(bin(m).count('1'))
    report("P3 support step s(n)", ns, sn, [7, 8], [bin(base.close((1<<8)-1, rules, list(rules))).count('1'),
                                                   bin(base.close((1<<9)-1, rules, list(rules))).count('1')])

    # P1: 예산 b → 도달 목표 (정수 계단, 작은 세계)
    chain_a = [(1, [0]), (2, [1]), (3, [2])]
    shared = {100 + i: r for i, r in enumerate(chain_a + [(5, [4]), (6, [5]), (7, [6]), (4, [3]), (0, [7])])}
    goals = [3, 7]
    pool = sorted(shared)
    def V(b):
        best = 0
        import itertools
        for k in range(0, b + 1):
            for S in itertools.combinations(pool, k):
                m = base.close((1 << 0) | (1 << 4), shared, list(S))
                best = max(best, bin(base.gbits(goals, m)).count('1'))
        return best
    vb = [V(b) for b in range(0, 7)]
    report("P1 V(b) goals", list(range(0, 7)), vb, [7, 8], [V(7), V(8)])

if __name__ == '__main__':
    main()
