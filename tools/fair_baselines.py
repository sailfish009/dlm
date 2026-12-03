#!/usr/bin/env python3
"""0.0371 공정 기준선: 순수 신경 vs 순수 이산 vs 결합, 동일 예산(라벨 60).

N (순수 신경): GNN 2층(차수 특징 → 이웃 평균) → 노드 차단 확률 p(v)
   학습: soft closure 도달성 BCE(라벨 60). 답: p 상위 2 → 컴파일 폐포.
D (순수 이산): 전수 가설(|S|<=2, 2080) 오류+MDL 점수 (라벨 60).
C (결합 L4): 능동 베이즈(사후 0.95 정지) + 컴파일 + 증명서 (라벨 <=60).
예산: 라벨 60 동일, wall은 신경 forward 포함해 측정.
"""
import itertools, json, math, random, sys, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from multiblock import dag, reach  # noqa: E402
from interval_state import identifiable_set  # noqa: E402
from ladder import soft_reach, candidates, verify  # noqa: E402

LOG = ROOT / 'logs/fair.txt'


class GNN(torch.nn.Module):
    def __init__(self, n, d=16):
        super().__init__()
        self.n = n
        self.w1 = torch.nn.Linear(2, d)
        self.w2 = torch.nn.Linear(d, d)
        self.out = torch.nn.Linear(d, 1)
    def forward(self, adj, x):
        A = torch.zeros(self.n, self.n)
        for i in range(self.n):
            m = adj[i]
            while m:
                j = (m & -m).bit_length() - 1; m &= m - 1
                A[i, j] = 1.0
        deg = A.sum(1, keepdim=True).clamp(min=1)
        h = torch.relu(self.w1(x))
        for _ in range(2):
            h = torch.relu(self.w2((A @ h) / deg) + h)
        return torch.sigmoid(self.out(h)).squeeze(-1)


def run_GNN(adj, n, obs, S_true, Rt, seed=0, steps=150, lr=0.1):
    torch.manual_seed(seed)
    indeg = torch.zeros(n); odeg = torch.zeros(n)
    for i in range(n):
        m = adj[i]; odeg[i] = bin(m).count('1')
        while m:
            j = (m & -m).bit_length() - 1; m &= m - 1
            indeg[j] += 1
    x = torch.stack([indeg / n, odeg / n], -1)
    m = GNN(n)
    opt = torch.optim.Adam(m.parameters(), lr=lr)
    for _ in range(steps):
        opt.zero_grad()
        p = m(adj, x)
        R = soft_reach(adj, n, p)
        loss = torch.tensor(0.0)
        for (a, b, y) in obs:
            loss = loss + torch.nn.functional.binary_cross_entropy(
                R[a, b].clamp(1e-4, 1 - 1e-4), torch.tensor(float(y)))
        (loss / len(obs)).backward(); opt.step()
    with torch.no_grad():
        p = m(adj, x)
    top2 = set(torch.topk(p, 2).indices.tolist())
    Rc = reach(adj, top2, n)
    return top2, Rc, p


