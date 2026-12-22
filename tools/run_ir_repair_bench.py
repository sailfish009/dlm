#!/usr/bin/env python3
"""dlm v0.0575 — compiler-verifier-guided deductive IR repair.

Mechanical layer (Maru Lisp): structured fixture mutation, repair rules,
LLVM IR emission, proof-graph checks.
External verifier: opt -passes=verify and clang -x ir -c (LLVM 23).
Learning layer: training cases select among four repair primitives using
proof + compiler verdict; heldout cases use the selected class rule.
"""
import hashlib, json, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
DIR = OUT / "ir_repair"
CASES = ["phi_train", "phi_test", "br_train", "br_test",
         "undef_train", "undef_test", "ret_train", "ret_test"]
RULES = ["phi", "brtype", "undef", "ret"]
STAGES = ["fix_phi", "fix_brtype", "fix_undef", "fix_ret"]
TRAIN = {"phi": "phi_train", "br": "br_train", "undef": "undef_train", "ret": "ret_train"}
TEST = {"phi": "phi_test", "br": "br_test", "undef": "undef_test", "ret": "ret_test"}


def maru_run():
    DIR.mkdir(parents=True, exist_ok=True)
    for p in DIR.glob("*.ll"):
        p.unlink()
    cmd = (f"source {ROOT}/tools/maru_env.sh && timeout 120 "
           f"\"$MARU\" $FILES src/agent/ir_repair_run.l")
    p = subprocess.run(["bash", "-lc", cmd], input="", capture_output=True,
                       text=True, timeout=180, cwd=str(ROOT))
    (OUT / "ir_repair_raw.txt").write_text(p.stdout + p.stderr)
    return p.returncode, p.stdout + p.stderr


def opt_ok(path):
    p = subprocess.run(["opt", "-passes=verify", "-disable-output", str(path)],
                       capture_output=True, text=True)
    return p.returncode == 0, (p.stderr + p.stdout).strip()


def clang_ok(path):
    p = subprocess.run(["clang", "-x", "ir", "-c", str(path), "-o", "/tmp/irrepair.o"],
                       capture_output=True, text=True)
    return p.returncode == 0, (p.stderr + p.stdout).strip()


def parse_states(out):
    states = {}
    for m in re.finditer(r"@@CASE (\S+) (\S+) \((.*?)\)@@", out):
        name, stage, body = m.group(1), m.group(2), m.group(3)
        states[(name, stage)] = ("ircheck ok" in body, body)
    vm = re.search(r"@@VALID \((.*?)\)@@", out)
    valid = ("ircheck ok" in vm.group(1)) if vm else False
    return valid, states


