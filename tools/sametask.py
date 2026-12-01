#!/usr/bin/env python3
"""동일 과제 비교(0.0294): 고정 DAG 도달성 — DLM(인덱스 폐쇄) vs MLP.

- 과제: 그래프의 (u,v) 도달 가능 여부. BFS 정답.
- DLM: edges 사실 + 이행 규칙 → ix-close → 질의 lookup.
- MLP: one-hot(u),one-hot(v) → 64 → 1. 깊이 ≤6 쌍으로만 학습, 8~16 외삽 시험.
"""
import json, random, re, subprocess, sys, time
from collections import deque
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
FIX = ROOT / 'experiments/sametask/fixture.l'
LOG = ROOT / 'logs/sametask.txt'
MARU = str(ROOT / 'maru-compiler')
SRC = ['src/maru/boot.l', 'src/dlm/logic.l', 'src/dlm/infer.l', 'src/dlm/proof.l',
       'src/dlm/dred.l', 'src/dlm/infer_idx.l']
N, HALF, SEED = 28, 14, 20261129


def build_graph():
    # 두 개의 분리된 사슬(0..13, 14..27). 도달 불가 쌍은 성분 간에서 만든다.
    edges = set()
    for base in (0, HALF):
        for i in range(HALF - 1):
            edges.add((base + i, base + i + 1))
    return sorted(edges)


def bfs(edges):
    adj = {i: [] for i in range(N)}
    for a, b in edges:
        adj[a].append(b)
    dist = {}
    for s in range(N):
        d = {s: 0}
        q = deque([s])
        while q:
            u = q.popleft()
            for v in adj[u]:
                if v not in d:
                    d[v] = d[u] + 1
                    q.append(v)
        for t, dd in d.items():
            if t != s:
                dist[(s, t)] = dd
    return dist


def queries(dist):
    tr = sorted((k, d) for k, d in dist.items() if 2 <= d <= 6)[:60]
    ex = sorted((k, d) for k, d in dist.items() if 8 <= d <= 13)[:40]
    neg = []
    rng = random.Random(SEED + 1)
    guard = 0
    while len(neg) < 40 and guard < 20000:
        guard += 1
        a = rng.randrange(HALF)            # 첫 성분
        b = HALF + rng.randrange(HALF)     # 둘째 성분 → 도달 불가
        if (a, b) not in dist:
            neg.append(((a, b), -1))
    return tr, ex, neg


def write_fixture(edges, tr, ex, neg):
    L = [';;; auto: tools/sametask.py — DAG 도달성 픽스처']
    L.append('(define *st-mode* 0)')
    L.append('(define *st-edges* (list')
    L += ['  (l-atom \'reach (list "n%d" "n%d"))' % e for e in edges]
    L.append('))')
    def q(rows, tag):
        out = ['(define *st-%s* (list' % tag]
        out += ['  (list %d %d "%s")' % (i, j, p) for i, j, p in rows]
        out.append('))')
        return out
    L += q([(a, b, 'p') for (a, b), _ in tr], 'train')
    L += q([(a, b, 'p') for (a, b), _ in ex], 'extrap')
    L += q([(a, b, 'n') for (a, b), _ in neg], 'neg')
    FIX.write_text('\n'.join(L) + '\n')


def maru(mode):
    arm = Path('/tmp/st_arm.l')
    arm.write_text('(set *st-mode* %d)\n(define *arm-ready* 0)\n' % mode)
    t0 = time.perf_counter()
    r = subprocess.run([MARU] + SRC + [str(FIX), str(arm),
                                       'experiments/sametask/start.l'],
                       capture_output=True, text=True)
    dt = time.perf_counter() - t0
    if r.returncode != 0 or 'END' not in r.stdout:
        raise SystemExit('maru failed: %s %s' % (r.stdout[-300:], r.stderr[-300:]))
    return dt, r.stdout


class MLP:
    def __init__(self, d, h=64, seed=7):
        rng = np.random.default_rng(seed)
        self.W1 = rng.standard_normal((d, h)) / np.sqrt(d)
        self.b1 = np.zeros(h)
        self.W2 = rng.standard_normal((h, 1)) / np.sqrt(h)
        self.b2 = np.zeros(1)

    def fwd(self, X):
        z = np.tanh(X @ self.W1 + self.b1)
        return 1 / (1 + np.exp(-(z @ self.W2 + self.b2))), z

    def step(self, X, y, lr=0.2):
        p, z = self.fwd(X)
        g = (p - y) / len(y)
        gW2 = z.T @ g
        gb2 = g.sum(0)
        gz = (g @ self.W2.T) * (1 - z ** 2)
        self.W1 -= lr * (X.T @ gz)
        self.b1 -= lr * gz.sum(0)
        self.W2 -= lr * gW2
        self.b2 -= lr * gb2


