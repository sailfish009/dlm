#!/usr/bin/env python3
"""0.0368 ⑧ 증명 항 출력 + ⑨ 라이브러리 누적.

⑧ 출력 = 스칼라 → 검증 가능한 증명서(경로). 커널(체커)이 재생.
   - 양성: a→b 경로(간선 목록, 차단노드 내부 불가, 길이 ≤L)
   - 음성: ≤L 도달 폐포 집합(재생으로 "b 없음" 확인)
   - 오염 증명서 10% 주입 → 체커가 거부해야(기제 게이트)
⑨ 라이브러리 누적: 태스크 시퀀스 d=2..8에서 표현 탐색(깊이≤3), 발견된 연산자를
   라이브러리에 편입. 편입 유무에 따른 누적 탐색 노드·재사용 히트·T(깊이) 비교.
"""
import json, random, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/proof_lib.txt'


# ---------- ⑧ 증명서 ----------
def chain(n):
    adj = [0] * n
    for i in range(n - 1):
        adj[i] |= 1 << (i + 1)
    return adj


def reach(adj, n, blocked, steps):
    out = [0] * n
    for s in range(n):
        seen = 1 << s; fr = seen
        for _ in range(steps):
            nxt = 0; f = fr
            while f:
                v = (f & -f).bit_length() - 1; f &= f - 1
                if v in blocked:
                    continue
                nxt |= adj[v]
            nxt &= ~seen; seen |= nxt; fr = nxt
            if not fr:
                break
        out[s] = seen
    return out


def make_cert(adj, n, blocked, a, b, L, R):
    """양성: BFS 경로. 음성: 폐포 집합."""
    ok = bool((R[a] >> b) & 1)
    if ok:
        prev = {a: None}; fr = [a]
        for _ in range(L):
            nf = []
            for v in fr:
                if v in blocked:
                    continue
                m = adj[v]
                while m:
                    w = (m & -m).bit_length() - 1; m &= m - 1
                    if w not in prev:
                        prev[w] = v; nf.append(w)
            if b in prev:
                break
            fr = nf
        if b not in prev:
            return None
        path = []; cur = b
        while cur is not None:
            path.append(cur); cur = prev[cur]
        return {'kind': 'path', 'path': path[::-1]}
    return {'kind': 'closure', 'set': [v for v in range(n) if (R[a] >> v) & 1]}


def check_cert(adj, n, blocked, a, b, L, cert):
    """반환: (증명서 유효, 증명하는 답)."""
    if cert is None:
        return (False, None)
    if cert['kind'] == 'path':
        p = cert['path']
        if not p or p[0] != a or p[-1] != b or len(p) - 1 > L:
            return (False, None)
        for u, v in zip(p, p[1:]):
            if v in blocked and v != b:   # 차단 노드는 통과 불가(도달은 허용)
                return (False, None)
            if not ((adj[u] >> v) & 1):
                return (False, None)
        return (True, True)
    # 폐포 증명: 주어진 집합이 실제 ≤L 폐포와 정확히 일치하고 b가 없어야
    R = reach(adj, n, blocked, L)
    ok = cert['set'] == [v for v in range(n) if (R[a] >> v) & 1] and b not in cert['set']
    return (ok, False if ok else None)


def part_proof(L_):
    rng = random.Random(0)
    n = 16
    adj = chain(n)
    blocked = {5, 11}
    T = 6
    R = reach(adj, n, blocked, T)
    good = bad = 0
    corrupted_rejected = 0
    certs = 0
    for _ in range(80):
        a = rng.randrange(n); b = rng.randrange(n)
        if a == b:
            continue
        ans = bool((R[a] >> b) & 1)
        cert = make_cert(adj, n, blocked, a, b, T, R)
        if cert is None:
            continue
        certs += 1
        v, proved = check_cert(adj, n, blocked, a, b, T, cert)
        good += int(v and proved == ans)
        # 오염: 경로 1개 간선 무작위 변경 / 폐포 집합 1개 원소 제거
        c = dict(cert)
        if c['kind'] == 'path':
            p = list(c['path'])
            if len(p) >= 3:
                i = rng.randrange(1, len(p) - 1)
                p[i] = rng.randrange(n)
            c['path'] = p
        else:
            s = list(c['set'])
            if s:
                s.pop(rng.randrange(len(s)))
            c['set'] = s
        rejected = not check_cert(adj, n, blocked, a, b, T, c)[0]
        corrupted_rejected += int(rejected)
    L_.append('PROOF certs=%d check_pass=%d/%d corrupted_rejected=%d/%d scalar_certifiable=0'
              % (certs, good, certs, corrupted_rejected, certs))


