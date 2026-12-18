#!/usr/bin/env python3
"""커널 라벨 수집: 각 줄을 (dlm 'read "...") 로 투입하고 반환값 첫 심볼을 라벨로 쓴다."""
import subprocess, sys, os
from pathlib import Path
from maru_runtime import ROOT, MARU_BIN, channel_files, require_runtime
R = Path(__file__).resolve().parents[1]
CH = channel_files(R)
rows = [l.rstrip("\n").split("\t") for l in open(R/"data/corpus/lines.tsv", encoding="utf-8")]
buf = []
for d, j, line in rows:
    esc = line.replace("\\", "\\\\").replace('"', '\\"')
    buf.append(f'(emit "L {d} {j}" (dlm \'read "{esc}"))')
script = R/"out/label.l"
script.write_text("\n".join(buf) + "\n", encoding="utf-8")
res = subprocess.run([require_runtime()] + CH + [str(script)],
                     capture_output=True, text=True, cwd=R)
labels = {}
for line in res.stdout.splitlines():
    if line.startswith("@@L "):
        body = line[4:]  # "@@L " 이후
        head, sep, tail = body.partition(" (")
        d, j = head.split()
        label = tail.split()[0].rstrip(")") if tail else "?"
        labels[(d, int(j))] = label
out = R/"out/labels.tsv"
with open(out, "w", encoding="utf-8") as f:
    for d, j, line in rows:
        f.write(f"{d}\t{j}\t{labels.get((d,int(j)),'MISSING')}\t{line}\n")
from collections import Counter
print(Counter(labels.values()))
print(f"labeled {len(labels)}/{len(rows)} -> {out}")
