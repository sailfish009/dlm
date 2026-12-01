#!/usr/bin/env python3
"""0.0344 깊이 외삽: g^k 감쇠 제거 — 이진(STE) 게이트 vs 곱 게이트 vs 고정.

0.0340 문제: g<1이 루프마다 곱해져 g^k로 감쇠 (n=64에서 0.19까지).
처방: 게이트를 이진(STE: forward 0/1, backward sigmoid)으로 → 감쇠 없음.
훈련 n=8 T=3, 평가 n=32/64 T=6/7 (L 비공개).
"""
import json, random, sys, time
from pathlib import Path
import torch
import torch.nn as nn
import torch.nn.functional as F

sys.path.insert(0, str(Path(__file__).resolve().parent))
from deep_reach import dag, closure, episode  # noqa: E402

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/depth_gate.txt'


def minmax(X, Y):
    return torch.min(X.unsqueeze(2), Y.unsqueeze(0)).amax(1)


class GateBlock(nn.Module):
    def __init__(self, T=3, mode='ste', h=32, init=2.0):
        super().__init__()
        self.T = T
        self.mode = mode
        self.logit = nn.Parameter(torch.tensor(float(init)))
        self.head = nn.Sequential(nn.Linear(1, h), nn.ReLU(), nn.Linear(h, 1))

    def gate(self):
        p = torch.sigmoid(self.logit)
        if self.mode == 'fixed':
            return torch.ones((), dtype=p.dtype)
        if self.mode == 'none':
            return torch.zeros((), dtype=p.dtype)
        hard = (p > 0.5).float()
        return p + (hard - p).detach()             # 올바른 STE: d/dp = 1

    def forward(self, A, q):
        U = A.clone()
        g = self.gate()
        for _ in range(self.T):
            U = torch.maximum(U, minmax(A, U))
            U = torch.maximum(U, g * minmax(U, U))
        feats = U[q[0], q[1]].view(1)
        return self.head(feats).squeeze(-1), U, float(torch.sigmoid(self.logit))


def train(mode='ste', steps=900, seed=0, n=8, T=3, init=2.0):
    torch.manual_seed(seed); rng = random.Random(seed)
    m = GateBlock(T=T, mode=mode, init=init)
    opt = torch.optim.Adam(m.parameters(), lr=3e-3)
    for it in range(steps):
        ep = episode(n, rng)
        if ep is None:
            continue
        A, q, y = ep
        lo, U, _ = m(A, q)
        loss = F.binary_cross_entropy_with_logits(lo, torch.tensor(y))
        assert torch.isfinite(loss)
        opt.zero_grad(); loss.backward(); opt.step()
    return m


def eval_acc(m, n, N=80, seed=900, T=None):
    rng = random.Random(seed)
    if T is not None:
        m.T = T
    ok = got = 0
    with torch.no_grad():
        for _ in range(N):
            ep = episode(n, rng)
            if ep is None:
                continue
            got += 1
            A, q, y = ep
            lo, _, _ = m(A, q)
            ok += int((torch.sigmoid(lo) > 0.5).item() == bool(y))
    return ok / max(1, got)


def main():
    L = []
    t0 = time.perf_counter()
    rows = {}
    # 메커니즘: logit 경사 비영
    torch.manual_seed(0)
    mm = GateBlock(T=3, mode='ste', init=0.0)
    ep0 = episode(8, random.Random(0))
    lo0, _, _ = mm(ep0[0], ep0[1])
    F.binary_cross_entropy_with_logits(lo0, torch.tensor(ep0[2])).backward()
    gnorm = float(mm.logit.grad.abs().sum()) if mm.logit.grad is not None else 0.0
    L.append('DEPTHG mechanism ste_logit_grad=%.4f' % gnorm)
    assert gnorm > 0, 'STE gradient is zero'
    for init in (0.0, 2.0):
        for mode in ('ste', 'gated'):
            m = train(mode, init=init)
            a32 = eval_acc(m, 32, T=6); a64 = eval_acc(m, 64, T=7)
            rows['%s@%.1f' % (mode, init)] = (a32, a64, float(torch.sigmoid(m.logit)))
            L.append('DEPTHG mode=%s init=%.1f n32=%.2f n64=%.2f gate=%.3f'
                     % (mode, init, a32, a64, float(torch.sigmoid(m.logit))))
    for mode in ('none', 'fixed'):
        if mode == 'gated':
            # 0.0340식: sigmoid 게이트를 곱 (감쇠 재현)
            class G(GateBlock):
                def gate(self):
                    return torch.sigmoid(self.logit)
            m = G(T=3, mode='gated')
            opt = torch.optim.Adam(m.parameters(), lr=3e-3)
            rng = random.Random(0)
            for it in range(900):
                ep = episode(8, rng)
                if ep is None:
                    continue
                A, q, y = ep
                lo, _, _ = m(A, q)
                loss = F.binary_cross_entropy_with_logits(lo, torch.tensor(y))
                opt.zero_grad(); loss.backward(); opt.step()
        else:
            m = train(mode)
        a32 = eval_acc(m, 32, T=6)
        a64 = eval_acc(m, 64, T=7)
        gv = float(torch.sigmoid(m.logit))
        rows[mode] = (a32, a64, gv)
        L.append('DEPTHG mode=%s n32=%.2f n64=%.2f gate=%.3f' % (mode, a32, a64, gv))
    dt = time.perf_counter() - t0
    L.append('DEPTHG-SUMMARY ste@0=%.2f gated@0=%.2f ste@2=%.2f gated@2=%.2f none=%.2f fixed=%.2f wall=%.1fs'
             % (rows['ste@0.0'][0], rows['gated@0.0'][0], rows['ste@2.0'][0],
                rows['gated@2.0'][0], rows['none'][0], rows['fixed'][0], dt))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/depth_gate.json').write_text(json.dumps(
        {k: [v[0], v[1], v[2]] for k, v in rows.items()} | {'wall': dt}, indent=1) + '\n')


if __name__ == '__main__':
    main()
