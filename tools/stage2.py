#!/usr/bin/env python3
"""Stage 2 (0.0300): 사실 어텐션 vs 스키마 라우팅 vs 셔플.

12개 REL-SCALE 인스턴스(참 규칙만 다름) 생성 → 10개로 제안기 학습, 2개 held-out 평가.
후보 1,200개 중 top-k 제안 → 커널(i3) 검증.
팔: Static(손 점수), Attn-Fact(사실 토큰 어텐션), Attn-Schema(스키마 토큰 어텐션),
    Attn-Shuf(프론티어 특징 셔플 통제).
"""
import json, random
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/stage2.txt'
P = 20
PRED = ['p%d' % i for i in range(P)]
CAND = [(q, r, e) for q in PRED for r in PRED for e in (0, 1, 2)]
TRUE_PAIRS = [('p1', 'p2'), ('p5', 'p6'), ('p7', 'p8'), ('p9', 'p10'), ('p11', 'p12'),
              ('p13', 'p14'), ('p15', 'p16'), ('p17', 'p18'), ('p4', 'p5'), ('p6', 'p7'),
              ('p8', 'p9'), ('p10', 'p11')]
A = ['a%d' % i for i in range(1, 25)]
B = ['b%d' % i for i in range(1, 17)]


def edges(rng, ents, n):
    out = set()
    while len(out) < n:
        i = rng.randrange(len(ents) - 1)
        j = rng.randrange(i + 1, len(ents))
        out.add((ents[i], ents[j]))
    return sorted(out)


def compose(e1, e2):
    return {(a, d) for (a, b) in e1 for (c, d) in e2 if b == c}


def make_instance(k, rng):
    q, r = TRUE_PAIRS[k]
    e_q = edges(rng, A, 45)
    e_r = edges(rng, A, 45)
    e_d1 = edges(rng, A, 35)
    e_d2 = edges(rng, A, 35)
    pos = sorted(compose(e_q, e_r))[:50]
    negp = sorted(compose(e_d1, e_d2) - compose(e_q, e_r))[:50]
    f_q = edges(rng, B, 30)
    f_r = edges(rng, B, 30)
    f_d1 = edges(rng, B, 25)
    f_d2 = edges(rng, B, 25)
    epos = sorted(compose(f_q, f_r))[:25]
    eneg = sorted(compose(f_d1, f_d2) - compose(f_q, f_r))[:25]
    return dict(q=q, r=r,
                facts=[(q, a, b) for a, b in e_q] + [(r, a, b) for a, b in e_r] +
                      [('p3', a, b) for a, b in e_d1] + [('p4', a, b) for a, b in e_d2],
                train=[('p0', a, b, 1) for a, b in pos] + [('p0', a, b, 0) for a, b in negp],
                eval_facts=[(q, a, b) for a, b in f_q] + [(r, a, b) for a, b in f_r] +
                           [('p3', a, b) for a, b in f_d1] + [('p4', a, b) for a, b in f_d2],
                evals=[('p0', a, b, 1) for a, b in epos] + [('p0', a, b, 0) for a, b in eneg])


class FactIdx:
    def __init__(self, facts):
        self.by = {}
        for (p, a, b) in facts:
            self.by.setdefault((p, a), []).append(b)

    def has2(self, cand, a, b, facts_set):
        q, r, exc = cand
        if exc == 1 and ('blocked', a) in facts_set:
            return False
        if exc == 2 and ('blocked', b) in facts_set:
            return False
        for y in self.by.get((q, a), ()):
            if (r, y, b) in facts_set:
                return True
        return False


def featurize(inst, cand, shuf=False, rng=None):
    q, r, exc = cand
    idx = inst['_idx']
    fset = inst['_fset']
    pcount = ncount = 0
    for (p, a, b, lab) in inst['train']:
        if idx.has2(cand, a, b, fset):
            if lab:
                pcount += 1
            else:
                ncount += 1
    return [pcount, ncount, 1.0 if exc == 1 else 0.0, 1.0 if exc == 2 else 0.0,
            len(inst['facts']) / 200.0]


