#!/usr/bin/env python3
"""dlm 0.0573 — save/load/verify explicit proof graph snapshots.
Pre-registration: 00-prereg-0573.sh / docs/prereg-0573-proof-graph-store.sha256.
"""
import json, re, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
GRAPH = OUT / "proof_graph.l"
BAD = OUT / "proof_graph_bad.l"
TAMPER = OUT / "proof_graph_tampered.l"
BOGUS = OUT / "proof_graph_bogus.l"
SAVE_SEQ = [
    ":axreset",
    ":axneg europe france", ":axneg europe italy",
    ":axneg asia japan", ":axneg france france",
    ":axpos paris europe",
    ":axsavegraph T1 out/proof_graph.l",
    ":axsavegraph T2 out/proof_graph_bad.l",
    ":axloadgraph out/proof_graph.l",
]


def run(lines):
    cmd = (f"source {ROOT}/tools/maru_env.sh && timeout 120 "
           f"\"$MARU\" $FILES src/agent/axiom_rev_run.l")
    p = subprocess.run(["bash", "-lc", cmd], input="\n".join(lines) + "\n",
                       capture_output=True, text=True, timeout=150, cwd=str(ROOT))
    return {"rc": p.returncode, "out": (p.stdout or "") + (p.stderr or "")}


def tag_lines(out, prefix):
    return [l for l in out.splitlines() if l.startswith("@@CMD (" + prefix)]


def main():
    OUT.mkdir(exist_ok=True)
    a = run(SAVE_SEQ)
    (OUT / "proof_graph_save_raw.txt").write_text(a["out"])
    if not GRAPH.exists():
        print("save failed", a["out"][-1500:]); sys.exit(1)
    # fresh process load
    b = run([":axloadgraph out/proof_graph.l"])
    (OUT / "proof_graph_load_raw.txt").write_text(b["out"])
    # tampered hash: change stored hash digits in snapshot file
    txt = GRAPH.read_text()
    m = re.search(r"(list \(quote axgraph\) 1 \(quote T1\) 50 50 )(\d+)", txt)
    if not m:
        print("snapshot header not found"); sys.exit(1)
    orig_hash = int(m.group(2))
    tampered_hash = orig_hash + 1
    TAMPER.write_text(txt[:m.start(2)] + str(tampered_hash) + txt[m.end(2):])
    c = run([":axloadgraph out/proof_graph_tampered.l"])
    (OUT / "proof_graph_tamper_raw.txt").write_text(c["out"])
    # bogus snapshot
    BOGUS.write_text("(set pv-axr-loaded-graph (list (quote bad)))\n")
    d = run([":axloadgraph out/proof_graph_bogus.l"])
    (OUT / "proof_graph_bogus_raw.txt").write_text(d["out"])

    save_ok = [l for l in tag_lines(a["out"], "axsavegraph ok T1") if "edges 50 proofs 50" in l]
    bad_save = [l for l in tag_lines(a["out"], "axsavegraph fail")]
    inproc_load = [l for l in tag_lines(a["out"], "axload ok T1") if "edges 50 proofs 50" in l]
    fresh_load = [l for l in tag_lines(b["out"], "axload ok T1") if "edges 50 proofs 50" in l]
    tamper_res = tag_lines(c["out"], "axload fail")
    bogus_res = tag_lines(d["out"], "axload fail")
    # independent base closure count from geo facts
    s = (ROOT / "data/web/geo_0528_facts.l").read_text()
    seeds = sorted(set((x, y) for x, y in re.findall(
        r"\(list \"[^\"]*\" 'in \(list \"([^\"]*)\" \"([^\"]*)\"\)", s)))
    edges = set(seeds)
    changed = True
    while changed:
        changed = False
        for x, y in list(edges):
            for u, v in list(edges):
                if y == u and (x, v) not in edges:
                    edges.add((x, v)); changed = True
    oracle_ok = len(edges) == 50 and ("paris", "europe") in edges
    hash_ok = save_ok and fresh_load and (str(orig_hash) in save_ok[0]) and (str(orig_hash) in fresh_load[0])
    gate = {
        "P1_save_T1_and_infeasible_T2": bool(save_ok) and bool(bad_save) and "infeasible" in bad_save[0] and orig_hash != 0,
        "P2_fresh_load_and_proof": bool(fresh_load) and bool(inproc_load) and hash_ok,
        "P3_tamper_and_bogus_rejected": bool(tamper_res) and bool(bogus_res)
            and ("hash" in tamper_res[0] or "closure-hash" in tamper_res[0] or "proof" in tamper_res[0])
            and "format" in bogus_res[0],
        "P4_closure_oracle": oracle_ok and GRAPH.exists() and ("(quote T1)" in txt),
        "P5_rc0": all(r["rc"] == 0 for r in (a, b, c, d)),
    }
    res = {
        "orig_hash": orig_hash, "tampered_hash": tampered_hash,
        "save": save_ok, "bad_save": bad_save, "inproc_load": inproc_load,
        "fresh_load": fresh_load, "tamper": tamper_res, "bogus": bogus_res,
        "oracle_T1_edges": len(edges), "gate": gate,
    }
    (OUT / "proof_graph_store.json").write_text(json.dumps(res, indent=2))
    print("PGSTORE save_T1", save_ok)
    print("PGSTORE save_T2_infeasible", bad_save)
    print("PGSTORE fresh_load", fresh_load)
    print("PGSTORE tamper", tamper_res, "bogus", bogus_res)
    print("PGSTORE oracle T1 edges", len(edges), "paris->europe", ("paris", "europe") in edges)
    print("PGSTORE", "PASS" if all(gate.values()) else "FAIL", gate)
    if not all(gate.values()):
        print(a["out"][-1500:]); print(b["out"][-1000:]); print(c["out"][-1000:]); print(d["out"][-1000:])
        sys.exit(1)


if __name__ == "__main__":
    main()
