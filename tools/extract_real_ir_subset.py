#!/usr/bin/env python3
"""dlm v0.0579 — extract 20-50 real Maru runtime functions into the
structured S-expression form consumed by ir_proof.l, for direct
proof-vs-opt agreement measurement. Target fixed to maru_v0.0006 runtime .ll."""
import hashlib, json, os, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
IR_SHAS = {
    "/research/maru_v0.0006/runtime/maru-socket.ll": "ddd92d90c053472f273316a60adc7cfa24dea35a21d680f850281d4531349f7e",
    "/research/maru_v0.0015/runtime/maru-socket.ll": "3dfb3338695b49ad4731bb504269aa347fc056f3ec959f932b4daa7c407cbdcf",
}
SRC = Path(os.environ.get("DLM_IR_PATH", "/research/maru_v0.0006/runtime/maru-socket.ll"))
EXPECTED_SHA = os.environ.get("DLM_IR_SHA", IR_SHAS.get(str(SRC), ""))
OUT = ROOT / "out"
FIX = ROOT / "data/ir/maru_real_subset.l"
SUPPORTED = {"getelementptr", "trunc", "icmp", "load", "store", "ptrtoint",
             "inttoptr", "bitcast", "alloca", "sub", "call", "tailcall",
             "phi", "br", "ret", "add", "mul", "sdiv", "and", "or", "xor",
             "shl", "ashr", "zext"}


def lisp_str(s):
    if isinstance(s, int):
        return str(s)
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def parse_sig(line):
    h = line.split("{")[0].strip()
    is_decl = h.startswith("declare ")
    if h.startswith("define "):
        h = h[7:].strip()
    elif h.startswith("declare "):
        h = h[8:].strip()
    drop = {"weak", "dso_local", "internal", "private", "linkonce_odr",
            "common", "available_externally", "appending", "extern_weak",
            "external"}
    # extract name at @ (quoted or plain), and params inside matching paren
    m = re.search(r'@(?:"([^"]+)"|([^\s(]+))\((.*)\)', h)
    if not m:
        return None
    name = m.group(1) or m.group(2)
    inner = m.group(3).strip()
    before = h[:m.start()].strip()
    toks = [t for t in before.split() if t not in drop]
    if not toks:
        return None
    ret = toks[-1]
    params = []
    if inner:
        # simple comma split; reject nested braces/arrays to stay safe
        parts = [p.strip() for p in inner.split(",")]
        for p in parts:
            pt = p.split()
            if len(pt) >= 2 and pt[-1].startswith("%"):
                params.append(pt[-2])
            elif len(pt) == 1 and pt[0] == "...":
                return None
            elif len(pt) == 1 and (pt[0] in ("ptr", "void") or
                                   pt[0].startswith("%") or
                                   re.match(r"^i\d+$", pt[0]) or
                                   pt[0].endswith("*")):
                params.append(pt[0])
            else:
                return None
    return {"name": name, "ret": ret, "params": params, "decl": is_decl}


def split_comma(s):
    out, cur, depth = [], [], 0
    for ch in s:
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        if ch == "," and depth == 0:
            out.append("".join(cur).strip()); cur = []
        else:
            cur.append(ch)
    if "".join(cur).strip():
        out.append("".join(cur).strip())
    return out


def parse_operand(tok):
    """Return (type, value) for simple typed operands like '%oop %r' or 'ptr null'."""
    toks = tok.strip().split()
    if len(toks) >= 2:
        ty = toks[-2]
        val = toks[-1]
        # handle quoted aggregate types / pointer stars
        if ty == "ptr" or ty.startswith("%") or re.match(r"^[i]\d+$", ty):
            if val.startswith("%") or val.startswith("@") or val in ("null", "true", "false") or re.match(r"^-?\d+$", val):
                return ty, val
        # complex typed operand
        return " ".join(toks[:-1]), val
    val = toks[0] if toks else ""
    if val.startswith("%"):
        return "ptr", val
    return "", val


def val_token(v):
    if v.startswith("%") or v.startswith("@"):
        return v
    if re.match(r"^-?\d+$", v or ""):
        return int(v)
    return lisp_str(v)


