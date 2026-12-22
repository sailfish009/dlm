#!/usr/bin/env python3
"""dlm v0.0578 — per-function isolated compiler-verified IR repair benchmark.

Target IR fixed to /research/maru_v0.0006/runtime/maru-socket.ll
(SHA-256 ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e).
Python provides full-module parsing and splice isolation; repair operators
operate only on the broken function body (no reference restoration), and opt
-passed=verify is the external oracle. Results are written as a Maru-readable
result S-expression for :irfullbench.
"""
import hashlib, json, os, re, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
IR_SHAS = {
    "/research/maru_v0.0006/runtime/maru-socket.ll": "ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e",
    "/research/maru_v0.0015/runtime/maru-socket.ll": "3dfb3338695b49ad4731bb504269aa347fc056f3ec959f932b4daa7c407cbdcf",
}
SRC = Path(os.environ.get("DLM_IR_PATH", "/research/maru_v0.0006/runtime/maru-socket.ll"))
EXPECTED_SHA = os.environ.get("DLM_IR_SHA", IR_SHAS.get(str(SRC), ""))
IR_TAG = os.environ.get("DLM_IR_TAG", "")
OUT_SUFFIX = ("_" + IR_TAG) if IR_TAG else ""
TMP = Path("/tmp/maru_pf_iso.ll")
TMP_BROKEN = Path("/tmp/maru_pf_broken.ll")

LINKAGE_DROP = {"weak", "dso_local", "internal", "private", "linkonce_odr",
                "common", "available_externally", "appending", "extern_weak"}


def parse_source():
    text = SRC.read_text()
    if hashlib.sha256(text.encode()).hexdigest() != EXPECTED_SHA:
        raise SystemExit("source sha mismatch")
    lines = text.splitlines()
    funcs = []
    mod = []
    i = 0
    while i < len(lines):
        l = lines[i]
        if l.startswith("define "):
            j = i
            while j < len(lines) and lines[j].strip() != "}":
                j += 1
            m = re.search(r'@(?:"([^"]+)"|([^\s(]+))\(', l)
            name = (m.group(1) or m.group(2)) if m else f"fn{len(funcs)}"
            funcs.append({"name": name, "header": l, "lines": lines[i:j + 1]})
            i = j + 1
        else:
            mod.append(l)
            i += 1
    types = set()
    type_lines = []
    glob_lines = {}
    for l in mod:
        s = l.strip()
        if not s:
            continue
        mt = re.match(r'^(%"[^"]+"|%\S+)\s*=\s*type\b', s)
        if mt:
            types.add(mt.group(1))
            type_lines.append(l)
            continue
        if re.match(r'^@\S+\s*=\s*external alias\b', s):
            continue
        mg = re.match(r'^@(?:"([^"]+)"|([^=\s]+))\s*=', s)
        if mg:
            glob_lines[mg.group(1) or mg.group(2)] = l
            continue
        type_lines.append(l)

    def decl_of(header):
        h = header.split("{")[0].strip()
        if h.startswith("define "):
            h = h[7:].strip()
        toks = [t for t in h.split() if t not in LINKAGE_DROP]
        return "declare " + " ".join(toks)

    all_decls = [decl_of(f["header"]) for f in funcs]
    tok_re = re.compile(r'@(?:"([^"]+)"|([A-Za-z0-9_.$/<>?%!*~+-]+))')

    def refs(text):
        out = set()
        for m in tok_re.finditer(text):
            out.add(m.group(1) or m.group(2))
        return out

    grefs = {k: refs(v) for k, v in glob_lines.items()}
    return {"text": text, "lines": lines, "funcs": funcs, "types": types,
            "type_lines": type_lines, "glob_lines": glob_lines,
            "all_decls": all_decls, "grefs": grefs}


SRC_INFO = parse_source()
FUNCS = SRC_INFO["funcs"]
NAME_TO_IDX = {f["name"]: i for i, f in enumerate(FUNCS)}


