#!/usr/bin/env python3
"""Independent oracle for dlm_v0.0609 non-circular CEGIS.

Re-derives all instances from maru_v0.0019 runtime .ll, re-evaluates the
actual rewritten modules with `opt -passes=verify`, checks the negative-control
retraction path, label/same_block measurements, premise coverage, refinement
counterexamples and synthetic rejection counts against native Maru output.
"""
import json, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import compare_emitter_graph as C

LL = C.LL_SRC
NATIVE = ROOT / 'out/ir_emitter_cegis_run.txt'
OUT = ROOT / 'out/emitter_cegis_audit.json'

_LABEL_OK = set('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_.$-')
def is_label_line(line):
    t = line.strip()
    if len(t) <= 1 or not t.endswith(':'): return False
    return all(ch in _LABEL_OK for ch in t[:-1])

def wide_class(toks, line):
    n = len(toks)
    if n >= 3 and toks[1] == '=': h = toks[2]
    elif n >= 1: h = toks[0]
    else: h = ''
    if h == 'ret': return 'RET'
    if h == 'phi': return 'PHI'
    if h in ('call', 'tail'): return 'CALL'
    if h == 'br': return 'BR'
    if h == 'store': return 'STORE'
    if h == 'load': return 'LOAD'
    return C.classify_use(toks, line)

# ---------------- module scan preserving full line indices ----------------
def scan_module(path, cmp_map, arith_map):
    C.cmp_map_lookup = lambda x: cmp_map.get(x, 'UNKNOWN')
    C.arith_map_lookup = lambda x: arith_map.get(x, 'UNKNOWN')
    lines = path.read_text().split('\n')
    funcs = []; lit = []; pairs = []
    labels_seen = 0
    i = 0; fnid = 0
    while i < len(lines):
        line = lines[i]
        if line.startswith('define '):
            fnid += 1; start = i; hdr = line; i += 1
            body_idx = []; body_lines = []; body_toks = []
            while i < len(lines) and not lines[i].startswith('}'):
                l2 = lines[i]
                if len(l2) > 0 and (l2[0] in ' \t' or is_label_line(l2)):
                    if is_label_line(l2): labels_seen += 1
                    body_idx.append(i)
                    body_lines.append(l2)
                    body_toks.append(C.ll_tokenize(l2))
                i += 1
            end = i
            cnt = {}
            for t in body_toks:
                for x in t:
                    if C.is_reg(x): cnt[x] = cnt.get(x, 0) + 1
            intops = {}; defs = {}
            for bi, (l2, t) in enumerate(zip(body_lines, body_toks)):
                if len(t) >= 3 and C.is_reg(t[0]) and t[1] == '=':
                    defs.setdefault(t[0], (bi, t))
                if (len(t) >= 7 and C.is_reg(t[0]) and t[1] == '=' and
                    t[2] == 'inttoptr' and t[6] == '%oop'):
                    intops.setdefault(t[0], (bi, t[3], t[4], l2))
                    if t[3] == '%word' and C.is_int_lit(t[4]):
                        r = t[0]; li = bi; uses = cnt.get(r, 0) - 1
                        cons = 'NONE'
                        ulist = []
                        for ui, (l3, t3) in enumerate(zip(body_lines, body_toks)):
                            if ui != li and r in t3:
                                ulist.append(ui)
                                if cons == 'NONE':
                                    cons = wide_class(t3, l3)
                        lit.append({'kind': 'LIT', 'prod': 'LITERAL',
                                    'uses': str(uses), 'cons': cons,
                                    'fid': fnid, 'li': li, 'fline': body_idx[li],
                                    'reg': r, 'ulist': ulist})
            for bi, (l2, t) in enumerate(zip(body_lines, body_toks)):
                if (len(t) >= 7 and C.is_reg(t[0]) and t[1] == '=' and
                    t[2] == 'ptrtoint' and t[3] == '%oop' and t[5] == 'to'):
                    res, arg, dst = t[0], t[4], t[6]
                    ii = intops.get(arg)
                    if ii is None: continue
                    ipi, ity, ival, il = ii
                    uses = [wide_class(t2, l2b) for bi2, (l2b, t2) in enumerate(zip(body_lines, body_toks))
                            if bi2 != bi and res in t2]
                    consu = uses[0] if uses else 'UNKNOWN'
                    if ity == 'i1': cls = 'i1'
                    elif ity == 'i8': cls = 'same_i8' if dst == 'i8' else 'i8'
                    elif ity == '%word' and C.is_int_lit(ival): cls = 'word_const'
                    elif ity == '%word': cls = 'word_reg'
                    else: cls = 'other'
                    between = body_lines[ipi+1:bi]
                    same_block = 0 if any(is_label_line(x) for x in between) else 1
                    pairs.append({'kind': cls, 'prod': 'TBD', 'cons': consu,
                                  'itype': ity, 'dsttype': dst,
                                  'width_ok': '1' if ity == dst else '0',
                                  'small': '1' if ity in ('i1','i8') else '0',
                                  'same_block': str(same_block),
                                  'oop_uses': str(cnt.get(arg, 0)),
                                  'fid': fnid, 'iiidx': ipi, 'pidx': bi,
                                  'fline_i': body_idx[ipi], 'fline_p': body_idx[bi],
                                  'res': res, 'arg': arg, 'ival': ival})
            funcs.append({'fid': fnid, 'hdr': hdr, 'start': start, 'end': end,
                          'body_lines': body_lines, 'body_toks': body_toks,
                          'body_idx': body_idx})
            i = end + 1; continue
        i += 1
    # producer attribution for pairs (for feature completeness only)
    # attach funcs to records
    fmap = {f['fid']: f for f in funcs}
    for p in pairs:
        f = fmap[p['fid']]
        toks_i = f['body_toks'][p['iiidx']]; val = toks_i[4]
        if p['itype'] == 'i1':
            # find def of val
            prod = 'UNKNOWN'
            for j, t in enumerate(f['body_toks']):
                if j < p['iiidx'] and len(t) >= 5 and t[0] == val and t[2] == 'icmp':
                    prod = C.cmp_map_lookup(t[3]); break
            p['prod'] = prod
        elif p['itype'] == 'i8': p['prod'] = 'LOAD-I8'
        elif p['itype'] == '%word':
            prod = 'UNKNOWN'
            for j, t in enumerate(f['body_toks']):
                if j >= p['iiidx']: break
                if len(t) >= 3 and t[0] == val and t[1] == '=':
                    if t[2] == 'call': prod = 'INTTOPTR'
                    elif t[2] == 'zext' and len(t) >= 4 and t[3] == 'i1': prod = 'LOGIC-NOT'
                    elif 'sub nsw %word 0,' in f['body_lines'][j]: prod = 'NEG'
                    else:
                        a = C.arith_map_lookup(t[2]); prod = a if a != 'UNKNOWN' else 'UNKNOWN'
                    break
            p['prod'] = prod
        else: p['prod'] = 'UNKNOWN'
    return lines, funcs, fmap, lit, pairs, labels_seen