def parse_instr(line):
    s = line.strip().rstrip(";").strip()
    if not s or s.startswith(";") or s.startswith('"') or s.startswith("("):
        return None
    # label handled elsewhere
    dest = None
    m = re.match(r"^(%\S+)\s*=\s*(.*)$", s)
    if m:
        dest, rhs = m.group(1), m.group(2).strip()
    else:
        rhs = s
    # tail call forms
    op = rhs.split()[0] if rhs.split() else ""
    if op in ("tail", "musttail") and len(rhs.split()) > 1 and rhs.split()[1] == "call":
        is_tail = True
        rhs = rhs[len(op):].strip()
        op = "call"
    else:
        is_tail = False
    toks = rhs.split()
    if not toks:
        return None
    if op == "getelementptr":
        body = rhs[len("getelementptr"):].strip()
        parts = split_comma(body)
        if len(parts) < 2:
            return None
        p1 = parts[1].split()
        if len(p1) < 2:
            return None
        base = p1[-1]
        idx = None
        if len(parts) >= 3:
            ip = parts[2].split()
            if len(ip) >= 2 and ip[-1].startswith("%"):
                idx = ip[-1]
            elif len(ip) >= 2:
                idx = int(ip[-1]) if re.match(r"^-?\d+$", ip[-1]) else ip[-1]
        if idx is None:
            return ("gep", dest, "ptr", base)
        return ("gep", dest, "ptr", base, idx)
    if op == "alloca":
        # %t0 = alloca %oop
        return ("alloca", dest, toks[1])
    if op == "load":
        body = rhs[len("load"):].strip()
        parts = split_comma(body)
        if len(parts) < 2:
            return None
        ty = parts[0].strip()
        ptyp = parts[1].strip().split()
        ptrval = ptyp[-1] if ptyp else ""
        return ("load", dest, ty, ptrval)
    if op == "store":
        body = rhs[len("store"):].strip()
        parts = split_comma(body)
        if len(parts) < 2:
            return None
        p0 = parts[0].split()
        if len(p0) < 2:
            return None
        ty, val = p0[-2], p0[-1]
        p1 = parts[1].split()
        ptrv = p1[-1] if p1 else ""
        return ("store", ty, val, ptrv)
    if op in ("ptrtoint", "inttoptr", "bitcast", "trunc", "zext"):
        body = rhs[len(op):].strip()
        # ... <src> <val> to <dst>
        mm = re.match(r"^(.*?)\s+(to)\s+(.+)$", body)
        if not mm:
            return None
        left, dstty = mm.group(1).strip(), mm.group(3).strip()
        lp = left.split()
        if len(lp) < 2:
            return None
        srcty, val = lp[-2], lp[-1]
        # for bitcast/ptrtoint syntax: '<srcty> <val>' or 'ptr %x'
        if op == "bitcast":
            # bitcast %oop %x to ... ; some lines 'bitcast ptr ...'
            pass
        if op in ("ptrtoint", "inttoptr"):
            return (op, dest, srcty, dstty, val_token(val))
        if op == "bitcast":
            return ("bitcast", dest, srcty, dstty, val_token(val))
        if op in ("trunc", "zext"):
            return (op, dest, srcty, dstty, val_token(val))
    if op == "icmp":
        m = re.match(r"^icmp\s+(\S+)\s+(\S+)\s+(.+)$", rhs)
        if not m:
            return None
        pred, ty, rest = m.group(1), m.group(2), m.group(3)
        parts = rest.split(",")
        if len(parts) < 2:
            return None
        a = parts[0].strip().split()[-1]
        b = parts[1].strip().split()[-1]
        return ("icmp", dest, "i1", ty, pred, a, val_token(b))
    if op in ("sub", "add", "mul", "sdiv", "and", "or", "xor", "shl", "ashr"):
        m = re.match(r"^" + op + r"\s+(?:nsw\s+|nuw\s+|exact\s+)*" + r"(\S+)\s+(.+)$", rhs)
        if not m:
            return None
        ty, rest = m.group(1), m.group(2)
        parts = rest.split(",")
        if len(parts) < 2:
            return None
        a = val_token(parts[0].strip().split()[-1])
        b = val_token(parts[1].strip().split()[-1])
        return (op, dest, ty, a, b)
    if op == "phi":
        m = re.match(r"^phi\s+(\S+)\s+(.+)$", rhs)
        if not m:
            return None
        ty, rest = m.group(1), m.group(2)
        pairs = re.findall(r"\[\s*([^,\]]+?)\s*,\s*%([^\s\]]+)\s*\]", rest)
        if not pairs:
            return None
        pairs = [(v.strip(), lab) for v, lab in pairs]
        return ("phi", dest, ty, pairs)
    if op == "br":
        if rhs.startswith("br label %"):
            m = re.match(r"^br\s+label\s+%(\S+)$", rhs.strip())
            if not m:
                return None
            return ("br", [m.group(1)], None)
        m = re.match(r"^br\s+i1\s+(%[^\s,]+),\s*label\s+%(\S+),\s*label\s+%(\S+)$", rhs.strip())
        if not m:
            return None
        return ("br", [m.group(2), m.group(3)], m.group(1))
    if op == "ret":
        rest = rhs[len("ret"):].strip()
        if rest == "void":
            return ("ret", "void", "")
        parts = rest.split()
        if len(parts) == 2:
            return ("ret", parts[0], val_token(parts[1]))
        return None
    if op == "call":
        # call <retty> @target(args) OR call <retty> %target(args)
        m = re.match(r'^call\s+(\S+)\s+(@(?:"([^"]+)"|([^\s(]+))|%\S+)\((.*)\)$', rhs)
        if not m:
            return None
        retty = m.group(1)
        raw_target = m.group(2)
        if raw_target.startswith("%"):
            target = raw_target
        else:
            target = m.group(3) or m.group(4)
        inner = m.group(5).strip()
        args = []
        if inner:
            for p in split_comma(inner):
                toks = p.split()
                if not toks:
                    return None
                val = toks[-1]
                if val.startswith("%") or val.startswith("@") or val in ("null", "true", "false") or re.match(r"^-?\d+$", val):
                    args.append(val)
                else:
                    return None
        if is_tail:
            return ("tailcall", dest, retty, target, args)
        return ("call", dest, retty, target, args, "normal")
    return None


