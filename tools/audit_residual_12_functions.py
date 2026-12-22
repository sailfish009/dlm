#!/usr/bin/env python3
"""dlm v0.0592 — focused audit of the 12 v0015 functions containing residual
target-function bitcasts (17) and opaque indirect calls (17)."""
import json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
SRC = Path("/research/maru_v0.0015/runtime/maru-socket.ll")
EXPECTED = "3dfb3338695b49ad4731bb504269aa347fc056f3ec959f932b4daa7c407cbdcf"


def main():
    import hashlib
    text = SRC.read_text()
    if hashlib.sha256(text.encode()).hexdigest() != EXPECTED:
        print("RESIDUAL FAIL source sha"); sys.exit(1)
    lines = text.splitlines()
    funcs = []
    i = 0
    while i < len(lines):
        if lines[i].startswith("define "):
            j = i
            while j < len(lines) and lines[j].strip() != "}":
                j += 1
            m = re.search(r'@(?:"([^"]+)"|([^\s(]+))\(', lines[i])
            name = (m.group(1) or m.group(2)) if m else "fn"
            body = lines[i:j + 1]
            bcs = [l.strip() for l in body if l.startswith("\t") and "bitcast" in l and "<target-function>" in l]
            ics = [l.strip() for l in body if l.startswith("\t") and
                   re.search(r'call\s+%oop\s+%\S+\(', l)]
            if bcs or ics:
                funcs.append({"name": name, "bitcast_lines": bcs,
                              "indirect_call_lines": ics})
            i = j + 1
        else:
            i += 1
    assumptions = [
        "target-function-object layout is compiler-defined (header+fields)",
        "bitcast %oop -> %\"<target-function>\"* is a field-layout cast",
        "program-code field load yields callable %oop function pointer",
        "opaque pointer verifier does not check indirect-callee signature/arity",
        "runtime/method dispatch must enforce arity/types externally",
        "no call-site function-type certificate exists for these 17 indirect calls",
    ]
    out = {"functions": len(funcs), "bitcast_lines": sum(len(f["bitcast_lines"]) for f in funcs),
           "indirect_call_lines": sum(len(f["indirect_call_lines"]) for f in funcs),
           "assumptions": assumptions, "details": funcs}
    ok = (out["functions"] == 12 and out["bitcast_lines"] == 17 and
          out["indirect_call_lines"] == 17)
    out["pass"] = ok
    (OUT / "residual_12_audit.json").write_text(json.dumps(out, indent=2))
    print("RESIDUAL functions=%d bitcast=%d indirect_calls=%d assumptions=%d" % (
        out["functions"], out["bitcast_lines"], out["indirect_call_lines"], len(assumptions)))
    for f in funcs:
        print("RESIDUAL-FN %s bitcast=%d indirect=%d" % (
            f["name"], len(f["bitcast_lines"]), len(f["indirect_call_lines"])))
    print("RESIDUAL PASS" if ok else "RESIDUAL FAIL")
    if not ok:
        sys.exit(1)


if __name__ == "__main__":
    main()