# ---------------- independent semantic validity via actual IR ----------------
def cfg_dom_ok(body_lines, defi, usei):
    labels = []; line_block = []; blk = ''
    for line in body_lines:
        if is_label_line(line):
            lb = line.strip()[:-1]
            blk = lb
            if lb not in labels: labels.append(lb)
        line_block.append(blk)
    if not labels:
        return True
    entry = 'entry' if 'entry' in labels else labels[0]
    for k in range(len(line_block)):
        if line_block[k] == '': line_block[k] = entry
    succ = {l: set() for l in labels}
    for k, line in enumerate(body_lines):
        lb = line_block[k]
        if ('br ' in line or 'switch ' in line):
            toks = C.ll_tokenize(line)
            for j, tok in enumerate(toks):
                if j and toks[j-1] == 'label' and tok.startswith('%') and tok[1:] in labels:
                    succ[lb].add(tok[1:])
    reach = set(); stack = [entry]
    while stack:
        b = stack.pop()
        if b in reach: continue
        reach.add(b); stack.extend(succ.get(b, ()))
    dom = {l: set(reach) for l in labels}
    dom[entry] = {entry}
    changed = True
    while changed:
        changed = False
        for b in labels:
            if b == entry: continue
            ps = [p for p in labels if b in succ.get(p, ()) and p in reach]
            if not ps: continue
            new = set.intersection(*(dom[p] for p in ps)) | {b}
            if new != dom[b]: dom[b] = new; changed = True
    db = line_block[defi]; ub = line_block[usei]
    return db == ub or db in dom.get(ub, set())

