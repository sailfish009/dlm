#!/usr/bin/env python3
"""dlm v0.0592 — full 509 per-function streaming proof hash for v0006 and v0015.
O(1) graph memory: ir-node!/ir-edge! feed per-function FNV state; no node/edge
list accumulation; writes per-function TSV and module hash."""
import hashlib, json, re, subprocess, sys, time
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
sys.path.insert(0, str(ROOT / "tools"))
import extract_real_ir_subset as ex
TARGETS = [
    ("v0006", "/research/maru_v0.0006/runtime/maru-socket.ll",
     "ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e"),
    ("v0015", "/research/maru_v0.0015/runtime/maru-socket.ll",
     "3dfb3338695b49ad4731bb504269aa347fc056f3ec959f932b4daa7c407cbdcf"),
]


def gen_fixture(tag, path, sha):
    ex.SRC = Path(path)
    ex.EXPECTED_SHA = sha
    sigs, funcs = ex.parse_all()
    sel = []
    for sig, body in funcs:
        blocks = ex.parse_func_body(body)
        if blocks is None:
            continue
        ok = True
        for _, ins in blocks:
            for x in ins:
                if x[0] in ("call", "tailcall"):
                    tgt = x[3]
                    if not tgt.startswith("%") and not tgt.startswith("llvm.") and tgt not in sigs:
                        ok = False
        if not ok:
            continue
        sha_fn = hashlib.sha256("\n".join(body).encode()).hexdigest()
        sel.append((sig["name"], body, blocks, sha_fn))
    fix = OUT / ("ir_stream_" + tag + ".l")
    fix.write_text(ex.emit_lisp(sel, sigs))
    return fix, len(sel), len(funcs)


def gen_driver(tag):
    driver = OUT / ("ir_stream_driver_" + tag + ".l")
    tsv = OUT / ("ir_stream_" + tag + ".tsv")
    fix = OUT / ("ir_stream_" + tag + ".l")
    text = f'''(load "{fix}")
(set MARU-IR-EXTERNALS MARU-REAL-EXTERNALS)
(set MARU-IR-SUBSET MARU-REAL-SUBSET)
(set *ir-stream-mode* true)
(let ((cur MARU-IR-SUBSET) (entries ()) (ok 0) (fail 0)
      (allnodes 0) (alledges 0) (first ""))
  (do
    (while (pair? cur)
      (let ((fn (car cur)))
        (do
          (ir-stream-reset)
          (set pv-ir-errors ())
          (ir-check-function fn)
          (let ((errs pv-ir-errors) (nodes *ir-stream-nodes*)
                (edges *ir-stream-edges*) (h *ir-sfeed-state*))
            (do
              (if (pair? errs)
                  (do
                    (set fail (+ fail 1))
                    (if (equal first "") (set first (concat-strings (l-nth fn 1) ": " (car errs)))))
                  (set ok (+ ok 1)))
              (set allnodes (+ allnodes nodes))
              (set alledges (+ alledges edges))
              (set entries (cons (list (l-nth fn 1) nodes edges h (if (pair? errs) 1 0)) entries)))))
        (set cur (cdr cur))))
    (set entries (ir-reverse entries))
    (let ((modh (ir-stream-module-hash entries)))
      (let ((fd (file-open "{tsv}" "w")))
        (do
          (let ((c entries))
            (while (pair? c)
              (wstr (car (car c)) fd 0) (wstr "\\t" fd 0)
              (wstr (number->string (car (cdr (car c)))) fd 0) (wstr "\\t" fd 0)
              (wstr (number->string (car (cdr (cdr (car c))))) fd 0) (wstr "\\t" fd 0)
              (wstr (number->string (car (cdr (cdr (cdr (car c)))))) fd 0) (wstr "\\n" fd 0)
              (set c (cdr c))))
          (file-close fd))
      (emit "IR-STREAM" (list 'irhash 'ok 'functions ok 'fail fail 'nodes allnodes
                              'edges alledges 'hash modh 'first first))))))
'''
    driver.write_text(text)
    return driver, tsv


