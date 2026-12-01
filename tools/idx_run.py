#!/usr/bin/env python3
"""0.0294 인덱스 커널 측정: s1~s3 동치(l-close 대비), s4 완주, 카운터/벽시계 기록."""
import json, re, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/idx_curve.txt'
MARU = str(ROOT / 'maru-compiler')
SRC = ['src/maru/boot.l', 'src/dlm/logic.l', 'src/dlm/infer.l', 'src/dlm/proof.l',
       'src/dlm/dred.l', 'src/dlm/infer_idx.l']
SCALES = [('s1', 4, 2, 6, 'eq'), ('s2', 4, 2, 8, 'eq'), ('s3', 8, 2, 8, 'eq'),
          ('s4', 8, 3, 12, 'ix')]


def run(tag, R, C, D, mode):
    subprocess.run([sys.executable, 'tools/knee_gen.py', tag, str(R), str(C), str(D)],
                   check=True, capture_output=True)
    arm = Path('/tmp/idx_arm.l')
    arm.write_text('(set *iv-mode* "%s")\n(define *arm-ready* 0)\n' % mode)
    t0 = time.perf_counter()
    r = subprocess.run([MARU] + SRC + ['experiments/knee/fixture_%s.l' % tag, str(arm),
                                       'experiments/knee/start.l',
                                       'experiments/idx/start.l'],
                       capture_output=True, text=True)
    dt = time.perf_counter() - t0
    if r.returncode != 0 or 'END' not in r.stdout:
        raise SystemExit('%s failed: %s %s' % (tag, r.stdout[-300:], r.stderr[-300:]))
    m = re.search(r'IDX \S+ mode=\S+ atoms=(\d+) expect=(\d+) unify=(\d+) cand=(\d+) '
                  r'steps=(\d+) status=(\w+)', r.stdout)
    e = re.search(r'EQ \S+ atoms_lc=(\d+) same=([01]) lc_unify=(\d+) lc_look=(\d+) ix_unify=(\d+)', r.stdout)
    d = dict(tag=tag, atoms=int(m.group(1)), expect=int(m.group(2)), unify=int(m.group(3)),
             cand=int(m.group(4)), steps=int(m.group(5)), status=m.group(6), wall=dt)
    if e:
        d.update(atoms_lc=int(e.group(1)), same=int(e.group(2)), lc_unify=int(e.group(3)),
                 lc_look=int(e.group(4)))
    return d


def main():
    rows = [run(*s) for s in SCALES]
    L = ['# tag atoms expect unify cand steps status wall_s lc_unify lc_look same']
    for r in rows:
        L.append('IDX %(tag)s %(atoms)d %(expect)d %(unify)d %(cand)d %(steps)d %(status)s '
                 '%(wall).3f %(lc)s %(ll)s %(same)s' % dict(
                     r, lc=r.get('lc_unify', 0), ll=r.get('lc_look', 0), same=r.get('same', -1)))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/idx_curve.json').write_text(json.dumps(rows, indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