def source_ok(body_lines, body_toks, hdr, val, useidx):
    if not isinstance(val, str) or len(val) == 0: return False
    if val[0] != '%':
        return C.is_int_lit(val)
    defi = -1
    for i, t in enumerate(body_toks):
        if len(t) >= 2 and t[0] == val and t[1] == '=':
            defi = i; break
    if defi < 0:
        return val in C.ll_tokenize(hdr)
    if defi >= useidx: return False
    if not any(is_label_line(x) for x in body_lines[defi+1:useidx]): return True
    return cfg_dom_ok(body_lines, defi, useidx)

def py_valid(op, rec, hdr, body_lines, body_toks):
    if op == 'O1_DROP_LITERAL':
        li, reg = rec['li'], rec['reg']
        t = body_toks[li]
        if not (len(t) >= 7 and t[0] == reg and t[1] == '=' and t[2] == 'inttoptr'
                and t[3] == '%word' and C.is_int_lit(t[4]) and t[6] == '%oop'):
            return False
        return all(reg not in t2 for i, t2 in enumerate(body_toks) if i != li)
    ii, pi = rec['iiidx'], rec['pidx']
    ti = body_toks[ii]; tp = body_toks[pi]
    res, arg = rec['res'], rec['arg']
    if not (len(ti) >= 7 and ti[0] == arg and ti[2] == 'inttoptr' and ti[6] == '%oop'
            and len(tp) >= 7 and tp[0] == res and tp[2] == 'ptrtoint'
            and tp[3] == '%oop' and tp[4] == arg and tp[5] == 'to'):
        return False
    ity, val, dstty = ti[3], ti[4], tp[6]
    if op in ('O2_PAIR_SUBST', 'O5_DIRECT_SUBST_NEG'):
        if ity != dstty: return False
        if not source_ok(body_lines, body_toks, hdr, val, pi): return False
        for i, t in enumerate(body_toks):
            if i != pi and res in t:
                if not source_ok(body_lines, body_toks, hdr, val, i): return False
        return True
    if op == 'O3_PAIR_ZEXT':
        if ity not in ('i1', 'i8') or dstty != '%word': return False
        if not source_ok(body_lines, body_toks, hdr, val, pi): return False
        for i, t in enumerate(body_toks):
            if i != pi and res in t:
                if not (i > pi and cfg_dom_ok(body_lines, pi, i)): return False
        return True
    if op == 'O4_PAIR_DROP':
        if ity != dstty: return False
        if not source_ok(body_lines, body_toks, hdr, val, pi): return False
        for i, t in enumerate(body_toks):
            if i not in (ii, pi) and arg in t: return False
            if i != pi and res in t and not source_ok(body_lines, body_toks, hdr, val, i):
                return False
        return True
    return False

