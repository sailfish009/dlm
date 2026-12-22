#!/usr/bin/env python3
"""dlm v0.0596 — counterexample-revision experiment for undef-repair constraint
theories over LLVM IR. Oracle harness (compiler opt + C semantic differential)
runs here; the revision/selection loop runs in native Maru Lisp (ir_undef_rev.l).
"""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
TARGETS = [
    ("v0006", "/research/maru_v0.0006/runtime/maru-socket.ll",
     "ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e"),
    ("v0015", "/research/maru_v0.0015/runtime/maru-socket.ll",
     "3dfb3338695b49ad4731bb504269aa347fc056f3ec959f932b4daa7c407cbdcf"),
]
RULES = {
    "T0": [],
    "T1": ["A"],
    "T2": ["R"],
    "T3": ["R", "A"],
    "T4": ["A", "R"],
    "T5": ["K"],
    "T6": ["R", "K"],
    "T7": ["R", "E", "K"],
    "T8": ["R", "K", "D"],
    "T9": ["R", "A", "D"],
    "T10": ["R", "E", "K", "D"],
}
TIDS = list(RULES.keys())
ADDR_OPS = {"alloca", "getelementptr", "bitcast", "phi"}
INT_RE = re.compile(r"^-?\d+$")


def lisp_str(s):
    if isinstance(s, bool):
        return "true" if s else "false"
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def pointerish(ty):
    t = str(ty)
    return t in ("%oop", "ptr") or t.endswith("*")


def native_like_def_entry(line_toks):
    """Return (lhs, ty, op, lit) if line_toks define an SSA value, else None.
    Mirrors irur-init/update-defs token logic (TOKEN_RE token stream)."""
    if not line_toks:
        return None
    eq = -1
    for i, t in enumerate(line_toks):
        if t == "=":
            eq = i
            break
    if eq >= 1:
        lhs = line_toks[0] if eq >= 1 else ""
        rs = eq + 1
        if not str(lhs).startswith("%"):
            return None
        cur = line_toks[rs:]
        if not cur:
            return None
        op0 = cur[0]
        if op0 in ("tail", "musttail") and len(cur) > 1 and cur[1] == "call":
            opn = "call"
            ty = cur[2] if len(cur) > 2 else ""
        else:
            opn = op0
            if op0 == "call":
                ty = cur[1] if len(cur) > 1 else ""
            elif op0 in ("load", "phi"):
                ty = cur[1] if len(cur) > 1 else ""
            elif op0 in ("add", "sub", "mul", "sdiv", "and",
                         "or", "xor", "shl", "ashr"):
                rest = cur[1:]
                j = 0
                while j < len(rest) and rest[j] in ("nsw", "nuw", "exact"):
                    j += 1
                ty = rest[j] if j < len(rest) else ""
            elif op0 in ("icmp", "fcmp"):
                ty = "i1"
            elif op0 in ("getelementptr", "alloca"):
                ty = "ptr"
            elif op0 in ("ptrtoint", "inttoptr", "bitcast", "trunc", "zext"):
                rest = cur[1:]
                ti = -1
                for j, t in enumerate(rest):
                    if t == "to":
                        ti = j
                        break
                ty = rest[ti + 1] if (ti >= 0 and ti + 1 < len(rest)) else ""
            else:
                ty = ""
        if not isinstance(ty, str) or ty == "" or ty == "void":
            return None
        lit = False
        if opn == "inttoptr":
            val = cur[2] if len(cur) > 2 else ""
            lit = bool(isinstance(val, str) and INT_RE.match(val))
        return (lhs, ty, opn, lit)
    return None


def init_defs_toks(header_toks):
    out = []
    try:
        p = header_toks.index("(")
    except ValueError:
        return out
    i = p + 1
    n = len(header_toks)
    while i < n and header_toks[i] != ")":
        if header_toks[i] == ",":
            i += 1
            continue
        ty = header_toks[i]
        i += 1
        if i < n and header_toks[i] not in (")", ","):
            nm = header_toks[i]
            i += 1
            if isinstance(nm, str) and nm.startswith("%"):
                out.insert(0, (nm, ty, "", False))
    return out


