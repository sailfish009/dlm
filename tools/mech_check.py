#!/usr/bin/env python3
"""0.0343 메커니즘 게이트 2항: isfinite 강제 + 올바른 동변성 테스트.

T1 isfinite: neg 관측이 있는 soft closure에서 clamped 손실은 finite, unclamped는 NaN임을 확인.
T2 동변성: 비대칭 비퇴화 가중치 + inv_perm으로 엔티티 치환 불변 확인,
           잘못된 perm[q] 사용 시 출력이 달라짐(버그 검출) 확인.
T3 술어 비대칭: R0@R1 ≠ R1@R0인 에피소드에서 채널 스왑(역할 고정)은 출력을 바꿔야 함.
"""
import json, random, sys, time
from pathlib import Path
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pair_block import PairBlock, episode  # noqa: E402

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/mech.txt'


def t1_isfinite():
    from naf_final import soft_closure
    torch.manual_seed(0)
    nodes = ['0', '1', '2', '3']
    edges = {('0', '1'), ('0', '2'), ('1', '3'), ('2', '3')}
    p = torch.full((4,), 0.05)          # D≈0.95, 두 경로 합 > 1
    ps = {z: p[i] for i, z in enumerate(nodes)}
    R, idx = soft_closure(edges, nodes, ps)
    loss = -torch.log(1 - R[idx['0'], idx['3']] + 1e-6)
    clamped_finite = bool(torch.isfinite(loss))
    # unclamped 대조
    n = len(nodes)
    A = torch.zeros(n, n)
    for (a, b) in edges:
        A[nodes.index(a), nodes.index(b)] = 1.0
    D = torch.diag_embed(1.0 - p)
    Ru = A.clone()
    for _ in range(n):
        Ru = torch.maximum(Ru, Ru @ D @ A)
    lu = -torch.log(1 - Ru[0, 3] + 1e-6)
    unclamped_nan = not bool(torch.isfinite(lu))
    return clamped_finite, unclamped_nan, float(Ru.max())


def t2_equivariance():
    torch.manual_seed(123)
    rng = random.Random(0)
    ep = episode(rng)
    m = PairBlock(T=4)
    # 비퇴화 비대칭 가중치
    for p in m.parameters():
        torch.nn.init.normal_(p, std=0.3)
    with torch.no_grad():
        l0, _, _ = m(ep['R'], ep['q'])
        perm = torch.randperm(8)
        inv = torch.argsort(perm)
        Rp = ep['R'][perm][:, perm]
        q_true = (int(inv[ep['q'][0]]), int(inv[ep['q'][1]]))
        q_wrong = (int(perm[ep['q'][0]]), int(perm[ep['q'][1]]))
        l_true, _, _ = m(Rp, q_true)
        l_wrong, _, _ = m(Rp, q_wrong)
    diff_true = float(abs(l_true - l0))
    diff_wrong = float(abs(l_wrong - l0))
    return diff_true, diff_wrong


def t3_asym():
    # R0@R1 ≠ R1@R0 인 에피소드 구성 (비대칭 체인)
    n = 8
    R = torch.zeros(n, n, 2)
    for i in range(n - 1):
        R[i, i + 1, 0] = 1.0     # e0: i->i+1
    for i in range(n - 2):
        R[i + 1, i + 2, 1] = 1.0  # e1: i+1->i+2
    A0, A1 = R[:, :, 0], R[:, :, 1]
    d1 = float((A0 @ A1 - A1 @ A0).abs().sum())
    torch.manual_seed(7)
    m = PairBlock(T=4)
    for p in m.parameters():
        torch.nn.init.normal_(p, std=0.3)
    with torch.no_grad():
        l0, _, _ = m(R, (0, 2))
        l1, _, _ = m(R.flip(-1), (0, 2))
    return d1, float(abs(l1 - l0))


def main():
    t0 = time.perf_counter()
    f1, nan1, rmax = t1_isfinite()
    dt_true, dt_wrong = t2_equivariance()
    asym, dl = t3_asym()
    L = ['MECH T1 clamped_finite=%d unclamped_nan=%d R_max=%.3f' % (int(f1), int(nan1), rmax),
         'MECH T2 inv_perm_diff=%.4f wrong_perm_diff=%.4f' % (dt_true, dt_wrong),
         'MECH T3 asym_norm=%.1f channel_swap_diff=%.4f' % (asym, dl)]
    ok = f1 and nan1 and dt_true < 1e-4 and dt_wrong > 1e-3 and asym > 0 and dl > 1e-3
    L.append('MECH-SUMMARY pass=%d (T1 finite, T2 inv_perm<1e-4 & wrong>1e-3, T3 asym>0 & diff>1e-3)' % int(ok))
    L.append('MECH wall=%.1fs' % (time.perf_counter() - t0))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    assert ok
    (ROOT / 'logs/mech.json').write_text(json.dumps({'ok': bool(ok)}, indent=1) + '\n')


if __name__ == '__main__':
    main()
