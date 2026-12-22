#!/usr/bin/env python3
"""Direct independent oracle for dlm_v0.0608 native emitter model.

Re-parses maru emit-llvm.l and runtime maru-socket.ll from source and compares
every emitter, op set, residual count, pair attribution and multi-use record
against the native Maru Lisp output.  No expected counts are hardcoded.
"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NATIVE = ROOT / 'out/ir_emitter_model_run.txt'
EMIT_SRC = Path('/research/maru_v0.0019/src/maru/source/compiler/emit-llvm.l')
LL_SRC = Path('/research/maru_v0.0019/runtime/maru-socket.ll')
GRAPH = Path('/research/maru_v0.0019/out/compiler_lowering_graph.json')

KNOWN_OPS = ["ret","br","phi","icmp","add","sub","mul","sdiv","and","or","xor",
             "shl","ashr","load","store","getelementptr","alloca","trunc","zext",
             "sext","bitcast","ptrtoint","inttoptr","call","declare","define"]

# ---------------- Maru Lisp S-expression reader ----------------
class Sym(str):
    pass

class StrTok:
    __slots__ = ('val',)
    def __init__(self, val): self.val = val

def char_lit_end(s, i, n):
    j = i + 1
    if j >= n: return n
    d = s[j]
    if d == '\\':
        if j + 1 < n and s[j + 1] == 'x':
            k = j + 2
            while k < n and s[k] in '0123456789abcdefABCDEF': k += 1
            return k
        return j + 2 if j + 1 < n else n
    return j + 1

def tokenize(src):
    n = len(src); i = 0; out = []
    while i < n:
        c = src[i]
        if c in ' \t\r\n': i += 1
        elif c == ';':
            while i < n and src[i] != '\n': i += 1
        elif c in '()':
            out.append(c); i += 1
        elif c == '?':
            j = char_lit_end(src, i, n); out.append(src[i:j]); i = j
        elif c == '"':
            j = i + 1
            while j < n:
                if src[j] == '\\': j += 2
                elif src[j] == '"': break
                else: j += 1
            out.append(StrTok(src[i+1:j])); i = j + 1
        else:
            j = i
            while j < n and src[j] not in ' \t\r\n()";': j += 1
            out.append(src[i:j]); i = j
    return out

def parse_all(toks):
    pos = 0; n = len(toks)
    def parse_list():
        nonlocal pos
        out = []; done = False
        while pos < n and not done:
            t = toks[pos]; pos += 1
            if t == ')': done = True
            elif t == '(':
                out.append(parse_list())
            else:
                out.append(t)
        return out
    forms = []
    while pos < n:
        t = toks[pos]; pos += 1
        if t == '(':
            forms.append(parse_list())
    return forms

# ---------------- emitter extraction ----------------
def word_char(c):
    return c.isalnum() and ord(c) < 128 or c == '_'

def ops_in_str(s, acc):
    out = list(acc); i = 0; n = len(s)
    while i < n:
        if word_char(s[i]):
            j = i
            while j < n and word_char(s[j]): j += 1
            w = s[i:j]
            if w in KNOWN_OPS and w not in out: out.insert(0, w)
            i = j
        else: i += 1
    return out

def collect_strs(form, acc):
    if isinstance(form, StrTok): return [form.val] + acc
    if isinstance(form, list):
        out = acc
        for x in form: out = collect_strs(x, out)
        return out
    return acc

def collect_refs(form, bodies, acc):
    if not isinstance(form, list): return acc
    out = acc
    for e in form:
        if isinstance(e, str) and not isinstance(e, StrTok):
            if e in bodies: out = [e] + out
        elif isinstance(e, list):
            out = collect_refs(e, bodies, out)
    return out

def extract_emitters(path):
    forms = parse_all(tokenize(path.read_text()))
    bodies = {}
    for f in forms:
        if isinstance(f, list) and len(f) >= 2 and f[0] == 'define-function' and isinstance(f[1], str):
            bodies[f[1]] = f
    emitters = {}; emitter_list = []; forms_count = 0
    cmp_map = {}; arith_map = {}
    cmp_tmpl = []; arith_tmpl = []

    def ops_of_form(form, kind, extra, deep):
        strs = collect_strs(form, [])
        ops = []
        for s in strs: ops = ops_in_str(s, ops)
        if deep:
            # native resolves refs recursively, ops_in_str on each form's strings
            def deep_ops(fm, depth, acc):
                acc = list(acc)
                for s in collect_strs(fm, []):
                    acc = ops_in_str(s, acc)
                if depth < 4:
                    for r in collect_refs(fm, bodies, []):
                        acc = deep_ops(bodies[r], depth + 1, acc)
                return acc
            ops = deep_ops(form, 0, ops)
        if kind == 'cmp':
            if 'icmp' not in ops: ops.insert(0, 'icmp')
            for t in cmp_tmpl:
                if t not in ops: ops.insert(0, t)
        elif kind == 'arith':
            if extra not in ops: ops.insert(0, extra)
            if 'inttoptr' not in ops: ops.insert(0, 'inttoptr')
            for t in arith_tmpl:
                if t not in ops: ops.insert(0, t)
        return ops

    def arg_string(x):
        if isinstance(x, StrTok): return x.val
        if isinstance(x, str): return x
        return ''

    def add_emitter(name, kind, ops, extra):
        nonlocal forms_count
        if not isinstance(name, str) or isinstance(name, StrTok) or len(name) == 0 or name[0] == ',':
            return
        forms_count += 1
        if name not in emitters:
            rec = {'name': name, 'kind': kind, 'ops': sorted(set(ops)), 'extra': extra}
            emitters[name] = rec; emitter_list.append(rec)
        if kind == 'cmp' and extra not in cmp_map: cmp_map[extra] = name
        if kind == 'arith' and extra not in arith_map: arith_map[extra] = name

    def walk(form):
        nonlocal cmp_tmpl, arith_tmpl
        if not isinstance(form, list): return
        head = form[0] if form else None
        if isinstance(head, str) and not isinstance(head, StrTok):
            if head == 'define-instruction':
                nm = form[1] if len(form) > 1 else ''
                if isinstance(nm, str): add_emitter(nm, 'instr', ops_of_form(form[2:], 'instr', '', True), '')
            elif head == 'define-cmp-instruction':
                if len(form) > 2:
                    nm = arg_string(form[1]); cmpop = arg_string(form[2])
                    add_emitter(nm, 'cmp', ops_of_form(form, 'cmp', '', True), cmpop)
            elif head == 'define-arithmetic-instruction':
                if len(form) > 2:
                    nm = arg_string(form[1]); aop = arg_string(form[2])
                    add_emitter(nm, 'arith', ops_of_form(form, 'arith', aop, True), aop)
            elif head == 'define-form':
                nm = form[1] if len(form) > 1 and isinstance(form[1], str) else ''
                if nm == 'define-cmp-instruction':
                    cmp_tmpl = ops_of_form(form, 'instr', '', True)
                elif nm == 'define-arithmetic-instruction':
                    arith_tmpl = ops_of_form(form, 'instr', '', True)
        for x in form:
            if isinstance(x, list): walk(x)

    for f in forms: walk(f)
    return emitter_list, forms_count, cmp_map, arith_map

# ---------------- LLVM runtime scanner ----------------
def word_char_uro(c):
    return c.isalnum() or c in '_.$-'

def at_word_char(c):
    return word_char_uro(c) or c in '/<>?%!*~+'

_LABEL_OK = set('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_.$-')
def is_label_line(line):
    t = line.strip()
    if len(t) <= 1 or not t.endswith(':'): return False
    return all(ch in _LABEL_OK for ch in t[:-1])

def ll_tokenize(line):
    n = len(line); i = 0; out = []
    while i < n:
        c = line[i]
        if c in ' \t\r\n': i += 1; continue
        if c == '@' and i + 1 < n and line[i+1] == '"':
            j = i + 2
            while j < n and line[j] != '"': j += 1
            if j < n and j > i + 2:
                out.append(line[i:j+1]); i = j + 1; continue
            i += 1; continue
        if c == '%' and i + 1 < n and line[i+1] == '"':
            j = i + 2
            while j < n and line[j] != '"': j += 1
            if j < n and j > i + 2:
                end = j + 1
                while end < n and line[end] == '*': end += 1
                out.append(line[i:end]); i = end; continue
            i += 1; continue
        if c == '"':
            j = i + 1
            while j < n and line[j] != '"': j += 1
            end = j + 1 if j < n else n
            out.append(line[i:end]); i = end; continue
        if c == '%':
            j = i + 1
            while j < n and word_char_uro(line[j]): j += 1
            if j > i + 1:
                out.append(line[i:j]); i = j; continue
            i += 1; continue
        if c == '@':
            j = i + 1
            while j < n and at_word_char(line[j]): j += 1
            if j > i + 1:
                out.append(line[i:j]); i = j; continue
            i += 1; continue
        if word_char_uro(c):
            j = i + 1
            while j < n and word_char_uro(line[j]): j += 1
            out.append(line[i:j]); i = j; continue
        if c in '[](),=*':
            out.append(c); i += 1; continue
        i += 1
    return out

def is_reg(s):
    return isinstance(s, str) and len(s) > 0 and s[0] == '%'

def is_int_lit(s):
    if not isinstance(s, str) or len(s) == 0: return False
    if s[0].isdigit(): return True
    return s[0] == '-' and len(s) > 1 and s[1].isdigit()

def nth(lst, i):
    return lst[i] if i < len(lst) else None

def classify_use(toks, line):
    n = len(toks)
    if n >= 4 and nth(toks, 2) == 'icmp':
        return cmp_map_lookup(nth(toks, 3))
    if n > 2 and nth(toks, 0) == 'store' and nth(toks, 1) == 'i8':
        return 'STORE-I8'
    if n >= 3:
        op = nth(toks, 2)
        if op == 'sub' and 'sub nsw %word 0,' in line: return 'NEG'
        return arith_map_lookup(op)
    return 'UNKNOWN'

cmp_map_lookup = lambda x: 'UNKNOWN'
arith_map_lookup = lambda x: 'UNKNOWN'

def scan_ll(path, cmp_map, arith_map, mult_recs):
    global cmp_map_lookup, arith_map_lookup
    cmp_map_lookup = lambda x: cmp_map.get(x, 'UNKNOWN')
    arith_map_lookup = lambda x: arith_map.get(x, 'UNKNOWN')
    lines = path.read_text().split('\n')
    stats = dict(functions=0, dead_lit=0, dead_all=0, word_const=0, word_reg=0,
                 i1=0, i8=0, same_i8=0, roundtrip_total=0, bitcast=0,
                 indirect=0, unknown=0, multi_use=0)
    pairs = {}

    def fn_name(line):
        idx = line.find('@')
        if idx < 0: return ''
        j = idx + 1
        while j < len(line) and line[j] not in '( \t': j += 1
        name = line[idx+1:j]
        if len(name) > 1 and name[0] == '"' and name[-1] == '"':
            name = name[1:-1]
        return name

    def scan_function(fn, body):
        stats['functions'] += 1
        parsed = []
        cnt = {}
        defs = {}
        intops = []
        defs_list = []
        for line in body:
            toks = ll_tokenize(line)
            parsed.append((line, toks))
            for t in toks:
                if is_reg(t): cnt[t] = cnt.get(t, 0) + 1
            if len(toks) >= 3 and is_reg(toks[0]) and toks[1] == '=':
                defs_list.append((toks[0], line, toks))
                defs.setdefault(toks[0], (line, toks))
            if (len(toks) >= 7 and is_reg(toks[0]) and toks[1] == '=' and
                toks[2] == 'inttoptr' and toks[6] == '%oop'):
                intops.append((toks[0], len(parsed)-1, toks[3], toks[4], line))
            if 'bitcast %oop' in line and 'to %"<target-function>"*' in line:
                stats['bitcast'] += 1
            if 'call %oop %' in line and 'call %oop @' not in line:
                stats['indirect'] += 1
        intops_rev = list(reversed(intops))
        def find_inttop(lhs):
            for rec in intops_rev:
                if rec[0] == lhs: return rec
            return None
        def find_def(reg):
            return defs.get(reg)
        def token_in(tok, toks):
            return tok in toks
        def producer_of(intop):
            ty, val, line = intop[2], intop[3], intop[4]
            if ty == 'i1':
                d = find_def(val)
                if d is None: return 'UNKNOWN'
                dt = d[1]
                if len(dt) >= 5 and dt[2] == 'icmp':
                    return cmp_map_lookup(dt[3])
                return 'UNKNOWN'
            if ty == 'i8': return 'LOAD-I8'
            if ty == '%word':
                d = find_def(val)
                if d is None: return 'UNKNOWN'
                dl, dt = d
                if len(dt) >= 3 and dt[2] == 'call': return 'INTTOPTR'
                if len(dt) >= 4 and dt[2] == 'zext' and dt[3] == 'i1': return 'LOGIC-NOT'
                if 'sub nsw %word 0,' in dl: return 'NEG'
                if len(dt) >= 3:
                    a = arith_map_lookup(dt[2])
                    if a != 'UNKNOWN': return a
                return 'UNKNOWN'
            return 'UNKNOWN'
        for line, toks in parsed:
            if (len(toks) >= 7 and is_reg(toks[0]) and toks[1] == '=' and
                toks[2] == 'inttoptr' and toks[6] == '%oop' and cnt.get(toks[0], 0) == 1):
                stats['dead_all'] += 1
                if toks[3] == '%word' and is_int_lit(nth(toks, 4)):
                    stats['dead_lit'] += 1
        for pi, (line, toks) in enumerate(parsed):
            if (len(toks) >= 7 and is_reg(toks[0]) and toks[1] == '=' and
                toks[2] == 'ptrtoint' and toks[3] == '%oop' and toks[5] == 'to'):
                res, arg, dst = toks[0], toks[4], toks[6]
                ii = find_inttop(arg)
                if ii is None: continue
                ity, ival = ii[2], ii[3]
                prod = producer_of(ii)
                uses = []
                for nline, ntoks in parsed[pi+1:]:
                    if token_in(res, ntoks):
                        uses.append(classify_use(ntoks, nline))
                consu = uses[0] if uses else 'UNKNOWN'
                if ity == 'i1': cls = 'i1'
                elif ity == 'i8': cls = 'same_i8' if dst == 'i8' else 'i8'
                elif ity == '%word' and is_int_lit(ival): cls = 'word_const'
                elif ity == '%word': cls = 'word_reg'
                else: cls = 'other'
                stats['roundtrip_total'] += 1
                if cls in ('word_const','word_reg','i1','same_i8','i8'):
                    stats[cls] += 1
                if len(uses) > 1:
                    stats['multi_use'] += 1
                    mult_recs.append((cls, prod, res, len(uses)))
                if prod == 'UNKNOWN' or consu == 'UNKNOWN':
                    stats['unknown'] += 1
                key = f'{cls}|{prod}->{consu}'
                pairs[key] = pairs.get(key, 0) + 1

    fn = ''; body = []
    for line in lines:
        if line.startswith('define '):
            fn = fn_name(line); body = []
        elif line.startswith('}'):
            if fn != '':
                scan_function(fn, body); fn = ''; body = []
        elif fn != '' and len(line) > 0 and (line[0] in ' \t' or is_label_line(line)):
            body.append(line)
    return stats, pairs

# ---------------- native output ----------------
def parse_native():
    text = NATIVE.read_text()
    emitters = {}; prov = {}; summary = {}; graph = {}
    mult = []
    for line in text.splitlines():
        m = re.match(r'@@EMITTER \(emitter name (\S+) kind (\S+) ops (\S*) extra (\S*)\)@@', line)
        if m:
            emitters[m.group(1)] = {'name': m.group(1), 'kind': m.group(2),
                                    'ops': sorted(x for x in m.group(3).split(',') if x),
                                    'extra': m.group(4)}
            continue
        m = re.match(r'@@EMITTER-GRAPH \((.*)\)@@', line)
        if m:
            toks = m.group(1).split()[1:]
            for i in range(0, len(toks) - 1, 2):
                graph[toks[i]] = int(toks[i+1])
            continue
        m = re.match(r'@@EMITTER-PROV \(emprov (\S+) (\d+)\)@@', line)
        if m: prov[m.group(1)] = int(m.group(2)); continue
        m = re.match(r'@@EMITTER-MULTI \(emmulti (\S+) (\S+) (\S+) (\d+)\)@@', line)
        if m: mult.append((m.group(1), m.group(2), m.group(3), int(m.group(4)))); continue
        m = re.match(r'@@EMITTER-PROVSUM \((.*)\)@@', line)
        if m:
            toks = m.group(1).split()[1:]
            for i in range(0, len(toks), 2):
                summary[toks[i]] = int(toks[i+1])
    return emitters, prov, summary, graph, mult

def main():
    latin = extract_emitters(EMIT_SRC)
    oemitters, oforms, cmp_map, arith_map = latin
    oem = {e['name']: e for e in oemitters}
    mult_oracle = []
    ostats, opairs = scan_ll(LL_SRC, cmp_map, arith_map, mult_oracle)
    nemitters, nprov, nsummary, ngraph, nmult = parse_native()

    em_diff = {
        'name_only_native': sorted(set(nemitters) - set(oem)),
        'name_only_oracle': sorted(set(oem) - set(nemitters)),
        'ops_mismatch': sorted(k for k in set(nemitters) & set(oem)
                               if nemitters[k]['ops'] != oem[k]['ops']
                               or nemitters[k]['kind'] != oem[k]['kind']
                               or nemitters[k]['extra'] != oem[k]['extra']),
    }
    summary_match = all(nsummary.get(k) == v for k, v in ostats.items())
    pair_match = nprov == opairs
    multi_match = sorted(nmult) == sorted(mult_oracle)
    graph_match = (ngraph.get('unique') == len(oemitters) and
                   ngraph.get('forms') == oforms and
                   ngraph.get('dups') == oforms - len(oemitters))

    # compare with old python lowering graph names (informational diff, no hardcode)
    graph_diff = None
    if GRAPH.exists():
        gem = json.loads(GRAPH.read_text())
        gnames = {e['name'] for e in gem['emitters']}
        nnames = set(oem)
        graph_diff = {
            'native_count': len(oem), 'graph_count': len(gnames),
            'common': len(nnames & gnames),
            'native_only': sorted(nnames - gnames),
            'graph_only': sorted(gnames - nnames),
        }

    ptrtoint_emitters = sorted(k for k, v in oem.items() if 'ptrtoint' in v['ops'])
    checks = {
        'emitter_sets_match': not em_diff['name_only_native'] and not em_diff['name_only_oracle'],
        'emitter_ops_match': not em_diff['ops_mismatch'],
        'graph_shape_match': graph_match,
        'summary_match': summary_match,
        'pairs_match': pair_match,
        'multi_use_match': multi_match,
        'ptrtoint_restored': len(ptrtoint_emitters) >= 2,
        'no_unknown': nsummary.get('unknown') == 0,
    }
    ok = all(checks.values())
    out = {
        'oracle_emitters': oemitters, 'oracle_forms': oforms,
        'native_emitters': nemitters, 'emitter_diff': em_diff,
        'oracle_summary': ostats, 'native_summary': nsummary,
        'oracle_pairs': opairs, 'native_pairs': nprov,
        'oracle_multi': mult_oracle, 'native_multi': nmult,
        'ptrtoint_emitters': ptrtoint_emitters,
        'graph_diff_vs_legacy': graph_diff,
        'checks': checks, 'pass': ok,
        'prereg_miss': [k for k, v in checks.items() if not v],
    }
    (ROOT / 'out/emitter_model_audit.json').write_text(json.dumps(out, indent=2))

    print('ORACLE-EMITTERS', len(oemitters), 'forms', oforms,
          'ptrtoint', len(ptrtoint_emitters), 'mismatch', len(em_diff['ops_mismatch']))
    print('ORACLE-SUMMARY', json.dumps(ostats, sort_keys=True))
    print('NATIVE-SUMMARY', json.dumps(nsummary, sort_keys=True))
    print('ORACLE-PAIRS-MATCH', pair_match, 'count', sum(opairs.values()))
    print('ORACLE-MULTI-MATCH', multi_match, 'count', len(mult_oracle))
    if graph_diff:
        print('LEGACY-GRAPH-DIFF native=%d graph=%d common=%d native_only=%s graph_only=%s' % (
            graph_diff['native_count'], graph_diff['graph_count'], graph_diff['common'],
            graph_diff['native_only'], graph_diff['graph_only']))
    if out['prereg_miss']:
        print('PREREG-MISS', ','.join(out['prereg_miss']))
    print('G-EMITTER-ORACLE', 'PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__ == '__main__': main()