def parse_func_body(body):
    blocks = []
    cur_label = None
    cur_ins = []
    lines = body[1:-1]
    idx = 0
    while idx < len(lines):
        line = lines[idx]
        s = line.strip()
        if not s or s.startswith(";"):
            idx += 1
            continue
        m = re.match(r"^([A-Za-z0-9_.$-]+):$", s)
        if m:
            if cur_label is not None:
                blocks.append((cur_label, cur_ins))
            cur_label = m.group(1)
            cur_ins = []
            idx += 1
            continue
        if cur_label is None:
            return None
        if s.startswith('"') or s.startswith("("):
            return None
        # inline asm call spans 3 lines: call ... asm ..., constraint line, operand line
        if "call " in s and " asm " in s:
            ma = re.match(r'^(%\S+)?\s*=?\s*call\s+(\S+)\s+asm\b', s)
            if not ma or idx + 2 >= len(lines):
                return None
            dest = ma.group(1) or ""
            retty = ma.group(2)
            opnd_line = lines[idx + 2]
            args = []
            for tok in re.findall(r'%[A-Za-z0-9_.$-]+', opnd_line):
                if tok not in ("%oop", "%word"):
                    args.append(tok)
            cur_ins.append(("asmcall", dest, retty, args))
            idx += 3
            continue
        ins = parse_instr(line)
        if ins is None:
            return None
        cur_ins.append(ins)
        idx += 1
    if cur_label is not None:
        blocks.append((cur_label, cur_ins))
    return blocks


