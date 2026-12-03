#!/usr/bin/env python3
"""0.0372 라벨-프리 규율: 외부 (x,y) 없이 연역 신호만으로 학습되는가.

A (오라클 BCE, 현행): 60 라벨로 soft closure BCE → 상위 2 노드
B (자기전개 S1): 라벨 0. 커널에게 "가상 차단 v"를 물어(대조적 절제) 영향력 벡터를 만들고
                 그로 노드를 순위화 → 상위 2
C (압축 S2): 라벨 0. 연산자 라이브러리 보유 정책(hop 배증)만으로 깊이·탐색노드 감소
게이트: B가 라벨 0으로 A와 동등하면 ③(상각 연역) 성립. 실패하면 신경 제안기 제거 결정.
"""
import json, math, random, sys, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from multiblock import dag, reach  # noqa: E402
from interval_state import identifiable_set  # noqa: E402
from ladder import soft_reach  # noqa: E402
from proof_lib import closure_d, search  # noqa: E402

LOG = ROOT / 'logs/labelfree.txt'


def oracle_bce(adj, n, obs, steps=120, lr=0.2):
    torch.manual_seed(0)
    z = torch.zeros(n, requires_grad=True)
    opt = torch.optim.Adam([z], lr=lr)
    for _ in range(steps):
        opt.zero_grad()
        p = torch.sigmoid(z)
        R = soft_reach(adj, n, p)
        loss = torch.tensor(0.0)
        for (a, b, y) in obs:
            loss = loss + torch.nn.functional.binary_cross_entropy(
                R[a, b].clamp(1e-4, 1 - 1e-4), torch.tensor(float(y)))
        (loss / len(obs)).backward(); opt.step()
    with torch.no_grad():
        p = torch.sigmoid(z)
    return set(torch.topk(p, 2).indices.tolist())


def kernel_contrastive(adj, n):
    """라벨 0: 커널 절제 대조. influence(v) = 차단 시 답이 바뀌는 쌍 수."""
    base = reach(adj, set(), n)
    infl = []
    for v in range(n):
        R = reach(adj, {v}, n)
        c = 0
        for a in range(n):
            c += bin(base[a] ^ R[a]).count('1')
        infl.append(c)
    return infl


def part_A(n, noise, seeds=3):
    ex = 0
    for seed in range(seeds):
        rng = random.Random(seed + (100 if noise else 0))
        adj = dag(n, rng); S = identifiable_set(adj, n, rng, 2)
        pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
        Rt = reach(adj, S, n)
        obs = []
        for (a, b) in rng.sample(pairs, 60):
            y = 1 if (Rt[a] >> b) & 1 else 0
            if noise and rng.random() < noise:
                y = 1 - y
            obs.append((a, b, y))
        ex += int(oracle_bce(adj, n, obs) == set(S))
    return ex


def part_B(n, seeds=3):
    ex = 0; rows = []
    for seed in range(seeds):
        rng = random.Random(seed)
        adj = dag(n, rng); S = identifiable_set(adj, n, rng, 2)
        infl = kernel_contrastive(adj, n)
        top = set(sorted(range(n), key=lambda v: -infl[v])[:2])
        ex += int(top == set(S))
        rows.append((sorted(S), sorted(top), sorted(infl, reverse=True)[:4]))
    return ex, rows


def part_C(n=64):
    adj = dag(n, random.Random(0))
    adjm = [0] * n
    for i in range(n):
        adjm[i] = adj[i]
    tasks = [2, 3, 4, 5, 6, 8]
    # 라이브러리 성장(hop 배증 보유)
    lib = {'U': (adjm, 1)}; c1 = [0]; solved1 = 0; depth1 = []
    for d in tasks:
        tgt = closure_d(adjm, n, d)
        r = search(tgt, lib, 3, c1)
        if r:
            solved1 += 1; depth1.append(r[1])
            if d in (2, 4, 8):
                lib[('L%d' % d,)] = (tgt, 1)
    c0 = [0]; solved0 = 0
    for d in tasks:
        tgt = closure_d(adjm, n, d)
        solved0 += int(search(tgt, {'U': (adjm, 1)}, 3, c0) is not None)
    return solved1, c1[0], solved0, c0[0], depth1


def main():
    L = []; t0 = time.perf_counter()
    n = 64
    for noise in (0.0, 0.05):
        exA = part_A(n, noise)
        L.append('LF A(oracleBCE) noise=%.2f exact=%d/3 labels=60' % (noise, exA))
    exB, rows = part_B(n)
    L.append('LF B(kernel-contrastive) exact=%d/3 labels=0' % exB)
    for r in rows:
        L.append('LF B detail S=%s top=%s infl_top4=%s' % r)
    s1, c1, s0, c0, dep = part_C(n)
    L.append('LF C(compression-only) labels=0 solved=%d/6 nodes=%d vs no_lib solved=%d nodes=%d depths=%s'
             % (s1, c1, s0, c0, dep))
    L.append('LF-SUMMARY wall=%.1fs' % (time.perf_counter() - t0))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/labelfree.json').write_text(json.dumps({'wall': time.perf_counter() - t0}, indent=1) + '\n')


if __name__ == '__main__':
    main()
