#!/usr/bin/env python3
"""A2 (0.0306 재시도): T3(알파-치환) 소형 트랜스포머 + 헤드/FFN 절제.

샘플 = (에피소드 사실, 질의 1개). 에피소드마다 엔티티·술어 전단사 치환.
배치 = 여러 에피소드의 여러 질의 → 학습 신호 확대. 2-hop 도달성.
"""
import json, random
from pathlib import Path
import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/a2.txt'
NE, NP, MAXF = 10, 4, 24


def make_episode(rng):
    ents = list(range(NE)); rng.shuffle(ents)
    preds = list(range(NP)); rng.shuffle(preds)
    p1, p2 = preds[0], preds[1]
    e1 = [(ents[i], ents[i + 1]) for i in range(NE - 1) if rng.random() < 0.55]
    e2 = [(ents[i], ents[i + 1]) for i in range(NE - 1) if rng.random() < 0.55]
    reach = {(a, d) for (a, b) in e1 for (c, d) in e2 if b == c}
    facts = [(p1, a, b) for a, b in e1] + [(p2, a, b) for a, b in e2]
    rng.shuffle(facts)
    facts = facts[:MAXF]
    pos = list(reach); rng.shuffle(pos)
    neg = [(a, b) for a in range(NE) for b in range(NE) if a != b and (a, b) not in reach]
    rng.shuffle(neg)
    if not pos or not neg:
        return None
    return facts, (p1, p2), pos, neg


def sample(rng):
    """에피소드 1개와 질의 1개(균형)를 뽑는다."""
    for _ in range(50):
        ep = make_episode(rng)
        if ep is None:
            continue
        facts, rule, pos, neg = ep
        if rng.random() < 0.5:
            a, b = rng.choice(pos); lab = 1
        else:
            a, b = rng.choice(neg); lab = 0
        return facts, rule, (a, b, lab)
    return sample(rng)


def batch(samples):
    B = len(samples); L = MAXF + 3
    tok = torch.zeros(B, L, 3, dtype=torch.long)
    mask = torch.zeros(B, L, dtype=torch.bool)
    y = torch.zeros(B)
    for i, (facts, rule, (qa, qb, lab)) in enumerate(samples):
        # 위치 0: RULE 토큰 (첫/둘째 술어), 사실은 1부터
        tok[i, 0] = torch.tensor([NP + 1, rule[0] + 1, rule[1] + 1]); mask[i, 0] = True
        for j, (p, a, b) in enumerate(facts):
            tok[i, 1 + j] = torch.tensor([p + 1, a + 1, b + 1]); mask[i, 1 + j] = True
        tok[i, MAXF + 3 - 1] = torch.tensor([0, qa + 1, qb + 1])
        mask[i, MAXF + 3 - 1] = True
        y[i] = lab
    return tok, mask, y


class Tok(nn.Module):
    def __init__(self, d=64):
        super().__init__()
        self.ep = nn.Embedding(NP + 3, d); self.ea = nn.Embedding(NE + 2, d)
        self.eb = nn.Embedding(NE + 2, d); self.et = nn.Embedding(2, d)
        self.proj = nn.Linear(d, d)
        layer = nn.TransformerEncoderLayer(d, 4, 64, batch_first=True, norm_first=True,
                                           dropout=0.0)
        self.enc = nn.TransformerEncoder(layer, 2)
        self.out = nn.Linear(d, 1)

    def forward(self, tok, mask):
        e = self.ep(tok[:, :, 0]) + self.ea(tok[:, :, 1]) + self.eb(tok[:, :, 2]) + \
            self.et((tok[:, :, 0] == 0).long())
        h = self.enc(self.proj(e), src_key_padding_mask=~mask)
        return self.out(h[:, MAXF + 2]).squeeze(-1)


def train(model, steps=2500, seed=0):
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
    samples = [sample(rng) for _ in range(n)]
    tok, mask, y = batch(samples)
    with torch.no_grad():
        p = torch.sigmoid(model(tok, mask)) > 0.5
    return float((p.float() == y).float().mean())


def main():
    base = []
    drops = {}
    for seed in range(2):
        model = Tok()
        train(model, seed=seed)
        a0 = acc(model)
        base.append(a0)
        if seed == 0:
            for li, layer in enumerate(model.enc.layers):
                for h in range(4):
                    W0 = layer.self_attn.out_proj.weight.data.clone()
                    layer.self_attn.out_proj.weight.data[h * 8:(h + 1) * 8, :] = 0
                    drops['L%dH%d' % (li, h)] = a0 - acc(model)
                    layer.self_attn.out_proj.weight.data.copy_(W0)
            Wf = [l.linear2.weight.data.clone() for l in model.enc.layers]
            for layer in model.enc.layers:
                layer.linear2.weight.data.zero_()
            drops['FFN'] = a0 - acc(model)
            for l, w in zip(model.enc.layers, Wf):
                l.linear2.weight.data.copy_(w)
    L = ['A2 RETRY T3 circuit (2 seeds, 1500 steps, samples=query-batched)',
         'BASE acc mean=%.2f min=%.2f max=%.2f' % (float(np.mean(base)), min(base), max(base))]
    for k, v in sorted(drops.items()):
        L.append('ABL %s drop=%.2f' % (k, v))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/a2.json').write_text(json.dumps({'base': base, 'drops': drops}, indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
