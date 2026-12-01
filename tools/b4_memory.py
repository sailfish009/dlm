#!/usr/bin/env python3
"""B4 (0.0310): 감쇠 연관 메모리(Retention) vs 고정 창 — 온라인 규칙 추적.

스트림: 앞 20스텝 규칙 R1, 뒤 20스텝 규칙 R2 (drift).
후보 3개(R1,R2,distractor)의 예측 정답 여부를 감쇠 누적(γ) 또는 최근 W개로 추적.
측정: drift 후 적응 스텝, drift 전 오전환 수, 최종 선택.
"""
import json, random
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/b4.txt'


def dag(rng, ents, n):
    out = set()
    while len(out) < n:
        i = rng.randrange(len(ents) - 1)
        j = rng.randrange(i + 1, len(ents))
        out.add((ents[i], ents[j]))
    return sorted(out)


def comp(e1, e2):
    return {(a, d) for (a, b) in e1 for (c, d) in e2 if b == c}


def build(seed):
    rng = random.Random(5000 + seed)
    ents = ['e%d' % i for i in range(1, 15)]
    rels = []
    for _ in range(3):
        e1, e2 = dag(rng, ents, 18), dag(rng, ents, 18)
        rels.append(set(comp(e1, e2)))
    return ents, rels


def make_obs(rng, ents, rel, n):
    atoms = sorted(rel)
    obs = []
    for _ in range(n):
        if rng.random() < 0.5:
            obs.append((*rng.choice(atoms), 1))
        else:
            a, b = rng.choice(ents), rng.choice(ents)
            if (a, b) not in rel:
                obs.append((a, b, 0))
    return obs


def run(obs, cands, gamma=0.0, W=0):
    S = np.zeros(len(cands))
    hist = []
    choice, prev, adapt, false = 0, 0, None, 0
    for t, (a, b, lab) in enumerate(obs):
        v = []
        for rel in cands:
            pred = 1 if (a, b) in rel else 0
            v.append(1.0 if pred == lab else -1.0)
        v = np.array(v)
        if W == 0:
            S = gamma * S + v
        else:
            hist.append(v)
            if len(hist) > W:
                hist = hist[-W:]
            S = np.sum(hist, 0)
        choice = int(np.argmax(S))
        if t < 20 and choice != 0:
            false += 1
        if t >= 20 and choice == 1 and adapt is None:
            adapt = t - 20
        prev = choice
    return dict(adapt=adapt, false=false, final=choice)


def main():
    rows = []
    for seed in range(3):
        ents, rels = build(seed)
        rng = random.Random(6000 + seed)
        obs = make_obs(rng, ents, rels[0], 20) + make_obs(rng, ents, rels[1], 20)
        for arm, gamma, W in (('decay0.8', 0.8, 0), ('decay0.9', 0.9, 0),
                              ('decay0.95', 0.95, 0), ('window6', 0, 6), ('window10', 0, 10)):
            r = run(obs, rels, gamma, W)
            r.update(seed=seed, arm=arm)
            rows.append(r)
    L = ['B4 decay memory vs fixed window (drift at 20)']
    for arm in ('decay0.8', 'decay0.9', 'decay0.95', 'window6', 'window10'):
        rs = [r for r in rows if r['arm'] == arm]
        L.append('%s adapt=%s false=%s final=%s'
                 % (arm, [r['adapt'] for r in rs], [r['false'] for r in rs],
                    [r['final'] for r in rs]))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/b4.json').write_text(json.dumps(rows, indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