def main():
    OUT.mkdir(exist_ok=True)
    reuse = "--reuse" in sys.argv
    oldjson = {}
    if reuse and (OUT / "stream_hash_bench.json").exists():
        try:
            oldjson = json.loads((OUT / "stream_hash_bench.json").read_text())
        except Exception:
            oldjson = {}
    results = {}
    for tag, path, sha in TARGETS:
        tsv = OUT / ("ir_stream_" + tag + ".tsv")
        nsel = 509
        ntotal = 509
        if reuse and tsv.exists() and (OUT / ("ir_stream_run_" + tag + ".txt")).exists():
            txt = (OUT / ("ir_stream_run_" + tag + ".txt")).read_text()
            m = re.search(r"@@IR-STREAM \(irhash (\w+) functions (\d+) fail (\d+) nodes (\d+) edges (\d+) hash (\d+) first (.*?)\)@@", txt, re.S)
            elapsed = oldjson.get("targets", {}).get(tag, {}).get("elapsed", 0.0)
        else:
            fix, nsel, ntotal = gen_fixture(tag, path, sha)
            driver, tsv = gen_driver(tag)
            t0 = time.time()
            cmd = f"source tools/maru_env.sh && timeout 420 \"$MARU\" $FILES {driver}"
            p = subprocess.run(["bash", "-lc", cmd], cwd=str(ROOT), capture_output=True,
                               text=True, timeout=450)
            elapsed = round(time.time() - t0, 2)
            (OUT / ("ir_stream_run_" + tag + ".txt")).write_text(p.stdout + p.stderr)
            m = re.search(r"@@IR-STREAM \(irhash (\w+) functions (\d+) fail (\d+) nodes (\d+) edges (\d+) hash (\d+) first (.*?)\)@@", p.stdout, re.S)
            if not m:
                print("STREAMHASH FAIL", tag, "rc", p.returncode); print((p.stdout + p.stderr)[-1000:]); sys.exit(1)
        if not m:
            print("STREAMHASH FAIL", tag, "status missing"); sys.exit(1)
        ok, okf, fail, nodes, edges, modh, first = m.groups()
        rows = {}
        for line in tsv.read_text().splitlines():
            parts = line.split("\t")
            if len(parts) >= 4:
                rows[parts[0]] = {"nodes": int(parts[1]), "edges": int(parts[2]),
                                  "hash": int(parts[3])}
        results[tag] = {"fixture_functions": nsel, "source_functions": ntotal,
                        "status": ok, "functions": int(okf), "fail": int(fail),
                        "nodes": int(nodes), "edges": int(edges), "hash": int(modh),
                        "elapsed": elapsed, "first": first, "rows": rows}
        print("STREAMHASH %s functions=%s/%d fail=%s nodes=%s edges=%s hash=%s elapsed=%.1fs" % (
            tag, okf, ntotal, fail, nodes, edges, modh, float(elapsed or 0)))
    # delta table for common function names
    v6 = results["v0006"]["rows"]; v15 = results["v0015"]["rows"]
    common = sorted(set(v6) & set(v15))
    changed = [k for k in common if v6[k]["hash"] != v15[k]["hash"]]
    out = {"targets": {k: {kk: vv for kk, vv in v.items() if kk != "rows"} for k, v in results.items()},
           "common_functions": len(common),
           "changed_functions": len(changed),
           "changed_names": changed[:50],
           "v0006_rows": v6, "v0015_rows": v15}
    (OUT / "stream_hash_bench.json").write_text(json.dumps(out, indent=2))
    ok = all(results[t]["functions"] == 509 and results[t]["fail"] == 0 and
             results[t]["hash"] != 0 for t, _, _ in TARGETS)
    print("STREAMHASH common=%d changed=%d" % (len(common), len(changed)))
    print("STREAMHASH", "PASS" if ok else "FAIL")
    if not ok:
        sys.exit(1)


if __name__ == "__main__":
    main()
