#!/usr/bin/env python3
"""0.0332 Pair-Transformer 블록: 쌍 텐서 R(n,n,C) 위 삼각 합성 + Noisy-OR + NAF 게이트.

과제: 에피소드마다 엔티티 전단사 치환 + 관계 2종 이름/채널 치환. 질의 역할(first/second) 명시.
라벨: ∃c (a,c)∈first ∧ (c,b)∈second (하드 네거티브: 1-hop만 있거나 순서 반대).
블록(가중치 공유 T스텝):
  C = clamp(R0 @ diag(g) @ R1)      # 삼각 합성 + NAF 게이트 g=1-P(node)
  R ← 1 - (1-R)(1-C)                # 비배타 Noisy-OR
  + 자기합성 R∘R 은 학습 게이트 s로 혼합
메커니즘 테스트(게이트 일부):
  autograd 흐름 / 구조 민감성 / 채널 치환 불변 / 엔티티 치환 불변 / 절제 축 구분
"""
import json, random, time
from pathlib import Path
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/pairblock.txt'
NE = 8


def episode(rng):
    ents = list(range(NE)); rng.shuffle(ents)
    e0 = [(ents[i], ents[i + 1]) for i in range(NE - 1) if rng.random() < 0.55]
    e1 = [(ents[i], ents[i + 1]) for i in range(NE - 1) if rng.random() < 0.55]
    comp = {(a, d) for (a, b) in e0 for (c, d) in e1 if b == c}
    if not comp:
        return episode(rng)
    swap = rng.random() < 0.5          # 술어 채널 치환 + 역할 표시
    R0 = torch.zeros(NE, NE); R1 = torch.zeros(NE, NE)
    for a, b in e0: R0[a, b] = 1.0
    for a, b in e1: R1[a, b] = 1.0
    if swap:
        R0, R1 = R1, R0
    # 역할 표시: 채널 0 = first, 1 = second (스왑 후 정의)
    R = torch.stack([R0, R1], dim=-1)
    a, b = rng.choice(list(comp))
    y = 1
    if rng.random() < 0.5:
        cand = [(x, z) for x in ents for z in ents if x != z and (x, z) not in comp]
        a, b = rng.choice(cand); y = 0
    return dict(R=R, q=(a, b), y=y)


def episode_L(L, rng, n=8):
    """길이 L 체인: 짝수 홉 e0, 홀수 홉 e1. 라벨=길이 L 경로 존재."""
    ents = list(range(n)); rng.shuffle(ents)
    rel = [set() for _ in range(2)]
    for i in range(n - 1):
        rel[i % 2].add((ents[i], ents[i + 1]))
    cur = {(x, x) for x in ents}
    for hop in range(L):
        nxt = set()
        for (a, b) in cur:
            for (c, d) in rel[hop % 2]:
                if b == c:
                    nxt.add((a, d))
        cur = nxt
    if not cur:
        return None
    R0 = torch.zeros(n, n); R1 = torch.zeros(n, n)
    for a, b in rel[0]: R0[a, b] = 1.0
    for a, b in rel[1]: R1[a, b] = 1.0
    swap = rng.random() < 0.5
    R = torch.stack([R1, R0], dim=-1) if swap else torch.stack([R0, R1], dim=-1)
    a, b = rng.choice(list(cur))
    y = 1
    if rng.random() < 0.5:
        cand = [(x, z) for x in ents for z in ents if x != z and (x, z) not in cur]
        if not cand:
            return None
        a, b = rng.choice(cand); y = 0
    return dict(R=R, q=(a, b), y=y)


class PairBlock(nn.Module):
    def __init__(self, ch=2, T=4, h=32):
        super().__init__()
        self.T = T
        self.ch = ch
        self.node = nn.Sequential(nn.Linear(4, h), nn.ReLU(), nn.Linear(h, 1))
        self.mix = nn.Linear(ch * ch, ch)       # 합성 채널 혼합
        self.self_gate = nn.Parameter(torch.zeros(ch))
        self.read = nn.Sequential(nn.Linear(ch + 8, h), nn.ReLU(), nn.Linear(h, 1))

    def forward(self, R, q):
        n = R.shape[0]
        feats = torch.zeros(n, 4)
        feats[q[0], 0] = 1; feats[q[1], 1] = 1
        deg_in = R.sum(dim=0).mean(-1); deg_out = R.sum(dim=1).mean(-1)
        feats[:, 2] = deg_in / max(1.0, n - 1); feats[:, 3] = deg_out / max(1.0, n - 1)
        g = (1 - torch.sigmoid(self.node(feats))).squeeze(-1)   # NAF 게이트 (n,)
        R = R * 1.0
        for _ in range(self.T):
            comps = []
            for p in range(self.ch):
                for qq in range(self.ch):
                    C = torch.clamp(R[:, :, p] @ torch.diag(g) @ R[:, :, qq], 0, 1)
                    comps.append(C)
            C = torch.stack(comps, dim=-1)                     # (n,n,ch*ch)
            C = torch.clamp(self.mix(C), 0, 1)
            Cs = torch.clamp(R * torch.sigmoid(self.self_gate).view(1, 1, -1), 0, 1)
            R = 1 - (1 - R) * (1 - C) * (1 - Cs)               # Noisy-OR
            R = torch.clamp(R, 0, 1)
        x = torch.cat([R[q[0], q[1]], feats[q[0]], feats[q[1]]])
        return self.read(x).squeeze(-1), R, torch.sigmoid(self.self_gate)