def onehot_pairs(pairs):
    X = np.zeros((len(pairs), 2 * N), np.float32)
    for i, (a, b) in enumerate(pairs):
        X[i, a] = 1
        X[i, N + b] = 1
    return X


def main():
    edges = build_graph()
    dist = bfs(edges)
    tr, ex, neg = queries(dist)
    write_fixture(edges, tr, ex, neg)

    tb, outb = maru(0)   # build only
    tq, outq = maru(1)   # build + queries
    m = re.search(r'BUILD atoms=(\d+) steps=(\d+)', outb)
    hits = {
        'train': int(re.search(r'HIT train=(\d+)', outq).group(1)),
        'extrap': int(re.search(r'extrap=(\d+)', outq).group(1)),
        'neg': int(re.search(r'REJ neg=(\d+)', outq).group(1)),
    }
    tot_line = re.search(r'^TOT (.+)$', outq, re.M).group(1)
    tot = {k: int(v) for k, v in re.findall(r'(\w+)=(\d+)', tot_line)}
    qtotal = sum(tot.values())
    qtime = max(tq - tb, 1e-6)

    # MLP 학습: 깊이 ≤6 양성 + 미도달 음성
    pos = [(a, b) for (a, b), _ in tr]
    rng = random.Random(SEED + 2)
    negs = [((a, b)) for (a, b), _ in neg]
    Xp, yp = onehot_pairs(pos), np.ones((len(pos), 1), np.float32)
    Xn, yn = onehot_pairs(negs), np.zeros((len(negs), 1), np.float32)
    X = np.vstack([Xp, Xn]); y = np.vstack([yp, yn])
    net = MLP(2 * N)
    t0 = time.perf_counter()
    for _ in range(3000):
        net.step(X, y)
    ttrain = time.perf_counter() - t0

    def acc(pairs, labels):
        if not pairs:
            return float('nan')
        P = onehot_pairs(pairs)
        p, _ = net.fwd(P)
        pred = (p.ravel() > 0.5)
        exp = np.array(labels, bool)
        return float((pred == exp).mean())

    # train/extrap/neg 정확도 (라벨: p→True, n→False)
    ng = [(a, b) for (a, b), _ in neg]
    a_tr = acc([(a, b) for (a, b), _ in tr] + ng, [True] * len(tr) + [False] * len(ng))
    a_ex = acc([(a, b) for (a, b), _ in ex] + ng, [True] * len(ex) + [False] * len(ng))
    a_ng = acc(ng, [False] * len(ng))
    # 추론 비용(과제당 forward)
    Xq = onehot_pairs([(a, b) for (a, b), _ in tr + ex + neg])
    t0 = time.perf_counter()
    for _ in range(50):
        net.fwd(Xq)
    fwd_ms = (time.perf_counter() - t0) / 50 / len(Xq) * 1e3

    dlm_ok = (hits.get('train', -1) == tot.get('train', 0)
              and hits.get('extrap', -1) == tot.get('extrap', 0)
              and hits.get('neg', -1) == tot.get('neg', 0))
    L = [
        'SAMETASK edges=%d atoms=%s steps=%s queries=%d build_s=%.3f query_s=%.4f'
        % (len(edges), m.group(1), m.group(2), qtotal, tb, qtime),
        'DLM hits train=%s/%s extrap=%s/%s neg=%s/%s all_ok=%d'
        % (hits.get('train'), tot.get('train'), hits.get('extrap'), tot.get('extrap'),
           hits.get('neg'), tot.get('neg'), int(dlm_ok)),
        'DLM query_ms_per_task=%.4f' % (qtime / max(qtotal, 1) * 1e3),
        'MLP train_s=%.2f acc_train=%.3f acc_extrap=%.3f acc_neg=%.3f fwd_ms_per_task=%.6f'
        % (ttrain, a_tr, a_ex, a_ng, fwd_ms),
        'AMORT Q=1 dlm=%.4fs mlp=%.4fs ; Q=16 dlm=%.4fs mlp=%.4fs ; Q=64 dlm=%.4fs mlp=%.4fs ; Q=1024 dlm=%.4fs mlp=%.4fs'
        % (tb + qtime, ttrain + fwd_ms / 1e3,
           tb / 16 + qtime / 16, ttrain / 16 + fwd_ms / 1e3,
           tb / 64 + qtime / 64, ttrain / 64 + fwd_ms / 1e3,
           tb / 1024 + qtime / 1024, ttrain / 1024 + fwd_ms / 1e3),
    ]
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/sametask.json').write_text(json.dumps(dict(
        edges=len(edges), atoms=int(m.group(1)), qtime=qtime, tb=tb, ttrain=ttrain,
        acc=dict(train=a_tr, extrap=a_ex, neg=a_ng), fwd_ms=fwd_ms,
        hits=hits, tot=tot, dlm_ok=dlm_ok), indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
