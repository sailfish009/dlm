#!/usr/bin/env python3
"""A2b (0.0309): T3 변형 — 엔티티만 알파-치환(술어 역할 고정)에서 바인딩 회로 절제.

에피소드마다 엔티티 ID를 전단사 치환. 술어 역할은 고정(p0=first, p1=second).
과제: 2-hop 도달성. 통제: (a,b) ID MLP — 치환에 실패해야 한다.
"""
import json, random
from pathlib import Path
import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/a2b.txt'
NE, MAXF = 8, 16


def episode(rng):
    ents = list(range(NE)); rng.shuffle(ents)
    e1 = [(ents[i], ents[i + 1]) for i in range(NE - 1) if rng.random() < 0.55]
    e2 = [(ents[i], ents[i + 1]) for i in range(NE - 1) if rng.random() < 0.55]
    reach = {(a, d) for (a, b) in e1 for (c, d) in e2 if b == c}
    facts = [(0, a, b) for a, b in e1] + [(1, a, b) for a, b in e2]
    rng.shuffle(facts)
    pos = list(reach); rng.shuffle(pos)
    neg = [(a, b) for a in range(NE) for b in range(NE) if a != b and (a, b) not in reach]
    rng.shuffle(neg)
    if not pos or not neg:
        return episode(rng)
    return facts[:MAXF], pos, neg


def sample(rng, kind='ep'):
    facts, pos, neg = episode(rng)
    if rng.random() < 0.5:
        a, b = rng.choice(pos); y = 1
    else:
        a, b = rng.choice(neg); y = 0
    return facts, (a, b, y)


def batch(samples):
    B = len(samples); L = MAXF + 1
    tok = torch.zeros(B, L, 3, dtype=torch.long)
    mask = torch.zeros(B, L, dtype=torch.bool)
    y = torch.zeros(B)
    for i, (facts, (qa, qb, lab)) in enumerate(samples):
        for j, (p, a, b) in enumerate(facts):
            tok[i, j] = torch.tensor([p + 1, a + 1, b + 1]); mask[i, j] = True
        tok[i, MAXF] = torch.tensor([0, qa + 1, qb + 1]); mask[i, MAXF] = True
        y[i] = lab
    return tok, mask, y


class Tok(nn.Module):
    def __init__(self, d=64):
        super().__init__()
        self.ep = nn.Embedding(4, d); self.ea = nn.Embedding(NE + 2, d)
        self.eb = nn.Embedding(NE + 2, d); self.et = nn.Embedding(2, d)
        self.proj = nn.Linear(d, d)
        layer = nn.TransformerEncoderLayer(d, 4, 128, batch_first=True, norm_first=True,
                                           dropout=0.0)
        self.enc = nn.TransformerEncoder(layer, 2)
        self.out = nn.Linear(d, 1)

    def forward(self, tok, mask):
        e = self.ep(tok[:, :, 0]) + self.ea(tok[:, :, 1]) + self.eb(tok[:, :, 2]) + \
            self.et((tok[:, :, 0] == 0).long())
        h = self.enc(self.proj(e), src_key_padding_mask=~mask)
        return self.out(h[:, MAXF]).squeeze(-1)


def train(model, steps=5000, seed=0):
    torch.manual_seed(seed)
    rng = random.Random(seed)
    opt = torch.optim.Adam(model.parameters(), lr=2e-3)
    for it in range(steps):
        samples = [sample(rng) for _ in range(64)]
        tok, mask, y = batch(samples)
        logit = model(tok, mask)
        loss = F.binary_cross_entropy_with_logits(logit, y)
        opt.zero_grad(); loss.backward(); opt.step()
    return model


def acc(model, n=400, seed=99):
    rng = random.Random(seed)
    s = [sample(rng) for _ in range(n)]
    tok, mask, y = batch(s)
    with torch.no_grad():
        p = torch.sigmoid(model(tok, mask)) > 0.5
    return float((p.float() == y).float().mean())


