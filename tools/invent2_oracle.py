#!/usr/bin/env python3
"""0.0296 픽스처: 예외 발명 · 보조 술어 발명 · 라벨 노이즈.

관측은 원자+라벨(언어층은 0.0287~0.0290에서 닫힘). 노이즈는 결정적 시드로 뒤집는다.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'experiments/invent2/fixture.l'
META = ROOT / 'experiments/invent2/meta.json'

# ---------- 예외 발명 도메인 ----------
EDGES = [(chr(97+i), chr(97+i+1)) for i in range(11)]
BLOCKED = ['a','d']
EDB = [('e', a, b) for (a, b) in EDGES]
NODES = [chr(97+i) for i in range(12)]


def path2(x, y):
    return any(a == x and b in NODES for (a, b) in EDGES) and \
           any(a2 == b and b2 == y for (a2, b2) in EDGES for (a, b) in EDGES if a == x)


def true_r(x, z):
    # r(x,z) iff 2-hop path x→y→z and x not blocked
    for (a, b) in EDGES:
        if a != x:
            continue
        for (a2, b2) in EDGES:
            if a2 == b and b2 == z:
                return x not in BLOCKED
    return False


def path3(x, w):
    for (a, b) in EDGES:
        if a != x:
            continue
        for (c, d) in EDGES:
            if c != b:
                continue
            for (e2, f2) in EDGES:
                if e2 == d and f2 == w:
                    return True
    return False


def make_r_obs():
    rows = []
    for x in NODES:
        for z in NODES:
            if any(a == x for (a, b) in EDGES) and true_r(x, z):
                rows.append(('r', x, z, True))
    for x in BLOCKED:
        for (a, b) in EDGES:
            if a != x:
                continue
            for (a2, b2) in EDGES:
                if a2 == b:
                    rows.append(('r', x, b2, False))
    # 중복 제거
    seen, out = set(), []
    for row in rows:
        k = row[:3]
        if k not in seen:
            seen.add(k)
            out.append(row)
    return out


def make_t_obs():
    pos = []
    for x in NODES:
        for w in NODES:
            if path3(x, w):
                pos.append(('t', x, w, True))
    neg = []
    for (x, y, z) in [('a','b','c'), ('b','c','d'), ('c','d','e'), ('d','e','f')]:
        neg.append(('t', x, z, False))  # 2-hop only
    seen, out = set(), []
    for row in pos + neg:
        k = row[:3]
        if k not in seen:
            seen.add(k)
            out.append(row)
    return out


OBS_EXC = make_r_obs()
HELD_EXC = [('r', 'c', 'e', True), ('r', 'a', 'e', False)]
OBS_T = make_t_obs()


def main():
    obs = []
    for (p, x, y, lab) in OBS_EXC:
        obs.append((p, x, y, lab))
    meta = {'blocked': BLOCKED, 'obs_exc': len(obs), 'obs_t': len(OBS_T)}
    def s_atom(p, x, y):
        return "(l-atom '%s (list \"%s\" \"%s\"))" % (p, x, y)
    L = [';;; auto: tools/invent2_oracle.py']
    L.append('(define *i2-edb* (list %s))' % ' '.join(s_atom(*e) for e in EDB))
    L.append('(define *i2-blocked* (list %s))' % ' '.join('"%s"' % b for b in BLOCKED))
    def q(rows, tag):
        out = ['(define *i2-%s* (list' % tag]
        for (p, x, y, lab) in rows:
            out.append('  (list %s "%s")' % (s_atom(p, x, y), 'yes' if lab else 'no'))
        out.append('))')
        return out
    L += q(OBS_EXC, 'obs')
    L += q(HELD_EXC, 'held')
    L += q(OBS_T, 'obs-t')
    L.append('(define *i2-held-t* (list')
    for (p, x, y, lab) in [('t', 'd', 'g', True), ('t', 'a', 'c', False)]:
        L.append('  (list %s "%s")' % (s_atom(p, x, y), 'yes' if lab else 'no'))
    L.append('))')
    # 노이즈 팔: 라벨을 결정적으로 뒤집는다
    for pct in (10, 20, 30):
        flipped = []
        step = max(1, int(round(100 / pct)))
        for idx, (pred, x, y, lab) in enumerate(OBS_EXC):
            flip = (idx % step == 0)
            flipped.append((pred, x, y, (not lab) if flip else lab))
        L.append('(define *i2-obs-n%d* (list' % pct)
        for (pred, x, y, lab) in flipped:
            L.append('  (list %s "%s")' % (s_atom(pred, x, y), 'yes' if lab else 'no'))
        L.append('))')
        meta['noise%d' % pct] = sum(1 for a, b in zip(flipped, OBS_EXC) if a[3] != b[3])
    L.append('')
    OUT.write_text('\n'.join(L) + '\n')
    META.write_text(json.dumps(meta, indent=1) + '\n')
    print('fixture obs=%d held=%d obs_t=%d blocked=%s noise=%s'
          % (len(OBS_EXC), len(HELD_EXC), len(OBS_T), BLOCKED,
             {k: v for k, v in meta.items() if k.startswith('noise')}))


if __name__ == '__main__':
    main()