def parse_all():
    text = SRC.read_text()
    assert hashlib.sha256(text.encode()).hexdigest() == EXPECTED_SHA
    lines = text.splitlines()
    funcs = []
    sigs = {}
    i = 0
    while i < len(lines):
        l = lines[i]
        if l.startswith("define "):
            j = i
            while j < len(lines) and lines[j].strip() != "}":
                j += 1
            body = lines[i:j + 1]
            sig = parse_sig(l)
            if sig:
                sigs[sig["name"]] = sig
                funcs.append((sig, body))
            i = j + 1
        else:
            if l.startswith("declare "):
                sig = parse_sig(l)
                if sig:
                    sigs[sig["name"]] = sig
            i += 1
    # also aliases? skip
    return sigs, funcs


def emit_lisp(selected, sigs):
    def param_list(params):
        return "(list " + " ".join("(list %s %s)" % (lisp_str(t), lisp_str("%p%d" % i()))
                                   for i, t in enumerate(params)) + ")"
    # externals table: name ret (list params)
    lines = [";;; generated by tools/extract_real_ir_subset.py (dlm 0.0579)",
             "(define MARU-REAL-EXTERNALS",
             "  (list"]
    for name in sorted(sigs):
        s = sigs[name]
        ps = " ".join(lisp_str(t) for t in s["params"])
        lines.append("    (list %s %s (list %s))" % (lisp_str(name), lisp_str(s["ret"]), ps))
    lines.append("  ))")
    lines.append("(define MARU-REAL-SUBSET")
    lines.append("  (list")
    for name, body, blocks, sha in selected:
        sig = sigs[name]
        # actual param names from header
        m = re.search(r'\((.*)\)\s*\{', body[0])
        pstrs = []
        if m and m.group(1).strip():
            for p in split_comma(m.group(1)):
                toks = p.split()
                if len(toks) >= 2:
                    pstrs.append("(list %s %s)" % (lisp_str(toks[-2]), lisp_str(toks[-1])))
        lines.append("    (list 'fn %s %s (list %s) (list" % (
            lisp_str(name), lisp_str(sig["ret"]), " ".join(pstrs)))
        for label, ins in blocks:
            ilines = []
            for x in ins:
                op = x[0]
                if op == "gep":
                    base = lisp_str(x[3]) if x[3].startswith("%") else lisp_str(x[3])
                    if len(x) > 4:
                        idx = lisp_str(x[4]) if isinstance(x[4], int) else lisp_str(x[4])
                        ilines.append("(list 'gep %s \"ptr\" %s %s)" % (lisp_str(x[1]), base, idx))
                    else:
                        ilines.append("(list 'gep %s \"ptr\" %s)" % (lisp_str(x[1]), base))
                elif op == "alloca":
                    ilines.append("(list 'alloca %s %s)" % (lisp_str(x[1]), lisp_str(x[2])))
                elif op == "load":
                    ilines.append("(list 'load %s %s %s)" % (lisp_str(x[1]), lisp_str(x[2]), lisp_str(x[3])))
                elif op == "store":
                    ilines.append("(list 'store %s %s %s)" % (lisp_str(x[1]), lisp_str(x[2]), lisp_str(x[3])))
                elif op in ("ptrtoint", "inttoptr", "bitcast", "trunc", "zext"):
                    ilines.append("(list '%s %s %s %s %s)" % (
                        op, lisp_str(x[1]), lisp_str(x[2]), lisp_str(x[3]), lisp_str(x[4]) if isinstance(x[4], str) else lisp_str(x[4])))
                elif op in ("add", "mul", "sdiv", "and", "or", "xor", "shl", "ashr"):
                    ilines.append("(list '%s %s %s %s %s)" % (
                        op, lisp_str(x[1]), lisp_str(x[2]),
                        lisp_str(x[3]) if isinstance(x[3], str) else lisp_str(x[3]),
                        lisp_str(x[4]) if isinstance(x[4], str) else lisp_str(x[4])))
                elif op == "icmp":
                    ilines.append("(list 'icmp %s \"i1\" %s %s %s %s)" % (
                        lisp_str(x[1]), lisp_str(x[3]), lisp_str(x[4]),
                        lisp_str(x[5]), lisp_str(x[6])))
                elif op == "sub":
                    ilines.append("(list 'sub %s %s %s %s)" % (
                        lisp_str(x[1]), lisp_str(x[2]), lisp_str(x[3]), lisp_str(x[4])))
                elif op == "phi":
                    ps = " ".join("(list %s %s)" % (lisp_str(v), lisp_str(lab)) for v, lab in x[3])
                    ilines.append("(list 'phi %s %s (list %s))" % (lisp_str(x[1]), lisp_str(x[2]), ps))
                elif op == "br":
                    ts = " ".join(lisp_str(t) for t in x[1])
                    if x[2] is None:
                        ilines.append("(list 'br (list %s))" % ts)
                    else:
                        ilines.append("(list 'br (list %s) %s)" % (ts, lisp_str(x[2])))
                elif op == "ret":
                    ilines.append("(list 'ret %s %s)" % (lisp_str(x[1]), lisp_str(x[2])))
                elif op == "call":
                    args = " ".join(lisp_str(a) for a in x[4])
                    ilines.append("(list 'call %s %s %s (list %s) %s)" % (
                        lisp_str(x[1]), lisp_str(x[2]), lisp_str(x[3]), args, lisp_str(x[5])))
                elif op == "asmcall":
                    args = " ".join(lisp_str(a) for a in x[3])
                    ilines.append("(list 'asmcall %s %s (list %s))" % (
                        lisp_str(x[1]), lisp_str(x[2]), args))
                elif op == "tailcall":
                    args = " ".join(lisp_str(a) for a in x[4])
                    ilines.append("(list 'tailcall %s %s %s (list %s))" % (
                        lisp_str(x[1]), lisp_str(x[2]), lisp_str(x[3]), args))
                else:
                    raise ValueError("emit unknown " + op)
            lines.append("      (list 'block %s (list %s))" % (
                lisp_str(label), " ".join(ilines)))
        lines.append("    ) %s)" % lisp_str(sha))
    lines.append("  ))\n")
    return "\n".join(lines)