def isolated_text(idx, body_lines):
    body_text = "\n".join(body_lines)
    used = set()
    for m in re.finditer(r'@(?:"([^"]+)"|([A-Za-z0-9_.$/<>?%!*~+-]+))', body_text):
        used.add(m.group(1) or m.group(2))
    seen = set()
    q = list(used)
    grefs = SRC_INFO["grefs"]
    glines = SRC_INFO["glob_lines"]
    while q:
        r = q.pop()
        if r in seen:
            continue
        seen.add(r)
        if r in grefs:
            q.extend(grefs[r])
    gsel = [glines[k] for k in sorted(seen & set(glines))]
    decls = [d for k, d in enumerate(SRC_INFO["all_decls"]) if k != idx]
    return ("\n".join(SRC_INFO["type_lines"]) + "\n" + "\n".join(gsel) + "\n" +
            "\n".join(decls) + "\n" + body_text + "\n")


def opt_ok(text):
    TMP.write_text(text)
    p = subprocess.run(["opt", "-passes=verify", "-disable-output", str(TMP)],
                       capture_output=True, text=True)
    err = (p.stderr + p.stdout).strip()
    return p.returncode == 0, err


def opt_lines(idx, body):
    return opt_ok(isolated_text(idx, body))


def header_ret_type(header):
    h = header.split("{")[0].strip()
    if h.startswith("define "):
        h = h[7:].strip()
    toks = [t for t in h.split() if t not in LINKAGE_DROP]
    return toks[0] if toks else "void"


def defs_in_body(body):
    """Collect (name, type) for params/results in function body order."""
    out = []
    header = body[0]
    m = re.search(r"\((.*)\)\s*\{", header)
    if m:
        inner = m.group(1).strip()
        if inner:
            for part in inner.split(","):
                toks = part.strip().split()
                if len(toks) >= 2 and toks[-1].startswith("%"):
                    out.append((toks[-1], toks[0]))
    for l in body[1:]:
        s = l.strip()
        mm = re.match(r"^(%\S+)\s*=\s*(.*)$", s)
        if not mm:
            continue
        var, rhs = mm.group(1), mm.group(2).strip()
        toks = rhs.split()
        if not toks:
            continue
        op = toks[0]
        ty = ""
        if op in ("load", "phi", "alloca"):
            ty = toks[1].rstrip(",") if len(toks) > 1 else "ptr"
            if op == "alloca":
                ty = "ptr"
        elif op in ("ptrtoint", "inttoptr", "bitcast", "trunc", "zext", "sext"):
            mm2 = re.search(r"\bto\s+(\S+)$", rhs)
            ty = mm2.group(1) if mm2 else ""
        elif op in ("getelementptr",):
            # result is pointer; source element type follows op
            ty = "ptr"
        elif op in ("icmp", "fcmp"):
            ty = "i1"
        elif op in ("add", "sub", "mul", "sdiv", "and", "or", "xor", "shl", "ashr"):
            ty = toks[1] if len(toks) > 1 else ""
        elif op == "call":
            ty = toks[1] if len(toks) > 1 else ""
        else:
            # default: token after op is often type
            ty = toks[1] if len(toks) > 1 else ""
        out.append((var, ty))
    return out


def type_at(body, line_idx, var):
    # definitions before line_idx
    defs = defs_in_body(body[:line_idx + 1])
    for name, ty in reversed(defs):
        if name == var:
            return ty
    return ""


# ---------- mutations (operate on function body lines) ----------
TOK_RE = re.compile(r'@"[^"]+"|%"[^"]+"|%[A-Za-z0-9_.$-]+')
TYPES = SRC_INFO["types"]


def ssa_operands(line, allow_global=False):
    eq = line.find("=")
    out = []
    for m in TOK_RE.finditer(line):
        tok = m.group(0)
        if eq >= 0 and m.start() < eq:
            continue
        if tok in TYPES or tok.startswith('%"'):
            continue
        before = line[max(0, m.start() - 10):m.start()]
        if "label " in before[-8:]:
            continue
        if tok.startswith("%"):
            out.append((m.start(), m.end(), tok))
    return out


def mutate_phi_body(body):
    pair_re = re.compile(r"\[\s*([^,\]]+?)\s*,\s*(%[^\s\]]+)\s*\]")
    b = list(body)
    for k in range(1, len(b)):
        l = b[k]
        if " = phi " not in l and not l.strip().startswith("phi "):
            continue
        ms = list(pair_re.finditer(l))
        if len(ms) < 2:
            continue
        first_label = ms[0].group(2)
        second = next((m for m in ms[1:] if m.group(2) != first_label), None)
        if second is None:
            continue
        b[k] = l[:second.start(2)] + first_label + l[second.end(2):]
        return b, {"line": k, "orig_label": second.group(2)}
    return None, None


