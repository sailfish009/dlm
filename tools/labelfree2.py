#!/usr/bin/env python3
"""0.0373 수정 라벨-프리: 진짜 S1(상각 연역) + 불변 라이브러리 MDL 보유. 5시드.

S1 (상각 연역): 커널이 스스로 만든 폐포를 목표로 저비용 예측기 학습(외부 라벨 0).
   질의 300개를 (a) 순수 커널 (b) 예측기+저신뢰만 커널 로 답해
   커널 호출 수와 커널 일치율을 측정.
S2 (압축): 라이브러리 보유 3-arm — 무보유 / 전부 / 압축(새 거리 커버만).
   lib는 호출마다 불변 복사(인플레이스 누수 제거). 하드코딩 (2,4,8) 없음.
5시드, 중앙값[최소-최대] 보고.
"""
import copy, json, math, random, sys, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from multiblock import dag, reach  # noqa: E402

LOG = ROOT / 'logs/labelfree2.txt'


# ---------- S1: 상각 연역 ----------
def two_hop(adj, n):
    out = [0] * n
    for i in range(n):
        acc = 0; m = adj[i]
        while m:
            v = (m & -m).bit_length() - 1; m &= m - 1
            acc |= adj[v]
        out[i] = acc
    return out


def feats(adj, adj2, n, P, a, b):
    ideg = [0] * n; odeg = [0] * n
    for i in range(n):
        m = adj[i]; odeg[i] = bin(m).count('1')
        while m:
            j = (m & -m).bit_length() - 1; m &= m - 1
            ideg[j] += 1
    return [float((adj[a] >> b) & 1), float((adj2[a] >> b) & 1),
            float(a in P), float(b in P), ideg[a] / n, odeg[a] / n,
            ideg[b] / n, odeg[b] / n, bin(adj2[a]).count('1') / n]


def s1_amortized(n, seed, P, Q=300, train=400):
    rng = random.Random(seed)
    adj = dag(n, rng)
    adj2 = two_hop(adj, n)
    R = reach(adj, P, n)                      # 커널(공리 전개) — 목표 생성기
    pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
    tr = rng.sample(pairs, train)
    X = torch.tensor([feats(adj, adj2, n, P, a, b) for (a, b) in tr])
    Y = torch.tensor([float((R[a] >> b) & 1) for (a, b) in tr])
    m = torch.nn.Sequential(torch.nn.Linear(9, 16), torch.nn.ReLU(), torch.nn.Linear(16, 1))
    opt = torch.optim.Adam(m.parameters(), lr=0.05)
    for _ in range(200):
        opt.zero_grad()
        loss = torch.nn.functional.binary_cross_entropy_with_logits(m(X).squeeze(-1), Y)
        loss.backward(); opt.step()
    qs = rng.sample([p for p in pairs if p not in tr], Q)
    with torch.no_grad():
        p = torch.sigmoid(m(torch.tensor([feats(adj, adj2, n, P, a, b) for (a, b) in qs])).squeeze(-1))
    true = torch.tensor([float((R[a] >> b) & 1) for (a, b) in qs])
    pred = (p > 0.5).float()
    agree = float((pred == true).float().mean())
    conf = (p - 0.5).abs()
    calls = int((conf < 0.15).sum())           # 저신뢰만 커널 호출
    esc = conf < 0.15
    if int((~esc).sum()) > 0:
        silent_err = float(((pred != true) & ~esc).float().sum()) / int((~esc).sum())
    else:
        silent_err = 0.0
    return agree, calls, Q, silent_err


# ---------- S2: 불변 라이브러리 + MDL 보유 ----------
def closure_d(adj, n, d):
    cur = [1 << i for i in range(n)]
    for _ in range(d):
        nxt = [0] * n
        for i in range(n):
            acc = 0; m = cur[i]
            while m:
                v = (m & -m).bit_length() - 1; m &= m - 1
                acc |= adj[v]
            nxt[i] = acc
        cur = [c | x for c, x in zip(cur, nxt)]
    return [c & ~(1 << i) for i, c in enumerate(cur)]


def eq(A, B):
    return all((a | b) == b and (b | a) == a for a, b in zip(A, B))


