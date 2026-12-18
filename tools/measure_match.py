#!/usr/bin/env python3
"""0480: 3-arm(기준선/pattern.l/patc-fast) 대조 — 문자 수, wall clock, 체크섬, 해석 스텝."""
import subprocess, time, re, sys, os
from pathlib import Path
from maru_runtime import ROOT as MU_ROOT, maru_channel_files, require_runtime
R = Path(__file__).resolve().parents[1]
ARMS = [("A", "src/experiments/arm_a_logic.l"), ("B", "src/experiments/arm_b_logic.l"), ("C", "src/dlm/logic.l")]
FUNCS = ["l-var?", "l-atom?", "l-rule?", "l-fact?"]
MARU_CH = maru_channel_files()
BENCH = str(R/"src/agent/bench_parse.l")

def form_text(s, name):
    i = s.find(f"(define-function {name} ")
    if i < 0: return ""
    d = 0; k = i
    while k < len(s):
        if s[k] == '(': d += 1
        elif s[k] == ')':
            d -= 1
            if d == 0: return s[i:k+1]
        k += 1
    return ""

chars = {}
for tag, path in ARMS:
    s = (R/path).read_text()
    chars[tag] = sum(len(form_text(s, f)) for f in FUNCS)

def run(tag, path):
    files = MARU_CH + [str(R/path), BENCH]
    t0 = time.perf_counter()
    out = subprocess.run([require_runtime()] + files, capture_output=True, text=True, cwd=R).stdout
    dt = time.perf_counter() - t0
    cs = re.search(r"@@CHECKSUM (\d+)@@", out)
    pt = re.search(r"@@PAT-TOTAL (\d+)@@", out)
    return (int(cs.group(1)) if cs else None, int(pt.group(1)) if pt else None, dt)

res = {}
for tag, path in ARMS:
    best = None
    for _ in range(int(os.environ.get('REPS','3'))):
        cs, pt, dt = run(tag, path)
        if best is None or dt < best[2]: best = (cs, pt, dt)
    res[tag] = best
    print(f"arm {tag}: chars={chars[tag]:4d}  checksum={best[0]}  pat_steps={best[1]:>9}  time={best[2]*1000:8.0f} ms")

same = len({res[t][0] for t, _ in ARMS}) == 1
m1 = same
m2 = chars["C"] <= chars["A"] * 0.80
m3 = res["C"][2] <= res["A"][2] * 1.05
print(f"chars A={chars['A']} C={chars['C']} ({(chars['C']-chars['A'])/chars['A']*100:+.1f}%)")
print(f"time  A={res['A'][2]*1000:.0f}ms C={res['C'][2]*1000:.0f}ms B={res['B'][2]*1000:.0f}ms")
print(f"M1 동치(체크섬 동일)          : {'SUPPORTED' if m1 else 'REJECTED'} ({res['A'][0]})")
print(f"M2 문자 -20% 이상             : {'SUPPORTED' if m2 else 'REJECTED'}")
print(f"M3 시간 회귀 +5% 이내         : {'SUPPORTED' if m3 else 'REJECTED'}")
print(f"M4 B 누적 해석 스텝            : {res['B'][1]}  (C: {res['C'][1]})")
print(f"ADOPT C (0480 기준: M1&M2&M3): {'YES' if (m1 and m2 and m3) else 'NO'}")
# 0481 기준: 시간 중심(공개된 기준 변경)
m2p = res["C"][2] <= res["A"][2] * 0.90          # >=10% 빠름
m3p = chars["C"] <= chars["A"]                    # 문자 나쁘지 않음
print(f"M2' 시간 -10% 이상            : {'SUPPORTED' if m2p else 'REJECTED'} ({(res['C'][2]-res['A'][2])/res['A'][2]*100:+.1f}%)")
print(f"M3' 문자 악화 없음             : {'SUPPORTED' if m3p else 'REJECTED'} ({(chars['C']-chars['A'])/chars['A']*100:+.1f}%)")
print(f"ADOPT C (0481 기준: M1&M2'&M3'): {'YES' if (m1 and m2p and m3p) else 'NO'}")
