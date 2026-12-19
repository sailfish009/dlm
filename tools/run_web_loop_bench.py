#!/usr/bin/env python3
"""dlm 0.0566 — cached web search -> nondet extraction -> kernel gate -> answer.
Pre-registration: 00-prereg-0566.sh / docs/prereg-0566-web-deductive-loop.sha256.
Runs the actual DLM REPL stdin loop in fresh Maru processes. Gold labels are
held outside the commands. Deterministic arm reads the top page only; nondet
arm uses Maru choice stream over matching pages with support >= 2.
"""
import json, os, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from maru_runtime import require_runtime, channel_files  # noqa: E402

GOLD = {
    "water": {"have:water:tension", "can:water:dissolve:salt", "liquid:water"},
    "france": {"in:france:europe", "have:france:paris"},
    "ice": {"cold:ice", "can:ice:melt", "have:ice:density"},
}


def run_one(query, mode):
    maru = require_runtime()
    cmd = [maru] + channel_files(root=ROOT) + [str(ROOT / "src/agent/web_loop_run.l")]
    line = ":websearch " + query if mode == "nondet" else ":websearch-det " + query
    p = subprocess.run(cmd, input=line + "\n", capture_output=True, text=True,
                       timeout=120, cwd=str(ROOT), env={**os.environ})
    out = (p.stdout or "") + (p.stderr or "")
    atoms = set(re.findall(r"@@WEB-ATOM (.*?)@@", out))
    obs = re.search(r"@@WEB-OBS (\d+)@@", out)
    prov = re.search(r"@@WEB-PROV (\d+)@@", out)
    rt = re.search(r"@@WEB-RT \((.*?)\)@@|@@WEB-RT (\S+)@@", out)
    rt_val = None
    if rt:
        rt_val = (rt.group(1) if rt.group(1) is not None else rt.group(2)) == "true"
    return {"rc": p.returncode, "atoms": sorted(atoms), "obs": int(obs.group(1)) if obs else 0,
            "prov": int(prov.group(1)) if prov else 0, "roundtrip": bool(rt_val),
            "out": out}


def score(mode):
    tp = fp = fn = tn = 0
    details = {}
    for q, gold in GOLD.items():
        r = run_one(q, mode)
        pred = set(r["atoms"])
        t = len(pred & gold)
        f_p = len(pred - gold)
        f_n = len(gold - pred)
        tp += t; fp += f_p; fn += f_n
        details[q] = {**r, "tp": t, "fp": f_p, "fn": f_n}
    prec = tp / (tp + fp) if (tp + fp) else 0.0
    rec = tp / (tp + fn) if (tp + fn) else 0.0
    return {"tp": tp, "fp": fp, "fn": fn, "precision": prec, "recall": rec,
            "details": details}


def main():
    det = score("det")
    nondet = score("nondet")
    all_runs = list(det["details"].values()) + list(nondet["details"].values())
    gate = {
        "W1_nondet_precision_ge_075": nondet["precision"] >= 0.75,
        "W2_nondet_recall_ge_075": nondet["recall"] >= 0.75,
        "W3_nondet_recall_gt_det": nondet["recall"] > det["recall"],
        "W4_nondet_precision_ge_det": nondet["precision"] >= det["precision"],
        "W5_roundtrip_all": all(r["roundtrip"] for r in all_runs),
        "W6_all_rc0_and_records": all(r["rc"] == 0 and r["obs"] > 0 and r["prov"] > 0 for r in all_runs),
    }
    res = {"deterministic": det, "nondeterministic": nondet, "gate": gate}
    out = ROOT / "out/web_loop_bench.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(res, indent=2))
    print("WEB-BENCH det    TP%d FP%d FN%d P=%.3f R=%.3f" % (
        det["tp"], det["fp"], det["fn"], det["precision"], det["recall"]))
    print("WEB-BENCH nondet TP%d FP%d FN%d P=%.3f R=%.3f" % (
        nondet["tp"], nondet["fp"], nondet["fn"], nondet["precision"], nondet["recall"]))
    print("WEB-BENCH", "PASS" if all(gate.values()) else "FAIL", gate)
    if not all(gate.values()):
        print(json.dumps(res, indent=2))
        sys.exit(1)


if __name__ == "__main__":
    main()
