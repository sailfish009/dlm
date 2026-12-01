#!/usr/bin/env python3
"""0.0297 픽스처: 온라인 스트림 · 순열 20 · drift(T1→T2) · probe/cert."""
import json, random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'experiments/online/fixture.l'
META = ROOT / 'experiments/online/meta.json'

NODES = [chr(97 + i) for i in range(12)]
EDGES = [(NODES[i], NODES[i + 1]) for i in range(11)]
BLOCKED = ['a', 'd']


def _has2(x, z):
    for (a, b) in EDGES:
        if a != x:
            continue
        for (a2, b2) in EDGES:
            if a2 == b and b2 == z:
                return True
    return False


def true_r(x, z, exc):
    # exc: 0 none, 1 not blocked(x), 2 not blocked(z)
    if not _has2(x, z):
        return False
    if exc == 1:
        return x not in BLOCKED
    if exc == 2:
        return z not in BLOCKED
    return True


def main():
    obs1, obs2 = [], []
    for x in NODES:
        for z in NODES:
            if not _has2(x, z):
                continue
            obs1.append(('r', x, z, true_r(x, z, 1)))
            obs2.append(('r', x, z, true_r(x, z, 0)))
    # 스트림: T1 10개 + T2 10개(서로 다른 라벨이 섞이도록)
    s1 = obs1[:10]
    diff = [o for o in obs2 if true_r(o[1], o[2], 1) != o[3]][:6]
    same = [o for o in obs2 if true_r(o[1], o[2], 1) == o[3]][:6]
    s2 = (diff + same)[:10]
    stream = [(o[0], o[1], o[2], o[3], 1) for o in s1] + [(o[0], o[1], o[2], o[3], 2) for o in s2]
    rng = random.Random(20261129)
    perms = []
    base = s1[:]
    for _ in range(20):
        p = base[:]
        rng.shuffle(p)
        perms.append(p)
    probes = obs1[:12]
    cert = [o for o in obs1 if o[1] not in BLOCKED]

    def q(t):
        return '(list ' + ' '.join('"%s"' % x for x in t) + ')'

    def atom(p, x, z):
        return "(l-atom '%s (list \"%s\" \"%s\"))" % (p, x, z)

    L = [';;; auto: tools/online_oracle.py']
    L.append('(define *on-edb* (list %s))' % ' '.join(atom('e', a, b) for a, b in EDGES))
    L.append('(define *on-blocked* (list %s))' % ' '.join('"%s"' % b for b in BLOCKED))
    L.append('(define *on-stream* (list')
    for (p, x, z, lab, ph) in stream:
        L.append('  (list %s "%s" %d)' % (atom(p, x, z), 'yes' if lab else 'no', ph))
    L.append('))')
    L.append('(define *on-perms* (list')
    for p in perms:
        L.append('  (list %s)' % ' '.join('(list %s "%s")' % (atom(o[0], o[1], o[2]), 'yes' if o[3] else 'no') for o in p))
    L.append('))')
    L.append('(define *on-probes* (list')
    for (p, x, z, lab) in probes:
        L.append('  (list %s "%s")' % (atom(p, x, z), 'yes' if lab else 'no'))
    L.append('))')
    L.append('(define *on-cert* (list %s))' % ' '.join(atom(o[0], o[1], o[2]) for o in cert))
    L.append('')
    OUT.write_text('\n'.join(L) + '\n')
    META.write_text(json.dumps({'stream': len(stream), 't1': len(s1), 't2': len(s2),
                                'cert': len(cert), 'probes': len(probes)}, indent=1) + '\n')
    print('stream=%d t1=%d t2=%d cert=%d probes=%d' % (len(stream), len(s1), len(s2), len(cert), len(probes)))


if __name__ == '__main__':
    main()
