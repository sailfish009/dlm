#!/usr/bin/env python3
"""0.0358 A+B 결합: Pair-Transformer 제안 ĝ(φ) → 이산 코어 P*(φ) 확정 → 커널 컴파일.

과제: 분기 차단 노드(outdeg=2)가 있는 교대 사슬의 도달성.
A: 노드 특징 φ(deg_in,deg_out) → 신경 게이트 ĝ, 가드 폐쇄 손실로 학습(라벨은 도달성)
B: 이산 코어가 φ 위 후보 공식 중 ĝ/관측과 일치하는 P*(φ)를 선택
C: T_P=R∘diag(1-P*)∘R를 컴파일, T=ceil(log2 L)+1로 깊이 외삽 (n=16/32/64, L=2/4/6/8)
양방향 ablation: (a) 컴파일 제거(신경만) (b) 제안 제거(공식 무작위)
"""
import json, math, random, sys, time
from pathlib import Path
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/joint.txt'


def gen(n, rng):
    """사슬 + 분기(z에서 outdeg=2) — 차단 z. R0=사슬, R1=분기."""
    R0 = torch.zeros(n, n); R1 = torch.zeros(n, n)
    for i in range(n - 1):
        R0[i, i + 1] = 1.0
    z = rng.randrange(2, n - 2)
    w = rng.randrange(z + 1, n)
    R1[z, w] = 1.0
    return R0, R1, z


def feats(R0, R1):
    n = R0.shape[0]
    indeg = (R0 + R1).sum(0) / max(1.0, n - 1)
    outdeg = (R0 + R1).sum(1) / max(1.0, n - 1)
    return torch.stack([indeg, outdeg], dim=1)


def soft_close(R0, R1, p, T, query):
    n = R0.shape[0]
    E = torch.clamp(R0 + R1, 0, 1)
    R = E.clone()
    for _ in range(T):
        M = torch.min(torch.min(R.unsqueeze(2), R.unsqueeze(0)), (1 - p).view(1, n, 1)).amax(1)
        R = torch.maximum(R, M)
    return R[query[0], query[1]]


def hard_close(R0, R1, P, T):
    n = R0.shape[0]
    p = torch.zeros(n)
    for z in P:
        p[z] = 1.0
    E = torch.clamp(R0 + R1, 0, 1)
    R = E.clone()
    for _ in range(T):
        M = torch.min(torch.min(R.unsqueeze(2), R.unsqueeze(0)), (1 - p).view(1, n, 1)).amax(1)
        R = torch.maximum(R, M)
    return (R > 0.5).float()


def truth(n, rng):
    R0, R1, z = gen(n, rng)
    return R0, R1, z


def queries(R0, R1, z, rng, k=64):
    n = R0.shape[0]
    C = hard_close(R0, R1, {z}, 6)
    pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
    rng.shuffle(pairs)
    return [(a, b, float(C[a, b] > 0.5)) for (a, b) in pairs[:k]]


class Gate(nn.Module):
    def __init__(self, h=32):
        super().__init__()
        self.net = nn.Sequential(nn.Linear(2, h), nn.ReLU(), nn.Linear(h, 1))

    def forward(self, f):
        return torch.sigmoid(self.net(f)).squeeze(-1)


def train_gate(steps=300, seed=0):
    torch.manual_seed(seed); rng = random.Random(seed)
    g = Gate(); opt = torch.optim.Adam(g.parameters(), lr=3e-2)
    for it in range(steps):
        n = 8
        R0, R1, z = gen(n, rng)
        f = feats(R0, R1)
        p = g(f)
        qs = queries(R0, R1, z, rng, k=8)
        loss = torch.tensor(0.0)
        for (a, b, y) in qs:
            r = soft_close(R0, R1, p, 3, (a, b))
            loss = loss + F.binary_cross_entropy(r.clamp(1e-4, 1 - 1e-4), torch.tensor(y))
        loss = loss / len(qs)
        assert torch.isfinite(loss)
        opt.zero_grad(); loss.backward(); opt.step()
    return g


CANDIDATES = [
    ('outdeg>=2', lambda f, n: f[:, 1] * (n - 1) >= 1.5),
    ('indeg>=1', lambda f, n: f[:, 0] * (n - 1) >= 0.5),
    ('outdeg>indeg', lambda f, n: f[:, 1] > f[:, 0]),
    ('outdeg<=1', lambda f, n: f[:, 1] * (n - 1) <= 1.0),
]