def cfg_dominators(body):
    labels = []
    line_block = [None] * len(body)
    cur = None
    for i, l in enumerate(body):
        s = l.strip()
        m = re.match(r"^([A-Za-z0-9_.$-]+):\s*$", s)
        if m:
            cur = m.group(1)
            if cur not in labels:
                labels.append(cur)
            line_block[i] = cur
        else:
            line_block[i] = cur
    if not labels:
        labels = ["entry"]
        entry = "entry"
        line_block = ["entry"] * len(body)
    else:
        entry = "entry" if "entry" in labels else labels[0]
    succ = {l: set() for l in labels}
    cur = None
    for i, l in enumerate(body):
        if line_block[i] in succ:
            cur = line_block[i]
        if cur is not None and ("br " in l or "switch " in l):
            for m in re.finditer(r"label\s+%([A-Za-z0-9_.$-]+)", l):
                t = m.group(1)
                if t in succ:
                    succ[cur].add(t)
    preds = {l: set() for l in labels}
    for u, vs in succ.items():
        for v in vs:
            preds[v].add(u)
    reach = set()
    stack = [entry]
    while stack:
        b = stack.pop()
        if b in reach or b not in succ:
            continue
        reach.add(b)
        stack.extend(succ[b])
    dom = {l: set(reach) for l in labels}
    dom[entry] = {entry}
    changed = True
    while changed:
        changed = False
        for b in labels:
            if b == entry:
                continue
            ps = [p for p in preds[b] if p in reach]
            if not ps:
                continue
            new = set(reach)
            for p in ps:
                new &= dom[p]
            new.add(b)
            if new != dom[b]:
                dom[b] = new
                changed = True
    return entry, labels, line_block, dom


def dom_ok(dom, def_block, use_block):
    if def_block is None or use_block is None:
        return True
    if def_block == use_block:
        return True
    return def_block in dom.get(use_block, set())


def build_defs_storevals(lines, stop_idx=None):
    entry, labels, line_block, dom = cfg_dominators(lines)
    toks_lines = [nf_toks(l) for l in lines]
    init = init_defs_toks(toks_lines[0]) if toks_lines else []
    defs = [(e[0], e[1], e[2], e[3], entry) for e in init]
    end = len(toks_lines) if stop_idx is None else stop_idx
    for k in range(1, end):
        ent = native_like_def_entry(toks_lines[k])
        if ent is not None:
            defs.insert(0, (ent[0], ent[1], ent[2], ent[3], line_block[k]))
    store_vals = []
    for l in lines[1:]:
        m = re.match(r"^\s*store\s+\S+\s+(%[A-Za-z0-9_.$-]+)\s*,", l)
        if m and m.group(1) not in store_vals:
            store_vals.append(m.group(1))
    if stop_idx is not None and 0 <= stop_idx < len(lines):
        use_block = line_block[stop_idx]
    else:
        use_block = entry
    defs_dom = [(e[0], e[1], e[2], e[3], dom_ok(dom, e[4], use_block)) for e in defs]
    return defs_dom, store_vals


def rule_pass(rule, ent, store_vals):
    name, ty, op, lit = ent[0], ent[1], ent[2], ent[3]
    if rule == "R":
        return name not in store_vals
    if rule == "A":
        return op != "inttoptr"
    if rule == "K":
        return not (op == "inttoptr" and lit)
    if rule == "E":
        return op in ADDR_OPS
    if rule == "D":
        return bool(ent[4]) if len(ent) > 4 else True
    return False


