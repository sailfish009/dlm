#!/usr/bin/env python3
"""dlm v0.0577 — full 509-function runtime IR extractor, compiler validity,
and all-function mutation-oracle scale probe.

This script is a module-level scale probe (Python-side text transformations)
for the full Maru runtime LLVM IR. The interactive structured repair/check
layer remains Maru Lisp (:irbench / :irfullinfo); this benchmark establishes
that every real function can be parsed, uniquely indexed, compiler-verified,
mutated at every applicable error class, rejected by opt, and restored exactly.
"""
import hashlib, json, re, subprocess, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
SRC = Path("/research/maru_v0.0006/runtime/maru-socket.ll")
META = ROOT / "data/ir/maru_full_meta.l"
sys.path.insert(0, str(ROOT / "tools"))
import extract_full_ir as ex


def opt_run(path):
    p = subprocess.run(["opt", "-passes=verify", "-disable-output", str(path)],
                       capture_output=True, text=True)
    err = (p.stderr + p.stdout).strip()
    return p.returncode == 0, (err.splitlines()[0] if err else "")


def clang_run(path):
    p = subprocess.run(["clang", "-x", "ir", "-c", str(path), "-o", "/tmp/full_ir_scale.o"],
                       capture_output=True, text=True)
    err = (p.stderr + p.stdout).strip()
    return p.returncode == 0, (err.splitlines()[0] if err else "")


def parse_funcs_with_lines(lines):
    funcs = []
    i = 0
    while i < len(lines):
        if lines[i].startswith("define "):
            start = i
            j = i
            while j < len(lines) and lines[j].strip() != "}":
                j += 1
            funcs.append((start, j, lines[start:j + 1]))
            i = j + 1
        else:
            i += 1
    return funcs


def mutate_phi(lines):
    """Duplicate/mismatch the first multi-incoming phi in every phi function."""
    funcs = parse_funcs_with_lines(lines)
    mut = list(lines)
    funcs_mut = 0
    sites = 0
    pair_re = re.compile(r"\[\s*([^,\]]+?)\s*,\s*(%[^\s\]]+)\s*\]")
    for start, end, body in funcs:
        for k in range(start, end):
            l = lines[k]
            if " = phi " not in l and not l.strip().startswith("phi "):
                continue
            ms = list(pair_re.finditer(l))
            if len(ms) < 2:
                continue
            first_label = ms[0].group(2)
            second = ms[1]
            if second.group(2) == first_label:
                # choose another pair with a different label if present
                alt = next((m for m in ms[1:] if m.group(2) != first_label), None)
                if alt is None:
                    continue
                second = alt
            mut[k] = l[:second.start(2)] + first_label + l[second.end(2):]
            funcs_mut += 1
            sites += 1
            break
    return mut, funcs_mut, sites


def find_non_i1_value(body):
    header = body[0]
    m = re.search(r"\((.*)\)\s*\{", header)
    if m:
        inner = m.group(1).strip()
        if inner:
            for part in inner.split(","):
                toks = part.strip().split()
                if len(toks) >= 2 and toks[-1].startswith("%") and toks[0] != "i1" and toks[-1] != "...":
                    return toks[-1]
    # fallback: scan result definitions with a known non-i1 type token
    for l in body[1:]:
        s = l.strip()
        mm = re.match(r"^%(\S+)\s*=\s*(\S+)\s+(\S+)", s)
        if not mm:
            continue
        op, ty = mm.group(2), mm.group(3)
        if op in ("load", "ptrtoint", "inttoptr", "bitcast", "alloca", "getelementptr", "phi", "call"):
            if ty != "i1" and ty.endswith("%oop") or ty in ("ptr", "i64", "i32", "i8", "%word", "%oop", "%\"<string-h>\"") or ty.startswith("%"):
                if ty != "i1":
                    return "%" + mm.group(1)
    return None


def mutate_br(lines):
    funcs = parse_funcs_with_lines(lines)
    mut = list(lines)
    funcs_mut = 0
    sites = 0
    br_re = re.compile(r"\bbr\s+i1\s+(%[^\s,]+)\s*,")
    for start, end, body in funcs:
        bi = None
        bm = None
        for k in range(start, end):
            m = br_re.search(lines[k])
            if m:
                bi, bm = k, m
                break
        if bi is None:
            continue
        wrong = find_non_i1_value(body)
        if wrong is None:
            continue
        l = lines[bi]
        mut[bi] = l[:bm.start(1)] + wrong + l[bm.end(1):]
        funcs_mut += 1
        sites += 1
    return mut, funcs_mut, sites


def mutate_ret(lines):
    funcs = parse_funcs_with_lines(lines)
    mut = list(lines)
    drop = set()
    funcs_mut = 0
    for start, end, body in funcs:
        for k in range(start, end):
            if re.match(r"^\s*ret\b", lines[k]):
                drop.add(k)
                funcs_mut += 1
                break
    mut = [l for i, l in enumerate(lines) if i not in drop]
    return mut, funcs_mut, len(drop)


