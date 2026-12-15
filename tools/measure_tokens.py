#!/usr/bin/env python3
"""0475: 표준형 vs compact형 문자/토큰 프록시 비교 + 의미 동등성 검증."""
import re, subprocess, json
from pathlib import Path
R = Path(__file__).resolve().parents[1]
TOK = re.compile(r'"(?:\\.|[^"\\])*"|[()\[\]]|[^\s()\[\]"]+')
pairs = [l.rstrip("\n").split("\t") for l in open(R/"out/code_pairs.tsv", encoding="utf-8")]
def ntokens(s): return len(TOK.findall(s))
std_c = sum(len(s) for _, s, _ in pairs); cmp_c = sum(len(c) for _, _, c in pairs)
std_t = sum(ntokens(s) for _, s, _ in pairs); cmp_t = sum(ntokens(c) for _, _, c in pairs)
out = (R/"out/code_eval.out").read_text(errors="replace") if (R/"out/code_eval.out").exists() else ""
vals = {}
for m in re.finditer(r"@@(STD|CMP) (\w+) (.*?)@@", out):
    vals.setdefault(m.group(2), {})[m.group(1)] = m.group(3)
same = [n for n in vals if vals[n].get("STD") == vals[n].get("CMP")]
diff = [n for n in vals if vals[n].get("STD") != vals[n].get("CMP")]
print(f"pairs={len(pairs)} chars std={std_c} cmp={cmp_c} ({(cmp_c-std_c)/std_c*100:+.1f}%)")
print(f"tokens(std) std={std_t} cmp={cmp_t} ({(cmp_t-std_t)/std_t*100:+.1f}%)")
print(f"semantic: equal={len(same)}/{len(pairs)}  diff={diff}")
per = sorted(((len(c)-len(s))/len(s)*100, n) for n, s, c in pairs)
print("per-pair char delta (%): " + ", ".join(f"{n}:{d:+.0f}" for d, n in per))
ok_c = (cmp_c - std_c)/std_c <= -0.20
ok_t = (cmp_t - std_t)/std_t <= -0.15
ok_s = len(same) == len(pairs) and not diff
print(f"P1 chars<=-20%: {'SUPPORTED' if ok_c else 'REJECTED'}")
print(f"P2 tokens<=-15%: {'SUPPORTED' if ok_t else 'REJECTED'}")
print(f"P3 semantic equality: {'SUPPORTED' if ok_s else 'REJECTED'}")
