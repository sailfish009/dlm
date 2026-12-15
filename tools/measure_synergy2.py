#!/usr/bin/env python3
"""0501: 워크로드 B(겹침 유형) 7-arm 측정 + 워크로드 A 런타임 측정."""
import re, subprocess, time
from pathlib import Path
R = Path(__file__).resolve().parents[1]
TOK = re.compile(r'"(?:\\.|[^"\\])*"|[()\[\]]|[^\s()\[\]"]+')
CH = ["src/maru/boot.l","src/dlm/logic.l","src/maru/source/adt.l","src/dlm/boundary.l","src/dlm/infer.l","src/dlm/neg.l",
      "data/lang/lexfeat_data.l","src/dlm/lang/conversion.l","src/dlm/lang/lexfeat.l","src/dlm/lang/pname.l",
      "src/dlm/lang/langdata.l","src/dlm/lang/deep_sem.l","src/dlm/proof.l","src/dlm/deduce.l","src/dlm/meta.l",
      "src/dlm/uneval.l","src/dlm/audit.l","src/maru/source/pattern.l","src/maru/source/patc.l",
      "src/maru/source/arc.l","src/agent/agent.l"]
ARMS = ["base","A","P","C","AP","AC","ALL"]
def nt(s): return len(TOK.findall(s))
rows = {}
for tag in ARMS:
    txt = (R/"out/synergy/arms"/(f"b_{tag}.txt")).read_text()
    out = subprocess.run([str(R/"runtime/maru-socket")] + CH + [f"out/synergy/arms/b_{tag}.l"],
                         capture_output=True, text=True, cwd=R).stdout
    res = dict(re.findall(r"@@(R-[A-Z0-9]+) (.*?)@@", out))
    rows[tag] = (nt(txt), res, [l for l in out.splitlines() if "ERROR" in l])
base = rows["base"]
print("workload B (overlap-prone):")
for tag in ARMS:
    t, res, err = rows[tag]
    print(f"  {tag:5} tokens={t:4d} d={t-base[0]:+4d} sem={'ok' if res==base[1] else 'DIFF'}"
          f"{' ERR' if err else ''}")
    if res != base[1]: print("    base:", base[1], "\n    this:", res)
def sv(tag): return base[0]-rows[tag][0]
sA,sP,sC = sv("A"),sv("P"),sv("C")
sAP,sAC,sALL = sv("AP"),sv("AC"),sv("ALL")
print(f"  savings A={sA} P={sP} C={sC} AP={sAP} AC={sAC} ALL={sALL}")
print(f"  gap ALL={sALL-(sA+sP+sC):+d}  AP={sAP-(sA+sP):+d}  AC={sAC-(sA+sC):+d}")