class IDMLP(nn.Module):
    def __init__(self):
        super().__init__()
        self.net = nn.Sequential(nn.Linear(2 * NE, 64), nn.ReLU(), nn.Linear(64, 1))

    def forward(self, a, b):
        x = torch.zeros(len(a), 2 * NE)
        x[torch.arange(len(a)), a] = 1
        x[torch.arange(len(a)), NE + b] = 1
        return self.net(x).squeeze(-1)


def ablate(model, a0):
    drops = {}
    for li, layer in enumerate(model.enc.layers):
        for h in range(4):
            W0 = layer.self_attn.out_proj.weight.data.clone()
            layer.self_attn.out_proj.weight.data[h * 16:(h + 1) * 16, :] = 0
            drops['L%dH%d' % (li, h)] = a0 - acc(model)
            layer.self_attn.out_proj.weight.data.copy_(W0)
    Ws = [l.self_attn.out_proj.weight.data.clone() for l in model.enc.layers]
    for l in model.enc.layers:
        l.self_attn.out_proj.weight.data.zero_()
    drops['ALL_HEADS'] = a0 - acc(model)
    for l, w in zip(model.enc.layers, Ws):
        l.self_attn.out_proj.weight.data.copy_(w)
    Wf = [l.linear2.weight.data.clone() for l in model.enc.layers]
    for l in model.enc.layers:
        l.linear2.weight.data.zero_()
    drops['FFN'] = a0 - acc(model)
    for l, w in zip(model.enc.layers, Wf):
        l.linear2.weight.data.copy_(w)
    return drops


def main():
    base, per_seed = [], []
    seeds = 5
    L = []
    for seed in range(seeds):
        model = Tok()
        train(model, seed=seed)
        a0 = acc(model)
        base.append(a0)
        d = ablate(model, a0)
        per_seed.append(d)
        hm = max(v for k, v in d.items() if k.startswith('L'))
        L.append('A2b seed=%d base=%.2f ALL_HEADS=%.2f FFN=%.2f heads_max=%.2f'
                 % (seed, a0, d['ALL_HEADS'], d['FFN'], hm))
    # ID MLP 통제: (a,b) one-hot, 같은 에피소드 학습 → 다른 치환 평가
    rng = random.Random(7)
    mlp = IDMLP(); opt = torch.optim.Adam(mlp.parameters(), lr=3e-3)
    for it in range(2000):
        s = [sample(rng) for _ in range(64)]
        a = torch.tensor([q[0] for _, q in s]); b = torch.tensor([q[1] for _, q in s])
        y = torch.tensor([q[2] for _, q in s], dtype=torch.float32)
        loss = F.binary_cross_entropy_with_logits(mlp(a, b), y)
        opt.zero_grad(); loss.backward(); opt.step()
    rng2 = random.Random(99)
    s = [sample(rng2) for _ in range(400)]
    a = torch.tensor([q[0] for _, q in s]); b = torch.tensor([q[1] for _, q in s])
    y = torch.tensor([q[2] for _, q in s], dtype=torch.float32)
    with torch.no_grad():
        id_acc = float(((torch.sigmoid(mlp(a, b)) > 0.5).float() == y).float().mean())
    ffn = [d['FFN'] for d in per_seed]
    ah = [d['ALL_HEADS'] for d in per_seed]
    heads = [v for d in per_seed for k, v in d.items() if k.startswith('L')]
    med = lambda xs: float(np.median(xs))
    L.append('BASE acc mean=%.2f min=%.2f max=%.2f (seeds=%d)'
             % (float(np.mean(base)), min(base), max(base), seeds))
    L.append('ID-MLP acc=%.2f (치환 통제)' % id_acc)
    L.append('A2B-SUMMARY seeds=%d base_med=%.3f ALL_HEADS_med=%.3f [%.2f-%.2f] '
             'FFN_med=%.3f [%.2f-%.2f] heads_max=%.2f'
             % (seeds, med(base), med(ah), min(ah), max(ah), med(ffn), min(ffn), max(ffn),
                max(heads)))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/a2b.json').write_text(json.dumps(
        {'base': base, 'per_seed': per_seed, 'id_mlp': id_acc,
         'medians': {'ALL_HEADS': med(ah), 'FFN': med(ffn), 'base': med(base)}},
        indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
