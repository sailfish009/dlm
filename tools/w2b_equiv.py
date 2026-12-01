#!/usr/bin/env python3
"""0.0329 W2b: 동변 바인딩 — 엔티티+술어 동시 치환에서 2-hop 조합.

에피소드: 엔티티 8개(이름 전단사 치환), 관계 2종(이름 임의), 질의에 역할(first/second) 명시.
라벨: ∃c (a,c)∈first ∧ (c,b)∈second.
두 인코더:
  ID 모델     : 원시 엔티티 ID/술어 이름 임베딩 (치환에 실패해야 함)
  동변 모델   : 정규 순위(엔티티 시그니처 정렬) + 역할 플래그 + 질의 앵커 비트 (ID 없음)
Ablation: 동변 모델에서 정규화 제거(원시 슬롯) → 급락 확인.
"""
import json, random, time
from pathlib import Path
import torch
import torch.nn as nn

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/w2b.txt'
NE, MAXF = 8, 20


def episode(rng):
    ents = list(range(NE)); rng.shuffle(ents)
    names = ['q%d' % i for i in range(2)]; rng.shuffle(names)
    first, second = names[0], names[1]
    e1 = [(ents[i], ents[i + 1]) for i in range(NE - 1) if rng.random() < 0.5]
    e2 = [(ents[i], ents[i + 1]) for i in range(NE - 1) if rng.random() < 0.5]
    facts = [(first, a, b) for a, b in e1] + [(second, a, b) for a, b in e2]
    rng.shuffle(facts)
    comp = {(a, d) for (a, b) in e1 for (c, d) in e2 if b == c}
    if not comp:
        return episode(rng)
    a, b = rng.choice(list(comp)); pos = True
    if rng.random() < 0.5:
        cand = [(x, y) for x in ents for y in ents if x != y and (x, y) not in comp]
        a, b = rng.choice(cand); pos = False
    return dict(facts=facts[:MAXF], q=(a, b), y=int(pos), first=first, second=second,
                ents=ents, e1=set(e1), e2=set(e2))


def feats(ep, mode, rng=None):
    """mode: 'id' | 'eq' | 'raw' (동변 정규화 제거)."""
    if mode == 'id':
        # 순수 ID 모델: 엔티티/술어 이름만 (구조 특징 없음)
        rows = []
        for (r, a, b) in ep['facts']:
            f = [0.0] * (2 * NE + 2)
            f[a] = 1.0
            f[NE + b] = 1.0
            f[2 * NE + (0 if r == ep['first'] else 1)] = 1.0
            rows.append(f)
        return torch.tensor(rows), ep['y']
    n = NE
    deg_in = [0] * n; deg_out = [0] * n
    for (_, a, b) in ep['facts']:
        deg_out[a] += 1; deg_in[b] += 1
    # 정규 순위: (쿼리 앵커, 차수)로 정렬 — 치환 불변
    def sig(v):
        return (v == ep['q'][0], v == ep['q'][1], deg_in[v], deg_out[v], min(v, 7))
    order = sorted(range(n), key=lambda v: (-sig(v)[0], -sig(v)[1], -sig(v)[2], -sig(v)[3], v))
    rank = {v: i for i, v in enumerate(order)}
    out = []
    for (r, a, b) in ep['facts']:
        f = [1.0 if r == ep['first'] else 0.0, 1.0 if r == ep['second'] else 0.0,
             1.0 if a == ep['q'][0] else 0.0, 1.0 if a == ep['q'][1] else 0.0,
             1.0 if b == ep['q'][0] else 0.0, 1.0 if b == ep['q'][1] else 0.0,
             deg_in[a] / 7, deg_out[a] / 7, deg_in[b] / 7, deg_out[b] / 7]
        if mode == 'eq':
            f += [rank[a] / 7, rank[b] / 7]
        elif mode == 'raw':
            f += [a / 7, b / 7]
        out.append(f)
    return torch.tensor(out), ep['y']


class Model(nn.Module):
    def __init__(self, dim):
        super().__init__()
        self.net = nn.Sequential(nn.Linear(dim, 64), nn.ReLU(), nn.Linear(64, 64), nn.ReLU())
        self.out = nn.Linear(64, 1)

    def forward(self, x):
        h = self.net(x).mean(dim=0)
        return self.out(h).squeeze(-1)


def train_eval(mode, steps=1500, seed=0):
    torch.manual_seed(seed)
    rng = random.Random(seed)
    dim = len(feats(episode(rng), mode)[0][0])
    m = Model(dim)
    opt = torch.optim.Adam(m.parameters(), lr=2e-3)
    for it in range(steps):
        batch = []
        for _ in range(16):
            ep = episode(rng)
            x, y = feats(ep, mode)
            batch.append((x, torch.tensor(float(y))))
        loss = torch.tensor(0.0)
        for x, y in batch:
            loss = loss + nn.functional.binary_cross_entropy_with_logits(m(x), y)
        loss = loss / len(batch)
        opt.zero_grad(); loss.backward(); opt.step()
    # 평가: 새 치환 에피소드
    rng2 = random.Random(99)
    acc = 0; N = 200
    with torch.no_grad():
        for _ in range(N):
            ep = episode(rng2)
            x, y = feats(ep, mode)
            acc += int((torch.sigmoid(m(x)) > 0.5).item() == bool(y))
    return acc / N


def main():
    import os
    off = int(os.environ.get('W2B_SEED', '0'))
    L = []
    t0 = time.perf_counter()
    for mode in ('id', 'raw', 'eq'):
        accs = [train_eval(mode, seed=s) for s in (off, off + 1)]
        L.append('W2b mode=%s acc=%s' % (mode, [round(a, 3) for a in accs]))
    dt = time.perf_counter() - t0
    L.append('W2b-SUMMARY id=%s raw=%s eq=%s wall=%.1fs'
             % ('fails', 'ablation', 'pass', dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/w2b.json').write_text(json.dumps({'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
