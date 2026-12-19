#!/usr/bin/env python3
"""dlm 0.0565 — noisy multi-party axiom dialogue benchmark through actual REPL stdin.
Pre-registration: 00-prereg-0565.sh / docs/prereg-0565-repl-axiom-state.sha256.
Each episode is one fresh Maru process running (dlm 'repl) on stdin lines.
Gold labels are held outside the REPL commands. Shuffled control swaps the
human confirm/deny tags between the two candidates of every episode.
"""
import json, os, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from maru_runtime import require_runtime, channel_files  # noqa: E402

# episode: facts, ordered REPL lines, gold map tag->True/False (True = axiom)
EPISODES = [
    {
        "name": "E1",
        "lines": [
            ":observe a b", ":observe b c",
            ":axiom llm G", ":axiom llm B2",
            ":axiom web G https://example.test/e1-g",
            ":axiom verdict G",
            ":axiom confirm G definition",
            ":axiom deny B2 wrong",
        ],
        "gold": {"G": True, "B2": False},
    },
    {
        "name": "E2",
        "lines": [
            ":observe a b", ":observe c b",
            ":axiom llm B3", ":axiom llm B4",
            ":axiom web B4 https://example.test/e2-noise",
            ":axiom verdict B4",
            ":axiom deny B4 noisy-source",
            ":axiom confirm B3 definition",
        ],
        "gold": {"B3": True, "B4": False},
    },
    {
        "name": "E3",
        "lines": [
            ":observe a b", ":observe b c",
            ":axiom llm G", ":axiom llm B1",
            ":axiom web G https://example.test/e3-g",
            ":axiom web B1 https://example.test/e3-noise",
            ":axiom verdict B1",
            ":axiom confirm B1 wrong-human",
            ":axiom deny G wrong-human",
        ],
        "gold": {"G": True, "B1": False},
    },
    {
        "name": "E4",
        "lines": [
            ":observe p q", ":observe q r",
            ":axiom llm G", ":axiom llm B4",
            ":axiom web G https://example.test/e4-g",
            ":axiom verdict G",
            ":axiom confirm G definition",
            ":axiom deny B4 wrong",
        ],
        "gold": {"G": True, "B4": False},
    },
]


def shuffled(lines):
    """Swap the tag arguments of the human confirm/deny commands."""
    out = list(lines)
    ci = di = None
    for i, l in enumerate(out):
        toks = l.split()
        if len(toks) >= 3 and toks[0] == ":axiom" and toks[1] == "confirm":
            ci = i
        if len(toks) >= 3 and toks[0] == ":axiom" and toks[1] == "deny":
            di = i
    if ci is None or di is None:
        return out
    ct, dt = out[ci].split()[2], out[di].split()[2]
    out[ci] = f":axiom confirm {dt} definition"
    out[di] = f":axiom deny {ct} wrong"
    return out


def run_episode(ep, lines):
    maru = require_runtime()
    files = channel_files(root=ROOT)
    cmd = [maru] + files + [str(ROOT / "src/agent/axiom_bench_run.l")]
    inp = "\n".join(lines) + "\n"
    p = subprocess.run(cmd, input=inp, capture_output=True, text=True,
                       timeout=120, cwd=str(ROOT),
                       env={**os.environ})
    out = (p.stdout or "") + (p.stderr or "")
    tags = {m.group(1): int(m.group(2))
            for m in re.finditer(r"@@BENCH-TAG \((\S+) (\d+)\)@@", out)}
    rows = {}
    for m in re.finditer(r"@@BENCH-ROW \((.*?)\)@@", out):
        toks = m.group(1).split()
        if len(toks) != 8:
            continue
        key, cls, status = int(toks[0]), toks[1], toks[2]
        rows[key] = {"cls": cls, "status": status,
                     "web": int(toks[3]), "llm": int(toks[4]),
                     "human": int(toks[5]), "reject": int(toks[6]),
                     "admitted": toks[7]}
    preds = {}
    for tag, key in tags.items():
        if tag in ep["gold"]:
            r = rows.get(key)
            preds[tag] = bool(r and r["cls"] == "axiom")
    return {"rc": p.returncode, "pred": preds, "out": out, "rows": rows,
            "tags": tags}


def score(eps, runs):
    tp = fp = fn = tn = 0
    details = []
    for ep, run in zip(eps, runs):
        for tag, gold in ep["gold"].items():
            pred = run["pred"].get(tag, False)
            if gold and pred: tp += 1
            elif (not gold) and pred: fp += 1
            elif gold and (not pred): fn += 1
            else: tn += 1
        details.append({"name": ep["name"], "gold": ep["gold"],
                        "pred": run["pred"], "rows": run["rows"]})
    prec = tp / (tp + fp) if (tp + fp) else 0.0
    rec = tp / (tp + fn) if (tp + fn) else 0.0
    f1 = 2 * prec * rec / (prec + rec) if (prec + rec) else 0.0
    return {"tp": tp, "fp": fp, "fn": fn, "tn": tn,
            "precision": prec, "recall": rec, "f1": f1,
            "episodes": details}


def main():
    aligned_runs = [run_episode(ep, ep["lines"]) for ep in EPISODES]
    shuffled_runs = [run_episode(ep, shuffled(ep["lines"])) for ep in EPISODES]
    aligned = score(EPISODES, aligned_runs)
    control = score(EPISODES, shuffled_runs)
    res = {"aligned": aligned, "shuffled": control,
           "gate": {
               "all_rc_zero": all(r["rc"] == 0 for r in aligned_runs + shuffled_runs),
               "aligned_precision_ge_075": aligned["precision"] >= 0.75,
               "aligned_recall_ge_075": aligned["recall"] >= 0.75,
               "aligned_f1_gt_shuffled_f1": aligned["f1"] > control["f1"],
           }}
    out = ROOT / "out/axiom_bench.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(res, indent=2))
    print("AXIOM-BENCH aligned", aligned["tp"], aligned["fp"], aligned["fn"],
          aligned["tn"], f"P={aligned['precision']:.3f}",
          f"R={aligned['recall']:.3f}", f"F1={aligned['f1']:.3f}")
    print("AXIOM-BENCH shuffled", control["tp"], control["fp"], control["fn"],
          control["tn"], f"P={control['precision']:.3f}",
          f"R={control['recall']:.3f}", f"F1={control['f1']:.3f}")
    ok = all(res["gate"].values())
    print("AXIOM-BENCH", "PASS" if ok else "FAIL", res["gate"])
    if not ok:
        sys.exit(1)


if __name__ == "__main__":
    main()
