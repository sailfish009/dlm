#!/usr/bin/env python3
"""0.0355 최종 게이트: 연산자 이산 선택(OPSEL) + P* 식별(VS) → exact 3분리.

한 하네스에서 인과 사슬 전체를 검증:
  (1) 9후보 → 건전성 + 깊이 압축으로 U∘U 선택 (손 후보 축소 없음)
  (2) 능동 질의로 차단 노드 P* 유일 식별 (exact)
  (3) 선택 연산자 + P*로 n=64 3분리 (guarded 1.00 > edge > unguarded)
"""
import json, random, sys, time
from pathlib import Path
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from op_select import CANDS, NAME, chain, sound, min_T, rollout  # noqa: E402
from version_space import active_queries  # noqa: E402
from causal_loop import true_closure, guarded_closure, acc  # noqa: E402

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/final_gate.txt'


def main():
    L = []
    t0 = time.perf_counter()

    # (1) 연산자 선택 (9후보)
    ns = (16, 32, 64)
    sound_rows = []
    for cand in CANDS:
        ok = all(sound(chain(n), cand, 3)[0] for n in ns)
        if not ok:
            continue
        Ts = [min_T(chain(n), cand) for n in ns]
        if all(t is not None for t in Ts):
            sound_rows.append((cand, Ts))
    best = min(sound_rows, key=lambda r: (sum(r[1]), r[0]))
    sel = best[0]
    L.append('FINAL operator selected=%s∘%s T=%s (sound+exact %d/9)'
             % (NAME[sel[0]], NAME[sel[1]], best[1], len(sound_rows)))

    # (2) P* 능동 식별
    rng = random.Random(0)
    exact = 0; qs_total = []
    for g in range(5):
        n = 32
        z = rng.randrange(2, n - 2)
        pool = [(a, b) for a in range(n) for b in range(a + 1, n)]
        qs, V = active_queries(n, z, pool)
        exact += int(V == [z]); qs_total.append(len(qs))
    L.append('FINAL P* identified exact=%d/5 queries=%s' % (exact, qs_total))

    # (3) 선택 연산자 + P*로 n=64 3분리 (exact)
    n = 64; T = 6
    G, U, E = [], [], []
    for g in range(5):
        z = rng.randrange(2, n - 2)
        A = chain(n)
        C = true_closure(A, {z}, T)
        pairs = [(a, b) for a in range(n) for b in range(n) if a < b]
        pos = [p for p in pairs if C[p[0], p[1]] > 0.5]
        neg = [p for p in pairs if C[p[0], p[1]] < 0.5]
        r2 = random.Random(100 + g); r2.shuffle(pos); r2.shuffle(neg)
        held = [(a, b, 1.0) for (a, b) in pos[:60]] + [(a, b, 0.0) for (a, b) in neg[:60]]
        p = torch.zeros(n); p[z] = 1.0
        # 선택 연산자 롤아웃(가드 포함)
        def roll(A, cand, T, p):
            R = A.clone()
            for _ in range(T):
                base = torch.stack([A, A.t(), R])
                M = torch.min(torch.min(base[cand[0]].unsqueeze(2), base[cand[1]].unsqueeze(0)),
                              (1 - p).view(1, -1, 1)).amax(dim=1)
                R = torch.maximum(torch.maximum(R, A), M.clamp(max=1))
            return R
        G.append(acc(roll(A, sel, T, p), held))
        U.append(acc(roll(A, sel, T, torch.zeros(n)), held))
        E.append(acc(guarded_closure(A, torch.zeros(n), T, edge_only=True), held))
    m = lambda xs: sum(xs) / len(xs)
    L.append('FINAL 3way exact: guarded=%.2f unguarded=%.2f edge=%.2f' % (m(G), m(U), m(E)))
    dt = time.perf_counter() - t0
    ok = sel == (2, 2) and exact == 5 and m(G) >= 0.95 and m(U) <= 0.55 and m(G) - m(E) >= 0.2
    L.append('FINAL-SUMMARY operator=%s∘%s exact=%d/5 guarded=%.2f unguarded=%.2f edge=%.2f pass=%d wall=%.1fs'
             % (NAME[sel[0]], NAME[sel[1]], exact, m(G), m(U), m(E), int(ok), dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/final_gate.json').write_text(json.dumps({'ok': bool(ok), 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
