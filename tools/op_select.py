#!/usr/bin/env python3
"""0.0353 넓은 연산자 공간(9후보)에서 이산 선택: 건전성 필터 + 깊이 압축.

후보 (X,Y) ∈ {A, Aᵀ, U}²: R_{t+1} = max(R, A, max_j min(X[i,j], Y[j,k]))
1) 건전성: 클린 전방 사슬에서 (a) R ⊆ 참 폐포(허위 경로 없음), (b) 후방 쌍(i>j) 없음.
2) 깊이: n=16/32/64에서 정확 폐포 도달 최소 T (cap 12).
선택: 건전 후보 중 최소 T (동률 시 단순도). 연속 혼합 없음.
"""
import json, sys, time
from pathlib import Path
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/op_select.txt'


def chain(n):
    A = torch.zeros(n, n)
    for i in range(n - 1):
        A[i, i + 1] = 1.0
    return A


def mn(X, Y):
    return torch.min(X.unsqueeze(2), Y.unsqueeze(0)).amax(dim=1)


def closure(n):
    C = chain(n)
    for _ in range(n):
        C = torch.maximum(C, (C @ chain(n)).clamp(max=1))
    return C


CANDS = [(i, j) for i in range(3) for j in range(3)]
NAME = {0: 'A', 1: 'At', 2: 'U'}


def rollout(A, cand, T):
    n = A.shape[0]
    R = A.clone()
    for _ in range(T):
        base = torch.stack([A, A.t(), R])
        R = torch.maximum(torch.maximum(R, A),
                          mn(base[cand[0]], base[cand[1]]).clamp(max=1))
    return R


def sound(A, cand, T):
    R = rollout(A, cand, T)
    n = A.shape[0]
    C = closure(n)
    if (R > 0.5).float().gt(C).any():          # 허위 경로
        return False, 'false_positive'
    if any(R[i, j] > 0.5 for i in range(n) for j in range(i)):
        return False, 'backward'
    return True, 'ok'


def min_T(A, cand, cap=12):
    C = closure(A.shape[0])
    for T in range(1, cap + 1):
        if torch.equal((rollout(A, cand, T) > 0.5).float(), C):
            return T
    return None


def main():
    L = []
    t0 = time.perf_counter()
    ns = (16, 32, 64)
    rows = []
    for cand in CANDS:
        reasons = []
        ok = True
        for n in ns:
            s, why = sound(chain(n), cand, T=3)
            if not s:
                ok = False; reasons.append('%s@n%d' % (why, n))
        Ts = [min_T(chain(n), cand) for n in ns] if ok else None
        rows.append((cand, ok, reasons, Ts))
        L.append('OPSEL %s∘%s sound=%d %s T=%s'
                 % (NAME[cand[0]], NAME[cand[1]], int(ok), reasons or '-', Ts))
    sound_rows = [r for r in rows if r[1] and r[3] and all(t is not None for t in r[3])]
    # 선택: 최소 T 합, 동률 시 후보 순서
    best = min(sound_rows, key=lambda r: (sum(r[3]), r[0])) if sound_rows else None
    L.append('OPSEL selected=%s∘%s T=%s (sound=%d/%d)'
             % (NAME[best[0][0]], NAME[best[0][1]], best[3], len(sound_rows), len(CANDS)) if best else 'OPSEL none')

    # 선택 연산자로 n=64 클린 정확도 + 차단 3분리 (기존 causal 함수 재사용)
    if best:
        from causal_loop import make_data, invent, acc, guarded_closure
        import random
        n, T = 64, 6
        A = chain(n); C = closure(n)
        R = rollout(A, best[0], T)
        L.append('OPSEL clean n=64 T=%d exact=%d' % (T, int(torch.equal((R > 0.5).float(), C))))
        rng = random.Random(0)
        G, Ua, E = [], [], []
        for g in range(3):
            Ag, blocked, obs, held, Cg = make_data(32, 5, rng)
            P, _ = invent(Ag, obs, 5, seed=g)
            p = torch.zeros(32)
            for z in P: p[z] = 1.0
            # 선택 연산자에 게이트 적용
            def groll(A, cand, T, p):
                R = A.clone()
                for _ in range(T):
                    base = torch.stack([A, A.t(), R])
                    M = torch.min(torch.min(base[cand[0]].unsqueeze(2), base[cand[1]].unsqueeze(0)),
                                  (1 - p).view(1, -1, 1)).amax(dim=1)
                    R = torch.maximum(torch.maximum(R, A), M.clamp(max=1))
                return R
            Rg = groll(Ag, best[0], 5, p)
            Ru = groll(Ag, best[0], 5, torch.zeros(32))
            Re = guarded_closure(Ag, torch.zeros(32), 5, edge_only=True)
            G.append(acc(Rg, held)); Ua.append(acc(Ru, held)); E.append(acc(Re, held))
        m = lambda xs: sum(xs) / len(xs)
        L.append('OPSEL blocked guarded=%.2f unguarded=%.2f edge=%.2f' % (m(G), m(Ua), m(E)))
    dt = time.perf_counter() - t0
    L.append('OPSEL-SUMMARY selected=%s∘%s sound=%d/9 wall=%.1fs'
             % (NAME[best[0][0]], NAME[best[0][1]], len(sound_rows), dt) if best else 'OPSEL-SUMMARY none')
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/op_select.json').write_text(json.dumps(
        {'rows': [[list(r[0]), r[1], r[2], r[3]] for r in rows],
         'selected': list(best[0]) if best else None, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
