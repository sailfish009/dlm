#!/usr/bin/env python3
"""B1 (0.0306): 연속 완화 규칙공간 → 이산 커널 투영.

A1의 dual(AND+softmax OR) 학습 결과에서 상위 규칙을 snap 해 Datalog 규칙으로 만들고,
T1(3-hop) 평가 B에서 커널(정확 조인)로 검증한다. 비교: greedy(2-body) 0.50 / oracle 1.00.
"""
import json, sys
from pathlib import Path
import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import a1_softmin as A1

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/b1.txt'


def snap(net, topk=3):
    rules = []
    P = net.P
    for h in range(P):
        w = torch.softmax(net.score[h].view(-1), dim=-1).view(P, P)
        vals, idx = torch.topk(w.view(-1), topk)
        for v, i in zip(vals.tolist(), idx.tolist()):
            q, r = divmod(i, P)
            if v > 1e-3:
                rules.append((h, q, r, v))
    return rules


def derive(rules, facts, ents):
    idx = {e: i for i, e in enumerate(ents)}
    n = len(ents)
    S = np.zeros((n, n, 5))
    for (p, a, b) in facts:
        S[idx[a], idx[b], p] = 1
    for _ in range(6):
        new = S.copy()
        for (h, q, r, v) in rules:
            A = np.einsum('xy,yz->xz', S[:, :, q], S[:, :, r])
            new[:, :, h] = np.maximum(new[:, :, h], A * min(1.0, 2 * v))
        if np.allclose(new, S):
            break
        S = new
    return S


def main():
    out = []
    for seed in range(2):
        acc, hist, net = A1.run('dual', seed)
        rules = snap(net)
        SA, tr, SB, ev = A1.make(seed)
        # B 엔티티 재구성 (A1.make 내부와 동일한 rng 순서를 재현해야 함 → 엔티티 목록만 사용)
        entsB = ['b%d' % i for i in range(1, 15)]
        # 사실은 SB 텐서에서 직접 읽는다
        facts = []
        for i in range(SB.shape[0]):
            for j in range(SB.shape[1]):
                for p in range(3):
                    if SB[i, j, p] > 0.5:
                        facts.append((p, entsB[i], entsB[j]))
        S = derive(rules, facts, entsB)
        idx = {e: i for i, e in enumerate(entsB)}
        cor = tot = 0
        for (i, j, y) in ev:
            tot += 1
            cor += int((S[i, j, 3] > 0.5) == bool(y))
        # snap 후보 상위 6개에 대해 부분집합 열거(2^6)로 투영 — 그리디 아님
        entsA = ['a%d' % i for i in range(1, 19)]
        factsA = []
        for i in range(SA.shape[0]):
            for j in range(SA.shape[1]):
                for p in range(3):
                    if SA[i, j, p] > 0.5:
                        factsA.append((p, entsA[i], entsA[j]))
        def train_acc(rs):
            S2 = derive(rs, factsA, entsA)
            return float(np.mean([1.0 if (1 if S2[i, j, 3] > 0.5 else 0) == y else 0.0
                                  for (i, j, y) in tr]))
        top = sorted(rules, key=lambda x: -x[3])[:6]
        best_sc, best_set = 0.5, []
        for mask in range(1, 1 << len(top)):
            rs = [top[k] for k in range(len(top)) if mask >> k & 1]
            sc = train_acc(rs)
            if sc > best_sc or (sc == best_sc and len(rs) < len(best_set)):
                best_sc, best_set = sc, rs
        S2 = derive(best_set, facts, entsB)
        cor2 = sum(1 for (i, j, y) in ev if (S2[i, j, 3] > 0.5) == bool(y))
        sel = best_set
        out.append(dict(seed=seed, cont_acc=acc, snap_acc=cor / tot, prune_acc=cor2 / tot,
                        nrules=len(sel), rules=sel))
    L = ['B1 relaxation->snap (T1 eval B)']
    for r in out:
        L.append('SNAP seed=%d cont=%.2f prune=%.2f nrules=%d rules=%s'
                 % (r['seed'], r['cont_acc'], r['prune_acc'], len(r['rules']),
                    [(h, q, p) for (h, q, p, v) in r['rules'] if h == 3][:4]))
    L.append('COMPARE greedy=0.50 oracle=1.00')
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/b1.json').write_text(json.dumps(out, default=str, indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