def mutate_br_body(body):
    br_re = re.compile(r"\bbr\s+i1\s+(%[^\s,]+)\s*,")
    b = list(body)
    defs = defs_in_body(body)
    wrong = None
    for name, ty in defs:
        if ty and ty != "i1" and name.startswith("%"):
            wrong = name
            break
    if wrong is None:
        return None, None
    for k in range(1, len(b)):
        m = br_re.search(b[k])
        if not m:
            continue
        orig = m.group(1)
        if orig == wrong:
            return None, None
        b[k] = b[k][:m.start(1)] + wrong + b[k][m.end(1):]
        return b, {"line": k, "orig_cond": orig}
    return None, None


def mutate_undef_body(body):
    # Preserve the v0.0577 applicability set: first load/gep line with >=2
    # %-tokens in the function; choose an actual pointer-ish SSA operand
    # (never a type token, never an index integer operand).
    old_tok = re.compile(r"%[A-Za-z0-9_.$-]+")
    b = list(body)

    def pointer_candidate(line, before_defs):
        for pos, end, tok in ssa_operands(line):
            ty = ""
            for name, t in reversed(before_defs):
                if name == tok:
                    ty = t
                    break
            if pointerish(ty):
                return pos, end, tok
        return None

    for k in range(1, len(b)):
        l = b[k]
        if "load " not in l and "getelementptr " not in l:
            continue
        if len(old_tok.findall(l)) < 2:
            continue
        cs = pointer_candidate(l, defs_in_body(body[:k + 1]))
        if cs:
            pos, end, tok = cs
            b[k] = l[:pos] + "%__missingptr__" + l[end:]
            return b, {"line": k, "orig": tok}
        # fallback: any pointer-ish SSA operand in any instruction line
        for k2 in range(1, len(b)):
            l2 = b[k2]
            st = l2.strip()
            if not st or st.endswith(":") or st == "}":
                continue
            cs2 = pointer_candidate(l2, defs_in_body(body[:k2 + 1]))
            if cs2:
                pos, end, tok = cs2
                b[k2] = l2[:pos] + "%__missingptr__" + l2[end:]
                return b, {"line": k2, "orig": tok}
    return None, None


def mutate_ret_body(body):
    b = list(body)
    for k in range(1, len(b)):
        if re.match(r"^\s*ret\b", b[k]):
            orig = b[k]
            del b[k]
            return b, {"line": k, "orig": orig}
    return None, None


# ---------- repair operators (only broken body; no reference) ----------
def block_preds(body):
    labels = []
    for l in body[1:]:
        m = re.match(r"^([A-Za-z0-9_.$-]+):\s*$", l.strip())
        if m:
            labels.append(m.group(1))
    preds = {x: [] for x in labels}
    cur = None
    for l in body[1:]:
        m = re.match(r"^([A-Za-z0-9_.$-]+):\s*$", l.strip())
        if m:
            cur = m.group(1)
            continue
        if re.search(r"\bbr\s+", l) or re.search(r"\bswitch\s+", l):
            targets = re.findall(r"label\s+%([A-Za-z0-9_.$-]+)", l)
            for t in targets:
                if t in preds and cur is not None:
                    preds[t].append(cur)
    return labels, preds


def repair_phi_body(body):
    b = list(body)
    labels, preds = block_preds(body)
    cur = None
    out = []
    pair_re = re.compile(r"\[\s*([^,\]]+?)\s*,\s*(%[^\s\]]+)\s*\]")
    for l in b:
        m = re.match(r"^([A-Za-z0-9_.$-]+):\s*$", l.strip())
        if m:
            cur = m.group(1)
            out.append(l)
            continue
        if " = phi " not in l and not l.strip().startswith("phi "):
            out.append(l)
            continue
        exp = preds.get(cur, [])
        ms = list(pair_re.finditer(l))
        if not ms or not exp:
            out.append(l)
            continue
        curr = [m.group(2)[1:] for m in ms]
        if sorted(curr) == sorted(exp):
            out.append(l)
            continue
        used = set()
        newlabs = []
        for lab in curr:
            if lab in exp and lab not in used:
                newlabs.append(lab); used.add(lab)
            else:
                newlabs.append(None)
        rem = [p for p in exp if p not in used]
        ri = 0
        for i in range(len(newlabs)):
            if newlabs[i] is None and ri < len(rem):
                newlabs[i] = rem[ri]; ri += 1
        # rebuild line replacing labels in match order
        pieces = []
        last = 0
        for m, nl in zip(ms, newlabs):
            if nl is None:
                nl = m.group(2)[1:]
            pieces.append(l[last:m.start(2)])
            pieces.append("%" + nl)
            last = m.end(2)
        pieces.append(l[last:])
        out.append("".join(pieces))
    return out