def select_candidate(defs, store_vals, rules, excluded=None):
    has_e = "E" in rules
    cands = []
    for ent in defs:
        name, ty, op, lit = ent[0], ent[1], ent[2], ent[3]
        if excluded is not None and name == excluded:
            continue
        elig = pointerish(ty) or (has_e and op in ADDR_OPS)
        if elig:
            cands.append(ent)
    if not cands:
        for ent in defs:
            if excluded is None or ent[0] != excluded:
                return ent[0]
        return None
    if "D" in rules:
        dc = [e for e in cands if (bool(e[4]) if len(e) > 4 else True)]
        if dc:
            cands = dc
    best = None
    best_score = -1
    for ent in cands:
        score = 0
        for r in rules:
            if r == "D":
                continue
            score *= 2
            if rule_pass(r, ent, store_vals):
                score += 1
        if score > best_score:
            best_score = score
            best = ent
    return best[0] if best is not None else None


def repair_undef_theory(body, rules):
    b = list(body)
    entry, labels, line_block, dom = cfg_dominators(b)
    params = init_defs_toks(nf_toks(b[0])) if b else []
    defs = [(e[0], e[1], e[2], e[3], entry) for e in params]
    store_vals = []
    for sl in b[1:]:
        sm = re.match(r"^\s*store\s+\S+\s+(%[A-Za-z0-9_.$-]+)\s*,", sl)
        if sm and sm.group(1) not in store_vals:
            store_vals.append(sm.group(1))
    all_names = set()
    for l in b[1:]:
        ent = native_like_def_entry(nf_toks(l))
        if ent:
            all_names.add(ent[0])
    for e in params:
        all_names.add(e[0])
    TOK = re.compile(r'@"[^"]+"|%"[^"]+"|%[A-Za-z0-9_.$-]+')
    TYPES = None
    try:
        import run_full_ir_per_function_bench as pb
        TYPES = pb.TYPES
    except Exception:
        TYPES = set()
    last_lhs = None
    for k in range(1, len(b)):
        l = b[k]
        st = l.strip()
        if not st or st == "}" or st.startswith(";") or re.match(r"^[A-Za-z0-9_.$-]+:$", st):
            continue
        has_assign = re.match(r"^\s*(%\S+)\s*=", l)
        cur_lhs = has_assign.group(1) if has_assign else None
        continuation = (cur_lhs is None and (st.startswith('"') or st.startswith("(")))
        excluded = cur_lhs if cur_lhs is not None else (last_lhs if continuation else None)
        is_phi = (" = phi " in l or st.startswith("phi "))
        phi_spans = []
        if is_phi:
            for pm in re.finditer(r"\[\s*[^,\]]+\s*,\s*(%[^\s\]]+)\s*\]", l):
                phi_spans.append((pm.start(1), pm.end(1)))
        for m in TOK.finditer(l):
            tok = m.group(0)
            if not tok.startswith("%"):
                continue
            if tok in TYPES or tok.startswith('%"'):
                continue
            if has_assign and m.start() < has_assign.start(1) + len(has_assign.group(1)):
                continue
            before = l[max(0, m.start() - 10):m.start()]
            if "label " in before[-8:]:
                continue
            if any(a <= m.start() < bnd for a, bnd in phi_spans):
                continue
            if is_phi and tok in all_names:
                continue
            if tok == excluded:
                continue
            known = False
            for e in defs:
                if e[0] == tok:
                    known = True
                    break
            if known:
                continue
            use_block = line_block[k] if k < len(line_block) else entry
            defs_dom = [(e[0], e[1], e[2], e[3], dom_ok(dom, e[4], use_block))
                        for e in defs]
            rep = select_candidate(defs_dom, store_vals, rules, excluded=excluded)
            if rep is None:
                return b
            b[k] = l[:m.start()] + rep + l[m.end():]
            return b
        if cur_lhs is not None:
            ent = native_like_def_entry(nf_toks(l))
            if ent is not None:
                defs.insert(0, (ent[0], ent[1], ent[2], ent[3], line_block[k]))
            last_lhs = cur_lhs
        elif not continuation:
            last_lhs = None
    return b


# lazy import names after env set
pb = None
nf = None
sem = None


def nf_toks(line):
    return nf.toks(line)


