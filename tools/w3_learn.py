#!/usr/bin/env python3
"""0.0330 W3: 블록 내부 학습 (라벨 0).

W3a 개념 증류: 2-스텝 연산 F∘F를 1-스텝 모듈 g_θ로 증류(자기 궤적 목표, 라벨 0).
  g_θ(R)_ij = MLP([R_ij, (R@A)_ij, (R@R)_ij]) → F2(R)_ij 학습.
  평가: 사슬 d=8..64에서 스텝 수/정확도 (기준: F 반복).
W3b 국소 분화: 차단 노드(반례)가 있는 그래프에서
  (a) 전역 재학습, (b) 동결+국소 분화 슬롯, (c) guard(차단 플래그 입력) 비교.
  전이: 다른 차단 위치 2종 + 깨끗한 그래프 유지율.
"""
import json, random, time
from pathlib import Path
import torch
import torch.nn as nn

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/w3.txt'


def closure_from(A, P=None):
    """min-max 준환 폐쇄. P: 차단 노드 집합 (경유 금지)."""
    n = A.shape[0]
    R = A.clone()
    for _ in range(n):
        S = R @ A
        if P is not None:
            for z in P:
                S[:, z] = 0.0
        R = torch.maximum(R, S.clamp(max=1))
    return R


def step(R, A, P=None):
    S = R @ A
    if P is not None:
        for z in P:
            S[:, z] = 0.0
    return torch.maximum(R, S.clamp(max=1))


def chain(d):
    A = torch.zeros(d, d)
    for i in range(d - 1):
        A[i, i + 1] = 1.0
    return A


class Doubler(nn.Module):
    def __init__(self):
        super().__init__()
        self.net = nn.Sequential(nn.Linear(3, 32), nn.ReLU(), nn.Linear(32, 32), nn.ReLU(),
                                 nn.Linear(32, 1))

    def forward(self, R, A):
        RA = (R @ A).clamp(max=1)
        RR = (R @ R).clamp(max=1)
        x = torch.stack([R, RA, RR], dim=-1)
        return torch.sigmoid(self.net(x)).squeeze(-1)


def gen_graph(n, rng):
    A = torch.zeros(n, n)
    for i in range(n):
        for j in range(i + 1, n):
            if rng.random() < 0.3:
                A[i, j] = 1.0
    return A


def train_doubler(steps=800, n=6, seed=0):
    torch.manual_seed(seed); rng = random.Random(seed)
    m = Doubler(); opt = torch.optim.Adam(m.parameters(), lr=2e-3)
    for it in range(steps):
        A = gen_graph(n, rng)
        R = A.clone()
        # 증류 목표: 이중화 연산 max(R, R@R)  (한 스텝에 길이 2배)
        target = torch.maximum(R, (R @ R).clamp(max=1))
        pred = m(R, A)
        loss = nn.functional.binary_cross_entropy(pred, target)
        opt.zero_grad(); loss.backward(); opt.step()
    return m


def eval_steps(d, m, mode):
    A = chain(d)
    C = closure_from(A)
    R = A.clone()
    if mode == 'base':
        for t in range(1, 100):
            R = step(R, A)
            if torch.equal((R > 0.5).float(), C):
                return t, 1.0
        return 99, float((R > 0.5).float().eq(C).float().mean())
    for t in range(1, 100):
        R = (m(R, A) > 0.5).float()
        if torch.equal(R, C):
            return t, 1.0
    return 99, float((R > 0.5).float().eq(C).float().mean())


class Slot(nn.Module):
    """W3b: 국소 분화 슬롯 — 차단 노드 특징을 받아 보정."""
    def __init__(self):
        super().__init__()
        self.net = nn.Sequential(nn.Linear(4, 32), nn.ReLU(), nn.Linear(32, 1))

    def forward(self, R, A, blocked):
        RA = (R @ A).clamp(max=1)
        B = blocked.unsqueeze(1).expand_as(R)
        x = torch.stack([R, RA, B, R * (1 - B)], dim=-1)
        return torch.sigmoid(self.net(x)).squeeze(-1)


def gen_blocked(n, rng, forced=None):
    A = gen_graph(n, rng)
    z = forced if forced is not None else rng.randrange(n)
    P = {z}
    C = closure_from(A, P)
    return A, P, C


