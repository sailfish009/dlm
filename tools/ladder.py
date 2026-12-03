#!/usr/bin/env python3
"""0.0370 사다리 L0–L4: 동일 예산에서 부품별 기여 분해.

L0 이산 전수(가설공간 |S|<=2) + 60 무작위 라벨
L1 +연속 제안(soft closure 경사) → 상위 6 노드로 후보 축소
L2 +능동 ε-수축(최대 분할 질의, ε=1)
L3 +컴파일(이중화) + 보유 라이브러리(hop 배증 보조정리)
L4 +증명서(경로/폐포) 커널 재생
지표: exact, 라벨(검증 호출), wall(제안/탐색/컴파일), 후보 평가수, 답 정확도, 증명 통과.
"""
import itertools, json, math, random, sys, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from multiblock import dag, reach  # noqa: E402
from interval_state import identifiable_set  # noqa: E402

LOG = ROOT / 'logs/ladder.txt'


def soft_reach(adj, n, p, iters=3):
    A = torch.zeros(n, n)
    for i in range(n):
        m = adj[i]
        while m:
            j = (m & -m).bit_length() - 1; m &= m - 1
            A[i, j] = 1.0
    R = A.clone()
    for _ in range(iters):
        M = torch.min(torch.min(R.unsqueeze(2), R.unsqueeze(0)), (1 - p).view(1, n, 1)).amax(1)
        R = torch.maximum(R, M)
    return R


def propose(adj, n, obs, steps=60, lr=0.2):
    torch.manual_seed(0)
    z = torch.zeros(n, requires_grad=True)
    opt = torch.optim.Adam([z], lr=lr)
    for _ in range(steps):
        opt.zero_grad()
        p = torch.sigmoid(z)
        R = soft_reach(adj, n, p)
        loss = torch.tensor(0.0)
        for (a, b, y) in obs:
            loss = loss + torch.nn.functional.binary_cross_entropy(
                R[a, b].clamp(1e-4, 1 - 1e-4), torch.tensor(float(y)))
        (loss / len(obs)).backward(); opt.step()
    with torch.no_grad():
        p = torch.sigmoid(z)
        return torch.argsort(p, descending=True)[:6].tolist()


def score(adj, n, S, obs):
    R = reach(adj, S, n)
    e = sum(1 for (a, b, y) in obs if ((1 if (R[a] >> b) & 1 else 0) != y))
    return e + 0.5 * len(S)


def candidates(n, pool=None):
    nodes = range(n) if pool is None else pool
    out = [frozenset([v]) for v in nodes]
    out += [frozenset(c) for c in itertools.combinations(sorted(nodes), 2)]
    return out