def run_worker(tag, src, sha):
    global pb, nf, sem
    os.environ["DLM_IR_PATH"] = src
    os.environ["DLM_IR_SHA"] = sha
    os.environ["DLM_IR_TAG"] = tag
    sys.path.insert(0, str(ROOT / "tools"))
    import run_full_ir_per_function_bench as pb_mod
    import run_native_ir_repair_bench as nf_mod
    import run_native_semantic_diff_bench as sem_mod
    pb, nf, sem = pb_mod, nf_mod, sem_mod
    t0 = time.time()
    # ---- compiler oracle: 414 undef-mutated functions ----
    comp_cases = []
    broken_meta = []
    for idx, f in enumerate(pb.FUNCS):
        broken, meta = pb.mutate_undef_body(f["lines"])
        if broken is None:
            continue
        broken_meta.append((idx, f, broken, meta))
    applicable = len(broken_meta)
    mut_reject = 0
    opt_cache = {}
    for idx, f, broken, meta in broken_meta:
        ok_b, err_b = pb.opt_lines(idx, broken)
        if not ok_b:
            mut_reject += 1
    comp_rows = {}
    sel_cases = []
    for tid in TIDS:
        rules = RULES[tid]
        accept = exact = 0
        cfails = []
        for idx, f, broken, meta in broken_meta:
            fixed = repair_undef_theory(broken, rules)
            if fixed == f["lines"]:
                exact += 1
            key = (idx, "\n".join(fixed))
            if key not in opt_cache:
                opt_cache[key] = pb.opt_lines(idx, fixed)
            okf, errf = opt_cache[key]
            if okf:
                accept += 1
            elif len(cfails) < 5:
                cfails.append([f["name"], str(errf)[:160]])
        comp_rows[tid] = {"applicable": applicable, "mut_reject": mut_reject,
                          "repair_accept": accept, "exact": exact,
                          "failures": cfails}
    # selection feature cases from compiler mutations
    for idx, f, broken, meta in broken_meta:
        k = meta.get("line") if isinstance(meta, dict) else None
        defs, sv = build_defs_storevals(broken, stop_idx=k)
        expected = []
        for tid in TIDS:
            sel = select_candidate(defs, sv, RULES[tid])
            expected.append((tid, sel if sel is not None else ""))
        sel_cases.append({"name": f["name"],
                          "defs": [[e[0], e[1], e[2], bool(e[3]), bool(e[4])] for e in defs],
                          "store_vals": sv,
                          "expected": expected})
    # ---- semantic oracle: 18 functions / 46 cases ----
    # originals
    orig = {}
    fmap = {f["name"]: (idx, f) for idx, f in enumerate(pb.FUNCS)}
    for fname in sem.FUNCS:
        idx, f = fmap[fname]
        op = OUT / ("ir_undef_%s_%s_orig.ll" % (tag, fname.replace("/", "_").replace("%", "_")))
        op.write_text(sem.render_original(f))
        orig[fname] = sem.compile_link_run(op, fname)
    sem_cases = []
    for fname in sem.FUNCS:
        idx, f = fmap[fname]
        for cls, mut in [("phi", pb.mutate_phi_body), ("br", pb.mutate_br_body),
                         ("undef", pb.mutate_undef_body), ("ret", pb.mutate_ret_body)]:
            broken, meta = mut(f["lines"])
            if broken is None:
                continue
            broken = [l for l in broken if not l.strip().startswith(";")]
            sem_cases.append({"fn": fname, "idx": idx, "cls": cls, "broken": broken})
    # non-undef baseline: reuse native baseline semantic rows (same 46 cases)
    base_json = json.loads((OUT / ("ir_undef_native_baseline_%s.json" % tag)).read_text())
    nonundef_match = {}
    for r in base_json["rows"]:
        nonundef_match[(r["fn"], r["cls"])] = bool(r["semantic_match"])
    for c in sem_cases:
        if c["cls"] == "undef":
            continue
        if (c["fn"], c["cls"]) not in nonundef_match:
            nonundef_match[(c["fn"], c["cls"])] = False
    sem_rows = {}
    for tid in TIDS:
        rules = RULES[tid]
        passn = 0
        fails = []
        for c in sem_cases:
            fn, cls = c["fn"], c["cls"]
            if cls != "undef":
                match = nonundef_match[(fn, cls)]
            else:
                fixed = repair_undef_theory(c["broken"], rules)
                p = OUT / ("ir_undef_%s_%s_undef_%s.ll" % (
                    tag, fn.replace("/", "_").replace("%", "_"), tid))
                f = fmap[fn][1]
                p.write_text("%word = type i64\n%oop = type ptr\n" + "\n".join(fixed) + "\n")
                res = sem.compile_link_run(p, fn)
                match = bool(res["run_ok"] and orig[fn]["run_ok"] and
                             res["output"] == orig[fn]["output"])
            if match:
                passn += 1
            else:
                fails.append([fn, cls])
        sem_rows[tid] = {"total": len(sem_cases), "pass": passn, "failures": fails}
    out = {
        "target": tag, "src": src, "sha": sha,
        "compiler": comp_rows, "semantic": sem_rows,
        "sem_cases": [[c["fn"], c["cls"]] for c in sem_cases],
        "selection_cases": sel_cases,
        "orig_outputs": {k: v["output"] for k, v in orig.items()},
        "elapsed_sec": round(time.time() - t0, 2),
    }
    (OUT / ("ir_undef_worker_%s.json" % tag)).write_text(json.dumps(out))
    print("IRUR-WORKER %s applicable=%d mut_reject=%d sem_cases=%d elapsed=%.1fs" % (
        tag, applicable, mut_reject, len(sem_cases), out["elapsed_sec"]))


