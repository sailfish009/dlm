#!/usr/bin/env python3
"""0.0295 DRed2: 다이아몬드 다중 지지 + 규모 삭제 wall 비교 (build/del/full)."""
import re, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MARU = str(ROOT / 'maru-compiler')
BASE = ['src/maru/boot.l', 'src/dlm/logic.l', 'src/dlm/infer.l', 'src/dlm/proof.l',
        'src/dlm/dred.l', 'src/dlm/infer_idx.l', 'src/dlm/dred2.l']
LOG = ROOT / 'logs/dred2_curve.txt'


def run(src, mode=0, arm=None):
    files = BASE + [src]
    if arm is not None:
        p = Path('/tmp/d2_arm.l')
        p.write_text('(set *d2-mode* %d)\n(define *arm-ready* 0)\n' % mode)
        files.append(str(p))
    files.append('experiments/dred2/scale.l' if arm is not None else 'experiments/dred2/start.l')
    t0 = time.perf_counter()
    r = subprocess.run([MARU] + files, capture_output=True, text=True)
    dt = time.perf_counter() - t0
    if r.returncode != 0 or 'END' not in r.stdout:
        raise SystemExit('failed: %s %s' % (r.stdout[-300:], r.stderr[-300:]))
    return dt, r.stdout


def main():
    subprocess.run([sys.executable, 'tools/knee_gen.py', 's2', '4', '2', '8'],
                   check=True, capture_output=True)
    # 다이아몬드
    _, dia = run('experiments/dred2/fixture.l')
    tb, ob = run('experiments/knee/fixture_s2.l', 0, True)
    tf, of = run('experiments/knee/fixture_s2.l', 1, True)
    tr, orr = run('experiments/knee/fixture_s2.l', 2, True)
    tfull, ofull = run('experiments/knee/fixture_s2.l', 3, True)
    _, ocf = run('experiments/knee/fixture_s2.l', 4, True)
    _, ocr = run('experiments/knee/fixture_s2.l', 5, True)
    def g(out, pat):
        m = re.search(pat, out)
        return m.group(1) if m else '?'
    L = ['DIAMOND ' + ' '.join(l for l in dia.splitlines() if l.startswith(('CHECK', 'DEL', 'HAS'))),
         'SCALE build_s=%.4f delfact_s=%.4f delrule_s=%.4f full_s=%.4f' % (tb, tf, tr, tfull),
         'SCALE delfact_inc_s=%.4f delrule_inc_s=%.4f full_steps=%s' % (tf - tb, tr - tb, g(ofull, r'steps=(\d+)')),
         'SCALE same_fact=%s same_rule=%s atoms_after_fact=%s atoms_after_rule=%s' % (
             g(ocf, r'SAME (\d)'), g(ocr, r'SAME (\d)'), g(ocf, r'DELFACT atoms=(\d+)'),
             g(ocr, r'DELRULE atoms=(\d+)'))]
    Path(LOG).write_text('\n'.join(L) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