# ---------- ⑨ 라이브러리 누적 ----------
def closure_d(adj, n, d):
    R = [0] * n
    cur = [1 << i for i in range(n)]
    for _ in range(d):
        nxt = [0] * n
        for i in range(n):
            acc = 0; m = cur[i]
            while m:
                v = (m & -m).bit_length() - 1; m &= m - 1
                acc |= adj[v]
            nxt[i] = acc
        for i in range(n):
            cur[i] |= nxt[i]
    for i in range(n):
        R[i] = cur[i] & ~(1 << i)
    return R


def eq(A, B):
    return all((a | b) == b and (b | a) == a for a, b in zip(A, B))


def search(target, lib, maxdepth, counter):
    """lib: name -> (matrix, depth). 깊이<=maxdepth 표현 탐색."""
    byd = {}
    for name, (M, d) in lib.items():
        byd.setdefault(d, []).append(name)
    frontier = [(name, d) for name, (M, d) in lib.items()]
    seen = set(n for n, _ in frontier)
    for depth in range(2, maxdepth + 1):
        new = []
        for (n1, d1) in frontier:
            for n2 in byd.get(depth - d1, []):
                for op in ('comp', 'union', 'gate'):
                    key = (op, n1, n2) if op == 'comp' else (op,) + tuple(sorted([n1, n2], key=str))
                    if key in seen:
                        continue
                    seen.add(key)
                    counter[0] += 1
                    M = lib[n1][0]
                    N = lib[n2][0]
                    if op == 'comp':
                        out = []
                        for i in range(len(M)):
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
                        return (op, n1, n2), depth
                    new.append((key, out))
        for (k, out) in new:
            lib[k] = (out, depth)
            byd.setdefault(depth, []).append(k)
            frontier.append((k, depth))
    return None


def part_lib(L_):
    n = 16
    adj = chain(n)
    tasks = [2, 3, 4, 5, 6, 8]

    # (a) 라이브러리 성장: 발견된 보조정리를 원자로 편입, hop 배증(d=2,4,8)만 유지
    l1 = {'U': (adj, 1)}
    cnt1 = [0]; hits = 0; depths = []; solved1 = 0
    for d in tasks:
        tgt = closure_d(adj, n, d)
        res = search(tgt, l1, 3, cnt1)
        if res:
            expr, dep = res
            solved1 += 1
            depths.append(dep)
            hits += int(any(isinstance(x, tuple) for x in expr))
            if d in (2, 4, 8):
                l1[('L%d' % d,)] = (tgt, 1)

    # (b) 성장 없음: {U}만, 깊이<=3
    cnt0 = [0]; solved0 = 0
    for d in tasks:
        tgt = closure_d(adj, n, d)
        res = search(tgt, {'U': (adj, 1)}, 3, cnt0)
        solved0 += int(res is not None)

    L_.append('LIB growth solved=%d/%d nodes=%d nodes_per_solved=%.1f depths=%s hits=%d lib_size=%d'
              % (solved1, len(tasks), cnt1[0], cnt1[0] / max(1, solved1), depths, hits, len(l1)))
    L_.append('LIB no_growth solved=%d/%d nodes=%d nodes_per_solved=%s'
              % (solved0, len(tasks), cnt0[0], ('%.1f' % (cnt0[0] / solved0)) if solved0 else 'inf'))


def main():
    L_ = []
    t0 = time.perf_counter()
    part_proof(L_)
    part_lib(L_)
    L_.append('PROOF-SUMMARY wall=%.1fs' % (time.perf_counter() - t0))
    print('\n'.join(L_))
    LOG.write_text('\n'.join(L_) + '\n')
    (ROOT / 'logs/proof_lib.json').write_text(json.dumps({'wall': time.perf_counter() - t0}, indent=1) + '\n')


if __name__ == '__main__':
    main()