def emit_fixtures():
    data = {}
    for tag, src, sha in TARGETS:
        data[tag] = json.loads((OUT / ("ir_undef_worker_%s.json" % tag)).read_text())
    lines = [";;; generated by tools/run_ir_undef_theory_rev.py (dlm 0.0596)",
             "(define IRUR-COMPILER", "  (list"]
    for tag, src, sha in TARGETS:
        for tid in TIDS:
            r = data[tag]["compiler"][tid]
            lines.append("    (list %s %s %d %d %d %d)" % (
                lisp_str(tag), lisp_str(tid), r["applicable"], r["mut_reject"],
                r["repair_accept"], r["exact"]))
    lines.append("  ))")
    lines.append("(define IRUR-SEMANTIC")
    lines.append("  (list")
    for tag, src, sha in TARGETS:
        for tid in TIDS:
            r = data[tag]["semantic"][tid]
            fl = " ".join("(list %s %s)" % (lisp_str(fn), lisp_str(cls))
                          for fn, cls in r["failures"])
            lines.append("    (list %s %s %d %d (list %s))" % (
                lisp_str(tag), lisp_str(tid), r["total"], r["pass"], fl))
    lines.append("  ))")
    lines.append("(define IRUR-CASES")
    lines.append("  (list")
    for tag, src, sha in TARGETS:
        for fn, cls in data[tag]["sem_cases"]:
            if cls != "undef":
                continue
            lines.append("    (list %s %s %s)" % (
                lisp_str(tag), lisp_str(fn), lisp_str(cls)))
    lines.append("  ))")
    (OUT / "ir_undef_oracle.l").write_text("\n".join(lines) + "\n")
    # selection fixture
    slines = [";;; generated by tools/run_ir_undef_theory_rev.py (dlm 0.0596)",
              "(define IRUR-SELECTION-CASES", "  (list"]
    ncases = 0
    for tag, src, sha in TARGETS:
        for c in data[tag]["selection_cases"]:
            defs_s = " ".join("(list %s %s %s %s %s)" % (
                lisp_str(e[0]), lisp_str(e[1]), lisp_str(e[2]), lisp_str(bool(e[3])),
                lisp_str(bool(e[4])))
                for e in c["defs"])
            sv_s = " ".join(lisp_str(x) for x in c["store_vals"])
            exp_s = " ".join("(list %s %s)" % (lisp_str(t), lisp_str(v))
                             for t, v in c["expected"])
            slines.append("    (list %s %s (list %s) (list %s) (list %s))" % (
                lisp_str(tag), lisp_str(c["name"]), defs_s, sv_s, exp_s))
            ncases += 1
    slines.append("  ))")
    (OUT / "ir_undef_selection_cases.l").write_text("\n".join(slines) + "\n")
    return data, ncases


