#!/usr/bin/env python3
"""0501: 워크로드 A 7-arm 실행 시간 측정(표면이 런타임 비용을 바꾸는가)."""
import subprocess, time, re
from pathlib import Path
R = Path(__file__).resolve().parents[1]
CH = ["src/maru/boot.l","src/dlm/logic.l","src/maru/source/adt.l","src/dlm/boundary.l","src/dlm/infer.l","src/dlm/neg.l",
      "data/lang/lexfeat_data.l","src/dlm/lang/conversion.l","src/dlm/lang/lexfeat.l","src/dlm/lang/pname.l",
      "src/dlm/lang/langdata.l","src/dlm/lang/deep_sem.l","src/dlm/proof.l","src/dlm/deduce.l","src/dlm/meta.l",
      "src/dlm/uneval.l","src/dlm/audit.l","src/maru/source/pattern.l","src/maru/source/patc.l",
      "src/maru/source/arc.l","src/agent/agent.l"]
ARMS = ["base","A","P","C","AP","AC","ALL"]
BENCH = r'''
(define BN 20000)
(define bi 0)
(define bacc 0)
(while (< bi BN)
  (if (s-var? (l-var 'x)) (set bacc (+ bacc 1)))
  (if (s-atom? (l-atom 'p (list "a" (l-var 'x)))) (set bacc (+ bacc 1)))
  (if (pair? (s-rule)) (set bacc (+ bacc 1)))
  (set bacc (+ bacc (l-len (s-terms (list (l-var 'v) "a" (l-atom 'p ()))))))
  (set bi (+ bi 1)))
(emit "BENCH" bacc)
'''
for tag in ARMS:
    txt = (R/"out/synergy/arms"/(tag+".txt")).read_text()
    (R/"out/synergy/arms"/(f"bench_{tag}.l")).write_text(txt + "\n" + BENCH)
    best = None
    for _ in range(3):
        t0 = time.perf_counter()
        out = subprocess.run([str(R/"runtime/maru-socket")] + CH + [f"out/synergy/arms/bench_{tag}.l"],
                             capture_output=True, text=True, cwd=R).stdout
        dt = time.perf_counter() - t0
        if best is None or dt < best: best = dt
    acc = re.search(r"@@BENCH (\d+)@@", out)
    print(f"{tag:5} {best*1000:8.0f} ms  bench_acc={acc.group(1) if acc else None}")