# ---------------- synthetic instances (same adversarial fragments) ----------------
def make_synth(cmp_map, arith_map):
    C.cmp_map_lookup = lambda x: cmp_map.get(x, 'UNKNOWN')
    C.arith_map_lookup = lambda x: arith_map.get(x, 'UNKNOWN')
    lit_synth = []
    frags_l = {
      'SL1': (1901, 'define void @synth_lit_phi() {', ["  %lit = inttoptr %word 7 to %oop", "  %p = phi %oop [ %lit, %entry ]"], '1', 'PHI'),
      'SL2': (1902, 'define void @synth_lit_call() {', ["  %lit = inttoptr %word 7 to %oop", "  call void %lit()"], '1', 'CALL'),
      'SL3': (1903, 'define void @synth_lit_ret() {', ["  %lit = inttoptr %word 7 to %oop", "  ret %oop %lit"], '1', 'RET'),
      'SL4': (1904, 'define void @synth_lit_phi2() {', ["  %lit = inttoptr %word 7 to %oop", "  %p = phi %oop [ %lit, %entry ]"], '3', 'PHI'),
      'SL5': (1905, 'define void @synth_lit_dead() {', ["  %lit = inttoptr %word 7 to %oop"], '0', 'NONE'),
    }
    for sid, (fid, hdr, lines, uses, cons) in frags_l.items():
        toks = [C.ll_tokenize(l) for l in lines]
        rec = {'id': sid, 'kind': 'SYNTH', 'prod': 'LITERAL', 'uses': uses, 'cons': cons,
               'fid': fid, 'li': 0, 'reg': '%lit'}
        rec['valid_o1'] = py_valid('O1_DROP_LITERAL', rec, hdr, lines, toks)
        lit_synth.append(rec)
    frags_p = {
      'SP1': (1910, 'define void @synth_pair_cross() {', ["entry:", "  %a = inttoptr %word 7 to %oop", "  br label %L2", "L2:", "  %b = ptrtoint %oop %a to %word", "  ret void"], 1, 4, 'synth_word', 'INTTOPTR', '%word', '%word', '1', '0', '0', '2'),
      'SP2': (1911, 'define void @synth_pair_small_cross() {', ["entry:", "  %x = icmp eq %word 0, 0", "  %a = inttoptr i1 %x to %oop", "  br label %L2", "L2:", "  %b = ptrtoint %oop %a to %word", "  ret void"], 2, 5, 'synth_i1', 'EQ', 'i1', '%word', '0', '1', '0', '2'),
      'SP3': (1912, 'define void @synth_pair_i1i1() {', ["  %a = inttoptr i1 7 to %oop", "  %b = ptrtoint %oop %a to i1"], 0, 1, 'synth_i1', 'EQ', 'i1', 'i1', '1', '1', '1', '2'),
      'SP4': (1913, 'define void @synth_pair_i32w() {', ["  %a = inttoptr i32 7 to %oop", "  %b = ptrtoint %oop %a to %word"], 0, 1, 'synth_i32', 'EQ', 'i32', '%word', '0', '0', '1', '2'),
      'SP5': (1914, 'define void @synth_pair_multi() {', ["  %a = inttoptr %word 7 to %oop", "  %b = ptrtoint %oop %a to %word", "  %p = phi %oop [ %a, %entry ]"], 0, 1, 'synth_word', 'INTTOPTR', '%word', '%word', '1', '0', '1', '3'),
      'SP6': (1915, 'define void @synth_pair_i1i8() {', ["  %a = inttoptr i1 7 to %oop", "  %b = ptrtoint %oop %a to i8"], 0, 1, 'synth_i1', 'EQ', 'i1', 'i8', '0', '1', '1', '2'),
    }
    pair_synth = []
    for sid, (fid, hdr, lines, ii, pi, kind, prod, ity, dst, wok, small, sblk, oopu) in frags_p.items():
        toks = [C.ll_tokenize(l) for l in lines]
        rec = {'id': sid, 'kind': kind, 'prod': prod, 'cons': 'UNKNOWN', 'itype': ity,
               'dsttype': dst, 'width_ok': wok, 'small': small, 'same_block': sblk,
               'oop_uses': oopu, 'fid': fid, 'iiidx': ii, 'pidx': pi,
               'res': '%b', 'arg': '%a', 'ival': toks[ii][4]}
        for op in ('O2_PAIR_SUBST', 'O3_PAIR_ZEXT', 'O4_PAIR_DROP'):
            rec['valid_' + op] = py_valid(op, rec, hdr, lines, toks)
        pair_synth.append(rec)
    return lit_synth, pair_synth

def matches(rec, prem):
    return all(str(rec.get(k)) == str(v) for k, v in prem.items())

# ---------------- native output parsing ----------------
def parse_native():
    rules = {}; refines = {}; univ = {}; checks = {}; feats = {}
    for line in NATIVE.read_text().splitlines():
        m = re.match(r'@@CEGIS-(UNIVERSE|RULE|REFINE|CHECK|FEATURES) \((.*)\)@@', line)
        if not m: continue
        kind, body = m.group(1), m.group(2).split()
        d = {}; i = 1
        while i + 1 < len(body):
            d[body[i]] = body[i+1]; i += 2
        if kind == 'FEATURES':
            feats = {k: int(v) for k, v in d.items()}
        elif kind == 'UNIVERSE':
            dd = {}
            for k, v in d.items():
                try: dd[k] = int(v)
                except ValueError: dd[k] = v
            univ[d['op']] = dd
        elif kind == 'RULE':
            prem = {}
            if d.get('premises') != 'NONE':
                for kv in d['premises'].split(','):
                    k, v = kv.split('=', 1); prem[k] = v
            d['prem'] = prem
            for k in ('coverage','revisions','retract','unsound'):
                d[k] = int(d[k])
            rules[d['name']] = d
        elif kind == 'REFINE':
            refines.setdefault(d['name'], []).append(d)
        elif kind == 'CHECK':
            dd = {}
            for k, v in d.items():
                try: dd[k] = int(v)
                except ValueError: dd[k] = v
            checks.update(dd)
    return rules, refines, univ, checks, feats