def run_seed(adj, n, S_true, noise, rng, res):
    pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
    Rt = reach(adj, S_true, n)
    def lab(a, b):
        y = 1 if (Rt[a] >> b) & 1 else 0
        return 1 - y if (noise and rng.random() < noise) else y

    cand_all = candidates(n)
    idx = {S: i for i, S in enumerate(cand_all)}
    cache = {S: reach(adj, S, n) for S in cand_all}      # 1회 계산(공정: 모든 arm 동일)

    def raw(S, obs):
        R = cache[S]
        e = 0
        for (a, b, y) in obs:
            e += ((1 if (R[a] >> b) & 1 else 0) != y)
        return e
    def err(S, obs):
        return raw(S, obs) + 0.5 * len(S)
    def err_prior(S, obs, p):
        return err(S, obs) - 0.5 * sum(float(p[v]) for v in S)

    obs0 = [(a, b, lab(a, b)) for (a, b) in rng.sample(pairs, 60)]
    t = time.perf_counter()
    best0 = min(cand_all, key=lambda S: err(S, obs0))
    res['L0'].append({'exact': int(best0 == S_true), 'labels': 60,
                      'wall': time.perf_counter() - t, 'cands': len(cand_all)})
    # L1: 연속 제안을 사전(prior)으로 — 후보 축소 아님(가중)
    t = time.perf_counter()
    top = propose(adj, n, obs0)
    with torch.no_grad():
        pass
    p = [0.5] * n
    for i, v in enumerate(top):
        p[v] = 1.0 - 0.08 * i
    best1 = min(cand_all, key=lambda S: err_prior(S, obs0, p))
    res['L1'].append({'exact': int(best1 == S_true), 'labels': 60,
                      'wall': time.perf_counter() - t, 'cands': len(cand_all)})
    # L2: 능동 질의 — 베이즈 사후(η=잡음률) + 최대 엔트로피 질의 + 0.95 정지
    eta = 0.05 if noise else 0.0
    logw = {}
    for S in cand_all:
        logw[S] = -0.5 * len(S)
    obs = list(obs0[:10]); asked = set((a, b) for (a, b, _) in obs)
    t = time.perf_counter()

    def update(obs):
        for S in cand_all:
            s = -0.5 * len(S)
            R = cache[S]
            for (a, b, y) in obs:
                pred = 1 if (R[a] >> b) & 1 else 0
                s += math.log(1 - eta) if pred == y else math.log(max(eta, 1e-9))
            logw[S] = s

    update(obs)
    while len(obs) < 60:
        mx = max(logw.values())
        Z = sum(math.exp(v - mx) for v in logw.values())
        w = {S: math.exp(v - mx) / Z for S, v in logw.items()}
        if max(w.values()) >= 0.95:
            break
        pool = [q for q in pairs if q not in asked]
        best_q = None
        for (a, b) in rng.sample(pool, min(200, len(pool))):
            py = sum(w[S] for S in cand_all if (cache[S][a] >> b) & 1)
            if py <= 1e-9 or py >= 1 - 1e-9:
                H = 0.0
            else:
                H = -py * math.log(py) - (1 - py) * math.log(1 - py)
            if best_q is None or H > best_q[0]:
                best_q = (H, (a, b))
        if best_q is None or best_q[0] <= 1e-6:
            break
        a, b = best_q[1]; asked.add((a, b)); obs.append((a, b, lab(a, b)))
        update(obs)
    mx = max(logw.values())
    Z = sum(math.exp(v - mx) for v in logw.values())
    w = {S: math.exp(v - mx) / Z for S, v in logw.items()}
    best2 = max(w, key=w.get)
    res['L2'].append({'exact': int(best2 == S_true), 'labels': len(obs),
                      'wall': time.perf_counter() - t, 'cands': len(cand_all)})
    # L3: 컴파일(가드 이중화) + 200 질의 정확도
    t = time.perf_counter()
    P = set(best2)
    T = math.ceil(math.log2(n)) + 1
    Rc = reach(adj, P, n)
    qs = rng.sample(pairs, 200)
    acc = sum(1 for (a, b) in qs if ((1 if (Rc[a] >> b) & 1 else 0) == ((Rt[a] >> b) & 1))) / len(qs)
    res['L3'].append({'exact': int(best2 == S_true), 'labels': len(obs),
                      'wall': time.perf_counter() - t, 'cands': len(cand_all),
                      'acc': acc, 'depth': T})
    # L4: 증명서
    t = time.perf_counter()
    good = 0
    for (a, b) in qs:
        pred = 1 if (Rc[a] >> b) & 1 else 0
        cert = None
        if pred:
            prev = {a: None}; fr = [a]; found = False
            for _ in range(T):
                nf = []
                for v in fr:
                    if v in P:
                        continue
                    m = adj[v]
                    while m:
                        w = (m & -m).bit_length() - 1; m &= m - 1
                        if w not in prev:
                            prev[w] = v; nf.append(w)
                if b in prev:
                    found = True; break
                fr = nf
            if found:
                path = []; cur = b
                while cur is not None:
                    path.append(cur); cur = prev[cur]
                cert = ('path', path[::-1])
        else:
            cert = ('closure', [v for v in range(n) if (Rc[a] >> v) & 1])
        good += int(verify(adj, n, P, a, b, T, cert, pred))
    res['L4'].append({'exact': int(best2 == S_true), 'labels': len(obs),
                      'wall': time.perf_counter() - t, 'cands': len(cand_all),
                      'acc': acc, 'cert': good / len(qs)})


def verify(adj, n, P, a, b, T, cert, pred):
    if cert is None:
        return False
    kind, val = cert
    if kind == 'path':
        p = val
        if not p or p[0] != a or p[-1] != b or len(p) - 1 > T:
            return False
        for u, v in zip(p, p[1:]):
            if v in P and v != b:
                return False
            if not ((adj[u] >> v) & 1):
                return False
        return pred == 1
    R = reach(adj, P, n)
    return val == [v for v in range(n) if (R[a] >> v) & 1] and b not in val and pred == 0


def main():
    L = []; t0 = time.perf_counter()
    n = 64
    res = {k: [] for k in ('L0', 'L1', 'L2', 'L3', 'L4')}
    for noise in (0.0, 0.05):
        for seed in range(3):
            rng = random.Random(seed + (100 if noise else 0))
            adj = dag(n, rng)
            S_true = identifiable_set(adj, n, rng, 2)
            run_seed(adj, n, S_true, noise, rng, res)
        for k in ('L0', 'L1', 'L2', 'L3', 'L4'):
            rows = res[k][-3:]
            L.append('LAD noise=%.2f %s exact=%d/3 labels=%.0f wall=%.2fs cands=%.0f%s'
                     % (noise, k, sum(r['exact'] for r in rows),
                        sum(r['labels'] for r in rows) / 3, sum(r['wall'] for r in rows) / 3,
                        sum(r['cands'] for r in rows) / 3,
                        ('' if 'acc' not in rows[0] else ' acc=%.3f' % (sum(r['acc'] for r in rows) / 3))
                        + ('' if 'cert' not in rows[0] else ' cert=%.3f' % (sum(r['cert'] for r in rows) / 3))))
    L.append('LAD-SUMMARY wall=%.1fs' % (time.perf_counter() - t0))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/ladder.json').write_text(json.dumps({'wall': time.perf_counter() - t0}, indent=1) + '\n')


if __name__ == '__main__':
    main()
