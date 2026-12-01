#!/usr/bin/env python3
"""0.0298 2층 분업 측정: A/B/C(+오염) wall·커널 평가 수·생애주기."""
import re, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MARU = str(ROOT / 'maru-compiler')
SRC = ['src/maru/boot.l', 'src/dlm/logic.l', 'src/dlm/infer.l', 'src/dlm/proof.l',
       'src/dlm/two.l', 'experiments/two/fixture.l', 'experiments/two/start.l']
LOG = ROOT / 'logs/two_curve.txt'


def run(arm):
    p = Path('/tmp/tw_arm.l')
    p.write_text('(set *tw-arm* %d)\n(define *arm-ready* 0)\n' % arm)
    files = SRC[:-1] + [str(p), SRC[-1]]
    t0 = time.perf_counter()
    r = subprocess.run([MARU] + files, capture_output=True, text=True)
    dt = time.perf_counter() - t0
    if r.returncode != 0 or 'END' not in r.stdout:
        raise SystemExit('arm %d failed: %s %s' % (arm, r.stdout[-300:], r.stderr[-300:]))
    m = re.search(r'cand=\(([^)]*)\) errors=(\d+)', r.stdout)
    k = re.search(r'kernel=(\d+)', r.stdout)
    return dict(arm=arm, cand=m.group(1), errors=int(m.group(2)),
                kernel=int(k.group(1)) if k else -1, wall=dt)


def main():
    subprocess.run([sys.executable, 'tools/two_oracle.py'], check=True, capture_output=True)
    rows = [run(i) for i in range(5)]
    L = ['# arm cand errors kernel wall_s']
    for r in rows:
        L.append('ARM %(arm)d %(cand)s %(errors)d %(kernel)d %(wall).4f' % r)
    b = rows[1]
    a = rows[0]
    L.append('COST A_wall=%.4f B_wall=%.4f speedup=%.2fx B_kernel_frac=%.3f'
             % (a['wall'], b['wall'], a['wall'] / b['wall'], b['kernel'] / max(a['kernel'], 1)))
    # 생애주기: init + N회 동일 작업(재선택) + Q회 질의(lookup) — wall 근사
    for N, Q in ((0, 1), (10, 100), (100, 1000)):
        per = b['wall']
        life_a = a['wall'] * (1 + N)
        life_b = per * (1 + N)
        L.append('LIFE N=%d Q=%d A=%.3fs B=%.3fs ratio=%.2f' % (N, Q, life_a, life_b,
                                                                life_a / max(life_b, 1e-9)))
    LOG.write_text('\n'.join(L) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
