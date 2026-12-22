#!/usr/bin/env python3
"""Independent oracle for dlm_v0.0610 frozen-rule transfer experiment."""
import json, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import compare_emitter_graph as C
import check_emitter_cegis as K

VERSIONS = {
  'v0015': Path('/research/maru_v0.0015/runtime/maru-socket.ll'),
  'v0016': Path('/research/maru_v0.0016/runtime/maru-socket.ll'),
  'v0019': Path('/research/maru_v0.0019/runtime/maru-socket.ll'),
  'v0020': Path('/research/maru_v0.0020/runtime/maru-socket.ll'),
  'v0021': Path('/research/maru_v0.0021/runtime/maru-socket.ll'),
  'v0022': Path('/research/maru_v0.0022/runtime/maru-socket.ll'),
  'v0023': Path('/research/maru_v0.0023/runtime/maru-socket.ll'),
  'v0024': Path('/research/maru_v0.0024/runtime/maru-socket.ll'),
}
RULES = [
  ('O1', 'O1_DROP_LITERAL', {'cons': 'NONE'}),
  ('O2', 'O2_PAIR_SUBST', {'width_ok': '1'}),
  ('O3', 'O3_PAIR_ZEXT', {'small': '1', 'width_ok': '0', 'dsttype': '%word'}),
  ('O4', 'O4_PAIR_DROP', {'width_ok': '1', 'oop_uses': '2'}),
]
def parse_native(tag):
    p = ROOT / 'out' / f'transfer_{tag}.txt'
    for line in p.read_text().splitlines():
        m = re.match(r'@@TRANSFER \((.*)\)@@', line)
        if not m: continue
        toks = m.group(1).split()
        d = {}
        for i in range(1, len(toks)-1, 2):
            k, v = toks[i], toks[i+1]
            try: d[k] = int(v)
            except ValueError: d[k] = v
        return d
    return None
def matches(rec, prem):
    return all(str(rec.get(k)) == str(v) for k, v in prem.items())
def opt_ok(path):
    p = subprocess.run(['opt', '-passes=verify', '-disable-output', str(path)], capture_output=True, text=True)
    return p.returncode == 0
def rewrite(lines, funcs, lit, pairs, op, prem):
    out = list(lines); removed = set(); edits = {}
    def sub(line, old, new):
        return re.sub(r'(?<![A-Za-z0-9_.$-])'+re.escape(old)+r'(?![A-Za-z0-9_.$-])', new, line)
    if op == 'O1_DROP_LITERAL':
        matched = [r for r in lit if matches(r, prem)]
        for r in matched: removed.add(r['fline'])
        return out, len(matched), removed, edits
    matched = [r for r in pairs if matches(r, prem)]
    fmap = {f['fid']: f for f in funcs}
    for r in matched:
        f = fmap[r['fid']]; fi = r['fline_i']; fp = r['fline_p']
        res, val = r['res'], r['ival']
        if op in ('O2_PAIR_SUBST', 'O5_DIRECT_SUBST_NEG'):
            removed.add(fp)
            for k in range(fi+1, f['end']):
                if k != fp: edits[k] = sub(out[k], res, val)
        elif op == 'O4_PAIR_DROP':
            removed.add(fi); removed.add(fp)
            for k in range(fi+1, f['end']):
                if k not in (fi, fp): edits[k] = sub(out[k], res, val)
        elif op == 'O3_PAIR_ZEXT':
            orig = out[fp]; indent = orig[:len(orig)-len(orig.lstrip())]
            edits[fp] = f"{indent}{res} = zext {r['itype']} {val} to %word"
    for k, v in edits.items():
        if k not in removed: out[k] = v
    return out, len(matched), removed, edits
