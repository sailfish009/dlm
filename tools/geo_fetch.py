#!/usr/bin/env python3
"""dlm 0.0528 — 실제 웹(위키피디아) 문서를 Maru https-open 으로 가져와 오픈 관측 코퍼스 생성.
사용: python3 tools/geo_fetch.py <out.jsonl>
각 제목마다 Maru 프로세스를 실행하여 @@T-/@@O-/@@P- 태그를 파싱한다(요청 간 1.5초)."""
import json, subprocess, sys, time, tempfile, os, re
from maru_runtime import ROOT, MARU_BIN, channel_files, require_runtime

COUNTRIES = ["France","Germany","Italy","Spain","Japan","Brazil","India","China","Kenya","Egypt",
             "Mexico","Canada","Australia","Norway","Poland"]
CITIES = ["Paris","London","Tokyo","Rome","Cairo","Berlin"]
CONTINENTS = ["Europe","Asia","Africa","Oceania","Antarctica"]
TITLES = COUNTRIES + CITIES + CONTINENTS

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(root)
files = channel_files(ROOT)
out_path = sys.argv[1] if len(sys.argv) > 1 else "data/web/geo_0528.jsonl"
os.makedirs(os.path.dirname(out_path), exist_ok=True)
recs = []
for t in TITLES:
    script = f'''(emit "T-{t}" (dlm 'https-open "simple.wikipedia.org" 443 "/api/rest_v1/page/summary/{t}"))
(emit "O-{t}" (dlm 'observations))
(emit "P-{t}" (dlm 'provenance))
'''
    with tempfile.NamedTemporaryFile("w", suffix=".l", delete=False) as f:
        f.write(script); path = f.name
    try:
        p = subprocess.run([require_runtime()] + files + [path],
                           capture_output=True, text=True, timeout=60)
        out = p.stdout + p.stderr
    except subprocess.TimeoutExpired:
        out = ""
    os.unlink(path)
    m = re.search(r"@@T-" + re.escape(t) + r" \((https-open .*?)\)@@", out)
    om = re.search(r"@@O-" + re.escape(t) + r" \(obs (\d+) (\(.*\))\)@@", out, re.S)
    pm = re.search(r"@@P-" + re.escape(t) + r" \((.*?)\)@@", out, re.S)
    atoms = []
    if om:
        body = om.group(2)
        for pmatch in re.finditer(r"\(atom ([^\s()]+) \(([^()]*)\)\)", body):
            atoms.append([pmatch.group(1)] + pmatch.group(2).split())
    rec = {"title": t, "status": m.group(1) if m else "fetch-fail",
           "atoms": atoms, "provenance": pm.group(1) if pm else ""}
    recs.append(rec)
    print(t, len(atoms), " ".join(a[0]+"("+",".join(a[1:])+")" for a in atoms)[:120], flush=True)
    time.sleep(1.5)
with open(out_path, "w") as f:
    for r in recs:
        f.write(json.dumps(r, ensure_ascii=False) + "\n")
print("wrote", out_path, len(recs))