def main():
    L = []; t0 = time.perf_counter()
    n = 64
    for noise in (0.0, 0.05):
        exN = exD = exC = 0
        wN = wD = wC = 0.0
        labC = []
        accN = accC = 0.0
        certC = 0.0
        for seed in range(3):
            rng = random.Random(seed + (100 if noise else 0))
            adj = dag(n, rng); S = identifiable_set(adj, n, rng, 2)
            pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
            Rt = reach(adj, S, n)
            def lab(a, b):
                y = 1 if (Rt[a] >> b) & 1 else 0
                return 1 - y if (noise and rng.random() < noise) else y
            obs = [(a, b, lab(a, b)) for (a, b) in rng.sample(pairs, 60)]
            # N
            t = time.perf_counter(); top2, RcN, _ = run_GNN(adj, n, obs, S, Rt)
            wN += time.perf_counter() - t
            exN += int(top2 == set(S))
            qs = rng.sample(pairs, 200)
            accN += sum(1 for (a, b) in qs if ((1 if (RcN[a] >> b) & 1 else 0) == ((Rt[a] >> b) & 1))) / 200
            # D
            cache = {C: reach(adj, C, n) for C in candidates(n)}
            t = time.perf_counter()
            def err(C):
                R = cache[C]
                return sum(1 for (a, b, y) in obs if ((1 if (R[a] >> b) & 1 else 0) != y)) + 0.5 * len(C)
            bestD = min(cache, key=err)
            wD += time.perf_counter() - t
            exD += int(bestD == S)
            # C: 능동 베이즈
            t = time.perf_counter()
            eta = 0.05 if noise else 0.0
            logw = {C: -0.5 * len(C) for C in cache}
            obs_c = list(obs[:10]); asked = set((a, b) for (a, b, _) in obs_c)
            def upd():
                for C in cache:
                    s = -0.5 * len(C); R = cache[C]
                    for (a, b, y) in obs_c:
                        pred = 1 if (R[a] >> b) & 1 else 0
                        s += math.log(1 - eta) if pred == y else math.log(max(eta, 1e-9))
                    logw[C] = s
            upd()
            while len(obs_c) < 60:
                mx = max(logw.values()); Z = sum(math.exp(v - mx) for v in logw.values())
                w = {C: math.exp(v - mx) / Z for C, v in logw.items()}
                if max(w.values()) >= 0.95:
                    break
                pool = [q for q in pairs if q not in asked]
                bq = None
                for (a, b) in rng.sample(pool, min(150, len(pool))):
                    py = sum(w[C] for C in cache if (cache[C][a] >> b) & 1)
                    H = 0.0 if (py <= 1e-9 or py >= 1 - 1e-9) else -py * math.log(py) - (1 - py) * math.log(1 - py)
                    if bq is None or H > bq[0]:
                        bq = (H, (a, b))
                if bq is None or bq[0] <= 1e-6:
                    break
                a, b = bq[1]; asked.add((a, b)); obs_c.append((a, b, lab(a, b))); upd()
            mx = max(logw.values()); Z = sum(math.exp(v - mx) for v in logw.values())
            w = {C: math.exp(v - mx) / Z for C, v in logw.items()}
            bestC = max(w, key=w.get)
            RcC = reach(adj, bestC, n)
            T = math.ceil(math.log2(n)) + 1
            good = 0
            for (a, b) in qs:
                pred = 1 if (RcC[a] >> b) & 1 else 0
                cert = None
                if pred:
                    prev = {a: None}; fr = [a]; found = False
                    for _ in range(T):
                        nf = []
                        for v in fr:
                            if v in bestC:
                                continue
                            mm = adj[v]
                            while mm:
                                u = (mm & -mm).bit_length() - 1; mm &= mm - 1
                                if u not in prev:
                                    prev[u] = v; nf.append(u)
                        if b in prev:
                            found = True; break
                        fr = nf
                    if found:
                        path = []; cur = b
                        while cur is not None:
                            path.append(cur); cur = prev[cur]
                        cert = ('path', path[::-1])
                else:
                    cert = ('closure', [v for v in range(n) if (RcC[a] >> v) & 1])
                good += int(verify(adj, n, set(bestC), a, b, T, cert, pred))
            wC += time.perf_counter() - t
            exC += int(bestC == S)
            labC.append(len(obs_c))
            accC += sum(1 for (a, b) in qs if ((1 if (RcC[a] >> b) & 1 else 0) == ((Rt[a] >> b) & 1))) / 200
            certC += good / 200
        L.append('FAIR noise=%.2f N(neural) exact=%d/3 labels=60 wall=%.2fs acc=%.3f cert=0'
                 % (noise, exN, wN / 3, accN / 3))
        L.append('FAIR noise=%.2f D(discrete) exact=%d/3 labels=60 wall=%.2fs acc=n/a cert=0'
                 % (noise, exD, wD / 3))
        L.append('FAIR noise=%.2f C(combined) exact=%d/3 labels=%.0f wall=%.2fs acc=%.3f cert=%.3f'
                 % (noise, exC, sum(labC) / 3, wC / 3, accC / 3, certC / 3))
    L.append('FAIR-SUMMARY wall=%.1fs' % (time.perf_counter() - t0))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/fair.json').write_text(json.dumps({'wall': time.perf_counter() - t0}, indent=1) + '\n')


if __name__ == '__main__':
    main()