def repair_br_body(body):
    """Repair every br i1 whose condition type is not i1 (position independent)."""
    b = list(body)
    br_re = re.compile(r"(\bbr\s+i1\s+)(%[^\s,]+)(\s*,)")
    defined = defs_in_body(body[:1])
    for k in range(1, len(b)):
        l = b[k]
        m = br_re.search(l)
        if m:
            cond = m.group(2)
            cty = None
            for name, ty in reversed(defined):
                if name == cond:
                    cty = ty
                    break
            if cty != "i1":
                cand = None
                for name, ty in reversed(defined):
                    if ty == "i1":
                        cand = name
                        break
                if cand is not None:
                    b[k] = l[:m.start(2)] + cand + l[m.end(2):]
        # update defs for subsequent lines
        mm = re.match(r"^\s*(%\S+)\s*=\s*(.*)$", l)
        if mm:
            var, rhs = mm.group(1), mm.group(2)
            toks = rhs.split()
            ty = ""
            if toks:
                op = toks[0]
                if op in ("load", "phi"):
                    ty = toks[1].rstrip(",") if len(toks) > 1 else ""
                elif op in ("ptrtoint", "inttoptr", "bitcast", "trunc", "zext", "sext"):
                    mm2 = re.search(r"\bto\s+(\S+)$", rhs)
                    ty = mm2.group(1) if mm2 else ""
                elif op in ("getelementptr", "alloca"):
                    ty = "ptr"
                elif op in ("icmp", "fcmp"):
                    ty = "i1"
                elif op in ("add", "sub", "mul", "sdiv", "and", "or", "xor", "shl", "ashr"):
                    ty = toks[1] if len(toks) > 1 else ""
                elif op == "call":
                    ty = toks[1] if len(toks) > 1 else ""
                else:
                    ty = toks[1] if len(toks) > 1 else ""
            defined.append((var, ty))
    return b


def pointerish(ty):
    return (ty in ("%oop", "ptr") or ty.endswith("*") or "ptr" in ty or
            ty.startswith('%\"'))