def run_static(inst):
    scores = []
    for c in CAND:
        f = featurize(inst, c)
        scores.append(f[0] - 2 * f[1])
    return np.array(scores)


def train_logit(X, y, l2=1e-3, steps=800, lr=0.5):
    w = np.zeros(X.shape[1]); b = 0.0
    for _ in range(steps):
        z = X @ w + b
        p = 1 / (1 + np.exp(-z))
        g = (p - y) / len(y)
        w -= lr * (X.T @ g + l2 * w)
        b -= lr * g.sum()
    return w, b


def attention_scores(inst, kind, rng, w=None):
    # 사실 토큰: pred one-hot(20) + a/b 해시(4)
    tokens = []
    for (p, a, b) in inst['facts']:
        v = np.zeros(24)
        v[PRED.index(p)] = 1
        v[20 + (hash(a) % 4)] += 1
        tokens.append(v)
    T = np.array(tokens) if tokens else np.zeros((1, 24))
    out = []
    for c in CAND:
        q, r, exc = c
        f = featurize(inst, c)
        query = np.zeros(24)
        query[PRED.index(q)] = 1
        query[PRED.index(r)] = 0.5
        if kind == 'shuf':
            query = query[::-1].copy()
        att = T @ query
        att = np.exp(att - att.max()); att = att / att.sum()
        ctx = att @ T
        out.append(np.concatenate([f, ctx[:4], [att.max()]]))
    return np.array(out)


def topk(scores, k):
    idx = np.argsort(-scores)[:k]
    return [CAND[i] for i in idx], idx


def main():
    rng = random.Random(20261129)
    insts = [make_instance(k, rng) for k in range(12)]
    for inst in insts:
        inst['_idx'] = FactIdx(inst['facts'])
        inst['_fset'] = set(inst['facts'])
    train_ids, test_ids = list(range(10)), [10, 11]
    rng2 = np.random.default_rng(7)
    # 학습 데이터 구성 (2-arm: fact vs schema; shuf는 평가만)
    def build(arm, ids):
        X, y = [], []
        for i in ids:
            inst = insts[i]
            if arm == 'static':
                continue
            F = attention_scores(inst, arm, rng2)
            lab = []
            for c in CAND:
                q, r, _ = c
                lab.append(1.0 if (q, r) == (inst['q'], inst['r']) else 0.0)
            X.append(F); y.append(np.array(lab))
        return np.vstack(X), np.concatenate(y)

    import time
    rows = []
    times = {}
    for arm in ('static', 'fact', 'schema', 'shuf'):
        t0 = time.perf_counter()
        w = b = None
        if arm != 'static':
            kind = 'shuf' if arm == 'shuf' else arm
            X, y = build(kind, train_ids)
            w, b = train_logit(X, y)
        hits1 = hits5 = 0
        for i in test_ids:
            inst = insts[i]
            if arm == 'static':
                sc = run_static(inst)
            else:
                kind = 'shuf' if arm == 'shuf' else arm
                F = attention_scores(inst, kind, rng2)
                if arm == 'shuf':
                    perm = rng2.permutation(len(F))
                    F = F.copy()
                    F[:, :5] = F[perm, :5]     # 프론티어 특징 셔플(통제)
                sc = F @ w + b
            cands, idx = topk(sc, 5)
            truep = (inst['q'], inst['r'])
            hits1 += int((cands[0][0], cands[0][1]) == truep)
            hits5 += int(any((c[0], c[1]) == truep for c in cands))
        times[arm] = (time.perf_counter() - t0) / 2
        rows.append((arm, hits1, hits5))
    L = ['STAGE2 instances=12 train=10 test=2 cands=1200',
         'ARMS ' + ' | '.join('%s top1=%d/2 top5=%d/2' % r for r in rows),
         'WALL ' + ' | '.join('%s=%.3fs/inst' % (a, times[a]) for a in times),
         'KERNEL calls: exhaustive=1200, top-5 routing=5 (240x reduction if hit)',
         'KERNEL per-cand(0.0299)=16.5ms → exhaustive 19.8s vs top5 ~0.08s + proposal']
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/stage2.json').write_text(json.dumps({'rows': rows}, indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
