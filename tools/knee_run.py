#!/usr/bin/env python3
"""knee 계측 v2 (0.0293): 단계별 프로세스 시간 차이로 build/query/proof/edit 분해.

Maru 에 시계가 없으므로 stage 0..4 를 각각 실행해 차이를 취한다.
카운터(*n-unify*, *n-look*, *n-append*, *n-scan*)로 원시 연산도 함께 기록한다.
에너지: RAPL 접근 불가 → CPU초 × 15W 프록시(측정 아님).
"""
import json, re, subprocess, sys, time
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/knee_curve2.txt'
MARU = str(ROOT / 'maru-compiler')
SRC = ['src/maru/boot.l', 'src/dlm/logic.l', 'src/dlm/infer.l', 'src/dlm/proof.l',
       'src/dlm/dred.l']
SCALES = [('s1', 4, 2, 6), ('s2', 4, 2, 8), ('s3', 8, 2, 8)]
WATT = 15.0


def stage_run(tag, stage):
    arm = Path('/tmp/knee_arm.l')
    arm.write_text('(set *kn-stage* %d)\n(define *arm-ready* 0)\n' % stage)
    t0 = time.perf_counter()
    r = subprocess.run([MARU] + SRC + ['experiments/knee/fixture_%s.l' % tag, str(arm),
                                       'experiments/knee/start.l'],
                       capture_output=True, text=True)
    dt = time.perf_counter() - t0
    if r.returncode != 0 or 'END' not in r.stdout:
        raise SystemExit('stage %d/%s failed: %s %s' % (stage, tag, r.stdout[-300:], r.stderr[-300:]))
    return dt, r.stdout


def parse(out):
    d = {}
    for key, pat in (('atoms', r'BUILD atoms=(\d+)'), ('steps', r'steps=(\d+)'),
                     ('unify', r'unify=(\d+)'), ('look', r'look=(\d+)'),
                     ('append', r'append=(\d+)'), ('hits', r'QUERY n=\d+ hits=(\d+)'),
                     ('scans', r'scans=(\d+)'), ('probes', r'PROOF n=\d+ probes=(\d+)'),
                     ('inc', r'EDIT inc=(\d+)'), ('ab', r'atoms_before=(\d+)'),
                     ('aa', r'atoms_after=(\d+)')):
        m = re.search(pat, out)
        if m:
            d[key] = int(m.group(1))
    return d


def run_scale(tag, R, C, D):
    subprocess.run([sys.executable, 'tools/knee_gen.py', tag, str(R), str(C), str(D)],
                   check=True, capture_output=True)
    t = {}
    outs = {}
    for st in range(5):
        t[st], outs[st] = stage_run(tag, st)
    d = parse(outs[4])
    for k in ('unify', 'look', 'append', 'scans', 'probes', 'inc', 'ab', 'aa'):
        d.setdefault(k, 0)
    d.update(tag=tag, facts=R * 2 * D, rules=R, depth=D,
             build=t[1] - t[0], query=t[2] - t[1], proof=t[3] - t[2],
             edit=t[4] - t[3])
    return d


def neural(P=1_000_000, batch=64, reps=200):
    rng = np.random.default_rng(7)
    X = rng.standard_normal((batch, 1000)).astype(np.float32)
    W1 = rng.standard_normal((1000, 1000)).astype(np.float32) / 31.6
    W2 = rng.standard_normal((1000, 1)).astype(np.float32) / 31.6
    for _ in range(5):
        np.maximum(X @ W1, 0) @ W2
    t0 = time.perf_counter()
    for _ in range(reps):
        np.maximum(X @ W1, 0) @ W2
    return (time.perf_counter() - t0) / reps / batch * 1e3, 2 * P


def main():
    tags = sys.argv[1:] or [s[0] for s in SCALES]
    rows = [run_scale(*s) for s in SCALES if s[0] in tags]
    nn_ms, nn_flops = neural()
    L = ['# tag facts rules depth atoms build_s query_s proof_s edit_s unify look append scans probes '
         'inc atoms_before atoms_after']
    for r in rows:
        L.append('KNEE %(tag)s %(facts)d %(rules)d %(depth)d %(atoms)d %(build).4f %(query).4f '
                 '%(proof).4f %(edit).4f %(unify)d %(look)d %(append)d %(scans)d %(probes)d '
                 '%(inc)d %(ab)d %(aa)d' % r)
    L.append('NEURAL P=1000000 flops_per_task=%d ms_per_task=%.4f' % (nn_flops, nn_ms))
    q = 8
    best = rows[0]
    for r in rows:
        for Q in (1, 8, 64):
            per = (r['build'] + r['query'] + r['proof']) / Q
            L.append('AMORT %s Q=%d sec_per_task=%.4f J_per_task=%.3f ratio_vs_neural=%.0f'
                     % (r['tag'], Q, per, per * WATT, per / (nn_ms / 1e3)))
    L.append('KNEE-SUMMARY scales=%d query_only_best=%s' % (len(rows), best['tag']))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/knee_curve2.json').write_text(json.dumps(
        {'rows': rows, 'neural_ms_per_task': nn_ms, 'neural_flops_per_task': nn_flops},
        indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
