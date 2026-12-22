#!/usr/bin/env python3
"""dlm v0.0583 — full 509-function structured proof validity (light mode)."""
import hashlib, json, re, subprocess, sys, time
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
SRC = Path("/research/maru_v0.0006/runtime/maru-socket.ll")
EXPECTED_SHA = "ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e"
sys.path.insert(0, str(ROOT / "tools"))
import extract_real_ir_subset as ex


def main():
    OUT.mkdir(exist_ok=True)
    # generate full 509 structured fixture to out/maru_real_full.l
    sigs, funcs = ex.parse_all()
    sel = []
    skipped = []
    for sig, body in funcs:
        blocks = ex.parse_func_body(body)
        if blocks is None:
            skipped.append(sig["name"]); continue
        ok = True
        for _, ins in blocks:
            for x in ins:
                if x[0] in ("call", "tailcall"):
                    tgt = x[3]
                    if not tgt.startswith("%") and not tgt.startswith("llvm.") and tgt not in sigs:
                        ok = False
        if not ok:
            skipped.append(sig["name"]); continue
        sha = hashlib.sha256("\n".join(body).encode()).hexdigest()
        sel.append((sig["name"], body, blocks, sha))
    (OUT / "maru_real_full.l").write_text(ex.emit_lisp(sel, sigs))
    opt = subprocess.run(["opt", "-passes=verify", "-disable-output", str(SRC)],
                         capture_output=True, text=True)
    t0 = time.time()
    cmd = 'source tools/maru_env.sh && timeout 280 "$MARU" $FILES src/agent/ir_real_subset_full_run.l'
    p = subprocess.run(["bash", "-lc", cmd], cwd=str(ROOT), capture_output=True,
                       text=True, timeout=300)
    elapsed = time.time() - t0
    (OUT / "real_ir_subset_full_run.txt").write_text(p.stdout + p.stderr)
    m = re.search(r"@@REAL-FULL \(irfull ok functions (\d+) fail (\d+) first (.*?) nodes (\d+) edges (\d+)\)@@", p.stdout, re.S)
    if not m:
        print("REAL-FULL FAIL no-status rc=%d elapsed=%.2f" % (p.returncode, elapsed))
        print((p.stdout + p.stderr)[-2000:]); sys.exit(1)
    ok_funcs = int(m.group(1)); fail = int(m.group(2)); first = m.group(3).strip()
    nodes = int(m.group(4)); edges = int(m.group(5))
    total = len(sel)
    out = {"source_sha256": EXPECTED_SHA, "extracted": total,
           "skipped_parse": len(skipped), "opt_ok": opt.returncode == 0,
           "proof_ok": ok_funcs, "proof_fail": fail, "first_error": first,
           "nodes": nodes, "edges": edges, "elapsed_sec": round(elapsed, 2),
           "light_mode": True,
           "pass": (total == 509 and ok_funcs == 509 and fail == 0 and opt.returncode == 0)}
    (OUT / "real_ir_subset_full.json").write_text(json.dumps(out, indent=2))
    print("REAL-FULL extracted=%d proof_ok=%d fail=%d opt_ok=%s nodes=%d edges=%d elapsed=%.1fs" % (
        total, ok_funcs, fail, opt.returncode == 0, nodes, edges, elapsed))
    if first:
        print("REAL-FULL first_error", first)
    print("REAL-FULL", "PASS" if out["pass"] else "FAIL")
    if not out["pass"]:
        sys.exit(1)


if __name__ == "__main__":
    main()