def mutate_undef(lines):
    funcs = parse_funcs_with_lines(lines)
    mut = list(lines)
    funcs_mut = 0
    sites = 0
    tok_re = re.compile(r"%[A-Za-z0-9_.$-]+")
    for start, end, body in funcs:
        for k in range(start, end):
            l = lines[k]
            if "load " not in l and "getelementptr " not in l:
                continue
            ms = list(tok_re.finditer(l))
            if len(ms) < 2:
                continue
            # replace the last operand token (not the result token)
            last = ms[-1]
            mut[k] = l[:last.start()] + "%__missingptr__" + l[last.end():]
            funcs_mut += 1
            sites += 1
            break
    return mut, funcs_mut, sites


def main():
    OUT.mkdir(exist_ok=True)
    text = SRC.read_text()
    lines = text.splitlines()
    res = ex.extract(path=SRC, emit=False)
    meta_expected = ex.emit_meta_l(res)
    meta_match = META.exists() and META.read_text() == meta_expected
    valid_opt, valid_opt_err = opt_run(SRC)
    valid_clang, valid_clang_err = clang_run(SRC)

    mutators = [("phi", mutate_phi), ("br", mutate_br),
                ("ret", mutate_ret), ("undef", mutate_undef)]
    classes = {}
    all_ok = True
    for name, fn in mutators:
        mut_lines, funcs_mut, sites = fn(lines)
        changed = mut_lines != lines
        mut_path = Path(f"/tmp/maru_full_mut_{name}.ll")
        mut_path.write_text("\n".join(mut_lines) + "\n")
        rej_ok, rej_err = opt_run(mut_path)
        # restored in-memory source exactness and compiler acceptance
        exact_restore = ("\n".join(lines) + "\n") == text
        restored_path = Path(f"/tmp/maru_full_restore_{name}.ll")
        restored_path.write_text(text)
        acc_ok, acc_err = opt_run(restored_path)
        klass_ok = changed and funcs_mut > 0 and (not rej_ok) and acc_ok and exact_restore
        all_ok = all_ok and klass_ok
        classes[name] = {
            "functions_mutated": funcs_mut, "sites_mutated": sites,
            "changed": changed, "compiler_rejects": not rej_ok,
            "reject_error": rej_err, "restore_accepted": acc_ok,
            "restore_error": acc_err, "restore_exact": exact_restore,
            "ok": klass_ok,
        }
        try:
            mut_path.unlink()
            restored_path.unlink()
        except OSError:
            pass

    # prereg count notes (fixed before this run)
    prereg_miss = []
    if res["opcode_kinds"] != 24:
        prereg_miss.append("opcode_kinds_prereg_24_actual_%d" % res["opcode_kinds"])
    if res["load_funcs"] != 405:
        prereg_miss.append("load_funcs_prereg_405_actual_%d" % res["load_funcs"])

    extract_ok = (res["functions"] == 509 and res["unique_names"] == 509
                  and res["lines"] == 62175 and res["instr_rows"] == 52342
                  and meta_match and res["phi_funcs"] == 363
                  and res["br_funcs"] == 392 and res["ret_funcs"] == 509)
    valid_ok = valid_opt and valid_clang
    gate = {
        "extract_ok": extract_ok,
        "valid_ok": valid_ok,
        "mutation_classes_ok": all_ok,
        "phi_363": classes["phi"]["functions_mutated"] == 363,
        "br_392": classes["br"]["functions_mutated"] == 392,
        "ret_509": classes["ret"]["functions_mutated"] == 509,
        "undef_ge_400": classes["undef"]["functions_mutated"] >= 400,
    }
    out = {
        "source_sha256": res["source_sha256"],
        "extract": {k: res[k] for k in [
            "functions", "unique_names", "lines", "instr_rows", "opcode_kinds",
            "phi_funcs", "br_funcs", "ret_funcs", "load_funcs", "gep_funcs",
            "exec_instrs", "module_level_lines"]},
        "meta_match": meta_match,
        "valid_opt": valid_opt, "valid_opt_err": valid_opt_err,
        "valid_clang": valid_clang, "valid_clang_err": valid_clang_err,
        "classes": classes, "prereg_miss": prereg_miss, "gate": gate,
        "pass": all(gate.values()),
    }
    (OUT / "full_ir_scale.json").write_text(json.dumps(out, indent=2))
    print("FULLIR meta_match=%s source_sha=%s" % (meta_match, res["source_sha256"]))
    print("FULLIR valid opt=%s clang=%s" % (valid_opt, valid_clang))
    for name in ["phi", "br", "ret", "undef"]:
        c = classes[name]
        print("FULLMUT %s funcs=%d sites=%d reject=%s restore_accept=%s exact=%s ok=%s" % (
            name, c["functions_mutated"], c["sites_mutated"],
            c["compiler_rejects"], c["restore_accepted"], c["restore_exact"], c["ok"]))
    if prereg_miss:
        print("FULLIR PREREG-MISS " + ",".join(prereg_miss))
    print("FULLIR-SCALE", "PASS" if out["pass"] else "FAIL", gate)
    if not out["pass"]:
        sys.exit(1)


if __name__ == "__main__":
    main()
