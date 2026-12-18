#!/usr/bin/env python3
"""0500: 3축 조합 행렬 측정 — 토큰/문자 절감의 가산성 검사."""
import re, subprocess, sys, time
from pathlib import Path
from maru_runtime import ROOT, MARU_BIN, channel_files, require_runtime
R = Path(__file__).resolve().parents[1]
TOK = re.compile(r'"(?:\\.|[^"\\])*"|[()\[\]]|[^\s()\[\]"]+')
CH = channel_files(R)
ARMS = ["base","A","P","C","AP","AC","ALL"]

def ntokens(s): return len(TOK.findall(s))

rows = {}
for tag in ARMS:
    txt = (R/"out/synergy/arms"/(tag+".txt")).read_text()
    toks = ntokens(txt); chars = len(txt)
    best = None
    for _ in range(3):
        t0 = time.perf_counter()
        out = subprocess.run([require_runtime()] + CH + [f"out/synergy/arms/{tag}.l"],
                             capture_output=True, text=True, cwd=R).stdout
        dt = time.perf_counter() - t0
        if best is None or dt < best: best = dt
    res = dict(re.findall(r"@@(R-[A-Z]+) (.*?)@@", out))
    err = [l for l in out.splitlines() if "ERROR" in l]
    rows[tag] = dict(toks=toks, chars=chars, res=res, err=err, ms=best*1000)

base = rows["base"]
print(f"{'arm':6} {'tokens':>7} {'chars':>7} {'d_tok':>7} {'ms':>7} {'sem':>5}")
for tag in ARMS:
    r = rows[tag]
    same = (r["res"] == base["res"])
    d = r["toks"] - base["toks"]
    print(f"{tag:6} {r['toks']:7d} {r['chars']:7d} {d:+7d} {r['ms']:7.0f} {'ok' if same else 'DIFF':>5}"
          f"{'  ERR' if r['err'] else ''}")
    if not same:
        print("   base:", base["res"]); print("   this:", r["res"])

def save(tag): return base["toks"] - rows[tag]["toks"]
sA, sP, sC = save("A"), save("P"), save("C")
sAP, sAC, sALL = save("AP"), save("AC"), save("ALL")
per = {}
for tag in ARMS:
    txt = (R/"out/synergy/arms"/(tag+".txt")).read_text()
    for line in txt.split("\n"):
        m = re.match(r"\(define-function (s-[a-z?]+)", line)
        if m: per.setdefault(m.group(1), {})[tag] = ntokens(line)
print()
print("per-function tokens:")
for fn, d in sorted(per.items()):
    print(f"  {fn:10} " + " ".join(f"{t}={d[t]}" for t in ARMS if t in d))
print()
print(f"savings(tokens): A={sA} P={sP} C={sC}  AP={sAP} AC={sAC} ALL={sALL}")
print(f"additive prediction ALL  = sA+sP+sC = {sA+sP+sC}   actual = {sALL}   gap = {sALL-(sA+sP+sC):+d}")
print(f"additive prediction AP   = sA+sP    = {sA+sP}      actual = {sAP}    gap = {sAP-(sA+sP):+d}")
print(f"additive prediction AC   = sA+sC    = {sA+sC}      actual = {sAC}    gap = {sAC-(sA+sC):+d}")