def repair_undef_body(body):
    """Repair an undefined SSA operand by name-independent defined-set check.

    The mutated token may be %__missingptr__ or any other missing SSA name.
    The current instruction LHS (including continuation lines of a multi-line
    call) is excluded from candidate replacements.
    """
    b = list(body)
    defined = defs_in_body(body[:1])  # function parameters
    all_names = set(name for name, _ in defs_in_body(body))
    inttoptr_names = set()
    store_vals = set()
    for sl in body[1:]:
        sm = re.match(r"^\s*store\s+\S+\s+(%[A-Za-z0-9_.$-]+)\s*,", sl)
        if sm:
            store_vals.add(sm.group(1))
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
        # detect undefined SSA operands on this line (type/label tokens excluded)
        phi_label_spans = []
        is_phi = (" = phi " in l or st.startswith("phi "))
        if is_phi:
            for pm in re.finditer(r"\[\s*[^,\]]+\s*,\s*(%[^\s\]]+)\s*\]", l):
                phi_label_spans.append((pm.start(1), pm.end(1)))
        for m in TOK_RE.finditer(l):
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
            if any(a <= m.start() < b for a, b in phi_label_spans):
                continue
            if is_phi and tok in all_names:
                continue
            if tok == excluded:
                continue
            if any(name == tok for name, _ in defined):
                continue
            # undefined operand found: choose nearest defined pointer-ish value.
            # Def-use role constraints:
            # - avoid candidates already used as a store value (e.g. m_set-car
            #   %value vs %pair parameter ambiguity)
            # - for load pointer operands avoid inttoptr boxed values when an
            #   address-like definition exists; GEP/other contexts may require
            #   the inttoptr result.
            lo = None
            try:
                pass
            except Exception:
                pass
            eqpos = l.find("=")
            rhs_str = l[eqpos + 1:].strip() if eqpos >= 0 else l.strip()
            op_toks = rhs_str.split()
            cur_op = op_toks[0] if op_toks else ""
            if cur_op in ("tail", "musttail") and len(op_toks) > 1 and op_toks[1] == "call":
                cur_op = "call"
            rep = None
            # 1) address-like non-inttoptr, not a store value
            for name, ty in reversed(defined):
                if name != excluded and pointerish(ty) and name not in inttoptr_names and name not in store_vals:
                    rep = name
                    break
            # 2) any pointer-ish non-store-value (inttoptr allowed)
            if rep is None:
                for name, ty in reversed(defined):
                    if name != excluded and pointerish(ty) and name not in store_vals:
                        rep = name
                        break
            # 3) non-inttoptr pointer-ish (store-value allowed)
            if rep is None:
                for name, ty in reversed(defined):
                    if name != excluded and pointerish(ty) and name not in inttoptr_names:
                        rep = name
                        break
            # 4) any pointer-ish
            if rep is None:
                for name, ty in reversed(defined):
                    if name != excluded and pointerish(ty):
                        rep = name
                        break
            if rep is None:
                for name, ty in reversed(defined):
                    if name != excluded:
                        rep = name
                        break
            if rep is None:
                return b
            b[k] = l[:m.start()] + rep + l[m.end():]
            return b
        # collect this line's result after checking operands
        if cur_lhs is not None:
            rhs = l.split("=", 1)[1].strip()
            toks = rhs.split()
            ty = ""
            if toks:
                op = toks[0]
                if op in ("load", "phi"):
                    ty = toks[1].rstrip(",") if len(toks) > 1 else ""
                elif op in ("ptrtoint", "inttoptr", "bitcast", "trunc", "zext", "sext"):
                    mm = re.search(r"\bto\s+(\S+)$", rhs)
                    ty = mm.group(1) if mm else ""
                elif op in ("getelementptr", "alloca"):
                    ty = "ptr"
                elif op in ("icmp", "fcmp"):
                    ty = "i1"
                elif op in ("add", "sub", "mul", "sdiv", "and", "or", "xor", "shl", "ashr"):
                    ty = toks[1] if len(toks) > 1 else ""
                elif op == "call":
                    ty = toks[1] if len(toks) > 1 else ""
                else:
                    ty = toks[1] if len(toks) > 1 else ""
            defined.append((cur_lhs, ty))
            if toks and toks[0] == "inttoptr":
                # set doesn't exist? use Python set; yes
                inttoptr_names.add(cur_lhs)
            # if assignment line ends with comma, keep last_lhs for continuation lines
            last_lhs = cur_lhs
        elif not continuation:
            last_lhs = None
    return b


def ret_line(ret_ty, defs):
    if ret_ty == "void":
        return "  ret void"
    val = None
    for name, ty in reversed(defs):
        if ty == ret_ty and name.startswith("%"):
            val = name
            break
    if val is not None:
        return f"  ret {ret_ty} {val}"
    if ret_ty in ("ptr", "%oop") or "ptr" in ret_ty or ret_ty.startswith('%"'):
        return f"  ret {ret_ty} null"
    return f"  ret {ret_ty} 0"


