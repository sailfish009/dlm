#!/usr/bin/env python3
"""0.0328 W2a: 고정점 깊이 외삽 — 가중치 공유 셀의 exactness vs 깊이.

두 셀을 동일 T(=깊이+2) 반복으로 비교:
  S (softmax 셀, B2형): R ← row_softmax(β(R@A + A))   — 확률 질량 분산으로 깊이에서 감쇠
  A (AND/softmin 셀):   R ← max(R, min-product(R, A)) — 트로피컬/부울 준환, 감쇠 없음
목표: 깊이 8..64에서 A 셀 exactness 1.00 (B2 0.88 포화 돌파), S 셀의 감쇠 원인 진단.
"""
import json, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/w2a.txt'


def chain(d):
    A = torch.zeros(d, d)
    for i in range(d - 1):
        A[i, i + 1] = 1.0
    return A


def rand_dag(d, p, seed):
    g = torch.Generator().manual_seed(seed)
    A = torch.zeros(d, d)
    for i in range(d):
        for j in range(i + 1, d):
            if torch.rand(1, generator=g).item() < p:
                A[i, j] = 1.0
    return A


def true_closure(A):
    d = A.shape[0]
    R = A.clone()
    for _ in range(d):
        R = torch.maximum(R, torch.min(R @ A, torch.ones_like(R))) if False else torch.maximum(R, (R @ A).clamp(max=1))
        R = (R > 0).float()
    return R


def softmax_cell(A, T, beta=5.0):
    d = A.shape[0]
    R = A.clone()
    eye = torch.eye(d)
    for _ in range(T):
        S = R @ A + A
        R = torch.softmax(beta * S, dim=1)
        R = torch.maximum(R, A)
    return R


def and_cell(A, T):
    d = A.shape[0]
    R = A.clone()
    for _ in range(T):
        R = torch.maximum(R, torch.min(R @ A, torch.ones_like(R)))
    return R


def exact(R, C):
    return float((R > 0.5).float().eq(C).float().mean())


def main():
    L = []
    t0 = time.perf_counter()
    for name, A in (('chain', None),):
        pass
    for d in (8, 16, 32, 64):
        A = chain(d)
        C = true_closure(A)
        T = d + 2
        S = softmax_cell(A, T)
        B = and_cell(A, T)
        # 감쇠 진단: softmax 셀의 최장 경로 확률
        L.append('W2a chain d=%d T=%d | softmax exact=%.3f | AND exact=%.3f'
                 % (d, T, exact(S, C), exact(B, C)))

    # 랜덤 DAG
    for d in (16, 32):
        A = rand_dag(d, 0.25, 7)
        C = true_closure(A)
        S = softmax_cell(A, d + 2)
        B = and_cell(A, d + 2)
        L.append('W2a rand d=%d | softmax exact=%.3f | AND exact=%.3f'
                 % (d, exact(S, C), exact(B, C)))

    # 포화 진단: 깊이에 따른 softmax 경로 확률 상한
    for d in (8, 16, 32, 64):
        A = chain(d)
        R = A.clone()
        beta = 5.0
        for _ in range(d + 2):
            R = torch.softmax(beta * (R @ A + A), dim=1)
            R = torch.maximum(R, A)
        p_end = float(R[0, d - 1])
        L.append('W2a spread d=%d p(0->%d)=%.3e (행 softmax가 경로 길이들에 질량 분산)' % (d, d - 1, p_end))

    dt = time.perf_counter() - t0
    L.append('W2a-SUMMARY chain_softmax=%s chain_and=%s diagnosis=row_softmax_mass_spreading wall=%.1fs'
             % ([round(exact(softmax_cell(chain(d), d + 2), true_closure(chain(d))), 3)
                 for d in (8, 16, 32, 64)],
                [round(exact(and_cell(chain(d), d + 2), true_closure(chain(d))), 3)
                 for d in (8, 16, 32, 64)], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/w2a.json').write_text(json.dumps({'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
