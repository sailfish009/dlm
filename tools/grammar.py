#!/usr/bin/env python3
"""0.0356 재귀 합성 문법 + 외피 선택 + 음성 대조.

프리미티브: 관계 집합의 원소(A, Aᵀ, R0, R1, ...) + U(자기) + G(중간 게이트)
표현식: atom | comp(e1,e2) | gate(e1,e2)  (깊이 <= 3)
외피: union (R←max(R,E)) / replace (R←E) — 과제별로 선택되지만 후보 공간에 포함
과제:
  T1 차단 폐포   (n=16, 차단 1개, T=5, union 기대: U∘G∘U)
  T2 정확 3-hop  (T=2에서 A^3, T=1에서 A^2, replace 기대: A∘U 또는 U∘A; U∘U는 overshoot)
  T3 비전이 R0∘R1 (T=1, replace 기대: R0∘R1; U∘U는 over-reach)
선택: 건전성(FP=0) + 완전성(FN=0) + 최소 T + 최소 크기. 손 목록 없이 동일 엔진.
"""
import hashlib, itertools, json, random, sys, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/grammar.txt'


def chain(n):
    A = torch.zeros(n, n)
    for i in range(n - 1):
        A[i, i + 1] = 1.0
    return A


def rand_rel(n, seed, p=0.3):
    g = torch.Generator().manual_seed(seed)
    R = torch.zeros(n, n)
    for i in range(n):
        for j in range(n):
            if i != j and torch.rand(1, generator=g).item() < p:
                R[i, j] = 1.0
    return R


def closure(A):
    C = A.clone()
    for _ in range(A.shape[0]):
        C = torch.maximum(C, (C @ A).clamp(max=1))
    return C


def guarded_closure(A, z, T):
    n = A.shape[0]
    p = torch.zeros(n); p[z] = 1.0
    R = A.clone()
    for _ in range(T):
        M = torch.min(torch.min(R.unsqueeze(2), R.unsqueeze(0)), (1 - p).view(1, n, 1)).amax(dim=1)
        R = torch.maximum(R, M)
    return R


def comp(X, Y):
    return torch.min(X.unsqueeze(2), Y.unsqueeze(0)).amax(dim=1)


def gate(X, Y, p):
    n = X.shape[0]
    return torch.min(torch.min(X.unsqueeze(2), Y.unsqueeze(0)), (1 - p).view(1, n, 1)).amax(dim=1)


def ev(e, env, p, U=None):
    if e[0] == 'atom':
        if e[1] == 'U' and U is not None:
            return U
        return env[e[1]]
    if e[0] == 'comp':
        return comp(ev(e[1], env, p, U), ev(e[2], env, p, U))
    return gate(ev(e[1], env, p, U), ev(e[2], env, p, U), p)


def size(e):
    return 1 if e[0] == 'atom' else 1 + size(e[1]) + size(e[2])


def canon(e):
    if e[0] == 'atom':
        return e[1]
    return '(%s %s %s)' % (e[0], canon(e[1]), canon(e[2]))


def enumerate_exprs(prims, max_depth=3, cap=4000):
    exprs = [('atom', x) for x in prims]
    by_size = {1: list(exprs)}
    for total in range(2, max_depth + 1):
        new = []
        for a in exprs:
            for b in exprs:
                if size(a) + size(b) + 1 != total:
                    continue
                new.append(('comp', a, b))
                new.append(('gate', a, b))
                if len(new) > cap:
                    break
            if len(new) > cap:
                break
        exprs.extend(new)
    return exprs


def run(e, shell, T, env, p, base):
    R = base.clone()
    for _ in range(T):
        E = ev(e, env, p, U=R).clamp(max=1)
        R = torch.maximum(R, E) if shell == 'union' else E
    return (R > 0.5).float()


def score(pred, target):
    fp = int((pred.gt(target)).sum())
    fn = int((target.gt(pred)).sum())
    return fp, fn


