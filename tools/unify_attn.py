#!/usr/bin/env python3
"""0.0367 ⑤ 매칭 역전: dot(Q,K) 유사도 → 정밀 단일화 + 충돌(clash).

과제: 3항(확장 4항) 관계 매칭. 패턴 R(x,y,x) 등 변수 재등장 제약.
arm A (어텐션/임베딩): 슬롯·변수·상수 임베딩 합 + MLP(BCE+SGD)
arm B (단일화): 정확 일치 + 치환 바인딩 전파 + 불일치 시 충돌
지표: α-치환 불변(변수 개명 후 예측 차이), 하드 네거티브(재등장 제약 위반),
      arity 일반화(3항 학습 → 4항 시험).
"""
import json, random, time
from pathlib import Path
import torch

torch.set_num_threads(1)
ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/unify.txt'
torch.manual_seed(0)


def make_data(rng, n, arity, nvars=3, K=8):
    """균형 데이터: 양성=인스턴스화, 음성=불일치(하드 포함). 재등장 제약은 단일화가 정의."""
    data = []
    while len(data) < n:
        nv = rng.randint(1, nvars)
        vs = [K + i for i in range(nv)]
        pat = []
        for s in range(arity):
            if rng.random() < 0.55:
                pat.append(rng.choice(vs))
            else:
                pat.append(rng.randrange(K))
        sigma = {v: rng.randrange(K) for v in vs}
        fact = tuple(sigma[s] if s >= K else s for s in pat)
        data.append((tuple(pat), fact, 1))
        if len(data) >= n:
            break
        # 음성 1: 위치별 그럴듯하지만 재등장 위반 (하드)
        made = False
        for i, s in enumerate(pat):
            if s >= K and pat.count(s) > 1:
                for v in range(K):
                    if v == fact[i]:
                        continue
                    bad = list(fact); bad[i] = v; bad = tuple(bad)
                    if not unify(pat, bad, K):
                        data.append((tuple(pat), bad, 0)); made = True; break
            if made:
                break
        if not made:
            for _ in range(200):
                bad = tuple(rng.randrange(K) for _ in range(arity))
                if not unify(pat, bad, K):
                    data.append((tuple(pat), bad, 0)); made = True; break
    return data


def unify(pat, fact, K):
    """σ 전파 + 충돌. 반환: 매칭 여부."""
    sigma = {}
    for s, v in zip(pat, fact):
        if s >= K:
            if s in sigma:
                if sigma[s] != v:
                    return False          # clash
            else:
                sigma[s] = v
        else:
            if s != v:
                return False
    return True


def encode(pat, fact, K, N):
    p = torch.zeros(K + N); f = torch.zeros(K)
    for s in pat:
        p[s] += 1
    for v in fact:
        f[v] += 1
    return p, f


class AttnMatcher(torch.nn.Module):
    def __init__(self, K, N, d=32):
        super().__init__()
        self.ep = torch.nn.Embedding(K + N, d)
        self.ef = torch.nn.Embedding(K, d)
        self.mlp = torch.nn.Sequential(torch.nn.Linear(3 * d, 1))
    def forward(self, pats, facts, K, N):
        P = torch.stack([self.ep(torch.tensor([s for s in p])).sum(0) for p in pats])
        F = torch.stack([self.ef(torch.tensor(list(f))).sum(0) for f in facts])
        return self.mlp(torch.cat([P, F, P * F], -1)).squeeze(-1)


def train_attn(data, K, N, steps=600, lr=3e-2):
    m = AttnMatcher(K, N)
    opt = torch.optim.Adam(m.parameters(), lr=lr)
    pats = [d[0] for d in data]; facts = [d[1] for d in data]
    y = torch.tensor([float(d[2]) for d in data])
    for _ in range(steps):
        opt.zero_grad()
        loss = torch.nn.functional.binary_cross_entropy_with_logits(
            m(pats, facts, K, N), y)
        loss.backward(); opt.step()
    return m


def predict_attn(m, data, K, N):
    with torch.no_grad():
        out = torch.sigmoid(m([d[0] for d in data], [d[1] for d in data], K, N))
    return out


def rename(pat, K, rng):
    """α-치환: 변수 이름 재매핑."""
    vs = sorted({s for s in pat if s >= K})
    perm = vs[:]; rng.shuffle(perm)
    mp = dict(zip(vs, perm))
    return tuple(mp.get(s, s) for s in pat)


def acc(pred, data):
    return sum(int((p > 0.5) == bool(d[2])) for p, d in zip(pred, data)) / len(data)


def main():
    L = []
    t0 = time.perf_counter()
    rng = random.Random(0)
    K, N = 8, 5
    train = make_data(rng, 800, 3, N, K)
    test3 = make_data(rng, 200, 3, N, K)
    test4 = make_data(rng, 200, 4, N, K)
    m = train_attn(train, K, N)
    a3 = acc(predict_attn(m, test3, K, N), test3)
    a4 = acc(predict_attn(m, test4, K, N), test4)
    # α-치환 불변: 동일 사실, 패턴 변수명만 개명
    ren = [(rename(p, K, rng), f, y) for (p, f, y) in test3]
    p0 = predict_attn(m, test3, K, N)
    p1 = predict_attn(m, ren, K, N)
    diff_a = float((p0 - p1).abs().mean())        # 연속 불변성 (α-치환)
    diff_b = 0.0
    for (p, f, y), (pr, fr, yr) in zip(test3, ren):
        diff_b += int(unify(p, f, K) != unify(pr, fr, K))
    diff_b /= len(test3)
    # 하드 네거티브 (재등장 제약 위반)
    hard = [d for d in test3 + test4 if d[2] == 0]
    a_hard = acc(predict_attn(m, hard, K, N), hard)
    b_hard = sum(int(unify(p, f, K) == 0) for (p, f, _) in hard) / len(hard)
    b3 = sum(int(unify(p, f, K) == y) for (p, f, y) in test3) / len(test3)
    b4 = sum(int(unify(p, f, K) == y) for (p, f, y) in test4) / len(test4)
    L.append('UNI attn arity3=%.3f arity4=%.3f alpha_rename_dp=%.4f hard_neg=%.3f'
             % (a3, a4, diff_a, a_hard))
    L.append('UNI unify arity3=%.3f arity4=%.3f alpha_rename_dp=%.4f hard_neg=%.3f'
             % (b3, b4, diff_b, b_hard))
    L.append('UNI-SUMMARY attn_drop=%.3f unify_drop=%.3f wall=%.1fs'
             % (a3 - a4, b3 - b4, time.perf_counter() - t0))
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/unify.json').write_text(json.dumps({'wall': time.perf_counter() - t0}, indent=1) + '\n')


if __name__ == '__main__':
    main()
