#!/usr/bin/env python3
"""dlm 0.0567 — REPL language understanding/generation acquisition loop.
Pre-registration: 00-prereg-0567.sh / docs/prereg-0567-auto-lang-loop.sha256.
Fresh Maru processes run the actual DLM REPL stdin loop; held-out gold is
outside the commands. Arms: mechanical baseline, acquisition loop, shuffled
surface control, and save/load persistence.
"""
import json, os, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from maru_runtime import require_runtime, channel_files  # noqa: E402

TRAIN = [
    (":langloop", None),
    ("alice depends on bob", None),
    ("book is made of paper", None),
    ("paris is located in france", None),
    ("book belongs to library", None),
]
SHUFFLED = [
    (":langloop", None),
    ("alice is made of bob", None),
    ("book depends on paper", None),
    ("paris belongs to france", None),
    ("book is located in library", None),
]
HOLDOUT = [
    ("depend", "carol", "dave", "carol depends on dave"),
    ("madeof", "table", "wood", "table is made of wood"),
    ("located", "berlin", "germany", "berlin is located in germany"),
    ("belongs", "car", "garage", "car belongs to garage"),
]


def holdout_lines():
    lines = []
    for pred, a, b, sent in HOLDOUT:
        lines.append(":langparse " + sent)
        lines.append(":langsay " + pred + " " + a + " " + b)
    return lines


def run(lines):
    maru = require_runtime()
    cmd = [maru] + channel_files(root=ROOT) + [str(ROOT / "src/agent/lang_loop_run.l")]
    p = subprocess.run(cmd, input="\n".join(lines) + "\n", capture_output=True,
                       text=True, timeout=120, cwd=str(ROOT), env={**os.environ})
    out = (p.stdout or "") + (p.stderr or "")
    return {"rc": p.returncode, "out": out}


def score_holdout(out):
    # order of CMD outputs is preserved by regex scan
    cmds = re.findall(r"@@CMD \((langparse|langsay) (.*?)\)@@", out)
    p_score = g_score = 0
    pi = gi = 0
    for idx, (pred, a, b, sent) in enumerate(HOLDOUT):
        expected_atom = "%s:%s:%s" % (pred, a, b)
        # commands appear in pairs: parse then say
        try:
            kind1, val1 = cmds[2 * idx]
            kind2, val2 = cmds[2 * idx + 1]
        except IndexError:
            kind1 = kind2 = ""; val1 = val2 = ""
        if kind1 == "langparse" and val1 == "learned " + expected_atom:
            pi += 1
        if kind2 == "langsay" and val2 == sent + ".":
            gi += 1
    return {"parse": pi, "gen": gi, "total": pi + gi}


def main():
    baseline = run(holdout_lines())
    acq_script = [l for l, _ in TRAIN] + holdout_lines() + [":save out/lang_loop_state.l"]
    acq = run(acq_script)
    ctrl_script = [l for l, _ in SHUFFLED] + holdout_lines()
    ctrl = run(ctrl_script)
    pers = run([":load out/lang_loop_state.l"] + holdout_lines())
    b = score_holdout(baseline["out"])
    a = score_holdout(acq["out"])
    c = score_holdout(ctrl["out"])
    d = score_holdout(pers["out"])
    probes = acq["out"].count("@@LANG-PROBE ")
    learn = acq["out"].count("@@LANG-LEARN ")
    done = "@@LANG-DONE " in acq["out"]
    sts = [(int(x), int(y)) for x, y in re.findall(r"@@LANG-SELFTEST \((\d+) (\d+)\)@@", acq["out"])]
    selftest_all = bool(sts) and all(x == y and y > 0 for x, y in sts)
    gate = {
        "L1_baseline_le_1": b["total"] <= 1,
        "L2_acquisition_8": a["total"] == 8 and a["parse"] == 4 and a["gen"] == 4,
        "L3_shuffled_le_1": c["total"] <= 1,
        "L4_probe_loop_selftest": probes == 4 and learn == 4 and done and selftest_all,
        "L5_persistence_8": d["total"] == 8 and d["parse"] == 4 and d["gen"] == 4,
        "L6_all_rc0": all(r["rc"] == 0 for r in (baseline, acq, ctrl, pers)),
    }
    res = {"baseline": b, "acquisition": a, "shuffled": c, "persistence": d,
           "probes": probes, "learn": learn, "done": done,
           "selftest": sts, "gate": gate}
    out = ROOT / "out/lang_loop_bench.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(res, indent=2))
    print("LANG-BENCH baseline  parse=%d gen=%d total=%d/8" % (b["parse"], b["gen"], b["total"]))
    print("LANG-BENCH acquire   parse=%d gen=%d total=%d/8 probes=%d learn=%d done=%s selftest=%s" % (
        a["parse"], a["gen"], a["total"], probes, learn, done, sts))
    print("LANG-BENCH shuffled  parse=%d gen=%d total=%d/8" % (c["parse"], c["gen"], c["total"]))
    print("LANG-BENCH persisted parse=%d gen=%d total=%d/8" % (d["parse"], d["gen"], d["total"]))
    print("LANG-BENCH", "PASS" if all(gate.values()) else "FAIL", gate)
    if not all(gate.values()):
        for name, r in (("baseline", baseline), ("acq", acq), ("ctrl", ctrl), ("pers", pers)):
            print("---", name, "---")
            print(r["out"][-2000:])
        sys.exit(1)


if __name__ == "__main__":
    main()
