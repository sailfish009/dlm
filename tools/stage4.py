#!/usr/bin/env python3
"""Stage 4 (0.0302): Backprop 해체 — 4팔 신용 할당.

같은 REL-SCALE 인스턴스에서 후보 점수 가중치를 얻는 방법만 바꾼다:
  random    : 난수 점수
  static    : pos - neg (의도적으로 약한 고정 prior; Stage 2의 pos-2neg는 강한 prior)
  backprop  : 로지스틱 SGD (표준 역전파)
  local     : 닫힌 해 ridge (0-backprop)
  eml       : margin 한 특징만 로지스틱 (EML-Shadow 대리)

라벨: 후보 규칙의 train 오류 0 여부(커널 등가 검사).
평가: held-out 인스턴스 top-1/top-5 (미학습 참 규칙), 5 시드.
"""
import json, random
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/stage4.txt'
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


class Idx:
    def __init__(self, facts):
        self.by = {}
        for (p, a, b) in facts:
            self.by.setdefault((p, a), []).append(b)

    def has(self, q, r, a, b):
        return any((r, y, b) in self.fset for y in self.by.get((q, a), ()))


def make(k, rng):
    q, r = TRUE_PAIRS[k]
    e_q, e_r = edges(rng, A, 45), edges(rng, A, 45)
    pos_set = compose(e_q, e_r)
    pos = sorted(pos_set)[:50]
    d1, d2 = edges(rng, A, 30), edges(rng, A, 30)
    neg = sorted(compose(d1, d2) - pos_set)[:50]
    f_q, f_r = edges(rng, B, 30), edges(rng, B, 30)
    f_d1, f_d2 = edges(rng, B, 25), edges(rng, B, 25)
    epos = sorted(compose(f_q, f_r))[:25]
    eneg = sorted(compose(f_d1, f_d2) - compose(f_q, f_r))[:25]
    facts = [(q, a, b) for a, b in e_q] + [(r, a, b) for a, b in e_r] + \
            [('p3', a, b) for a, b in d1] + [('p4', a, b) for a, b in d2]
    ev_facts = [(q, a, b) for a, b in f_q] + [(r, a, b) for a, b in f_r] + \
               [('p3', a, b) for a, b in f_d1] + [('p4', a, b) for a, b in f_d2]
    inst = dict(q=q, r=r, facts=facts, ev_facts=ev_facts,
                train=[('p0', a, b, 1) for a, b in pos] + [('p0', a, b, 0) for a, b in neg],
                evals=[('p0', a, b, 1) for a, b in epos] + [('p0', a, b, 0) for a, b in eneg])
    inst['idx'] = Idx(facts); inst['idx'].fset = set(facts)
    inst['evidx'] = Idx(ev_facts); inst['evidx'].fset = set(ev_facts)
    return inst


def feats(inst, idx):
    F = []
    for (q, r, e) in CAND:
        pc = nc = 0
        for (p, a, b, lab) in inst['train']:
            if idx.has(q, r, a, b):
                pc += 1 if lab else 0
                nc += 0 if lab else 1
        F.append([pc, nc, 1.0 if e == 1 else 0.0, 1.0 if e == 2 else 0.0,
                  (len(idx.by.get((q, 'a1'), ())) + len(idx.by.get((r, 'a1'), ()))) / 10.0])
    return np.array(F)


def labels(inst):
    y = []
    for (q, r, e) in CAND:
        err = 0
        for (p, a, b, lab) in inst['train']:
            got = 1 if inst['idx'].has(q, r, a, b) else 0
            if got != lab:
                err += 1
        y.append(1.0 if err == 0 else 0.0)
    return np.array(y)


def fit_logit(X, y, steps=600, lr=0.3):
    w = np.zeros(X.shape[1]); b = 0.0
    for _ in range(steps):
        p = 1 / (1 + np.exp(-(X @ w + b)))
        g = (p - y) / len(y)
        w -= lr * (X.T @ g + 1e-3 * w); b -= lr * g.sum()
    return w, b


def fit_ridge(X, y, lam=1.0):
    Xb = np.hstack([X, np.ones((len(X), 1))])
    w = np.linalg.solve(Xb.T @ Xb + lam * np.eye(Xb.shape[1]), Xb.T @ y)
    return w[:-1], w[-1]


def eprint(*a):
    print(*a)


def main():
    rng = random.Random(20261129)
    insts = [make(k, rng) for k in range(12)]
    arms = ('random', 'static', 'oracle', 'backprop', 'local', 'eml')
    res = {a: [] for a in arms}
    twall = {a: [] for a in arms}
    for seed in range(5):
        rr = random.Random(100 + seed)
        ids = list(range(12)); rr.shuffle(ids)
        tr, te = ids[:10], ids[10:]
        X = []; Y = []
        for i in tr:
            X.append(feats(insts[i], insts[i]['idx'])); Y.append(labels(insts[i]))
        X = np.vstack(X); Y = np.concatenate(Y)
        mu, sd = X.mean(0), X.std(0) + 1e-6
        Xs = (X - mu) / sd
        import time
        for a in arms:
            t0 = time.perf_counter()
            if a == 'random':
                w = np.zeros(5); b = 0.0
            elif a == 'static':
                w = np.array([1.0, -1.0, 0, 0, 0]); b = 0.0
            elif a == 'oracle':
                w = np.array([1.0, -2.0, 0, 0, 0]); b = 0.0
            elif a == 'backprop':
                w, b = fit_logit(Xs, Y)
            elif a == 'local':
                w, b = fit_ridge(Xs, Y)
            else:
                w, b = fit_logit(Xs[:, [0, 1]], Y)
            twall[a].append(time.perf_counter() - t0)
            hits1 = hits5 = 0
            for i in te:
                inst = insts[i]
                F = feats(inst, inst['idx'])
                if a == 'eml':
                    sc = ((F[:, [0, 1]] - mu[[0, 1]]) / sd[[0, 1]]) @ w + b
                elif a == 'random':
                    sc = rr.random() * 0 + np.random.default_rng(seed).random(len(F))
                else:
                    sc = ((F - mu) / sd) @ w + b
                order = np.argsort(-sc)[:5]
                tp = (inst['q'], inst['r'])
                hits1 += int((CAND[order[0]][0], CAND[order[0]][1]) == tp)
                hits5 += int(any((CAND[j][0], CAND[j][1]) == tp for j in order))
            res[a].append((hits1, hits5))
    L = ['STAGE4 instances=12 seeds=5 train=10 test=2 cands=1200']
    for a in arms:
        h1 = sum(x[0] for x in res[a]) / (2 * 5)
        h5 = sum(x[1] for x in res[a]) / (2 * 5)
        L.append('ARM %s top1=%.2f top5=%.2f train_s=%.4f' % (a, h1, h5, np.mean(twall[a])))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/stage4.json').write_text(json.dumps({a: res[a] for a in arms}, indent=1) + '\n')
    eprint('\n'.join(L))


if __name__ == '__main__':
    main()