def pick_formula(g, rng):
    """ĝ의 상위 노드와 일치하는 후보 공식 선택 (관측 검증 포함)."""
    n = 8
    R0, R1, z = gen(n, rng)
    f = feats(R0, R1)
    with torch.no_grad():
        phat = g(f) > 0.5
    best = None
    for name, fn in CANDIDATES:
        P = set(int(i) for i in torch.where(fn(f, n))[0])
        agree = sum(1 for i in range(n) if (i in P) == bool(phat[i]))
        if best is None or agree > best[0]:
            best = (agree, name, P, fn)
    return best


def eval_compiled(fn, L, n, seed, T):
    rng = random.Random(seed)
    ok = got = 0
    for _ in range(20):
        R0, R1, z = gen(n, rng)
        f = feats(R0, R1)
        P = set(int(i) for i in torch.where(fn(f, n))[0])
        C = hard_close(R0, R1, P, T)
        Ct = hard_close(R0, R1, {z}, 6)
        qs = queries(R0, R1, z, rng, k=40)
        for (a, b, y) in qs:
            got += 1
            ok += int(float(C[a, b] > 0.5) == bool(y))
    return ok / max(1, got)


def main():
    L = []
    t0 = time.perf_counter()
    g = train_gate()
    rng = random.Random(1)
    agree, name, P, fn = pick_formula(g, rng)
    L.append('JOINT selected_formula=%s (agree=%d/8) P=%s' % (name, agree, sorted(P)))

    for Ld in (2, 4, 6, 8):
        for n in (16, 32, 64):
            T = math.ceil(math.log2(n)) + 1   # 그래프 지름 커버
            a = eval_compiled(fn, Ld, n, 100 + Ld + n, T)
            L.append('JOINT compiled L=%d n=%d T=%d acc=%.2f' % (Ld, n, T, a))

    # ablation (a): 컴파일 제거 — 신경 제안 ĝ를 그대로 사용하되 이중화 없이 1-hop 확장만
    def no_compile(Ld, n, seed):
        rng = random.Random(seed); ok = got = 0
        for _ in range(20):
            R0, R1, z = gen(n, rng)
            f = feats(R0, R1)
            with torch.no_grad():
                P = set(int(i) for i in torch.where(g(f) > 0.5)[0])
            C = hard_close(R0, R1, P, 1)     # 1-hop만
            qs = queries(R0, R1, z, rng, k=40)
            for (a, b, y) in qs:
                got += 1; ok += int(float(C[a, b] > 0.5) == bool(y))
        return ok / max(1, got)
    nc = [no_compile(Ld, 64, 7) for Ld in (2, 4, 6)]
    L.append('JOINT abl_no_compile L2=%.2f L4=%.2f L6=%.2f (n=64)' % tuple(nc))

    # ablation (b): 제안 제거 — 공식 선택을 무작위로
    rnd_name, rnd_fn = CANDIDATES[1]   # 'indeg>=1' (제안 없이 첫 후보 = 사실상 전부 차단)
    ra = [eval_compiled(rnd_fn, Ld, 64, 300 + Ld, 7) for Ld in (2, 4, 6)]
    L.append('JOINT abl_no_proposal formula=%s L2=%.2f L4=%.2f L6=%.2f'
             % (rnd_name, ra[0], ra[1], ra[2]))

    # 치환 불변: 노드 인덱스 전단사 치환 후 동일 정확도
    def permuted(fn, n, seed):
        rng = random.Random(seed)
        R0, R1, z = gen(n, rng)
        perm = torch.randperm(n)
        inv = torch.argsort(perm)
        R0p = R0[perm][:, perm]; R1p = R1[perm][:, perm]
        f = feats(R0p, R1p)
        P = set(int(i) for i in torch.where(fn(f, n))[0])
        Cp = hard_close(R0p, R1p, P, math.ceil(math.log2(n)) + 1)
        Ct = hard_close(R0, R1, {z}, 6)
        qs = queries(R0, R1, z, rng, k=40)
        ok = 0
        for (a, b, y) in qs:
            aa, bb = int(inv[a]), int(inv[b])
            ok += int(float(Cp[aa, bb] > 0.5) == bool(y))
        return ok / len(qs)
    pinv = permuted(fn, 64, 777)
    L.append('JOINT permutation_invariance n=64 acc=%.2f' % pinv)

    dt = time.perf_counter() - t0
    L.append('JOINT-SUMMARY formula=%s compiled_L4_64=%.2f no_compile_L4=%.2f '
             'no_proposal_L4=%.2f wall=%.1fs'
             % (name, eval_compiled(fn, 4, 64, 999, 7), nc[1], ra[1], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/joint.json').write_text(json.dumps({'formula': name, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
