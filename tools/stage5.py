#!/usr/bin/env python3
"""Stage 5 (0.0303): 생애주기 총비용 + 적대적 오염 + 네이티브 핫패스 분리.

- 네이티브 핫패스: tools/hot (C, (pred,first-arg) 인덱스 조인) vs Maru invent3 19.8s.
- 생애주기: init + N*edit + Q*query 를 Maru-DLM / C-DLM / GNN 에 대해 비교.
- 오염: 상위 1위로 승격된 오답 후보를 커널(정확 검사)이 거부하는지.
"""
import json, re, subprocess, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / 'logs/stage5.txt'
P = ['p%d' % i for i in range(20)]
PR = {p: i for i, p in enumerate(P)}


def parse_fixture():
    t = (ROOT / 'experiments/relscale/fixture.l').read_text()
    facts = re.findall(r"\(l-atom '(\w+) \(list \"([^\"]+)\" \"([^\"]+)\"\)\)",
                       re.search(r'\(define \*rs-facts\* \(list(.*?)\n\)\)', t, re.S).group(1))
    obs = re.findall(r'\(list \(l-atom \'p0 \(list "([^"]+)" "([^"]+)"\)\) "(yes|no)"\)',
                     re.search(r'\(define \*rs-train\* \(list(.*?)\n\)\)', t, re.S).group(1))
    cands = re.findall(r"\(list '(\w+) '(\w+) (\d+)\)", t)
    return facts, obs, cands


def write_hot(facts, obs, cands):
    nodes = {}
    def nid(x):
        if x not in nodes:
            nodes[x] = len(nodes)
        return nodes[x]
    L = ['%d %d %d' % (len(facts), len(obs), len(cands))]
    for (p, a, b) in facts:
        L.append('%d %d %d' % (PR[p], nid(a), nid(b)))
    for (a, b, lab) in obs:
        L.append('%d %d %d' % (nid(a), nid(b), 1 if lab == 'yes' else 0))
    for (q, r, e) in cands:
        L.append('%d %d %s' % (PR[q], PR[r], e))
    Path('/tmp/hot_in.txt').write_text('\n'.join(L) + '\n')
    return nodes


def has2(facts, q, r, a, b):
    return any((x[0] == q and x[1] == a and any(y[0] == r and y[1] == x[2] and y[2] == b for y in facts)) for x in facts)


def errs(facts, obs, cand):
    q, r, e = cand
    return sum(1 for (a, b, lab) in obs
               if (1 if has2(facts, q, r, a, b) else 0) != (1 if lab == 'yes' else 0))


def main():
    facts, obs, cands = parse_fixture()
    write_hot(facts, obs, cands)
    t0 = time.perf_counter()
    r = subprocess.run([str(ROOT / 'tools/hot')], stdin=open('/tmp/hot_in.txt'),
                       capture_output=True, text=True)
    wall = time.perf_counter() - t0
    bq, br, bx, be, zeros, ms = r.stdout.split()
    # 오염: 오답 후보를 1위로 올렸을 때
    wrong = ('p3', 'p4', 0)
    true = ('p1', 'p2', 0)
    err_w = errs(facts, obs, wrong)
    err_t = errs(facts, obs, true)
    # 생애주기 비용 (측정/기록):
    #  Maru: init 19.8s (0.0299), edit ~ init, query 1ms(추정)
    #  C   : init = hot ms, edit ~ init, query 0.05ms(추정)
    #  GNN : train 0.5s, edit = retrain 0.5s, query 0.0012ms (0.0294 측정)
    maru_init = 19.8; c_init = float(ms) / 1e3
    gnn_train = 0.5; gnn_fwd = 0.0012 / 1e3  # s
    rows = []
    for N, Q in ((0, 1), (1, 100), (10, 1000), (100, 1000)):
        maru = maru_init * (1 + N) + Q * 1e-3
        cr = c_init * (1 + N) + Q * 0.05e-3
        gnn = gnn_train * (1 + N) + Q * gnn_fwd
        rows.append((N, Q, maru, cr, gnn))
    L = ['STAGE5 hot cands=%d best=(%s,%s,%s) err=%s zeros=%s time=%.3fms wall=%.3fs'
         % (len(cands), bq, br, bx, be, zeros, float(ms), wall),
         'CONTAM wrong-errs=%d true-errs=%d -> kernel-adopt=%d unverified-adopt=%d'
         % (err_w, err_t, 1 if err_w == 0 else 0, 1),
         'SPEEDUP vs maru 19.8s = %.0fx' % (19.8 / (float(ms) / 1e3))]
    for (N, Q, maru, cr, gnn) in rows:
        L.append('LIFE N=%d Q=%d maru=%.2fs c=%.5fs gnn=%.2fs' % (N, Q, maru, cr, gnn))
    LOG.write_text('\n'.join(L) + '\n')
    (ROOT / 'logs/stage5.json').write_text(json.dumps(dict(
        hot_ms=float(ms), err_wrong=err_w, err_true=err_t, rows=rows), indent=1) + '\n')
    print('\n'.join(L))


if __name__ == '__main__':
    main()