def run_native(driver, timeout=120):
    cmd = 'source tools/maru_env.sh && timeout %d "$MARU" $FILES %s' % (timeout, driver)
    p = subprocess.run(["bash", "-lc", cmd], cwd=str(ROOT), capture_output=True, text=True)
    return p


def main():
    if "--worker" in sys.argv:
        i = sys.argv.index("--worker")
        tag = sys.argv[i + 1]
        src = os.environ["DLM_IR_PATH"]
        sha = os.environ["DLM_IR_SHA"]
        run_worker(tag, src, sha)
        return
    t0 = time.time()
    for tag, src, sha in TARGETS:
        env = dict(os.environ)
        env.update({"DLM_IR_PATH": src, "DLM_IR_SHA": sha, "DLM_IR_TAG": tag})
        bp = subprocess.run([sys.executable, str(ROOT / "tools/run_native_semantic_diff_bench.py")],
                            cwd=str(ROOT), env=env, capture_output=True, text=True)
        if bp.returncode != 0:
            print("IRUR BASELINE-SEM FAIL", tag, bp.stdout[-1000:], bp.stderr[-1000:])
            sys.exit(1)
        (OUT / ("ir_undef_native_baseline_%s.json" % tag)).write_text(
            (OUT / "semantic_diff_bench.json").read_text())
    for tag, src, sha in TARGETS:
        env = dict(os.environ)
        env.update({"DLM_IR_PATH": src, "DLM_IR_SHA": sha, "DLM_IR_TAG": tag})
        p = subprocess.run([sys.executable, str(Path(__file__)), "--worker", tag],
                           cwd=str(ROOT), env=env, capture_output=True, text=True)
        print(p.stdout.strip())
        if p.returncode != 0:
            print("IRUR WORKER FAIL", tag, p.stderr[-2000:])
            sys.exit(1)
    data, ncases = emit_fixtures()
    p1 = run_native("src/agent/ir_undef_theory_equiv_run.l", 120)
    (OUT / "ir_undef_theory_equiv_run.txt").write_text(p1.stdout + p1.stderr)
    if p1.returncode != 0:
        print("IRUR EQUIV DRIVER FAIL", (p1.stdout + p1.stderr)[-2000:])
        sys.exit(1)
    p2 = run_native("src/agent/ir_undef_rev_run.l", 120)
    (OUT / "ir_undef_rev_run.txt").write_text(p2.stdout + p2.stderr)
    if p2.returncode != 0:
        print("IRUR REV DRIVER FAIL", (p2.stdout + p2.stderr)[-2000:])
        sys.exit(1)
    m_eq = re.search(r"@@IRUR-EQUIV \(irureqiv cases (\d+) checks (\d+) mismatch (\d+)\)@@",
                     p1.stdout)
    m_base = re.search(r"@@IRUR-BASE \(irurbase feasible (\d+) selected (\S+) underdet (\w+)\)@@",
                       p2.stdout)
    m_fin = re.search(r"@@IRUR-FINAL \(irurfinal selected (\S+) feasible (\d+) "
                      r"revisions (\d+) retractions (\d+) steps (\d+) underdet (\w+) "
                      r"sem_v0006 (\d+) (\d+) sem_v0015 (\d+) (\d+) "
                      r"accept_v0006 (\d+) (\d+) accept_v0015 (\d+) (\d+) "
                      r"exact_v0006 (\d+) exact_v0015 (\d+)\)@@", p2.stdout)
    if not (m_eq and m_base and m_fin):
        print("IRUR parse FAIL")
        print(p1.stdout[-1000:]); print(p2.stdout[-2000:])
        sys.exit(1)
    eq_cases, eq_checks, eq_mism = map(int, m_eq.groups())
    base_feas, base_sel, base_under = int(m_base.group(1)), m_base.group(2), m_base.group(3)
    sel = m_fin.group(1)
    fin_feas = int(m_fin.group(2))
    revs, retrs, steps = int(m_fin.group(3)), int(m_fin.group(4)), int(m_fin.group(5))
    fin_under = m_fin.group(6)
    sem6, sem6t = int(m_fin.group(7)), int(m_fin.group(8))
    sem15, sem15t = int(m_fin.group(9)), int(m_fin.group(10))
    acc6, acc6t = int(m_fin.group(11)), int(m_fin.group(12))
    acc15, acc15t = int(m_fin.group(13)), int(m_fin.group(14))
    ex6, ex15 = int(m_fin.group(15)), int(m_fin.group(16))
    # predictions from data / measured (0597 prereg)
    all_accept = all(data[t]["compiler"][tid]["repair_accept"] == 414 and
                     data[t]["compiler"][tid]["applicable"] == 414
                     for t, _, _ in TARGETS for tid in TIDS)
    base_f = [tid for tid in TIDS
              if all(data[t]["compiler"][tid]["applicable"] == 414 and
                     data[t]["compiler"][tid]["repair_accept"] == 414
                     for t, _, _ in TARGETS)]
    final_f = []
    for tid in base_f:
        bad = False
        for t, _, _ in TARGETS:
            for fn, cls in data[t]["semantic"][tid]["failures"]:
                if cls == "undef":
                    bad = True
        if not bad:
            final_f.append(tid)
    p1_ok = all_accept and base_feas == len(TIDS) and len(base_f) == len(TIDS)
    p2_ok = len(final_f) >= 2 and fin_under == "true"
    p3_ok = (sel == "T6" and len(RULES["T6"]) == 2 and
             acc6 == 414 and acc6t == 414 and acc15 == 414 and acc15t == 414 and
             sem6 == 46 and sem6t == 46 and sem15 >= 44 and sem15t == 46)
    # D-augmented theories: accept 414 both; T6/T8 semantics preserved; T7/T10 preserved
    d_accept = all(data[t]["compiler"][tid]["repair_accept"] == 414 and
                   data[t]["compiler"][tid]["applicable"] == 414
                   for t, _, _ in TARGETS for tid in ["T8", "T9", "T10"])
    sem_preserve = (data["v0006"]["semantic"]["T6"]["pass"] == 46 and
                    data["v0015"]["semantic"]["T6"]["pass"] >= 44 and
                    data["v0006"]["semantic"]["T8"]["pass"] == 46 and
                    data["v0015"]["semantic"]["T8"]["pass"] >= 44 and
                    data["v0006"]["semantic"]["T7"]["pass"] == 46 and
                    data["v0015"]["semantic"]["T7"]["pass"] >= 44 and
                    data["v0006"]["semantic"]["T10"]["pass"] == 46 and
                    data["v0015"]["semantic"]["T10"]["pass"] >= 44)
    p4_ok = d_accept and sem_preserve
    p5_ok = (eq_mism == 0 and eq_checks == ncases * len(TIDS))
    preds = [("P1_fix_all_theories_base11", p1_ok),
             ("P2_semantic_underdetermined_ge2", p2_ok),
             ("P3_selected_T6_2rule_46_44", p3_ok),
             ("P4_D_preserve_accept_semantics", p4_ok),
             ("P5_native_equiv_9108", p5_ok)]
    # D divergence counts over selection feature cases
    div = {"T6_vs_T8": 0, "T7_vs_T10": 0, "T3_vs_T9": 0}
    dom_false_defs = 0
    dom_cases = 0
    for tag, _, _ in TARGETS:
        for c in data[tag]["selection_cases"]:
            em = dict(c["expected"])
            if em.get("T6") != em.get("T8"):
                div["T6_vs_T8"] += 1
            if em.get("T7") != em.get("T10"):
                div["T7_vs_T10"] += 1
            if em.get("T3") != em.get("T9"):
                div["T3_vs_T9"] += 1
            nf = sum(1 for e in c["defs"] if not e[4])
            dom_false_defs += nf
            if nf > 0:
                dom_cases += 1
    res = {
        "elapsed_sec": round(time.time() - t0, 2),
        "cases": ncases,
        "equiv": {"cases": eq_cases, "checks": eq_checks, "mismatch": eq_mism},
        "base": {"feasible": base_feas, "selected": base_sel, "underdetermined": base_under,
                 "feasible_ids": base_f},
        "final": {"selected": sel, "feasible": fin_feas, "feasible_ids": final_f, "revisions": revs,
                  "retractions": retrs, "steps": steps, "underdetermined": fin_under,
                  "sem_v0006": [sem6, sem6t], "sem_v0015": [sem15, sem15t],
                  "accept_v0006": [acc6, acc6t], "accept_v0015": [acc15, acc15t],
                  "exact_v0006": ex6, "exact_v0015": ex15},
        "predictions": {k: bool(v) for k, v in preds},
        "dominance": {"dom_false_defs": dom_false_defs,
                      "dom_cases": dom_cases, "divergence": div},
        "targets": {t: {"compiler": data[t]["compiler"],
                        "semantic": data[t]["semantic"]} for t, _, _ in TARGETS},
    }
    (OUT / "ir_undef_rev_bench.json").write_text(json.dumps(res, indent=2))
    print("IRUR-EQUIV cases=%d checks=%d mismatch=%d" % (eq_cases, eq_checks, eq_mism))
    print("IRUR-BASE feasible=%d selected=%s underdet=%s" % (
        base_feas, base_sel, base_under))
    print("IRUR-FINAL selected=%s feasible=%d revisions=%d retractions=%d steps=%d underdet=%s "
          "sem_v0006=%d/%d sem_v0015=%d/%d accept_v0006=%d/%d accept_v0015=%d/%d exact_v0006=%d exact_v0015=%d" % (
              sel, fin_feas, revs, retrs, steps, fin_under,
              sem6, sem6t, sem15, sem15t, acc6, acc6t, acc15, acc15t, ex6, ex15))
    for k, ok in preds:
        print("IRUR-PRED %s=%s" % (k, "PASS" if ok else "MISS"))
        if not ok:
            print("PREREG-MISS %s" % k)
    for tid in TIDS:
        c6 = data["v0006"]["compiler"][tid]
        c15 = data["v0015"]["compiler"][tid]
        s6 = data["v0006"]["semantic"][tid]
        s15 = data["v0015"]["semantic"][tid]
        print("IRUR-THEORY %s rules=%s v0006_accept=%d/414 exact=%d sem=%d/46 v0015_accept=%d/414 exact=%d sem=%d/46" % (
            tid, ",".join(RULES[tid]) or "-", c6["repair_accept"], c6["exact"], s6["pass"],
            c15["repair_accept"], c15["exact"], s15["pass"]))
    ok = (eq_mism == 0 and eq_checks == ncases * len(TIDS) and
          acc6 == 414 and acc15 == 414 and fin_under in ("true", "false"))
    print("IRUR-DOM dom_false_defs=%d dom_cases=%d div_t6_t8=%d div_t7_t10=%d div_t3_t9=%d" % (
        dom_false_defs, dom_cases, div["T6_vs_T8"], div["T7_vs_T10"], div["T3_vs_T9"]))
    print("IRUR-REV", "PASS" if ok else "FAIL")
    if not ok:
        sys.exit(1)


if __name__ == "__main__":
    main()