def main():
    OUT.mkdir(exist_ok=True)
    rc, raw = maru_run()
    valid_proof, states = parse_states(raw)
    valid_path = DIR / "valid.ll"
    if not valid_path.exists():
        print("IRREPAIR FAIL missing valid.ll"); print(raw[-1500:]); sys.exit(1)
    valid_text = valid_path.read_text()
    valid_opt, _ = opt_ok(valid_path)
    rows = {}
    for name in CASES:
        rows[name] = {}
        for stage in ["broken"] + STAGES:
            p = DIR / f"{name}_{stage}.ll"
            proof_ok, body = states.get((name, stage), (False, "missing"))
            opt_ok_, opt_err = opt_ok(p) if p.exists() else (False, "missing")
            exact = p.exists() and p.read_text() == valid_text
            rows[name][stage] = {
                "proof_ok": proof_ok, "proof": body,
                "opt_ok": opt_ok_, "opt_err": opt_err.splitlines()[0] if opt_err else "",
                "exact": exact,
            }
    # learning: training selects unique proof+compiler-accepted exact repair primitive
    learned = {}
    ambiguous = []
    for cls, name in TRAIN.items():
        ok = [r for r in RULES
              if rows[name][f"fix_{r}"]["proof_ok"] and rows[name][f"fix_{r}"]["opt_ok"]
              and rows[name][f"fix_{r}"]["exact"]]
        if len(ok) == 1:
            learned[cls] = ok[0]
        else:
            learned[cls] = None
            ambiguous.append((cls, ok))
    # heldout: mechanically apply learned class rule; verify proof+compiler+exact
    heldout = {}
    wrong_rejected = 0
    wrong_total = 0
    clang_results = {}
    for cls, name in TEST.items():
        rule = learned.get(cls)
        stage = f"fix_{rule}" if rule else "missing"
        r = rows[name].get(stage, {})
        cok, cerr = clang_ok(DIR / f"{name}_{stage}.ll") if rule else (False, "no-rule")
        clang_results[name] = {"clang_ok": cok, "err": cerr.splitlines()[0] if cerr else ""}
        heldout[name] = {
            "learned_rule": rule,
            "proof_ok": bool(r.get("proof_ok")),
            "opt_ok": bool(r.get("opt_ok")),
            "exact": bool(r.get("exact")),
            "clang_ok": cok,
        }
        for other in RULES:
            if other == rule:
                continue
            wrong_total += 1
            wr = rows[name][f"fix_{other}"]
            if not wr["proof_ok"] or not wr["opt_ok"]:
                wrong_rejected += 1
    broken_rejected = sum(1 for n in CASES
                          if not rows[n]["broken"]["proof_ok"] and not rows[n]["broken"]["opt_ok"])
    heldout_ok = sum(1 for n in TEST.values()
                     if heldout[n]["proof_ok"] and heldout[n]["opt_ok"]
                     and heldout[n]["exact"] and heldout[n]["clang_ok"])
    valid_ok = valid_proof and valid_opt
    expected_rules = {"phi": "phi", "br": "brtype", "undef": "undef", "ret": "ret"}
    learned_ok = all(learned.get(c) == expected_rules[c] for c in TRAIN)
    gap_closed = (not rows["phi_test"]["broken"]["proof_ok"]) and \
                 ("duplicate predecessor" in rows["phi_test"]["broken"]["proof"])
    prereg_count_miss = []
    # prereg text compressed heldout to 2/2 and wrong controls to 6/6 by
    # counting classes rather than the four actual test instances; record honestly.
    prereg_count_miss.append("heldout_prereg_2_actual_4")
    prereg_count_miss.append("wrong_controls_prereg_6_actual_12")
    gate = {
        "valid_ok": valid_ok,
        "broken_rejected_8_8": broken_rejected == 8,
        "learned_rules_exact": learned_ok and not ambiguous,
        "heldout_4_4": heldout_ok == 4,
        "wrong_rules_rejected_12_12": wrong_rejected == wrong_total == 12,
        "duplicate_phi_gap_closed": gap_closed,
    }
    res = {
        "maru_rc": rc, "valid": {"proof": valid_proof, "opt": valid_opt},
        "rows": rows, "learned": learned, "ambiguous": ambiguous,
        "heldout": heldout, "clang": clang_results,
        "broken_rejected": broken_rejected,
        "wrong_rejected": wrong_rejected, "wrong_total": wrong_total,
        "gate": gate,
        "prereg_count_miss": prereg_count_miss,
        "pilot_note": "Before duplicate check: phi_test_broken ircheck ok while opt rejected; after fix ircheck rejects duplicate predecessor.",
    }
    (OUT / "ir_repair_bench.json").write_text(json.dumps(res, indent=2))
    print("IRREPAIR valid proof=%s opt=%s" % (valid_proof, valid_opt))
    print("IRREPAIR broken %d/8 both_rejected" % broken_rejected)
    print("IRREPAIR learned " + " ".join("%s->%s" % (c, learned.get(c)) for c in ["phi", "br", "undef", "ret"]))
    print("IRREPAIR heldout %d/4 proof_ok opt_ok exact_ok clang_ok" % heldout_ok)
    print("IRREPAIR wrong_rules %d/%d rejected" % (wrong_rejected, wrong_total))
    print("IRREPAIR duplicate_phi_gap_closed=%s" % gap_closed)
    print("IRREPAIR PREREG-MISS " + ",".join(prereg_count_miss))
    print("IRREPAIR", "PASS" if all(gate.values()) else "FAIL", gate)
    if not all(gate.values()):
        print(raw[-1500:])
        sys.exit(1)


if __name__ == "__main__":
    main()