# ---------------- full module rewrite + opt verification ----------------
def rewrite_module(lines, funcs, lit, pairs, op, prem):
    out = list(lines)
    removed = set(); edits = {}
    def tok_sub(line, old, new):
        return re.sub(r'(?<![A-Za-z0-9_.$-])'+re.escape(old)+r'(?![A-Za-z0-9_.$-])', new, line)
    if op == 'O1_DROP_LITERAL':
        matched = [r for r in lit if matches(r, prem)]
        for r in matched: removed.add(r['fline'])
        count = len(matched)
    else:
        matched = [r for r in pairs if matches(r, prem)]
        count = len(matched)
        fmap = {f['fid']: f for f in funcs}
        # group edits per function
        for r in matched:
            f = fmap[r['fid']]
            fi = r['fline_i']; fp = r['fline_p']
            res, val = r['res'], r['ival']
            if op in ('O2_PAIR_SUBST', 'O5_DIRECT_SUBST_NEG'):
                removed.add(fp)
                for k in range(fi+1, f['end']):
                    if k != fp:
                        edits[k] = tok_sub(out[k], res, val)
            elif op == 'O4_PAIR_DROP':
                removed.add(fi); removed.add(fp)
                for k in range(fi+1, f['end']):
                    if k not in (fi, fp):
                        edits[k] = tok_sub(out[k], res, val)
            elif op == 'O3_PAIR_ZEXT':
                orig = out[fp]
                indent = orig[:len(orig) - len(orig.lstrip())]
                edits[fp] = f"{indent}{res} = zext {r['itype']} {val} to %word"
    for k, v in edits.items():
        if k not in removed: out[k] = v
    out = [line for i, line in enumerate(out) if i not in removed]
    return out, count

def opt_verify(path):
    p = subprocess.run(['opt', '-passes=verify', '-disable-output', str(path)],
                       capture_output=True, text=True)
    return p.returncode, (p.stderr or '')[:300]

