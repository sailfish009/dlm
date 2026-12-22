#!/usr/bin/env python3
"""dlm 0.0572 — competing axiom theories -> proof graphs -> constraint revision.
Pre-registration: 00-prereg-0572.sh / docs/prereg-0572-axiom-rev.sha256.
"""
import json, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
SEQ = [
    ":axreset", ":axeval",
    ":axneg europe france", ":axneg europe italy",
    ":axneg asia japan", ":axneg france france",
    ":axstatus",
    ":axpos paris europe", ":axstatus", ":axeval",
    ":save out/axiom_rev_state.l",
]
PERS = [":load out/axiom_rev_state.l", ":axstatus", ":axeval"]
IDS = ["T0", "T1", "T2", "T3", "T4"]


def run(lines):
    cmd = (f"source {ROOT}/tools/maru_env.sh && timeout 120 "
           f"\"$MARU\" $FILES src/agent/axiom_rev_run.l")
    p = subprocess.run(["bash", "-lc", cmd], input="\n".join(lines) + "\n",
                       capture_output=True, text=True, timeout=150, cwd=str(ROOT))
    return {"rc": p.returncode, "out": (p.stdout or "") + (p.stderr or "")}


def parse_evals(out):
    evs = []
    for m in re.finditer(r"@@CMD \(axeval (.*?)\)@@", out):
        toks = m.group(1).split()
        rec = {}
        for i in range(0, len(toks), 8):
            if i + 8 > len(toks):
                break
            tid = toks[i]
            rec[tid] = {
                "feasible": toks[i+1] == "1",
                "edges": int(toks[i+2]), "derived": int(toks[i+3]),
                "rules": int(toks[i+4]), "proof": toks[i+5],
                "posmiss": int(toks[i+6]), "negviol": int(toks[i+7]),
            }
        evs.append(rec)
    return evs


def parse_status(out):
    return [tuple(m.groups()) for m in re.finditer(
        r"@@CMD \(axstatus feas (\d+) underdet (true|\(\)) rev (\d+)\)@@", out)]


def oracle_counts():
    s = (ROOT / "data/web/geo_0528_facts.l").read_text()
    seeds = sorted(set((a, b) for a, b in re.findall(
        r"\(list \"[^\"]*\" 'in \(list \"([^\"]*)\" \"([^\"]*)\"\)", s)))
    base = set(seeds)
    def close(trans=False, sym=False, reflex=False):
        edges = set(base)
        ents = sorted({x for e in base for x in e})
        changed = True
        while changed:
            changed = False
            if reflex:
                for x in ents:
                    if (x, x) not in edges:
                        edges.add((x, x)); changed = True
            if sym:
                for x, y in list(edges):
                    if (y, x) not in edges:
                        edges.add((y, x)); changed = True
            if trans:
                for x, y in list(edges):
                    for a, b in list(edges):
                        if y == a and (x, b) not in edges:
                            edges.add((x, b)); changed = True
        return edges
    counts = {
        "T0": len(close()),
        "T1": len(close(trans=True)),
        "T2": len(close(sym=True)),
        "T3": len(close(trans=True, sym=True)),
        "T4": len(close(reflex=True)),
    }
    return counts, ("paris", "europe") in close(trans=True)


def main():
    OUT.mkdir(exist_ok=True)
    a = run(SEQ)
    b = run(PERS)
    (OUT / "axiom_rev_raw_a.txt").write_text(a["out"])
    (OUT / "axiom_rev_raw_b.txt").write_text(b["out"])
    evs = parse_evals(a["out"])
    pevs = parse_evals(b["out"])
    sts = parse_status(a["out"])
    psts = parse_status(b["out"])
    if len(evs) < 2 or len(pevs) < 1 or len(sts) < 3:
        print("missing outputs", a["out"][-2000:], b["out"][-1000:])
        sys.exit(1)
    init, final = evs[0], evs[1]
    oc, oracle_has_paris = oracle_counts()
    init_keep = all(init[t]["feasible"] and init[t]["proof"] == "ok" for t in IDS)
    counts_match = all(init[t]["edges"] == oc[t] for t in IDS)
    differ = len({oc[t] for t in IDS}) > 1 and oc["T0"] < oc["T1"]
    gate = {
        "R1_initial_all_feasible_proof_counts": init_keep and counts_match and differ,
        "R2_negative_underdetermined": (sts[4] == ("2", "true", "3")
                                        and not final["T2"]["feasible"]
                                        and not final["T3"]["feasible"]
                                        and not final["T4"]["feasible"]
                                        and final["T0"]["negviol"] == 0
                                        and final["T1"]["feasible"]),
        "R3_positive_selects_T1": (sts[4] == ("2", "true", "3") and sts[7] == ("1", "()", "4")
                                   and final["T1"]["feasible"] and final["T1"]["proof"] == "ok"
                                   and final["T1"]["posmiss"] == 0 and final["T1"]["negviol"] == 0
                                   and not final["T0"]["feasible"] and final["T0"]["posmiss"] == 1
                                   and oracle_has_paris),
        "R4_persistence": pevs[0] == final and psts[0] == sts[-1],
        "R5_rc0": a["rc"] == 0 and b["rc"] == 0,
    }
    res = {"initial": init, "final": final, "statuses": sts, "persisted_status": psts[0],
           "oracle_counts": oc, "oracle_has_paris_europe": oracle_has_paris, "gate": gate}
    (OUT / "axiom_rev_bench.json").write_text(json.dumps(res, indent=2))
    print("AXREV oracle counts", oc, "paris->europe=", oracle_has_paris)
    print("AXREV initial", {t: (init[t]["feasible"], init[t]["edges"], init[t]["proof"]) for t in IDS})
    print("AXREV statuses", sts)
    print("AXREV final", {t: (final[t]["feasible"], final[t]["edges"], final[t]["proof"],
                               final[t]["posmiss"], final[t]["negviol"]) for t in IDS})
    print("AXREV persisted status", psts[0])
    print("AXREV", "PASS" if all(gate.values()) else "FAIL", gate)
    if not all(gate.values()):
        print(a["out"][-3000:]); print(b["out"][-1000:])
        sys.exit(1)


if __name__ == "__main__":
    main()
