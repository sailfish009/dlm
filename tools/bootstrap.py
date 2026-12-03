#!/usr/bin/env python3
"""0.0357 2-관계 부트스트랩: B=R0∘G∘R1 발견 → 라이브러리 편입 → B⁺를 O(log n)에.

1) 1단계: 목표 B(T=1, replace)를 문법이 발견.
2) 편입: B를 prims에 추가.
3) 2단계: 목표 B⁺(교대 게이트 폐포, BFS 독립 계산)를 B 위에서 발견.
대조: 편입 전(깊이 ≤3, B 없음)에는 B⁺ 도달 불가(무해) vs 편입 후 O(log n).
"""
import json, math, random, sys, time
from pathlib import Path
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from grammar import (comp, gate, ev, enumerate_exprs, run, score, canon, size)  # noqa: E402

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/bootstrap.txt'


def alternating(n, seed, p=0.35):
    """긴 지름: 짝수 i의 (i,i+1)은 R0, 홀수 i의 (i,i+1)은 R1 (교대 사슬)."""
    R0 = torch.zeros(n, n); R1 = torch.zeros(n, n)
    for i in range(n - 1):
        if i % 2 == 0:
            R0[i, i + 1] = 1.0
        else:
            R1[i, i + 1] = 1.0
    return R0, R1


def alt_closure(R0, R1, blocked, n):
    """(R0 G R1)^+ 교대 도달: BFS 상태 (v, parity)."""
    out = torch.zeros(n, n)
    for a in range(n):
        seen = {(a, 0)}
        stack = [(a, 0)]
        while stack:
            v, par = stack.pop()
            if v in blocked and v != a:
                continue          # 차단 노드는 통과 불가(도달은 허용)
            E = R0 if par == 0 else R1
            for w in range(n):
                if E[v, w] > 0.5 and (w, 1 - par) not in seen:
                    seen.add((w, 1 - par))
                    stack.append((w, 1 - par))
        for (v, par) in seen:
            if par == 0 and v != a:
                out[a, v] = 1.0
    return out


def main():
    L = []
    t0 = time.perf_counter()
    n = 32
    R0, R1 = alternating(n, 3)
    z = 15
    blocked = {z}
    p = torch.zeros(n); p[z] = 1.0
    B = gate(R0, R1, p)                      # R0 ∘ G ∘ R1
    target_B = (B > 0.5).float()
    target_Bp = alt_closure(R0, R1, blocked, n)

    # 1단계: B 발견 (T=1, replace)
    prims1 = ('R0', 'R1', 'R0t', 'R1t', 'U')
    env1 = {'R0': R0, 'R1': R1, 'R0t': R0.t(), 'R1t': R1.t(), 'U': R0}
    exprs1 = enumerate_exprs(prims1, 3)
    hitsB = []
    for e in exprs1:
        pred = run(e, 'replace', 1, env1, p, R0)
        if score(pred, target_B) == (0, 0):
            hitsB.append((size(e), canon(e)))
    hitsB.sort()
    L.append('BOOT stage1 B_hits=%d first=%s' % (len(hitsB), hitsB[0] if hitsB else None))
    assert hitsB, 'B not found'

    # 편입: B를 prims에 추가
    env2 = dict(env1); env2['B'] = B
    prims2 = prims1 + ('B',)
    exprs2 = enumerate_exprs(prims2, 3)

    # 편입 전: B 없이 B⁺ 도달 시도 (T<=8)
    hit_before = []
    for T in range(1, 9):
        for e in exprs1:
            for shell in ('union', 'replace'):
                pred = run(e, shell, T, env1, p, R0)
                if score(pred, target_Bp) == (0, 0):
                    hit_before.append((T, canopy := canon(e), shell)); break
            if hit_before: break
        if hit_before: break
    L.append('BOOT before_library hits=%s' % (hit_before[:1] if hit_before else []))

    # 편입 후: B 위에서 B⁺ (union)
    hit_after = []
    for T in range(1, 9):
        for e in exprs2:
            for shell in ('union', 'replace'):
                pred = run(e, shell, T, env2, p, B)
                if score(pred, target_Bp) == (0, 0):
                    hit_after.append((T, canon(e), shell)); break
            if hit_after: break
        if hit_after: break
    L.append('BOOT after_library hits=%s (ceil(log2 n)=%d)'
             % (hit_after[:1] if hit_after else [], math.ceil(math.log2(n))))
    assert hit_after, 'no hit after bootstrap'
    assert not hit_before, 'library should be necessary'

    dt = time.perf_counter() - t0
    L.append('BOOT-SUMMARY B_found=%s before=0 after_T=%d expr=%s wall=%.1fs'
             % (hitsB[0][1], hit_after[0][0], hit_after[0][1], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/bootstrap.json').write_text(json.dumps(
        {'B': hitsB[0][1], 'after_T': hit_after[0][0], 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
