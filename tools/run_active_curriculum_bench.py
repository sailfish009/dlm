#!/usr/bin/env python3
"""dlm 0.0571 — active novelty curriculum over live-fetched web corpus.
Pre-registration: 00-prereg-0571.sh / docs/prereg-0571-active-web-curriculum.sha256.
"""
import json, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
SEQ = [":wseq 4", ":weval", ":wseq 4", ":weval", ":wseq 4", ":weval", ":wstatus"]
ACT = [":wactive 4", ":weval", ":wactive 4", ":weval", ":wactive 4", ":weval",
       ":wstatus", ":save out/active_curriculum_state.l"]
PERS = [":load out/active_curriculum_state.l", ":weval", ":wstatus"]
KEYS = ["pages","obs","admitted","rejected","templates","preds","prov",
        "lparse","mparse","gencov","genrt","genexact","mgenrt","mgenexact"]


def run(lines):
    cmd = (f"source {ROOT}/tools/maru_env.sh && timeout 120 "
           f"\"$MARU\" $FILES src/agent/web_active_run.l")
    p = subprocess.run(["bash", "-lc", cmd], input="\n".join(lines) + "\n",
                       capture_output=True, text=True, timeout=150, cwd=str(ROOT))
    return {"rc": p.returncode, "out": (p.stdout or "") + (p.stderr or "")}


def parse_tag(out, tag):
    res = []
    for m in re.finditer(r"@@CMD \(" + tag + r" (.*?)\)@@", out):
        body = m.group(1)
        d = {}
        for k in KEYS:
            mm = re.search(r"\b" + k + r" (\d+)", body)
            if mm:
                d[k] = int(mm.group(1))
        res.append(d)
    return res


def main():
    OUT.mkdir(exist_ok=True)
    s = run(SEQ)
    a = run(ACT)
    p = run(PERS)
    (OUT / "active_seq_raw.txt").write_text(s["out"])
    (OUT / "active_run_raw.txt").write_text(a["out"])
    (OUT / "active_persist_raw.txt").write_text(p["out"])
    se, ae, pe = parse_tag(s["out"], "weval"), parse_tag(a["out"], "weval"), parse_tag(p["out"], "weval")
    if len(se) < 3 or len(ae) < 3 or len(pe) < 1:
        print("missing evals", s["out"][-1500:], a["out"][-1500:], p["out"][-1500:])
        sys.exit(1)
    nondec = lambda arr, key: arr[0][key] <= arr[1][key] <= arr[2][key]
    gate = {
        "A1_both_ladders": (all(x[0]["pages"] == 4 and x[1]["pages"] == 8 and x[2]["pages"] == 12 for x in (se, ae))
                            and all(nondec(arr, k) for arr in (se, ae) for k in ("obs","templates","prov"))
                            and se[2]["prov"] == 12 and ae[2]["prov"] == 12),
        "A2_active_templates_gt_seq": ae[2]["templates"] > se[2]["templates"],
        "A3_roundtrip": (se[2]["gencov"] > 0 and se[2]["genrt"] == se[2]["gencov"]
                         and ae[2]["gencov"] > 0 and ae[2]["genrt"] == ae[2]["gencov"]),
        "A4_persistence": pe[0] == ae[2],
        "A5_rc0": s["rc"] == 0 and a["rc"] == 0 and p["rc"] == 0,
    }
    res = {"sequential": se, "active": ae, "persisted": pe[0], "gate": gate}
    (OUT / "active_curriculum.json").write_text(json.dumps(res, indent=2))
    for label, arr in (("seq", se), ("active", ae)):
        for i, e in enumerate(arr):
            print("ACTIVE-%s N=%d pages=%d obs=%d admitted=%d rejected=%d templates=%d preds=%d prov=%d lparse=%d mparse=%d gencov=%d genrt=%d genexact=%d mgenrt=%d mgenexact=%d" % (
                label, e["pages"], e["pages"], e["obs"], e["admitted"], e["rejected"],
                e["templates"], e["preds"], e["prov"], e["lparse"], e["mparse"],
                e["gencov"], e["genrt"], e["genexact"], e["mgenrt"], e["mgenexact"]))
    print("ACTIVE persisted", pe[0])
    print("ACTIVE", "PASS" if all(gate.values()) else "FAIL", gate)
    if not all(gate.values()):
        sys.exit(1)


if __name__ == "__main__":
    main()
