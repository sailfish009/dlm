#!/usr/bin/env python3
"""0469: 순서 민감성/절감 여지/깊이 상관. 입력 out/search_probe.out (게이트가 생성)."""
import re, sys
from pathlib import Path
R = Path(__file__).resolve().parents[1]
txt = (R/"out/search_probe.out").read_text(encoding="utf-8", errors="replace")
cells = {}
for m in re.finditer(r"@@PR (O\d) (\d+) (\d+)@@", txt):
    cells[(m.group(1), int(m.group(2)))] = int(m.group(3))
orders = sorted({o for o, _ in cells}); depths = sorted({d for _, d in cells})
if not cells: raise SystemExit("NO DATA")
sens = 0; ceil = 0
rows = []
for d in depths:
    vals = [cells[(o, d)] for o in orders]
    mn, mx = min(vals), max(vals)
    r = mx / mn if mn else float("inf")
    s = mx >= 1.5 * mn
    c = (mx - mn) / mx if mx else 0.0
    sens += 1 if s else 0
    ceil += 1 if c >= 0.25 else 0
    rows.append((d, vals, r, c))
print(f"{'depth':>5} " + " ".join(f"{o:>6}" for o in orders) + f" {'max/min':>8} {'save':>6}")
for d, vals, r, c in rows:
    print(f"{d:5} " + " ".join(f"{v:6}" for v in vals) + f" {r:8.1f} {c:6.2f}")
n = len(depths)
print(f"P1 순서민감(max/min>=1.5) {sens}/{n} ({sens/n:.0%}) -> {'SUPPORTED' if sens/n >= 0.30 else 'REJECTED'}")
print(f"P2 절감여지(>=25%) {ceil}/{n} ({ceil/n:.0%}) -> {'SUPPORTED' if ceil/n >= 0.30 else 'REJECTED'}")
def spearman(xs, ys):
    def rank(v):
        s = sorted(range(len(v)), key=lambda i: v[i]); r = [0]*len(v)
        for pos, i in enumerate(s): r[i] = pos + 1
        return r
    rx, ry = rank(xs), rank(ys)
    n_ = len(xs); mx = sum(rx)/n_; my = sum(ry)/n_
    num = sum((a-mx)*(b-my) for a, b in zip(rx, ry))
    den = (sum((a-mx)**2 for a in rx) * sum((b-my)**2 for b in ry)) ** 0.5
    return num/den if den else 0.0
per = {o: spearman(depths, [cells[(o, d)] for d in depths]) for o in orders}
agg = spearman([d for d in depths for _ in orders], [cells[(o, d)] for d in depths for o in orders])
print("깊이 상관(순서별): " + ", ".join(f"{o}={per[o]:+.2f}" for o in orders) + f" ; 통합={agg:+.2f}")
print(f"P3 깊이상관(통합>0.5) -> {'SUPPORTED' if agg > 0.5 else 'REJECTED'} (순서별 부호가 갈리는 것이 원인)")