def main():
    emitters, forms, cmp_map, arith_map = C.extract_emitters(C.EMIT_SRC)
    lines, funcs, fmap, lit, pairs, labels_seen = scan_module(LL, cmp_map, arith_map)
    lit_synth, pair_synth = make_synth(cmp_map, arith_map)
    rules, refines, univ, checks, feats = parse_native()
    ops = ['O1_DROP_LITERAL','O2_PAIR_SUBST','O3_PAIR_ZEXT','O4_PAIR_DROP']
    out = {'labels_seen': labels_seen, 'checks': {}}
    ck = out['checks']

    # features / same_block measurement
    same = sum(1 for r in pairs if r['same_block'] == '1')
    cross = sum(1 for r in pairs if r['same_block'] == '0')
    ck['features_line'] = (feats.get('labels_seen') == labels_seen and
        feats.get('pair_same_block') == same and feats.get('pair_cross_block') == cross and
        feats.get('pair_total') == len(pairs) and labels_seen > 0)

    # independent validity for real instances
    for r in lit:
        f = fmap[r['fid']]
        r['valid_O1_DROP_LITERAL'] = py_valid('O1_DROP_LITERAL', r, f['hdr'], f['body_lines'], f['body_toks'])
    for r in pairs:
        f = fmap[r['fid']]
        for op in ops[1:] + ['O5_DIRECT_SUBST_NEG']:
            r['valid_'+op] = py_valid(op, r, f['hdr'], f['body_lines'], f['body_toks'])
    # universe checks
    u1 = univ.get('O1_DROP_LITERAL', {})
    valid_l = sum(1 for r in lit if r['valid_O1_DROP_LITERAL'])
    inv_l = len(lit) - valid_l
    inv_phi = sum(1 for r in lit if not r['valid_O1_DROP_LITERAL'] and r['cons'] == 'PHI')
    inv_call = sum(1 for r in lit if not r['valid_O1_DROP_LITERAL'] and r['cons'] == 'CALL')
    inv_ret = sum(1 for r in lit if not r['valid_O1_DROP_LITERAL'] and r['cons'] == 'RET')
    ck['universe_o1'] = (u1.get('real') == len(lit) and u1.get('valid') == valid_l and
        u1.get('invalid') == inv_l and u1.get('invalid_phi') == inv_phi and
        u1.get('invalid_call') == inv_call and u1.get('invalid_ret') == inv_ret)
    up = univ.get('PAIR_ALL', {})
    pv = {op: sum(1 for r in pairs if r['valid_'+op]) for op in ops[1:]}
    ck['universe_pairs'] = (up.get('real') == len(pairs) and
        all(up.get('valid_o'+op[1]) == pv[op] for op in ops[1:]))
    o5_univ = [r for r in pairs if r['dsttype'] == '%word' and r['width_ok'] != '1']
    u5 = univ.get('O5_DIRECT_SUBST_NEG', {})
    ck['universe_o5'] = (u5.get('real') == len(o5_univ) and u5.get('valid') == 0 and
                         u5.get('invalid') == len(o5_univ) and len(o5_univ) == 245)

    # rules: coverage, soundness, retraction
    ck['rules_present'] = all(op in rules for op in ops + ['O5_DIRECT_SUBST_NEG'])
    if not ck['rules_present']:
        print('G-EMITTER-CEGIS-ORACLE FAIL (missing rule)'); sys.exit(1)
    for op in ops:
        r = rules[op]; prem = r['prem']
        real = lit if op == 'O1_DROP_LITERAL' else pairs
        matched = [x for x in real if matches(x, prem)]
        unsound = [x for x in matched if not x['valid_'+op]]
        ck[op+'_coverage'] = len(matched) == r['coverage']
        ck[op+'_sound'] = len(unsound) == 0 and r['unsound'] == 0
        ck[op+'_no_retract'] = r['retract'] == 0
    r5 = rules['O5_DIRECT_SUBST_NEG']
    ck['o5_retract'] = (r5['retract'] == 1 and r5['unsound'] > 0)

    # rewrite real module per rule and verify with external LLVM opt
    opt_res = {}
    for op, tag in [(ops[0], 'o1'), (ops[1], 'o2'), (ops[2], 'o3'), (ops[3], 'o4')]:
        newlines, cnt = rewrite_module(lines, funcs, lit, pairs, op, rules[op]['prem'])
        path = ROOT / 'out' / f'cegis_{tag}.ll'
        path.write_text('\n'.join(newlines) + '\n')
        rc, err = opt_verify(path)
        opt_res[op] = {'rc': rc, 'changed_instances': cnt, 'path': str(path), 'err': err}
        ck[op+'_opt_verify'] = (rc == 0 and cnt == rules[op]['coverage'])
    # negative control: direct mismatched-width substitution must be rejected by opt
    o5_lines, o5_cnt = rewrite_module(lines, funcs, lit, pairs, 'O5_DIRECT_SUBST_NEG',
                                      {'dsttype': '%word', 'width_ok': '1'})
    # explicitly apply O5 to all small->%word mismatches by matching width_ok=0,dsttype=%word
    o5_lines, o5_cnt = rewrite_module(lines, funcs, lit, pairs, 'O5_DIRECT_SUBST_NEG',
                                      {'width_ok': '0', 'dsttype': '%word'})
    p5 = ROOT / 'out' / 'cegis_o5_neg.ll'
    p5.write_text('\n'.join(o5_lines) + '\n')
    rc5, err5 = opt_verify(p5)
    opt_res['O5_DIRECT_SUBST_NEG'] = {'rc': rc5, 'changed_instances': o5_cnt, 'path': str(p5), 'err': err5}
    ck['o5_opt_reject'] = (rc5 != 0 and o5_cnt > 0)
    out['opt'] = opt_res

    # partition union and check fields
    p2, p3, p4 = [rules[o]['prem'] for o in ops[1:]]
    union = sum(1 for r in pairs if matches(r,p2) or matches(r,p3) or matches(r,p4))
    ck['partition_union'] = (union == len(pairs) == 359 and checks.get('pair_covered') == union)

    # synthetic rejection counts
    lit_rej = sum(1 for r in lit_synth if not matches(r, rules[ops[0]]['prem'])
                  and not r['valid_o1'])
    lit_phi = sum(1 for r in lit_synth if not matches(r, rules[ops[0]]['prem'])
                  and not r['valid_o1'] and r['cons'] == 'PHI')
    lit_call = sum(1 for r in lit_synth if not matches(r, rules[ops[0]]['prem'])
                   and not r['valid_o1'] and r['cons'] == 'CALL')
    lit_ret = sum(1 for r in lit_synth if not matches(r, rules[ops[0]]['prem'])
                  and not r['valid_o1'] and r['cons'] == 'RET')
    ps_rej = {}
    for op in ops[1:]:
        ps_rej[op] = sum(1 for r in pair_synth if not matches(r, rules[op]['prem'])
                         and not r['valid_'+op])
    ck['synth_rejections'] = (
        checks.get('lit_synth_rejected') == lit_rej and
        checks.get('lit_rej_phi') == lit_phi and
        checks.get('lit_rej_call') == lit_call and
        checks.get('lit_rej_ret') == lit_ret and
        checks.get('pair_synth_rejected_o2') == ps_rej[ops[1]] and
        checks.get('pair_synth_rejected_o3') == ps_rej[ops[2]] and
        checks.get('pair_synth_rejected_o4') == ps_rej[ops[3]] and
        lit_phi >= 1 and lit_call >= 1 and lit_ret >= 1)
    ck['check_fields'] = (checks.get('o5_retract') == 1 and
        checks.get('o5_tested') == len(o5_univ) and
        checks.get('pair_real') == len(pairs) and
        checks.get('unsound_total') == 0)
    out['synthetic_rejections'] = {'lit': [lit_rej,lit_phi,lit_call,lit_ret], 'pair': ps_rej}

    # refinement steps trace actual invalid counterexamples
    ck['refine_trace'] = True
    out['refines'] = {}
    all_lit = lit + lit_synth
    all_pair = pairs + pair_synth
    for op in ops + ['O5_DIRECT_SUBST_NEG']:
        seq = sorted(refines.get(op, []), key=lambda d: int(d['rev']))
        r = rules[op]
        if len(seq) != r['revisions'] or r['revisions'] < 1:
            ck['refine_trace'] = False; continue
        prev = {}
        okay = True
        for idx, st in enumerate(seq, 1):
            k, v = st['key'], st['val']
            if int(st['rev']) != idx or k in prev or r['prem'].get(k) != v:
                okay = False
            universe = all_lit if op == 'O1_DROP_LITERAL' else all_pair
            def is_valid(x):
                key = 'valid_O1_DROP_LITERAL' if op == 'O1_DROP_LITERAL' else 'valid_'+op
                return x.get(key, x.get('valid_O2_PAIR_SUBST', False)) if op == 'O5_DIRECT_SUBST_NEG' else x.get(key, False)
            # for O5 universe restricted to mismatched small->word; all_pair okay extra ignored
            cands = [x for x in universe if matches(x, prev) and not is_valid(x)
                     and str(x.get(k)) != str(v)]
            if not cands: okay = False
            prev[k] = v
        if prev != r['prem']: okay = False
        ck['refine_trace'] = ck['refine_trace'] and okay

    ok = all(ck.values())
    out.update({'lit_count': len(lit), 'pair_count': len(pairs),
                'rules': rules, 'universe': univ, 'checks': ck,
                'native_check': checks, 'pass': ok})
    OUT.write_text(json.dumps(out, indent=2, default=str))
    print('ORACLE-CEGIS-LABELS', labels_seen, 'same_block', same, 'cross', cross)
    print('ORACLE-CEGIS-LIT', len(lit), 'valid', valid_l, 'invalid', inv_l,
          'real_invalid_cons PHI', inv_phi, 'CALL', inv_call, 'RET', inv_ret)
    print('ORACLE-CEGIS-PAIRS', len(pairs), json.dumps(pv, sort_keys=True))
    for op in ops + ['O5_DIRECT_SUBST_NEG']:
        r = rules[op]
        print('ORACLE-CEGIS-RULE', op, 'premises', r['premises'], 'coverage', r['coverage'],
              'revisions', r['revisions'], 'retract', r['retract'])
    for op, res in opt_res.items():
        print('ORACLE-CEGIS-OPT', op, 'rc', res['rc'], 'instances', res['changed_instances'])
    if not ok:
        print('PREREG-MISS', ','.join(k for k, v in ck.items() if not v))
    print('G-EMITTER-CEGIS-ORACLE', 'PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)

if __name__ == '__main__': main()