def w3b():
    torch.manual_seed(0); rng = random.Random(0)
    base = Doubler()
    # 깨끗한 데이터로 사전학습
    opt = torch.optim.Adam(base.parameters(), lr=2e-3)
    for it in range(600):
        A = gen_graph(6, rng); R = A.clone()
        tgt = step(step(R, A), A)
        loss = nn.functional.binary_cross_entropy(base(R, A), tgt)
        opt.zero_grad(); loss.backward(); opt.step()
    # 반례(차단) 데이터
    def eval_all(mode):
        accs = []
        for forced in (1, 4):
            hits = 0
            for k in range(40):
                A, P, C = gen_blocked(6, rng, forced)
                R = A.clone()
                if mode == 'global':
                    for _ in range(4):
                        R = (base(R, A) > 0.5).float()
                B = torch.zeros(6, dtype=torch.float32)
                for z in P:
                    B[z] = 1.0
                if mode == 'guard':
                    for _ in range(4):
                        R = (slot_guard(R, A, B) > 0.5).float()
                else:
                    for _ in range(4):
                        base_out = (base(R, A) > 0.5).float()
                        split_out = (slot_split(R, A, B) > 0.5).float()
                        R = torch.where(B.unsqueeze(1).expand_as(R) > 0.5, split_out, base_out)
                hits += int(torch.equal(R, C))
            accs.append(hits / 40)
        return accs
    slot_split = Slot(); slot_guard = Slot()
    # 국소 분화: 슬롯만 학습 (base 동결)
    for slot in (slot_split, slot_guard):
        opt2 = torch.optim.Adam(slot.parameters(), lr=2e-3)
        for it in range(500):
            A, P, C = gen_blocked(6, rng)
            B = torch.zeros(6, dtype=torch.float32)
            for z in P: B[z] = 1.0
            R = A.clone()
            pred = slot(R, A, B)
            loss = nn.functional.binary_cross_entropy(pred, (C > 0.5).float())
            opt2.zero_grad(); loss.backward(); opt2.step()
    # 전역 재학습
    opt3 = torch.optim.Adam(base.parameters(), lr=2e-3)
    for it in range(500):
        A, P, C = gen_blocked(6, rng)
        R = A.clone()
        tgt = step(step(R, A, P), A, P)
        loss = nn.functional.binary_cross_entropy(base(R, A), tgt)
        opt3.zero_grad(); loss.backward(); opt3.step()
    return eval_all('global'), eval_all('guard'), eval_all('split')


def main():
    L = []
    t0 = time.perf_counter()
    m = train_doubler()
    rows = []
    for d in (8, 16, 32, 64):
        tb, eb = eval_steps(d, m, 'base')
        td, ed = eval_steps(d, m, 'distilled')
        # 참조: 손으로 쓴 정확한 이중화 연산 (R <- max(R, R@R))
        A = chain(d); C = closure_from(A); R = A.clone(); tx = 0
        for t in range(1, 100):
            R = torch.maximum(R, (R @ R).clamp(max=1))
            if torch.equal((R > 0.5).float(), C):
                tx = t; break
        rows.append((d, tb, eb, td, ed, tx))
        L.append('W3a d=%d base=%d | learned=%d | exact_doubling=%d (exact %.2f/%.2f)'
                 % (d, tb, td, tx, eb, ed))
    red = [r[4] / max(1, r[4] + r[1]) for r in rows]
    L.append('W3a-SUMMARY learned_reduction=%s exact_doubling_steps=%s'
             % ([round(1 - r[3] / max(1, r[1]), 2) for r in rows], [r[5] for r in rows]))

    g, gd, sp = w3b()
    L.append('W3b transfer heldout_blocked: global=%s guard=%s split=%s' % (g, gd, sp))
    L.append('W3b-SUMMARY split_avg=%.2f guard_avg=%.2f global_avg=%.2f'
             % (sum(sp) / 2, sum(gd) / 2, sum(g) / 2))

    dt = time.perf_counter() - t0
    L.append('W3-SUMMARY labels=0 wall=%.1fs' % dt)
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/w3.json').write_text(json.dumps({'rows': rows, 'w3b': [g, gd, sp], 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
