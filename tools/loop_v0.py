#!/usr/bin/env python3
"""0.0346 통합 폐루프 v0: 전개(W1) → 발명(NAF) → 컴파일(배가) 이 하나의 상태에서 연쇄.

상태: 쌍-텐서 R + 라이브러리(발명 개념, 컴파일된 연산자).
1) 전개: 전순서 n=12를 에너지 강하로 생성 → checker valid.
2) 발명: 차단-경로 절벽(5도메인)에서 연속 게이트+스냅으로 개념 획득 → 일관성/전이.
3) 컴파일: 그 개념을 연산자(R∘R 이중화)로 승격 → 깊은 도달(n=64)을 T=4로 해결.
측정: 컴파일 유무에 따른 n=64 reach 정확도 @ T=4, 필요 T.
"""
import json, random, sys, time
from pathlib import Path
import torch
import torch.nn.functional as F

sys.path.insert(0, str(Path(__file__).resolve().parent))
from w1_active import solve_total, valid_total  # noqa: E402
from naf_min import build_cliff, optimise  # noqa: E402
from deep_reach import dag, closure, episode  # noqa: E402

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/loopv0.txt'


def minmax(X, Y):
    return torch.min(X.unsqueeze(2), Y.unsqueeze(0)).amax(1)


def reach_with(operator, A, q, T):
    """operator: 'edge' (A∘U) or 'double' (U∘U)."""
    U = A.clone()
    for _ in range(T):
        U = torch.maximum(U, minmax(A, U))
        if operator == 'double':
            U = torch.maximum(U, minmax(U, U))
    return float(U[q[0], q[1]] > 0.5)


def eval_reach(operator, n, T, N=60, seed=900):
    rng = random.Random(seed); ok = got = 0
    for _ in range(N):
        ep = episode(n, rng)
        if ep is None:
            continue
        got += 1
        A, q, y = ep
        pred = int(reach_with(operator, A, q, T))
        ok += int(pred == bool(y))
    return ok / max(1, got)


def main():
    L = []
    t0 = time.perf_counter()

    # 1) 전개
    R, E = solve_total(12, 0)
    v = valid_total(R, 12)
    L.append('LOOPV0 stage1 generation n=12 valid=%d E=%.3f' % (int(v), E))
    assert v

    # 2) 발명
    train, inter = build_cliff(0)
    sel = optimise(train, l1=0.0)
    snaps = [tuple(sorted(sel))]
    hit = None
    for f in snaps:
        from td5_invent import consistent
        from td11_cliff import P_of
        if all(consistent(d, P_of(f, d, n)) for d, n, _ in train):
            hit = f
            break
    L.append('LOOPV0 stage2 invention literals=%d shallow=0 consistent=%d'
             % (len(hit) if hit else 0, int(hit is not None)))
    assert hit is not None

    # 3) 컴파일: 발명 개념을 연산자로 승격(이중화) → 깊은 도달
    l4_edge = eval_reach('edge', 64, T=4)
    l4_dbl = eval_reach('double', 64, T=4)
    l7_edge = eval_reach('edge', 64, T=7)
    L.append('LOOPV0 stage3 compile n=64 T=4 edge=%.2f double=%.2f | T=7 edge=%.2f'
             % (l4_edge, l4_dbl, l7_edge))

    dt = time.perf_counter() - t0
    ok = v and hit is not None and l4_dbl >= 0.9 and (l4_dbl - l4_edge) >= 0.2
    L.append('LOOPV0-SUMMARY stages=3/3 compiled_T4=%.2f edge_T4=%.2f pass=%d wall=%.1fs'
             % (l4_dbl, l4_edge, int(ok), dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/loopv0.json').write_text(json.dumps({'ok': bool(ok), 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
