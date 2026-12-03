#!/usr/bin/env python3
"""0.0363 역축 ②: 목표-구동 역방향 마스크 (Magic-Set Attention).

전 쌍 이중화 폐포 T=(U∘G∘U) vs 질의 (a,b) 역방향 원뿔(F(a)∩B(b))로 제한한 폐포.
지표: 조인 수(실제 검사한 (i,k) 쌍), 정확도 일치(전 쌍 대비), wall.
정직: 국소 질의는 마스크가 이기고, 전 쌍(all-pairs)은 전량 폐포가 이긴다(양방향 보고).
"""
import json, random, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/rev_mask.txt'


def gen_chain(n, rng, shortcuts=0.15):
    """사슬 + 앞방향 지름길 (DAG). 인접 비트마스크."""
    adj = [0] * n
    radj = [0] * n
    for i in range(n - 1):
        adj[i] |= 1 << (i + 1); radj[i + 1] |= 1 << i
    for i in range(n):
        for _ in range(int(n * shortcuts)):
            j = rng.randrange(i + 1, min(n, i + 1 + max(2, n // 8))) if i + 1 < n else None
            if j is not None:
                adj[i] |= 1 << j; radj[j] |= 1 << i
    return adj, radj


def steps(mask):
    c = 0
    while mask:
        mask &= mask - 1; c += 1
    return c


def cone(adj, n, a):
    seen = 1 << a; fr = seen
    while fr:
        nxt = 0; f = fr
        while f:
            v = (f & -f).bit_length() - 1; f &= f - 1
            nxt |= adj[v]
        nxt &= ~seen; seen |= nxt; fr = nxt
    return seen


def full_closures(adj, n, L):
    """≤L 도달 폐포를 이중화로. 조인 수 = Σ_i Σ_{k∈R_i} |R_k| (실제 확장)."""
    R = [adj[i] & ~(1 << i) for i in range(n)]
    joins = sum(steps(R[i]) for i in range(n))
    span = 1
    while span * 2 <= L:
        NR = [0] * n; nj = 0
        for i in range(n):
            acc = R[i]; m = R[i]
            while m:
                k = (m & -m).bit_length() - 1; m &= m - 1
                acc |= R[k]; nj += steps(R[k])
            NR[i] = acc & ~(1 << i)
        R = NR; joins += nj; span *= 2
    return R, joins


def masked_closure(adj, radj, n, a, L):
    """질의 (a,b)에 무관한 전방/역방향 원뿔은 b별로 계산; 여기서는 S=F(a)∩B(b)."""
    F = cone(adj, n, a)
    return F


def masked_query(adj, radj, n, a, b, L):
    F = cone(adj, n, a)
    B = cone(radj, n, b)
    S = F & B
    # S 내부에서 a→b 도달 (≤L 홉)
    seen = 1 << a; fr = seen; joins = 0; hop = 0
    while fr and hop < L:
        nxt = 0; f = fr
        while f:
            v = (f & -f).bit_length() - 1; f &= f - 1
            nxt |= adj[v] & S; joins += 1
        nxt &= ~seen; seen |= nxt; fr = nxt; hop += 1
    return bool((seen >> b) & 1), joins + steps(F) + steps(B)


def main():
    L = []
    t0 = time.perf_counter()
    for n in (64, 256):
        rng = random.Random(0)
        adj, radj = gen_chain(n, rng)
        Lh = n // 2
        R, full_joins = full_closures(adj, n, Lh)
        # 국소 질의 256개: (a, a+d), d∈[1,8]
        qs = []
        for _ in range(256):
            a = rng.randrange(n - 9)
            qs.append((a, a + rng.randint(1, 8)))
        mism = 0; mjoins = 0
        for (a, b) in qs:
            ans, j = masked_query(adj, radj, n, a, b, Lh)
            mjoins += j
            mism += int(ans != bool((R[a] >> b) & 1))
        # 전 쌍 대조: 마스크 총비용(전 쌍 질의 시)
        allpairs = [(a, b) for a in range(n) for b in range(a + 1, n)]
        ap_joins = 0
        for (a, b) in allpairs[:min(len(allpairs), 2000)]:
            _, j = masked_query(adj, radj, n, a, b, Lh)
            ap_joins += j
        scale = len(allpairs) / min(len(allpairs), 2000)
        L.append('RM n=%d full_joins=%d masked_local_joins=%d ratio=%.1fx mismatch=%d | allpairs_est=%d (mask/full=%.2fx)'
                 % (n, full_joins, mjoins, full_joins / max(1, mjoins), mism,
                    int(ap_joins * scale), ap_joins * scale / full_joins))
    dt = time.perf_counter() - t0
    L.append('RM-SUMMARY wall=%.1fs' % dt)
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/rev_mask.json').write_text(json.dumps({'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
