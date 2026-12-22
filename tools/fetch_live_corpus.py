#!/usr/bin/env python3
"""Fetch real simple.wikipedia summary pages through Maru https-open (fresh
process per title) and save raw T/O/P lines with retries."""
import os, re, subprocess, tempfile, time
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
TITLES = ["Acid","Air","Atom","Carbon","Cell","Cloud","Earth","Electricity","Energy","Fish","Force","Gas","Gravity","Heat","Hydrogen","Ice","Iron","Light","Liquid","Magnet","Moon","Ocean","Plant","Rain","River","Salt","Snow","Solid","Sound","Star","Sun","Water","Wind"]
out_path = ROOT / "out/live_obs_0571_raw.txt"
cmd_base = f"source {ROOT}/tools/maru_env.sh && timeout 30 \"$MARU\" $FILES"
by = {}
def fetch_one(t, attempts=3):
    path = f"/api/rest_v1/page/summary/{t}"
    script = f'''(emit "T-{t}" (dlm 'https-open "simple.wikipedia.org" 443 "{path}"))
(emit "O-{t}" (dlm 'observations))
(emit "P-{t}" (dlm 'provenance))
'''
    for a in range(attempts):
        with tempfile.NamedTemporaryFile("w", suffix=".l", delete=False) as f:
            f.write(script); sp = f.name
        try:
            p = subprocess.run(["bash", "-lc", cmd_base + " " + sp], capture_output=True, text=True, cwd=str(ROOT), timeout=45)
            out = (p.stdout or "") + (p.stderr or "")
        except Exception:
            out = ""
        os.unlink(sp)
        got = {}
        for l in out.splitlines():
            if l.startswith(f"@@T-{t} "): got["T"] = l
            elif l.startswith(f"@@O-{t} "): got["O"] = l
            elif l.startswith(f"@@P-{t} "): got["P"] = l
        if "T" in got and "O" in got and "P" in got:
            return got
        time.sleep(1.0)
    return {}
for t in TITLES:
    g = fetch_one(t)
    if g:
        by[t] = g
    print(t, "ok" if g else "fail", flush=True)
lines = []
for t in sorted(by):
    lines.extend([by[t]["T"], by[t]["O"], by[t]["P"]])
out_path.write_text("\n".join(lines) + "\n")
print("pages", len(by), "wrote", out_path)