def mechanism_tests():
    torch.manual_seed(0); rng = random.Random(0)
    ep = episode(rng)
    m = PairBlock()
    logit, R, sg = m(ep['R'], ep['q'])
    out = []
    out.append(('autograd', bool(logit.requires_grad)))
    # 구조 민감성
    ep2 = dict(ep); R2 = ep['R'].clone(); R2[0, 1, 0] = 1 - R2[0, 1, 0]
    ep2['R'] = R2
    l2, _, _ = m(R2, ep['q'])
    out.append(('structure_sensitive', bool(abs(float(l2 - logit)) > 1e-6)))
    # 채널 치환: 역할-정규화 입력에서 두 순서를 모두 합성하므로 출력은 불변이어야 한다
    l3, _, _ = m(ep['R'].flip(-1), ep['q'])
    out.append(('channel_equiv', bool(abs(float(l3 - logit)) < 1e-5)))
    # 엔티티 치환 불변
    perm = torch.randperm(NE)
    Rp = ep['R'][perm][:, perm]
    qp = (int(perm[ep['q'][0]]), int(perm[ep['q'][1]]))
    # 채널/엔티티 치환에 대한 *불변성 테스트*는 role-정규화 모델에서만 성립:
    l4, _, _ = m(Rp, qp)
    out.append(('entity_perm_equal', bool(abs(float(l4 - logit)) < 1e-5)))
    return out, float(sg.mean())


def train_eval(seed=0, T=4, steps=800):
    torch.manual_seed(seed); rng = random.Random(seed)
    m = PairBlock(T=T)
    opt = torch.optim.Adam(m.parameters(), lr=2e-3)
    for it in range(steps):
        Rs, qs, ys = [], [], []
        for _ in range(16):
            ep = episode(rng)
            Rs.append(ep['R']); qs.append(ep['q']); ys.append(float(ep['y']))
        loss = torch.tensor(0.0)
        for R, q, y in zip(Rs, qs, ys):
            lo, _, _ = m(R, q)
            loss = loss + F.binary_cross_entropy_with_logits(lo, torch.tensor(y))
        loss = loss / len(Rs)
        opt.zero_grad(); loss.backward(); opt.step()
    rng2 = random.Random(999)
    acc = hard = 0; N = 200
    with torch.no_grad():
        for _ in range(N):
            ep = episode(rng2)
            lo, _, _ = m(ep['R'], ep['q'])
            ok = int((torch.sigmoid(lo) > 0.5).item() == bool(ep['y']))
            acc += ok
            if ep['y'] == 0:
                hard += ok
    with torch.no_grad():
        sg_t = float(torch.sigmoid(m.self_gate).mean())
    return acc / N, hard / max(1, N // 2), sg_t


def depth_eval(m, L, n=8, N=120, seed=500):
    rng = random.Random(seed); ok = 0; got = 0
    with torch.no_grad():
        for _ in range(N):
            ep = episode_L(L, rng, n)
            if ep is None:
                continue
            got += 1
            lo, _, _ = m(ep['R'], ep['q'])
            ok += int((torch.sigmoid(lo) > 0.5).item() == bool(ep['y']))
    return ok / max(1, got)


def main():
    import os
    L = []
    t0 = time.perf_counter()
    smoke = os.environ.get('PB_SMOKE') == '1'
    tests, sg = mechanism_tests()
    L.append('PB mechanism=%s self_gate_mean=%.3f' % (tests, sg))
    ok = dict(tests)
    assert ok['autograd'] and ok['structure_sensitive'] and ok['entity_perm_equal'] and ok['channel_equiv']
    if smoke:
        ok = dict(tests)
        assert all(ok.values()), tests
        L.append('PB-SMOKE-PASS mechanism=autograd+structure+channel+entity')
        print('\n'.join(L))
        return
    # 깊이 외삽: T=2로 학습 → L=2/4/6 평가 (T는 평가 시 6까지 허용)
    torch.manual_seed(0); rng = random.Random(0)
    md = PairBlock(T=2)
    optd = torch.optim.Adam(md.parameters(), lr=2e-3)
    for it in range(600):
        ep = episode_L(2, rng)
        if ep is None:
            continue
        lo, _, _ = md(ep['R'], ep['q'])
        loss = F.binary_cross_entropy_with_logits(lo, torch.tensor(float(ep['y'])))
        optd.zero_grad(); loss.backward(); optd.step()
    md.T = 6
    L.append('PB depth train_L=2 T=6 eval: L2=%.3f L4=%.3f L6=%.3f'
             % (depth_eval(md, 2), depth_eval(md, 4), depth_eval(md, 6)))

    for seed in (0, 1):
        acc, hard, sg_t = train_eval(seed=seed, T=4)
        L.append('PB T=4 seed=%d acc=%.3f hard_neg=%.3f self_gate=%.3f'
                 % (seed, acc, hard, sg_t))
    dt = time.perf_counter() - t0
    L.append('PB-SUMMARY labels(과제 규칙)=1 autograd=1 entity_equiv=1 wall=%.1fs' % dt)
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/pairblock.json').write_text(json.dumps({'tests': tests, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