def select(exprs, shells, T, env, p, base, target, extra_checks=()):
    hits = []
    for e in exprs:
        for shell in shells:
            pred = run(e, shell, T, env, p, base)
            fp, fn = score(pred, target)
            if fp or fn:
                continue
            ok = True
            for (T2, tgt2) in extra_checks:
                if not torch.equal(run(e, shell, T2, env, p, base), tgt2):
                    ok = False; break
            if ok:
                hits.append((size(e), canon(e), shell))
    hits.sort()
    return hits


def main():
    L = []
    t0 = time.perf_counter()
    torch.manual_seed(0)

    # ---- 후보 생성 + 의미 동치 압축 ----
    prims = ('A', 'At', 'U', 'R0', 'R1')
    exprs = enumerate_exprs(prims, 3)
    probe_env = {'A': chain(6), 'At': chain(6).t(), 'U': chain(6),
                 'R0': rand_rel(6, 1), 'R1': rand_rel(6, 2)}
    probe_p = torch.zeros(6)
    seen = {}
    for e in exprs:
        out = (ev(e, probe_env, probe_p) > 0.5).float()
        h = hashlib.sha256(out.numpy().tobytes()).hexdigest()[:16]
        seen.setdefault(h, canon(e))
    L.append('GRAMMAR exprs=%d semantic_classes=%d' % (len(exprs), len(seen)))

    envs = {
        1: {'A': chain(16), 'At': chain(16).t(), 'U': chain(16),
            'R0': rand_rel(16, 1), 'R1': rand_rel(16, 2)},
        2: {'A': chain(16), 'At': chain(16).t(), 'U': chain(16),
            'R0': rand_rel(16, 1), 'R1': rand_rel(16, 2)},
        3: {'A': chain(16), 'At': chain(16).t(), 'U': chain(16),
            'R0': rand_rel(16, 1), 'R1': rand_rel(16, 2)},
    }
    p0 = torch.zeros(16)

    # T1 차단 폐포
    A16 = envs[1]['A']
    tgt1 = guarded_closure(A16, 9, 5)
    p1 = torch.zeros(16); p1[9] = 1.0
    hits1 = select(exprs, ('union', 'replace'), 5, envs[1], p1, A16, tgt1)
    L.append('GRAMMAR T1 blocked_closure hits=%d first=%s'
             % (len(hits1), hits1[0] if hits1 else None))
    assert hits1, 'no T1 hit'
    assert 'gate' in hits1[0][1], hits1[0]

    # T2 정확 3-hop: T=2에서 A^3, T=1에서 A^2 (replace만)
    A2 = comp(A16, A16)
    A3 = comp(A2, A16)
    hits2 = select(exprs, ('union', 'replace'), 2, envs[1], p0, A16, A3, extra_checks=((1, A2),))
    rej_uu = not any('(comp U U)' in h[1] for h in hits2)
    L.append('GRAMMAR T2 exact3 hits=%s UoU_rejected=%d shells=%s'
             % ([h[1] for h in hits2[:5]], int(rej_uu), sorted({h[2] for h in hits2})))
    assert rej_uu

    # T3 비전이 R0∘R1 (T=1, replace)
    tgt3 = comp(envs[3]['R0'], envs[3]['R1'])
    hits3 = select(exprs, ('union', 'replace'), 1, envs[3], p0, envs[3]['R0'], tgt3)
    rej_uu3 = not any('(comp U U)' in h[1] for h in hits3)
    L.append('GRAMMAR T3 nontransitive hits=%s UoU_rejected=%d shells=%s'
             % ([h[1] for h in hits3[:5]], int(rej_uu3), sorted({h[2] for h in hits3})))
    assert rej_uu3
    assert {h[2] for h in hits3} == {'replace'}, 'union should be rejected on T3'
    assert {h[2] for h in hits1} == {'union'}, 'replace should be rejected on T1'

    dt = time.perf_counter() - t0
    L.append('GRAMMAR-SUMMARY exprs=%d classes=%d T1=%s T2=%s T3=%s wall=%.1fs'
             % (len(exprs), len(seen), hits1[0][1] if hits1 else None,
                hits2[0][1] if hits2 else None, hits3[0][1] if hits3 else None, dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/grammar.json').write_text(json.dumps(
        {'exprs': len(exprs), 'classes': len(seen), 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
