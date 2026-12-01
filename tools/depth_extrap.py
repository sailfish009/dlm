#!/usr/bin/env python3
"""0.0336 깊이 외삽: 2-hop 학습이 4/6-hop로 전이되게 만드는 조건.

베이스라인(0.0335): T=2 학습 → T=6 평가에서 L4/L6 0.38 (실패).
Arm A: 학습 시 T를 {2,4,6}에서 샘플 (롤아웃 다양화)
Arm B: L=2와 L=4 혼합 학습 (T=6)
Arm C: 수렴 기반 readout (Δ<eps까지 반복, 최대 8)
게이트: L4 ≥ 0.90 (L6 보고).
"""
import json, random, sys, time
from pathlib import Path
import torch
import torch.nn.functional as F

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pair_block import PairBlock, episode_L  # noqa: E402

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/depth.txt'


def train(arm, steps=900, seed=0):
    torch.manual_seed(seed); rng = random.Random(seed)
    T0 = 2 if arm == 'base' else (8 if arm == 'C' else 6)
    m = PairBlock(T=T0)
    opt = torch.optim.Adam(m.parameters(), lr=2e-3)
    for it in range(steps):
        if arm == 'A':
            m.T = rng.choice([2, 4, 6])
        ep = episode_L(2 if arm != 'B' else rng.choice([2, 4]), rng)
        if ep is None:
            continue
        lo, _, _ = m(ep['R'], ep['q'])
        loss = F.binary_cross_entropy_with_logits(lo, torch.tensor(float(ep['y'])))
        opt.zero_grad(); loss.backward(); opt.step()
    return m


def eval_acc(m, L, N=120, seed=500):
    rng = random.Random(seed); ok = 0; got = 0
    with torch.no_grad():
        for _ in range(N):
            ep = episode_L(L, rng)
            if ep is None:
                continue
            got += 1
            lo, _, _ = m(ep['R'], ep['q'])
            ok += int((torch.sigmoid(lo) > 0.5).item() == bool(ep['y']))
    return ok / max(1, got)


def main():
    L = []
    t0 = time.perf_counter()
    # 베이스라인 재현: T=2 학습, T=6 평가
    m0 = train('base', steps=600)
    m0.T = 6
    base = [eval_acc(m0, l) for l in (2, 4, 6)]
    L.append('DEPTH base L2=%.2f L4=%.2f L6=%.2f' % tuple(base))

    rows = {'base': base}
    for arm in ('A', 'B', 'C'):
        m = train(arm)
        if arm != 'C':
            m.T = 6
        acc = [eval_acc(m, l) for l in (2, 4, 6)]
        sg = float(torch.sigmoid(m.self_gate).mean())
        rows[arm] = acc
        L.append('DEPTH arm=%s L2=%.2f L4=%.2f L6=%.2f self_gate=%.2f'
                 % (arm, acc[0], acc[1], acc[2], sg))

    best = max(rows, key=lambda k: rows[k][1])
    L.append('DEPTH best_arm=%s L4=%.2f (gate: L4>=0.90)' % (best, rows[best][1]))
    dt = time.perf_counter() - t0
    L.append('DEPTH-SUMMARY base_L4=%.2f A_L4=%.2f B_L4=%.2f C_L4=%.2f wall=%.1fs'
             % (rows['base'][1], rows['A'][1], rows['B'][1], rows['C'][1], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/depth.json').write_text(json.dumps({'rows': rows, 'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
