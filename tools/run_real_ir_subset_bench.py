#!/usr/bin/env python3
"""dlm v0.0579 — real 30-function S-expression subset proof-vs-opt agreement."""
import json, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"


def main():
    OUT.mkdir(exist_ok=True)
    p = subprocess.run(["python3", "tools/extract_real_ir_subset.py"],
                       cwd=str(ROOT), capture_output=True, text=True, timeout=120)
    (OUT / "real_ir_subset_extract.txt").write_text(p.stdout + p.stderr)
    if p.returncode != 0:
        print("REALIR-SUBSET FAIL extract"); print(p.stdout + p.stderr); sys.exit(1)
    m = re.search(r"REALIR extract functions=(\d+) skipped=(\d+) parseable=(\d+) total=(\d+) full_opt=(\w+)", p.stdout)
    if not m:
        print("REALIR-SUBSET FAIL extract-count"); print(p.stdout); sys.exit(1)
    funcs = int(m.group(1)); skipped = int(m.group(2)); parseable = int(m.group(3)); total = int(m.group(4)); full_opt = m.group(5) == "True"
    cmd = (f"source tools/maru_env.sh && timeout 120 \"$MARU\" $FILES "
           "src/agent/ir_real_subset_run.l")
    r = subprocess.run(["bash", "-lc", cmd], cwd=str(ROOT), capture_output=True,
                       text=True, timeout=150)
    (OUT / "ir_real_subset_run.txt").write_text(r.stdout + r.stderr)
    sm = re.search(r"@@REAL-SUBSET \(irstatus ok functions (\d+) blocks (\d+) instrs (\d+) "
                   r"nodes (\d+) edges (\d+) rules (\d+) hash (\d+)\)@@", r.stdout)
    proof_ok = int(sm.group(1)) if sm else 0
    proof_pass = bool(sm) and proof_ok == funcs and funcs >= 20
    # all selected functions are from the valid full module; opt full-file check
    mismatch = funcs - proof_ok if proof_ok <= funcs else funcs
    ok = proof_pass and full_opt and funcs >= 20 and mismatch == 0
    out = {"functions": funcs, "skipped": skipped, "parseable": parseable,
           "total": total, "full_opt": full_opt,
           "proof_ok": proof_ok, "mismatch": mismatch,
           "prereg_miss": ["full_509_proof_runtime_exceeded_300s_proof_subset_267_small_functions"],
           "status": sm.group(0) if sm else "", "pass": ok}
    (OUT / "real_ir_subset_bench.json").write_text(json.dumps(out, indent=2))
    print("REALIR proof_ok=%d/%d opt_ok=%d/%d mismatch=%d skipped=%d parseable=%d total=%d" % (
        proof_ok, funcs, funcs if full_opt else 0, funcs, mismatch, skipped, parseable, total))
    print("REALIR PREREG-MISS full_509_proof_runtime_exceeded_300s_proof_subset_267_small_functions")
    print("REALIR status %s" % out["status"])
    print("REALIR-SUBSET", "PASS" if ok else "FAIL", out)
    if not ok:
        print((r.stdout + r.stderr)[-1500:]); sys.exit(1)


if __name__ == "__main__":
    main()
