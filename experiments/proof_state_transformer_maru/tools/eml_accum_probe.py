#!/usr/bin/env python3
"""0.0276: 축적 법칙 vs 허가 구조 — 같은 증거 축(n)에서 EML이 어느 쪽을 압축하는가.

기저공리는 '데이터에서 추출·축적된 사실에 관한 논리'다. 그 논리에는 두 종류의 수치가 붙는다.
  (A) 축적 법칙  : 증거 n → 신뢰도 conf(n) = (k+1)/(m+2)   매끄러운 포화 곡선
  (B) 허가 구조  : 증거 n → 허가되는 사실 수 L(n)          정수 계단(closure, exact)
같은 n 축에서 둘을 EML로 적합하고 학습 범위 밖(9..12)으로 외삽한다.
사전등록: (A)는 EML이 선형보다 우수하고 [0,1]을 벗어나지 않음, (B)는 압축 실패 또는
선형보다 나쁜 외삽.
"""
import sys, os, io, contextlib, random
sys.path.insert(0, '/research/eml_20260524_v0.9')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import eml_domain, facade, lisp_core
import basis_exp as base

# ---------- 증거 스트림 생성 (결정적) ----------
def make_stream(n_max=12, p_body=0.75, p_head=0.85, seed=7):
    rnd = random.Random(seed)
    obs = []           # (body_held, head_held)
    for i in range(n_max):
        body = rnd.random() < p_body
        head = body and (rnd.random() < p_head)
        obs.append((body, head))
    return obs

# ---------- (A) 축적 법칙: Laplace 신뢰도 ----------
def conf_curve(obs):
    k = m = 0; out = []
    for body, head in obs:
        if body:
            m += 1
            if head: k += 1
        out.append((k + 1) / (m + 2))
    return out

# ---------- (B) 허가 구조: closure가 만드는 사실 수 ----------
CHAIN = {100 + i: r for i, r in enumerate([(1, [0]), (2, [1]), (3, [2])])}
def licensed_curve(obs):
    """관측 i까지 누적된 사실로 닫았을 때 추가로 허가된 원자 수(정확 폐포)."""
    mask = 0; out = []
    for i, (body, head) in enumerate(obs):
        if body:  mask |= 1 << ((i % 10) + 0)      # 관측마다 새 원자 하나
        if head:  mask |= 1 << 10
        m = base.close(mask, CHAIN, list(CHAIN))
        out.append(bin(m).count('1'))
    return out

# ---------- EML 적합/예측 ----------
def eml_fit(xs, ys, max_k=3, cycles=3):
    obs = [{'x': float(x), 'y': float(y)} for x, y in zip(xs, ys)]
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            accum = facade.learn(obs, eml_domain.PRIM, eml_domain.propose,
                                 feature_keys=['x'], target_key='y',
                                 max_cycles=cycles, max_k=max_k, rtol=0.20, use_cv=False)
    except Exception:
        return None
    return [t for t in accum if t is not None]

def eml_predict(terms, x):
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

def rmse(pred, true):
    if pred is None or any(p is None for p in pred): return float('inf')
    return float(np.sqrt(np.mean((np.array(pred, float) - np.array(true, float)) ** 2)))

def lin_fit(xs, ys):
    A = np.column_stack([np.ones(len(xs)), xs])
    c, *_ = np.linalg.lstsq(A, ys, rcond=None)
    return lambda x: c[0] + c[1] * x

def report(name, xs, ys, xo, yo, clamp=None):
    terms = eml_fit(xs, ys)
    if not terms:
        print(f"{name}: EML-FIT-FAIL"); return
    fit = [eml_predict(terms, x) for x in xs]
    out = [eml_predict(terms, x) for x in xo]
    lin = lin_fit(xs, ys)
    rout = rmse(out, yo); rlin = rmse([lin(x) for x in xo], yo)
    lo = min(v for v in out if v is not None) if out and all(v is not None for v in out) else float('nan')
    hi = max(v for v in out if v is not None) if out and all(v is not None for v in out) else float('nan')
    out_of_range = ''
    if clamp is not None and out and all(v is not None for v in out):
        bad = [v for v in out if v < clamp[0] - 1e-9 or v > clamp[1] + 1e-9]
        out_of_range = f" out_of_range={len(bad)}/{len(out)}"
    print(f"{name}: terms={len(terms)} train_rmse={rmse(fit, ys):.4f} "
          f"extrap_rmse={rout:.4f} vs linear={rlin:.4f} "
          f"[{lo:.3f},{hi:.3f}]{out_of_range}")

def licensed_plateau(obs, cap_atoms=6):
    """탐색적: 세계의 원자가 유한해 허가 수가 포화되는 경우(계단+평탄)."""
    mask = 0; out = []
    for i, (body, head) in enumerate(obs):
        if body and i < cap_atoms: mask |= 1 << (i % cap_atoms)
        if head: mask |= 1 << 10
        m = base.close(mask, CHAIN, list(CHAIN))
        out.append(bin(m).count('1'))
    return out

def main():
    obs = make_stream()
    xs = list(range(1, 9)); xo = list(range(9, 13))
    conf = conf_curve(obs); lic = licensed_curve(obs)
    print("== (A) 축적 법칙: 신뢰도 conf(n)")
    report("A confidence", xs, [conf[n-1] for n in xs], xo, [conf[n-1] for n in xo], clamp=(0.0, 1.0))
    print("== (B) 허가 구조: closure 사실 수 L(n)")
    report("B licensed", xs, [lic[n-1] for n in xs], xo, [lic[n-1] for n in xo])
    print("== (C) 탐색적: 허가 포화(유한 원자) — 위 예측 집합에 포함되지 않음")
    plat = licensed_plateau(obs)
    report("C plateau", xs, [plat[n-1] for n in xs], xo, [plat[n-1] for n in xo])
    print(f"STREAM conf_last={conf[-1]:.4f} lic_last={lic[-1]} plat_last={plat[-1]}")

if __name__ == '__main__':
    main()