def repair_ret_body(body):
    b = list(body)
    ret_ty = header_ret_type(body[0])
    labels = []
    for i, l in enumerate(b):
        m = re.match(r"^([A-Za-z0-9_.$-]+):\s*$", l.strip())
        if m:
            labels.append((i, m.group(1)))
    terms = re.compile(r"^\s*(?:ret|br|switch|unreachable|resume|invoke)\b")
    blocks = []
    for bi, (li, lab) in enumerate(labels):
        end = labels[bi + 1][0] if bi + 1 < len(labels) else len(b)
        blocks.append((lab, li + 1, end))
    params = defs_in_body(body[:1])

    def defs_in_range(lines):
        out = list(params)
        for l in lines:
            mm = re.match(r"^\s*(%\S+)\s*=\s*(.*)$", l)
            if not mm:
                continue
            var, rhs = mm.group(1), mm.group(2)
            toks = rhs.split()
            ty = ""
            if toks:
                op = toks[0]
                if op in ("load", "phi"):
                    ty = toks[1].rstrip(",") if len(toks) > 1 else ""
                elif op in ("ptrtoint", "inttoptr", "bitcast", "trunc", "zext", "sext"):
                    mm2 = re.search(r"\bto\s+(\S+)$", rhs)
                    ty = mm2.group(1) if mm2 else ""
                elif op in ("getelementptr", "alloca"):
                    ty = "ptr"
                elif op in ("icmp", "fcmp"):
                    ty = "i1"
                elif op in ("add", "sub", "mul", "sdiv", "and", "or", "xor", "shl", "ashr"):
                    ty = toks[1] if len(toks) > 1 else ""
                elif op in ("tail", "musttail") and len(toks) > 2 and toks[1] == "call":
                    ty = toks[2]
                elif op == "call":
                    ty = toks[1] if len(toks) > 1 else ""
                else:
                    ty = toks[1] if len(toks) > 1 else ""
            out.append((var, ty))
        return out

    entry_range = blocks[0][1:3] if blocks else (1, 1)
    entry_defs = defs_in_range(b[entry_range[0]:entry_range[1]])
    for lab, st, en in blocks:
        last_i = None
        for i in range(st, en):
            x = b[i].strip()
            if x and x != "}" and not x.startswith(";"):
                last_i = i
        if last_i is not None and terms.match(b[last_i]):
            continue
        # dominance-scoped candidate set: entry defs + defs in current block so far
        cur_lines = b[st:(last_i + 1 if last_i is not None else st)]
        cur_defs = defs_in_range(cur_lines) if lab != (blocks[0][1] if blocks else None) else entry_defs
        # deduplicate while preserving order; prefer current-block defs, then entry
        cand_defs = list(cur_defs)
        if lab != (blocks[0][2] if blocks else None):
            cand_defs += entry_defs
        ins = ret_line(ret_ty, cand_defs)
        if last_i is None:
            b.insert(st, ins)
        else:
            b.insert(last_i + 1, ins)
        return b
    b.insert(len(b) - 1, ret_line(ret_ty, defs_in_range(b[1:-1])))
    return b


REPAIR = {"phi": repair_phi_body, "br": repair_br_body,
          "undef": repair_undef_body, "ret": repair_ret_body}
MUTATE = {"phi": mutate_phi_body, "br": mutate_br_body,
          "undef": mutate_undef_body, "ret": mutate_ret_body}


def heldout(name):
    return int(hashlib.sha256(name.encode()).hexdigest()[:8], 16) % 5 == 0


