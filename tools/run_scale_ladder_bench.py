#!/usr/bin/env python3
"""dlm 0.0570 — web data-scale ladder in the DLM REPL (real cached web obs).
Pre-registration: 00-prereg-0570.sh / docs/prereg-0570-web-scale-ladder.sha256.
Cumulative stream: 2 -> 6 -> 11 pages, fixed held-out last 6 pages.
"""
import json, os, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
TRAIN_LINES = [
    ":scaleload 2", ":scaleeval",
    ":scaleload 4", ":scaleeval",
    ":scaleload 5", ":scaleeval",
    ":scalestatus", ":save out/scale_ladder_state.l",
]
PERSIST_LINES = [":load out/scale_ladder_state.l", ":scaleeval", ":scalestatus"]


def run(lines):
    cmd = (f"source {ROOT}/tools/maru_env.sh && timeout 120 "
           f"\"$MARU\" $FILES src/agent/web_scale_run.l")
    p = subprocess.run(["bash", "-lc", cmd], input="\n".join(lines) + "\n",
                       capture_output=True, text=True, timeout=150, cwd=str(ROOT))
    out = (p.stdout or "") + (p.stderr or "")
    return {"rc": p.returncode, "out": out}


def parse_evals(out):
    res = []
    for m in re.finditer(r"@@CMD \(scaleeval (.*?)\)@@", out):
        body = m.group(1)
        d = {}
        for k in ["pages","obs","admitted","rejected","templates","prov",
                  "lparse","mparse","gencov","genrt","genexact","mgenrt","mgenexact"]:
            mm = re.search(r"\b" + k + r" (\d+)", body)
            d[k] = int(mm.group(1)) if mm else None
        res.append(d)
    return res


def main():
    OUT.mkdir(exist_ok=True)
    a = run(TRAIN_LINES)
    (OUT / "web_scale_raw_a.txt").write_text(a["out"])
    b = run(PERSIST_LINES)
    (OUT / "web_scale_raw_b.txt").write_text(b["out"])
    evals = parse_evals(a["out"])
    pevals = parse_evals(b["out"])
    if len(evals) < 3 or len(pevals) < 1:
        print("missing scaleeval outputs", a["out"][-1000:], b["out"][-1000:])
        sys.exit(1)
    e2, e6, e11 = evals[0], evals[1], evals[2]
    bfinal = pevals[0]
    nondec = lambda key: e2[key] <= e6[key] <= e11[key]
    gate = {
        "S1_cumulative": (e11["pages"] == 11 and e11["obs"] > 0 and e11["templates"] > 0
                          and nondec("pages") and nondec("obs") and nondec("templates")),
        "S2_provenance_admitted": e11["prov"] > 0 and e11["admitted"] > 0 and e11["rejected"] >= 0,
        "S3_learned_parse": e11["lparse"] > 0 and e11["lparse"] >= e2["lparse"],
        "S4_generation_roundtrip": e11["gencov"] > 0 and e11["genrt"] == e11["gencov"],
        "S5_persistence_parity": bfinal == e11,
        "S6_rc0": a["rc"] == 0 and b["rc"] == 0,
    }
    res = {"ladder": [e2, e6, e11], "persisted": bfinal, "gate": gate}
    (OUT / "web_scale_ladder.json").write_text(json.dumps(res, indent=2))
    for name, e in (("N=2", e2), ("N=6", e6), ("N=11", e11)):
        print("SCALE-LADDER %-4s pages=%d obs=%d admitted=%d rejected=%d templates=%d prov=%d lparse=%d mparse=%d gencov=%d genrt=%d genexact=%d mgenrt=%d mgenexact=%d" % (
            name, e["pages"], e["obs"], e["admitted"], e["rejected"], e["templates"], e["prov"],
            e["lparse"], e["mparse"], e["gencov"], e["genrt"], e["genexact"], e["mgenrt"], e["mgenexact"]))
    print("SCALE-LADDER persisted", bfinal)
    print("SCALE-LADDER", "PASS" if all(gate.values()) else "FAIL", gate)
    if not all(gate.values()):
        print(a["out"][-2000:]); print(b["out"][-2000:])
        sys.exit(1)


if __name__ == "__main__":
    main()