def main():
    em, forms, cm, am = C.extract_emitters(C.EMIT_SRC)
    out = {'checks': {}, 'versions': {}}
    ck = out['checks']; opt_res = {}
    for tag, path in VERSIONS.items():
        nat = parse_native(tag)
        lines, funcs, fmap, lit, pairs, labels = K.scan_module(path, cm, am)
        # dead_all
        dead_all = 0
        for f in funcs:
            cnt = {}
            for t in f['body_toks']:
                for x in t:
                    if C.is_reg(x): cnt[x] = cnt.get(x, 0) + 1
            for t in f['body_toks']:
                if (len(t) >= 7 and C.is_reg(t[0]) and t[1] == '=' and
                    t[2] == 'inttoptr' and t[6] == '%oop' and cnt.get(t[0], 0) == 1):
                    dead_all += 1
        dead_lit = sum(1 for r in lit if r['uses'] == '0')
        unknown = sum(1 for r in pairs if r['prod'] == 'UNKNOWN' or r['cons'] == 'UNKNOWN')
        counts = {
          'functions': len(funcs), 'labels': labels, 'roundtrip': len(pairs),
          'dead_lit': dead_lit, 'dead_all': dead_all, 'unknown': unknown,
          'lit_total': len(lit), 'pair_total': len(pairs),
        }
        c1, c2, c3, c4 = [RULES[i][2] for i in range(4)]
        rule_stats = {}
        for key, op, prem in RULES:
            insts = lit if op == 'O1_DROP_LITERAL' else pairs
            matched = [r for r in insts if matches(r, prem)]
            valid_key = 'valid_O1_DROP_LITERAL' if op == 'O1_DROP_LITERAL' else 'valid_'+op
            # semantic validity computed independent actual-check only for matched
            valid = 0
            for r in matched:
                f = fmap[r['fid']]
                if K.py_valid(op, r, f['hdr'], f['body_lines'], f['body_toks']): valid += 1
            rule_stats[key] = {'match': len(matched), 'valid': valid,
                               'bad': len(matched)-valid}
        union = sum(1 for r in pairs if matches(r,c2) or matches(r,c3) or matches(r,c4))
        exp = dict(counts)
        exp.update({'o1_match': rule_stats['O1']['match'], 'o1_bad': rule_stats['O1']['bad'],
                    'o2_match': rule_stats['O2']['match'], 'o2_bad': rule_stats['O2']['bad'],
                    'o3_match': rule_stats['O3']['match'], 'o3_bad': rule_stats['O3']['bad'],
                    'o4_match': rule_stats['O4']['match'], 'o4_bad': rule_stats['O4']['bad'],
                    'pair_union': union})
        ok = nat is not None and all(nat.get(k) == v for k, v in exp.items())
        out['versions'][tag] = {'native': nat, 'independent': exp, 'rule_stats': rule_stats,
                                'match': ok}
        ck[f'{tag}_matches'] = ok
        if tag in ('v0015', 'v0016', 'v0019'):
            for key, op, prem in RULES:
                newlines, cnt, _, _ = rewrite(lines, funcs, lit, pairs, op, prem)
                p = ROOT / 'out' / f'xfer_{tag}_{key}.ll'
                p.write_text('\n'.join(newlines) + '\n')
                rc = opt_ok(p)
                opt_res[f'{tag}_{key}'] = {'rc': 0 if rc else 1, 'instances': cnt}
                ck[f'{tag}_{key}_opt'] = rc and cnt == rule_stats[key]['match']
    # key expected properties
    ck['v0024_zero'] = (out['versions']['v0024']['independent']['roundtrip'] == 0 and
        out['versions']['v0024']['independent']['dead_lit'] == 0 and
        out['versions']['v0024']['independent']['dead_all'] == 0 and
        all(out['versions']['v0024']['independent'][f'o{i}_match'] == 0 for i in range(1,5)))
    ck['v0016_transfer_clean'] = (out['versions']['v0016']['independent']['unknown'] == 0 and
        all(out['versions']['v0016']['independent'][f'o{i}_bad'] == 0 for i in range(1,5)))
    ck['v0015_bad_zero'] = all(out['versions']['v0015']['independent'][f'o{i}_bad'] == 0 for i in range(1,5))
    ck['v0019_reproduces_0609'] = (out['versions']['v0019']['independent']['o1_match'] == 2428 and
        out['versions']['v0019']['independent']['o2_match'] == 114 and
        out['versions']['v0019']['independent']['o3_match'] == 245 and
        out['versions']['v0019']['independent']['o4_match'] == 96 and
        out['versions']['v0019']['independent']['pair_union'] == 359)
    ok = all(ck.values())
    out.update({'opt': opt_res, 'pass': ok})
    (ROOT / 'out/emitter_transfer_audit.json').write_text(json.dumps(out, indent=2))
    for tag in VERSIONS:
        v = out['versions'][tag]['independent']
        print(f"XFER-{tag} roundtrip={v['roundtrip']} dead_lit={v['dead_lit']} dead_all={v['dead_all']} unknown={v['unknown']} o1={v['o1_match']} o2={v['o2_match']} o3={v['o3_match']} o4={v['o4_match']} union={v['pair_union']} bad={v['o1_bad']+v['o2_bad']+v['o3_bad']+v['o4_bad']}")
    for k in sorted(opt_res):
        if opt_res[k]['rc'] != 0: print('OPT-FAIL', k)
    if not ok:
        print('PREREG-MISS', ','.join(k for k, v in ck.items() if not v))
    print('G-TRANSFER-HELDOUT', 'PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__ == '__main__': main()
