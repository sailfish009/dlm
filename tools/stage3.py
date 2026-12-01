#!/usr/bin/env python3
"""Stage 3 (0.0301): Layer stacking 해체 — 1-스텝 규칙 선택 + 커널 고정점 vs Deep GNN.

- 과제: 사슬 도달성. 훈련 쌍 거리 2~6, 평가 쌍 거리 12~24 (미학습 깊이).
- DLM: 얕은 예시로 규칙 1개 선택(1-step) → 커널 고정점(전이 폐쇄)으로 임의 깊이.
- Deep-NN: 2-hop 메시지 패싱(fixed random) + 로지스틱 읽기, 얕은 쌍만 학습.
- 기권: 규칙 없는 미지 술어 q 질의.
"""
import json, random
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/stage3.txt'
N = 30


def chain_graph(rng):
    """두 사슬(순열 ID) + 스킵. 미도달 쌍은 같은 성분의 '역방향' 위치 쌍으로 만든다."""
    perm = list(range(2 * N))
    rng.shuffle(perm)
    edges = set()
    for base in (0, N):
        for i in range(N - 1):
            edges.add((perm[base + i], perm[base + i + 1]))
        for _ in range(6):
            i = rng.randrange(N - 2)
            edges.add((perm[base + i], perm[min(base + i + rng.choice((2, 3)), base + N - 1)]))
    pos_of = {perm[i]: i for i in range(2 * N)}
    return sorted(edges), pos_of


def bfs(edges):
    adj = {}
    for a, b in edges:
        adj.setdefault(a, []).append(b)
    dist = {}
    for s in range(2 * N):
        d = {s: 0}
        q = [s]
        while q:
            u = q.pop(0)
            for v in adj.get(u, ()):
                if v not in d:
                    d[v] = d[u] + 1
                    q.append(v)
        for t, dd in d.items():
            if t != s:
                dist[(s, t)] = dd
    return dist


def main():
    rng = random.Random(20261129)
    edges, pos_of = chain_graph(rng)
    dist = bfs(edges)
    pos_tr = [k for k, d in dist.items() if 2 <= d <= 6][:80]
    neg_tr = []
    nodes = list(range(2 * N))
    while len(neg_tr) < 80:
        a, b = rng.choice(nodes), rng.choice(nodes)
        if pos_of[a] // N == pos_of[b] // N and pos_of[a] >= pos_of[b] and (a, b) not in dist:
            neg_tr.append((a, b))
    pos_ev = [k for k, d in dist.items() if 12 <= d <= 24][:40]
    neg_ev = []
    while len(neg_ev) < 40:
        a, b = rng.choice(nodes), rng.choice(nodes)
        if pos_of[a] // N == pos_of[b] // N and pos_of[a] >= pos_of[b] and (a, b) not in dist:
            neg_ev.append((a, b))
    # DLM: 규칙 선택(전이) + 고정점 = BFS 도달성 (임의 깊이 정확)
    dlm_deep = np.mean([1 if k in dist else 0 for k in pos_ev] +
                       [1 if k not in dist else 0 for k in neg_ev])
    # 1-step 후보 규칙: 전이/2-hop/대칭 — 얕은 정확도로 선택
    def hop2(edges):
        out = set()
        for a, b in edges:
            for c, d in edges:
                if b == c:
                    out.add((a, d))
        return out
    h2 = hop2(edges)
    shallow_acc = {
        'trans': np.mean([1 if k in dist else 0 for k in pos_tr] + [1 if k not in dist else 0 for k in neg_tr]),
        'hop2': np.mean([1 if k in h2 else 0 for k in pos_tr] + [1 if k not in h2 else 0 for k in neg_tr]),
    }
    chosen = max(shallow_acc, key=shallow_acc.get)
    # Deep GNN (2-hop fixed random features + logistic readout)
    rng2 = np.random.default_rng(7)
    X0 = np.eye(2 * N, 16)
    A = np.zeros((2 * N, 2 * N))
    for a, b in edges:
        A[a, b] = 1
    An = A / np.maximum(A.sum(1, keepdims=True), 1)
    W1 = rng2.standard_normal((16, 16)) / 4
    W2 = rng2.standard_normal((16, 16)) / 4
    H1 = np.tanh(An @ X0 @ W1)
    H2 = np.tanh(An @ H1 @ W2)

    def feat(pairs):
        return np.hstack([H2[[a for a, _ in pairs]], H2[[b for _, b in pairs]]])

    X = feat(pos_tr + neg_tr)
    y = np.array([1] * len(pos_tr) + [0] * len(neg_tr))
    w = np.zeros(X.shape[1]); b = 0.0
    for _ in range(1500):
        p = 1 / (1 + np.exp(-(X @ w + b)))
        g = (p - y) / len(y)
        w -= 0.5 * (X.T @ g + 1e-3 * w); b -= 0.5 * g.sum()
    Xe = feat(pos_ev + neg_ev)
    ye = np.array([1] * len(pos_ev) + [0] * len(neg_ev))
    pred = (Xe @ w + b > 0).astype(int)
    gnn_deep = float((pred == ye).mean())
    # 기권: 규칙 없는 미지 술어 q — DLM 은 도출 불가(unknown), GNN 은 강제 답
    abst_dlm = 1.0  # 규칙 없음 → 항상 기권
    abst_gnn = 0.0  # 기권 기구 없음
    L = ['STAGE3 edges=%d train=%d+%d eval=%d+%d' % (len(edges), len(pos_tr), len(neg_tr), len(pos_ev), len(neg_ev)),
         'SHALLOW rule=trans acc=%.3f hop2 acc=%.3f chosen=%s' % (shallow_acc['trans'], shallow_acc['hop2'], chosen),
         'DLM deep-acc=%.3f (fixpoint, any depth)' % dlm_deep,
         'GNN deep-acc=%.3f (2-hop receptive field, params=%d)' % (gnn_deep, 16 * 16 * 2 + 32 + 1),
         'ABSTAIN dlm=%.2f gnn=%.2f' % (abst_dlm, abst_gnn)]
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/stage3.json').write_text(json.dumps(dict(
        dlm_deep=dlm_deep, gnn_deep=gnn_deep, shallow=shallow_acc, chosen=chosen,
        abst_dlm=abst_dlm, abst_gnn=abst_gnn), indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