def span(M, n):
    return max(bin(M[i]).count('1') for i in range(n))


def search_immutable(target, lib, maxdepth, counter, n):
    """lib는 불변 복사본. 반환: (expr, depth, out) 또는 None. lib 변이 없음."""
    local = dict(lib)
    byd = {}
    for name, (M, d) in local.items():
        byd.setdefault(d, []).append(name)
    frontier = [(name, d) for name, (M, d) in local.items()]
    seen = set(local)
    for depth in range(2, maxdepth + 1):
        new = []
        for (n1, d1) in frontier:
            for n2 in byd.get(depth - d1, []):
                for op in ('comp', 'union', 'gate'):
                    key = (op, n1, n2) if op == 'comp' else (op,) + tuple(sorted([n1, n2], key=str))
                    if key in seen:
                        continue
                    seen.add(key); counter[0] += 1
                    M = local[n1][0]; N = local[n2][0]
                    if op == 'comp':
                        out = []
                        for i in range(n):
                            acc = 0; m = M[i]
                            while m:
                                v = (m & -m).bit_length() - 1; m &= m - 1
                                acc |= N[v]
                            out.append(acc)
                    elif op == 'union':
                        out = [m | k for m, k in zip(M, N)]
                    else:
                        out = [m & k for m, k in zip(M, N)]
                    if eq(out, target):
                        return key, depth, out
                    new.append((key, out))
        for (k, out) in new:
            local[k] = (out, depth); byd.setdefault(depth, []).append(k); frontier.append((k, depth))
    return None


def s2_arm(policy, n, seed, tasks=(2, 3, 4, 5, 6, 8)):
    rng = random.Random(seed)
    adj = dag(n, rng)
    lib = {'U': (adj, 1)}
    best_span = span(adj, n)
    c = [0]; solved = 0; depths = []
    for d in tasks:
        tgt = closure_d(adj, n, d)
        r = search_immutable(tgt, lib, 3, c, n)
        if not r:
            continue
        expr, dep, out = r
        solved += 1; depths.append(dep)
        if policy == 'none':
            continue
        if policy == 'all':
            lib[('K', len(lib))] = (out, 1)
        else:  # compress: 새 거리 커버(span 증가)일 때만 보유
            sp = span(out, n)
            if sp > best_span:
                best_span = sp
                lib[('K', len(lib))] = (out, 1)
    return solved, c[0], depths, len(lib)


def stats(xs):
    xs = sorted(xs)
    med = xs[len(xs) // 2]
    return med, xs[0], xs[-1]


def main():
    L = []; t0 = time.perf_counter()
    n = 64
    # S1: 5시드
    ag, cl, se_l = [], [], []
    for seed in range(5):
        rng = random.Random(seed)
        adj = dag(n, rng)
        P = set(rng.sample(range(n), 2))
        a, c, Q, se = s1_amortized(n, seed, P)
        ag.append(a); cl.append(c / Q); se_l.append(se)
    m1, lo1, hi1 = stats(ag); m2, lo2, hi2 = stats(cl)
    m3, lo3, hi3 = stats(se_l)
    L.append('LF2 S1 amortized agree=%.3f[%.3f-%.3f] kernel_call_frac=%.3f[%.3f-%.3f] silent_err=%.3f[%.3f-%.3f] labels=0'
             % (m1, lo1, hi1, m2, lo2, hi2, m3, lo3, hi3))
    # S2: 3정책 × 5시드
    for pol in ('none', 'all', 'compress'):
        sv, nd, libs = [], [], []
        for seed in range(5):
            s, c, dep, nl = s2_arm(pol, n, seed)
            sv.append(s); nd.append(c); libs.append(nl)
        ms, los, his = stats(sv); mn, lon, hin = stats(nd)
        L.append('LF2 S2 policy=%s solved=%d[%d-%d] nodes=%d[%d-%d] lib_size=%s'
                 % (pol, ms, los, his, mn, lon, hin, libs))
    L.append('LF2-SUMMARY wall=%.1fs' % (time.perf_counter() - t0))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/labelfree2.json').write_text(json.dumps({'wall': time.perf_counter() - t0}, indent=1) + '\n')


if __name__ == '__main__':
    main()
