#!/usr/bin/env python3
"""dlm 0.0568 — deductive language-rule filling in the Maru/DLM REPL.
Pre-registration: 00-prereg-0568.sh / docs/prereg-0568-deductive-lang-fill.sha256.
Runs fresh Maru runtime processes with actual DLM REPL stdin.
"""
import json, os, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from maru_runtime import require_runtime, channel_files  # noqa: E402

POSITIVES = [
    (":dlpos depend alice bob alice really depends on bob"),
    (":dlpos depend carol dave carol depends on dave"),
    (":dlpos madeof book paper book is made of paper"),
    (":dlpos madeof table wood table is made from wood"),
]
NEGS = [
    ":dlneg erin depends in frank",
    ":dlneg chair is made with metal",
]
HELDOUT = [
    ("parse", ":dlparse erin depends on frank", "learned depend:erin:frank"),
    ("parse", ":dlparse erin really depends on frank", "learned depend:erin:frank"),
    ("say", ":dlsay depend erin frank", "erin depends on frank."),
    ("negparse", ":dlparse erin depends in frank", "depend:erin:frank"),
    ("parse", ":dlparse chair is made of metal", "learned madeof:chair:metal"),
    ("parse", ":dlparse chair is made from metal", "learned madeof:chair:metal"),
    ("say", ":dlsay madeof chair metal", "chair is made of metal."),
    ("negparse", ":dlparse chair is made with metal", "madeof:chair:metal"),
]


def run(lines):
    maru = require_runtime()
    cmd = [maru] + channel_files(root=ROOT) + [str(ROOT / "src/agent/lang_deduce_run.l")]
    p = subprocess.run(cmd, input="\n".join(lines) + "\n", capture_output=True,
                       text=True, timeout=120, cwd=str(ROOT), env={**os.environ})
    out = (p.stdout or "") + (p.stderr or "")
    return {"rc": p.returncode, "out": out}


def score(out):
    cmds = re.findall(r"@@CMD \((dlparse|dlsay) (.*?)\)@@", out)
    ok = 0
    details = []
    for i, (kind, cmd, want) in enumerate(HELDOUT):
        try:
            got_kind, got_val = cmds[i]
        except IndexError:
            got_kind, got_val = "", ""
        if kind == "parse":
            good = got_kind == "dlparse" and got_val == want
        elif kind == "say":
            good = got_kind == "dlsay" and got_val == want
        else:  # negative: must not be learned as wrong atom
            good = not (got_kind == "dlparse" and got_val == "learned " + want)
        if good:
            ok += 1
        details.append({"i": i, "kind": kind, "got": [got_kind, got_val],
                        "want": want, "ok": good})
    return {"score": ok, "total": len(HELDOUT), "details": details}


def main():
    holdout_lines = [l for _, l, _ in HELDOUT]
    baseline = run(holdout_lines)
    oneshot_lines = [":dlmode 0"] + POSITIVES + NEGS + holdout_lines
    oneshot = run(oneshot_lines)
    ded_lines = ([":dlmode 1",
                  ":dlpos depend alice bob alice depends in bob",
                  ":dlneg alice depends in bob"]
                 + POSITIVES + NEGS
                 + holdout_lines
                 + [":dlstatus", ":save out/ded_lang_state.l"])
    ded = run(ded_lines)
    pers = run([":load out/ded_lang_state.l"] + holdout_lines + [":dlstatus"])
    b, o, d, p = score(baseline["out"]), score(oneshot["out"]), score(ded["out"]), score(pers["out"])
    m = re.search(r"@@LDL-STATUS \(dlstatus rules (\d+) pos (\d+) neg (\d+) rev (\d+) mode (\d+)\)@@", ded["out"])
    status = tuple(int(m.group(i)) for i in range(1, 6)) if m else None
    gate = {
        "D1_baseline_le_2": b["score"] <= 2,
        "D2_oneshot_le_5": o["score"] <= 5,
        "D3_deductive_8_and_gt_oneshot": d["score"] == 8 and d["score"] > o["score"],
        "D4_revision_status": status == (2, 4, 3, 1, 1),
        "D5_persistence_8": p["score"] == 8,
        "D6_all_rc0": all(r["rc"] == 0 for r in (baseline, oneshot, ded, pers)),
    }
    res = {"baseline": b, "oneshot": o, "deductive": d, "persistence": p,
           "deductive_status": status, "gate": gate}
    out = ROOT / "out/ded_lang_bench.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(res, indent=2))
    print("DEDLANG baseline  %d/%d" % (b["score"], b["total"]))
    print("DEDLANG oneshot   %d/%d" % (o["score"], o["total"]))
    print("DEDLANG deductive %d/%d status=%s" % (d["score"], d["total"], status))
    print("DEDLANG persisted %d/%d" % (p["score"], p["total"]))
    print("DEDLANG", "PASS" if all(gate.values()) else "FAIL", gate)
    if not all(gate.values()):
        print(json.dumps({"baseline": b, "oneshot": o, "deductive": d, "persistence": p}, indent=2))
        sys.exit(1)


if __name__ == "__main__":
    main()