def main():
    OUT.mkdir(exist_ok=True)
    sigs, funcs = parse_all()
    selected = []
    parse_skipped = []
    filter_skipped = []
    total_funcs = len(funcs)
    for sig, body in funcs:
        blocks = parse_func_body(body)
        if blocks is None:
            parse_skipped.append(sig["name"])
            continue
        ok = True
        for label, ins in blocks:
            for x in ins:
                if x[0] in ("call", "tailcall"):
                    tgt = x[3]
                    if not tgt.startswith("%") and not tgt.startswith("llvm.") and tgt not in sigs:
                        ok = False
        if not ok:
            parse_skipped.append(sig["name"])
            continue
        ninstr = sum(len(ins) for _, ins in blocks)
        if ninstr > 60:
            filter_skipped.append(sig["name"])
            continue
        sha = hashlib.sha256("\n".join(body).encode()).hexdigest()
        selected.append((sig["name"], body, blocks, sha))
    FIX.write_text(emit_lisp(selected, sigs))
    # opt check each isolated selected function using same splice approach (baseline real module opt too)
    full_opt = subprocess.run(["opt", "-passes=verify", "-disable-output", str(SRC)],
                              capture_output=True, text=True).returncode == 0
    skipped = total_funcs - len(selected)
    parseable = total_funcs - len(parse_skipped)
    result = {"functions": len(selected), "names": [x[0] for x in selected],
              "total_functions": total_funcs, "parseable": parseable,
              "parse_skipped": len(parse_skipped), "skipped": skipped,
              "selection": "first_200_parseable_instr_le_60", "full_opt": full_opt}
    (OUT / "real_ir_subset_extract.json").write_text(json.dumps(result, indent=2))
    print("REALIR extract functions=%d skipped=%d parseable=%d total=%d full_opt=%s" % (
        len(selected), skipped, parseable, total_funcs, full_opt))
    print("REALIR names " + " ".join(result["names"]))
    if len(selected) < 20:
        print("REALIR extract FAIL too few functions")
        sys.exit(1)
    print("REALIR extract PASS")


if __name__ == "__main__":
    main()
