#!/usr/bin/env python3
"""0.0310 최종 통합: B1(스냅) + B3(패치) + 커널 + B4(감쇠 메모리) + 네이티브 핫패스.

각 부품을 실제로 실행해 결과를 모으고, 통합 게이트(정확도·오염·적응·비용)를 판정한다.
"""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/integrate.txt'
PY = sys.executable


def run(cmd, **kw):
    t0 = time.perf_counter()
    r = subprocess.run(cmd, capture_output=True, text=True, **kw)
    dt = time.perf_counter() - t0
    assert r.returncode == 0, (cmd, r.stdout[-300:], r.stderr[-300:])
    return dt, r.stdout


def main():
    L = []
    total = 0.0
    # B1: 연속완화 → 스냅 → 투영 (T1) — 소스 해시 캐시(야간은 INTEGRATE_FRESH=1)
    src = ''.join(Path(f).read_text() for f in ('tools/b1_snap.py', 'tools/a1_softmin.py')
                  if Path(f).exists())
    h = hashlib.sha256(src.encode()).hexdigest()
    cache = ROOT / 'logs/b1_cache.json'
    cached = None
    if os.environ.get('INTEGRATE_FRESH') != '1' and cache.exists():
        d = json.loads(cache.read_text())
        if d.get('hash') == h:
            cached = d
    if cached:
        dt = 0.0
        out = '\n'.join(cached['lines'])
        L.append('B1 cached (source hash match, 야간은 fresh)')
    else:
        dt, out = run([PY, 'tools/b1_snap.py'])
        lines = [ln for ln in out.splitlines() if ln.startswith('SNAP')]
        cache.write_text(json.dumps({'hash': h, 'lines': lines}) + '\n')
    total += dt
    snaps = re.findall(r'SNAP seed=(\d+) cont=([0-9.]+) prune=([0-9.]+) nrules=(\d+)', out)
    assert snaps and all(float(s[2]) >= 0.99 for s in snaps), snaps
    L.append('B1 prune=%s (cont=%s) wall=%.1fs'
             % ([s[2] for s in snaps], [s[1] for s in snaps], dt))
    # B3: 실패증명 패치 (T2)
    dt, out = run([PY, 'tools/b3_patch.py'])
    total += dt
    b3 = re.findall(r'chosen=(\w+) edits=(\d+) trap=([0-9.]+) patch=([0-9.]+) oracle=([0-9.]+)', out)
    assert b3 and all(r[0] == 'guard_x' and r[1] == '1' and float(r[3]) >= 0.99 for r in b3), b3
    L.append('B3 chosen=guard_x edits=1 patch=%s wall=%.1fs' % ([r[3] for r in b3], dt))
    # B4: 감쇠 메모리 drift
    dt, out = run([PY, 'tools/b4_memory.py'])
    total += dt
    b4 = re.search(r'decay0\.8 adapt=\[([0-9, ]+)\] false=\[([0-9, ]+)\] final=\[([0-9, ]+)\]', out)
    assert b4, out
    adapt = [int(x) for x in b4.group(1).split(',')]
    false = [int(x) for x in b4.group(2).split(',')]
    final = [int(x) for x in b4.group(3).split(',')]
    assert max(adapt) <= 6 and sum(false) == 0 and all(f == 1 for f in final), (adapt, false, final)
    L.append('B4 decay0.8 adapt=%s false=%s final=%s wall=%.1fs' % (adapt, false, final, dt))
    # T3: 구조 커널(ID 무관) — bench_t 3 시드
    dt, out = run([PY, 'tools/bench_t.py'])
    total += dt
    t3 = re.search(r'T3-SUMMARY oracle=([0-9.]+)\.\.([0-9.]+) static=([0-9.]+)\.\.([0-9.]+)', out)
    assert t3 and float(t3.group(1)) >= 0.99 and float(t3.group(4)) <= 0.70, t3.group(0)
    L.append('T3 oracle=%s..%s ID=%s..%s wall=%.1fs' % (t3.group(1), t3.group(2), t3.group(3), t3.group(4), dt))
    # 네이티브 핫패스: REL-SCALE 후보 1,200 (0.0303 도구 재사용)
    dt, out = run([PY, 'tools/stage5.py'])
    total += dt
    hot = re.search(r'hot cands=(\d+) best=\(\w+,\w+,\d+\) err=(\d+).*?time=([0-9.]+)ms', out)
    cont = re.search(r'CONTAM wrong-errs=(\d+) true-errs=(\d+) -> kernel-adopt=(\d+) unverified-adopt=(\d+)', out)
    assert hot and hot.group(2) == '0' and float(hot.group(3)) < 5.0, out
    assert cont and cont.group(3) == '0' and cont.group(4) == '1', out
    L.append('NATIVE hot=%.3fms err=0 contam kernel=0/unverified=1' % float(hot.group(3)))
    L.append('INTEGRATE total_components_wall=%.1fs' % total)
    print('\n'.join(L))
    LOG.write_text('\n'.join(L) + '\n')


if __name__ == '__main__':
    main()
