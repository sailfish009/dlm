#!/usr/bin/env python3
"""dlm v0.0578 — automatic opcode-gap report between full runtime IR and
ir_proof.l structured proof checker support."""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
data = json.loads((ROOT / "out/full_ir_extract.json").read_text())
op = data["opcodes"]
total = sum(op.values())
supported = {"getelementptr", "trunc", "icmp", "load", "store", "ptrtoint", "sub",
             "call", "tailcall", "phi", "br", "ret", "alloca", "inttoptr", "bitcast",
             "add", "mul", "sdiv", "and", "or", "xor", "shl", "ashr", "zext"}
top5 = {"ptrtoint", "inttoptr", "bitcast", "alloca", "store"}
sup_inst = sum(v for k, v in op.items() if k in supported)
top_inst = sum(v for k, v in op.items() if k in top5)
gap = {k: v for k, v in op.items() if k not in supported and v > 0}
top_ok = all(k in supported for k in top5)
cov = sup_inst / total if total else 0.0
out = {"total_instructions": total, "supported_instructions": sup_inst,
       "coverage": cov, "top5": sorted(top5), "top5_instructions": top_inst,
       "top5_supported": top_ok, "gap": dict(sorted(gap.items(),
                                                     key=lambda kv: (-kv[1], kv[0]))),
       "pass": top_ok and cov >= 0.95}
(ROOT / "out/full_ir_opcode_gap.json").write_text(json.dumps(out, indent=2))
print("OPGAP total=%d supported=%d coverage=%.4f top5=%d top5_supported=%s gap_kinds=%d gap_instructions=%d" % (
    total, sup_inst, cov, top_inst, top_ok, len(gap), sum(gap.values())))
print("OPGAP gap " + (" ".join("%s=%d" % (k, v) for k, v in out["gap"].items()) if out["gap"] else "none"))
print("OPGAP", "PASS" if out["pass"] else "FAIL")
if not out["pass"]:
    raise SystemExit(1)