def main():
    OUT.mkdir(exist_ok=True)
    t0 = time.time()
    baseline_ok = 0
    for idx, f in enumerate(FUNCS):
        ok, _ = opt_lines(idx, f["lines"])
        if ok:
            baseline_ok += 1
    # split counts
    split = {}
    for cls in ["phi", "br", "undef", "ret"]:
        tr = ho = 0
        for idx, f in enumerate(FUNCS):
            m, _ = MUTATE[cls](f["lines"])
            if m is None:
                continue
            if heldout(f["name"]):
                ho += 1
            else:
                tr += 1
        split[cls] = {"train": tr, "heldout": ho}
    # evaluate all mutations + correct repair
    results = {}
    for cls in ["phi", "br", "undef", "ret"]:
        cnt = mut_reject = repair_accept = exact_ok = 0
        undef_undefined = 0
        sample_errors = []
        for idx, f in enumerate(FUNCS):
            broken, meta = MUTATE[cls](f["lines"])
            if broken is None:
                continue
            cnt += 1
            ok_b, err_b = opt_lines(idx, broken)
            if not ok_b:
                mut_reject += 1
            if cls == "undef" and not ok_b and ("undefined value" in err_b or "use of undefined value" in err_b):
                undef_undefined += 1
            if len(sample_errors) < 3 and ok_b:
                sample_errors.append((f["name"], "broken accepted"))
            fixed = REPAIR[cls](broken)
            ok_f, err_f = opt_lines(idx, fixed)
            if ok_f:
                repair_accept += 1
            elif len(sample_errors) < 3:
                sample_errors.append((f["name"], err_f.splitlines()[0] if err_f else "fail"))
            if fixed == f["lines"]:
                exact_ok += 1
        results[cls] = {"applicable": cnt, "mut_reject": mut_reject,
                        "repair_accept": repair_accept, "exact": exact_ok,
                        "accept_rate": repair_accept / cnt if cnt else 0.0,
                        "exact_rate": exact_ok / cnt if cnt else 0.0,
                        "undef_value_diag": undef_undefined if cls == "undef" else None,
                        "sample_errors": sample_errors}
    # train sample learning: use first 8 train functions per class, all 4 operators; choose unique accepted
    learned = {}
    for cls in ["phi", "br", "undef", "ret"]:
        train_names = []
        for idx, f in enumerate(FUNCS):
            b, _ = MUTATE[cls](f["lines"])
            if b is None:
                continue
            if not heldout(f["name"]):
                train_names.append((idx, f, b))
            if len(train_names) >= 8:
                break
        scores = {}
        for op in ["phi", "br", "undef", "ret"]:
            okn = 0
            for idx, f, b in train_names:
                ok, _ = opt_lines(idx, REPAIR[op](b))
                if ok:
                    okn += 1
            scores[op] = okn
        best = max(scores.values()) if scores else 0
        winners = [op for op in ["phi", "br", "undef", "ret"] if scores.get(op) == best]
        learned[cls] = winners[0] if len(winners) == 1 and best > 0 else (winners if winners else None)
    # heldout wrong-rule controls
    wrong = {}
    for cls in ["phi", "br", "undef", "ret"]:
        total = rejected = correct_accept = ho_n = 0
        for idx, f in enumerate(FUNCS):
            if not heldout(f["name"]):
                continue
            broken, _ = MUTATE[cls](f["lines"])
            if broken is None:
                continue
            ho_n += 1
            chosen = learned.get(cls)
            if isinstance(chosen, str) and chosen in REPAIR:
                ok, _ = opt_lines(idx, REPAIR[chosen](broken))
                if ok:
                    correct_accept += 1
            for op in ["phi", "br", "undef", "ret"]:
                if op == (learned.get(cls) if isinstance(learned.get(cls), str) else cls):
                    continue
                total += 1
                ok, _ = opt_lines(idx, REPAIR[op](broken))
                if not ok:
                    rejected += 1
        wrong[cls] = {"heldout": ho_n, "correct_accept": correct_accept,
                      "wrong_total": total, "wrong_rejected": rejected,
                      "wrong_reject_rate": rejected / total if total else 0.0}
    # control probes for audit counterexamples: sentinel rename + last br i1
    sentinel_renamed = False
    last_br_ok = False
    # 1) renamed undefined token on strlen-like first applicable undef function
    for idx, f in enumerate(FUNCS):
        br, meta = mutate_undef_body(f["lines"])
        if br is None:
            continue
        renamed = [l.replace("%__missingptr__", "%__other_undef__") for l in br]
        fixed = repair_undef_body(renamed)
        ok, _ = opt_lines(idx, fixed)
        sentinel_renamed = bool(ok)
        break
    # 2) mutate last (not first) br i1 in a multi-branch function; repair type-driven
    for idx, f in enumerate(FUNCS):
        br_indices = [k for k, l in enumerate(f["lines"]) if re.search(r"\bbr\s+i1\s+%", l)]
        if len(br_indices) < 2:
            continue
        body = list(f["lines"])
        defs = defs_in_body(body)
        wrong_val = next((name for name, ty in defs if ty and ty != "i1" and name.startswith("%")), None)
        if wrong_val is None:
            continue
        k = br_indices[-1]
        m = re.search(r"\bbr\s+i1\s+(%[^\s,]+)\s*,", body[k])
        if not m:
            continue
        body[k] = body[k][:m.start(1)] + wrong_val + body[k][m.end(1):]
        fixed = repair_br_body(body)
        ok, _ = opt_lines(idx, fixed)
        last_br_ok = bool(ok)
        break
    controls = {"sentinel_renamed": sentinel_renamed, "last_br_i1": last_br_ok}

    # undef purity full isolated check: all 414 broken must be undefined-value errors
    undef_ok = (results["undef"]["applicable"] == 414 and
                results["undef"]["undef_value_diag"] == 414)
    gate = {
        "baseline_509": baseline_ok == 509,
        "undef_purity_414": undef_ok,
        "repair_accept_ge_95pct": all(results[c]["accept_rate"] >= 0.95 for c in results),
        "wrong_reject_gt_80pct": all(wrong[c]["wrong_reject_rate"] > 0.80 for c in wrong if wrong[c]["wrong_total"] > 0),
        "learned_mapping_ok": learned == {"phi": "phi", "br": "br", "undef": "undef", "ret": "ret"},
        "sentinel_renamed_control": sentinel_renamed,
        "last_br_i1_control": last_br_ok,
    }
    out = {
        "source_sha256": EXPECTED_SHA,
        "baseline": {"ok": baseline_ok, "total": len(FUNCS)},
        "split": split, "results": results, "learned": learned,
        "wrong_heldout": wrong, "controls": controls, "gate": gate,
        "elapsed_sec": round(time.time() - t0, 2),
        "pass": all(gate.values()),
    }
    (OUT / ("full_ir_per_function" + OUT_SUFFIX + ".json")).write_text(json.dumps(out, indent=2))
    # compact Maru-readable result
    def fmt_cls(c):
        r = results[c]
        return "(list '%s %d %d %d %d \"%.4f\" \"%.4f\")" % (
            c, r["applicable"], r["mut_reject"], r["repair_accept"],
            r["exact"], r["accept_rate"], r["exact_rate"])
    result_sexp = (
        "(set FULL-IR-PER-FUNCTION-RESULT (list 'irfullbench '%s "
        "'baseline %d 'total %d 'undef_pure %d "
        "'phi %s 'br %s 'undef %s 'ret %s "
        "'wrong_phi \"%d/%d\" 'wrong_br \"%d/%d\" "
        "'wrong_undef \"%d/%d\" 'wrong_ret \"%d/%d\" "
        "'learned '%s '%s '%s '%s 'sentinel_renamed %s 'last_br_i1 %s 'elapsed %d))" % (
            "PASS" if out["pass"] else "FAIL",
            baseline_ok, len(FUNCS),
            results["undef"]["undef_value_diag"] or 0,
            fmt_cls("phi"), fmt_cls("br"), fmt_cls("undef"), fmt_cls("ret"),
            wrong["phi"]["wrong_rejected"], wrong["phi"]["wrong_total"],
            wrong["br"]["wrong_rejected"], wrong["br"]["wrong_total"],
            wrong["undef"]["wrong_rejected"], wrong["undef"]["wrong_total"],
            wrong["ret"]["wrong_rejected"], wrong["ret"]["wrong_total"],
            learned.get("phi"), learned.get("br"), learned.get("undef"), learned.get("ret"),
            "true" if sentinel_renamed else "false",
            "true" if last_br_ok else "false",
            int(round(out["elapsed_sec"]))))
    (OUT / ("full_ir_per_function_result" + OUT_SUFFIX + ".l")).write_text(result_sexp + "\n")
    print("PFF baseline", baseline_ok, "/", len(FUNCS))
    for c in ["phi", "br", "undef", "ret"]:
        r = results[c]; w = wrong[c]
        print("PFF %s apply=%d mut_reject=%d repair_accept=%d exact=%d accept_rate=%.4f exact_rate=%.4f heldout=%d wrong=%d/%d" % (
            c, r["applicable"], r["mut_reject"], r["repair_accept"], r["exact"],
            r["accept_rate"], r["exact_rate"], w["heldout"],
            w["wrong_rejected"], w["wrong_total"]))
    print("PFF undef_pure", results["undef"]["undef_value_diag"], "/ 414")
    print("PFF learned", learned)
    print("PFF controls sentinel_renamed=%s last_br_i1=%s" % (sentinel_renamed, last_br_ok))
    print("PFF split", split)
    print("PFF gate", gate)
    print("PFF", "PASS" if out["pass"] else "FAIL")
    if not out["pass"]:
        sys.exit(1)


if __name__ == "__main__":
    main()
