#!/usr/bin/env python3
"""0.0365 표본 효율 대결: 라벨(검증 호출) 수 대비 전 쌍 정확도.

arm1 (귀납): 쌍 특징 위 MLP(BCE+SGD) — 라벨로 규칙을 근사
arm2 (이산+무작위): 가설공간 {차단집합 |S|<=2} 무작위 라벨 제거 → 다수결 예측
arm3 (이산+능동): U-L 최대 분할 질의 제거 → 다수결 예측 (0.0361 부품 재사용)
지표: 예산별 정확도, exact(가설 유일+정답) 도달 라벨 수.
"""
import itertools, json, random, sys, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from multiblock import dag, reach  # noqa: E402
from interval_state import identifiable_set, hyp_space  # noqa: E402

LOG = ROOT / 'logs/sample_eff.txt'
torch.manual_seed(0)


def feats(adj, n, a, b):
    ideg = [sum((adj[v] >> u) & 1 for v in range(n)) for u in range(n)]
    odeg = [(adj[u]).bit_count() for u in range(n)]
    ca = sum(1 for v in range(n) if (adj[v] >> a) & 1)
    cb = sum(1 for v in range(n) if (adj[v] >> b) & 1)
    succ = (adj[a] & adj[b]).bit_count()
    pred = sum(1 for v in range(n) if ((adj[v] >> a) & 1) and ((adj[v] >> b) & 1))
    return [ideg[a] / n, odeg[a] / n, ideg[b] / n, odeg[b] / n,
            float((adj[a] >> b) & 1), float((adj[b] >> a) & 1),
            ca / n, cb / n, succ / n, pred / n, abs(a - b) / n]


def arm_mlp(adj, n, pairs, labels, budget, steps=200, lr=0.05):
    X = torch.tensor([feats(adj, n, a, b) for (a, b) in pairs])
    Y = torch.tensor([float(labels.get((a, b), 0)) for (a, b) in pairs])
    idx = [i for i, p in enumerate(pairs) if p in labels]
    if len(idx) < 2:
        return 0.5
    m = torch.nn.Sequential(torch.nn.Linear(11, 32), torch.nn.ReLU(), torch.nn.Linear(32, 1))
    opt = torch.optim.Adam(m.parameters(), lr=lr)
    Xt, Yt = X[idx], Y[idx]
    for _ in range(steps):
        opt.zero_grad()
        loss = torch.nn.functional.binary_cross_entropy_with_logits(m(Xt).squeeze(-1), Yt)
        loss.backward(); opt.step()
    with torch.no_grad():
        pred = (torch.sigmoid(m(X).squeeze(-1)) > 0.5).float()
    return float((pred == Y).float().mean())


def vspace_predict(V, Rt, n, pairs):
    ok = 0
    for (a, b) in pairs:
        yes = sum(1 for S in V if (reach_cache[S][a] >> b) & 1)
        pred = 1 if yes * 2 > len(V) else 0
        ok += int(pred == ((Rt[a] >> b) & 1))
    return ok / len(pairs)


def filter_V(V, obs, eps=0):
    out = []
    for S in V:
        R = reach_cache[S]
        e = sum(1 for (a, b, y) in obs if ((1 if (R[a] >> b) & 1 else 0) != y))
        if e <= eps:
            out.append(S)
    return out


def run_arm(order_fn, adj, n, S_true, pairs, Rt):
    V = list(H_all)
    obs = []
    res = {}
    for t in range(len(pairs)):
        q = order_fn(V, pairs, obs, adj, n)
        if q is None:
            break
        y = 1 if (Rt[q[0]] >> q[1]) & 1 else 0
        obs.append((q[0], q[1], y))
        V = filter_V(V, obs)
        if len(pairs) and (t + 1) in (1, 2, 4, 8, 16, 32, 64):
            res[t + 1] = (vspace_predict(V, Rt, n, pairs) if V else 0.0, len(V))
    exact = next((k for k, (a, m) in res.items() if m == 1), None)
    return res, exact


def order_random(V, pairs, obs, adj, n):
    asked = {(a, b) for (a, b, _) in obs}
    rest = [p for p in pairs if p not in asked]
    return rest[0] if rest else None


def order_active(V, pairs, obs, adj, n):
    asked = {(a, b) for (a, b, _) in obs}
    rest = [p for p in pairs if p not in asked]
    if not rest:
        return None
    best = None
    for (a, b) in rest:
        yes = sum(1 for S in V if (reach_cache[S][a] >> b) & 1)
        m = max(yes, len(V) - yes)
        if best is None or m < best[0]:
            best = (m, (a, b))
    return best[1]


def main():
    global H_all, reach_cache
    L = []
    t0 = time.perf_counter()
    n = 16
    budgets = (1, 2, 4, 8, 16, 32, 64)
    acc = {1: {b: [] for b in budgets}, 2: {b: [] for b in budgets}, 3: {b: [] for b in budgets}}
    ex = {1: [], 2: [], 3: []}
    rng = random.Random(5)
    for g in range(6):
        adj = dag(n, rng)
        S = identifiable_set(adj, n, rng, 2)
        pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
        Rt = reach(adj, S, n)
        H_all = hyp_space(n, 2)
        reach_cache = {T: reach(adj, T, n) for T in H_all}
        for arm, fn in ((2, order_random), (3, order_active)):
            res, e = run_arm(fn, adj, n, S, pairs, Rt)
            for b in budgets:
                if b in res:
                    acc[arm][b].append(res[b][0])
            if e:
                ex[arm].append(e)
        # arm1: 라벨 예산별 MLP
        order = pairs[:]
        random.Random(9 + g).shuffle(order)
        for b in budgets:
            labels = {}
            for (a, bb) in order[:b]:
                labels[(a, bb)] = 1 if (Rt[a] >> bb) & 1 else 0
            acc[1][b].append(arm_mlp(adj, n, pairs, labels, b))
    for arm, name in ((1, 'mlp'), (2, 'vspace_random'), (3, 'vspace_active')):
        row = ' '.join('%d:%.3f' % (b, sum(acc[arm][b]) / max(1, len(acc[arm][b]))) for b in budgets)
        L.append('SE arm=%s %s' % (name, row))
    L.append('SE exact_labels random=%s active=%s' % (ex[2], ex[3]))
    # 0.95 도달 최소 예산 (그래프별) — 헤드라인 지표
    def cross(arm_):
        out = []
        for gi in range(len(acc[arm_][1])):
            hit = next((b for b in budgets if acc[arm_][b][gi] >= 0.95), None)
            out.append(hit)
        return out
    L.append('SE labels_to_0.95 mlp=%s random=%s active=%s' % (cross(1), cross(2), cross(3)))
    a16 = sum(acc[3][16]) / len(acc[3][16]); r16 = sum(acc[2][16]) / len(acc[2][16])
    L.append('SE-SUMMARY arm3(active)@16=%.3f arm2(random)@16=%.3f arm1(mlp)@16=%.3f wall=%.1fs'
             % (a16, r16, sum(acc[1][16]) / len(acc[1][16]), time.perf_counter() - t0))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/sample_eff.json').write_text(json.dumps({'wall': time.perf_counter() - t0}, indent=1) + '\n')


if __name__ == '__main__':
    main()
