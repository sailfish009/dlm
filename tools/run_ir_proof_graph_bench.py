#!/usr/bin/env python3
"""dlm 0.0574 — deductive proof graph over a structured subset of actual Maru LLVM IR.
Pre-registration: 00-prereg-0574.sh / docs/prereg-0574-ir-proof-graph.sha256.
"""
import hashlib, json, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
GRAPH = OUT / "ir_proof_graph.l"
TAMPER = OUT / "ir_proof_graph_tampered.l"
BOGUS = OUT / "ir_proof_graph_bogus.l"


def run(script, lines):
    cmd = (f"source {ROOT}/tools/maru_env.sh && timeout 120 "
           f"\"$MARU\" $FILES {script}")
    p = subprocess.run(["bash", "-lc", cmd], input="\n".join(lines) + "\n",
                       capture_output=True, text=True, timeout=150, cwd=str(ROOT))
    return {"rc": p.returncode, "out": (p.stdout or "") + (p.stderr or "")}


def tag(out, name):
    m = re.search(r"@@" + re.escape(name) + r" (.*?)@@", out, re.S)
    return m.group(1) if m else ""


def provenance_ok():
    ll = Path("/research/maru_v0.0006/runtime/maru-socket.ll").read_text().splitlines()
    fixture = (ROOT / "data/ir/maru_ir_subset.l").read_text()
    expected = []
    for name in ["memset", "strlen", "m_caar.code"]:
        pat = f"@{name}("
        block = None
        for i, l in enumerate(ll):
            if l.startswith("define ") and pat in l:
                j = i
                while j < len(ll) and not ll[j].startswith("}"):
                    j += 1
                block = "\n".join(ll[i:j+1]) + "\n"
                break
        if block is None:
            return False, []
        h = hashlib.sha256(block.encode()).hexdigest()
        expected.append(h)
        if h not in fixture:
            return False, expected
    return True, expected


def main():
    OUT.mkdir(exist_ok=True)
    a = run("src/agent/ir_proof_run.l", [":irbuild", ":irsavegraph out/ir_proof_graph.l", ":irstatus"])
    (OUT / "ir_proof_run_raw.txt").write_text(a["out"])
    b = run("src/agent/ir_proof_run.l", [":irloadgraph out/ir_proof_graph.l"])
    (OUT / "ir_proof_load_raw.txt").write_text(b["out"])
    if not GRAPH.exists():
        print("save missing", a["out"][-1500:]); sys.exit(1)
    txt = GRAPH.read_text()
    m = re.search(r"(\d+)\)\)\s*$", txt)
    if not m:
        print("hash tail not found"); sys.exit(1)
    orig = int(m.group(1))
    TAMPER.write_text(txt[:m.start(1)] + str(orig + 1) + txt[m.end(1):])
    c = run("src/agent/ir_proof_run.l", [":irloadgraph out/ir_proof_graph_tampered.l"])
    (OUT / "ir_proof_tamper_raw.txt").write_text(c["out"])
    BOGUS.write_text("(set pv-ir-loaded-graph (list (quote bad)))\n")
    d = run("src/agent/ir_proof_run.l", [":irloadgraph out/ir_proof_graph_bogus.l"])
    (OUT / "ir_proof_bogus_raw.txt").write_text(d["out"])
    e = run("src/agent/ir_bad_phi_run.l", [])
    f = run("src/agent/ir_bad_type_run.l", [])
    (OUT / "ir_proof_bad_phi_raw.txt").write_text(e["out"])
    (OUT / "ir_proof_bad_type_raw.txt").write_text(f["out"])

    st = tag(a["out"], "IR-STATUS")
    # irstatus ok functions 3 blocks 8 instrs 24 nodes 31 edges 33 rules 5 hash H
    m2 = re.search(r"\(irstatus ok functions (\d+) blocks (\d+) instrs (\d+) nodes (\d+) edges (\d+) rules (\d+) hash (\d+)\)", st)
    build_ok = bool(m2) and a["rc"] == 0 and m2.groups()[:6] == ("3","8","24","31","33","5")
    save_ok = bool(re.search(r"@@CMD \(irsavegraph ok nodes 31 edges 33 hash (\d+)", a["out"]))
    fresh_load = tag(b["out"], "IR-STATUS")  # driver final status not load; parse CMD
    load_ok = bool(re.search(r"@@CMD \(irload ok nodes 31 edges 33 hash " + str(orig) + r"\)@@", b["out"]))
    tamper_ok = bool(re.search(r"@@CMD \(irload fail (hash|closure-hash|proof)\)@@", c["out"]))
    bogus_ok = bool(re.search(r"@@CMD \(irload fail format\)@@", d["out"]))
    bad_phi = tag(e["out"], "IR-BAD-PHI")
    bad_type = tag(f["out"], "IR-BAD-TYPE")
    prov_ok, prov_hashes = provenance_ok()
    gate = {
        "I1_build_and_provenance": build_ok and save_ok and prov_ok,
        "I2_save_load_and_tamper": load_ok and tamper_ok and bogus_ok and orig != 0,
        "I3_bad_phi_rejected": "irbuild fail" in bad_phi and "phi" in bad_phi,
        "I4_bad_type_rejected": "irbuild fail" in bad_type and "type" in bad_type,
        "I5_all_rc0": all(r["rc"] == 0 for r in (a, b, c, d, e, f)),
    }
    res = {
        "build_status": st, "hash": orig, "load_raw": b["out"],
        "tamper": c["out"], "bogus": d["out"],
        "bad_phi": bad_phi, "bad_type": bad_type,
        "provenance_hashes": prov_hashes, "gate": gate,
    }
    (OUT / "ir_proof_graph_bench.json").write_text(json.dumps(res, indent=2))
    print("IRGRAPH build", st)
    print("IRGRAPH save hash", orig, "fresh_load_ok", load_ok, "tamper_ok", tamper_ok, "bogus_ok", bogus_ok)
    print("IRGRAPH bad_phi", bad_phi)
    print("IRGRAPH bad_type", bad_type)
    print("IRGRAPH provenance", prov_ok, prov_hashes)
    print("IRGRAPH", "PASS" if all(gate.values()) else "FAIL", gate)
    if not all(gate.values()):
        print(a["out"][-1500:]); print(b["out"][-1500:]); print(c["out"][-1000:]); print(d["out"][-1000:])
        sys.exit(1)


if __name__ == "__main__":
    main()
