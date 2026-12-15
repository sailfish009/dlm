#!/usr/bin/env python3
"""0469: 목표 x 규칙순서 격자에서 p-prove probes 를 방출하는 Lisp 생성 (결정적)."""
import random, sys
from pathlib import Path
R = Path(__file__).resolve().parents[1]
N = 8                      # parent(0..N-1 -> i+1)
DEPTHS = [2, 3, 4, 5, 6, 7]
def rules_lines(order):
    """6개 규칙을 주어진 순서로 방출."""
    base = ('ancestor-base',
            '(l-rule (l-atom \'ancestor (list (l-var \'x) (l-var \'y)))'
            ' (list (l-atom \'parent (list (l-var \'x) (l-var \'y)))))')
    rec = ('ancestor-rec',
           '(l-rule (l-atom \'ancestor (list (l-var \'x) (l-var \'z)))'
           ' (list (l-atom \'parent (list (l-var \'x) (l-var \'y)))'
           ' (l-atom \'ancestor (list (l-var \'y) (l-var \'z)))))')
    decoys = []
    for k in range(4):
        decoys.append((f'decoy{k}',
            f"(l-rule (l-atom 'ancestor (list (l-var 'x) (l-var 'z)))"
            f" (list (l-atom 'rel{k} (list (l-var 'x) (l-var 'y)))"
            f" (l-atom 'ancestor (list (l-var 'y) (l-var 'z)))))"))
    pool = {'base': base, 'rec': rec, 'd0': decoys[0], 'd1': decoys[1], 'd2': decoys[2], 'd3': decoys[3]}
    return [pool[k][1] for k in order]
ORDERS = {
    "O0": ['base', 'rec', 'd0', 'd1', 'd2', 'd3'],
    "O1": ['d3', 'd2', 'd1', 'd0', 'rec', 'base'],
    "O2": ['d1', 'base', 'd3', 'rec', 'd0', 'd2'],
    "O3": ['rec', 'd2', 'base', 'd0', 'd3', 'd1'],
}
out = []
out.append('(define F (list ' + ' '.join(
    f'(l-fact "f{i}" (l-atom \'parent (list "{i}" "{i+1}")))' for i in range(N)) + '))')
for oid, order in ORDERS.items():
    out.append(f'(define R{oid} (list ' + ' '.join(rules_lines(order)) + '))')
for oid in ORDERS:
    for d in DEPTHS:
        out.append(f'(set *p-prove-probes* 0)')
        out.append(f'(p-prove F R{oid} (l-atom \'ancestor (list "0" "{d}")) 20000)')
        out.append(f'(emit "PR {oid} {d}" *p-prove-probes*)')
Path(R/"out/search_probe.l").write_text("\n".join(out) + "\n", encoding="utf-8")
print(f"wrote {R/'out/search_probe.l'} ({len(ORDERS)}x{len(DEPTHS)} cells)")
