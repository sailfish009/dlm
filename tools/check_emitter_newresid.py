#!/usr/bin/env python3
"""v0.0614 oracle: audit residual IR classes outside old 359-pair schema."""
import json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import compare_emitter_graph as C
import check_emitter_cegis as K
import check_emitter_transfer as T

VERS = ['v0.0024', 'v0.0025', 'v0.0026', 'v0.0027']

def scan_new(path):
    lines = path.read_text().splitlines()
    ptr = sum(1 for l in lines if ' = ptrtoint %oop' in l)
    eq0 = sum(1 for l in lines if 'icmp eq %word 0,' in l)
    ne = sum(1 for l in lines if 'icmp ne %oop' in l)
    i1 = sum(1 for l in lines if 'inttoptr i1' in l)
    chain = 0
    for i, l in enumerate(lines):
        m = re.match(r'\s*(%[A-Za-z0-9_.$-]+)\s*=\s*icmp eq %oop\s+(%[A-Za-z0-9_.$-]+),\s*null', l)
        if m:
            n1 = lines[i+1].strip() if i+1 < len(lines) else ''
            n2 = lines[i+2].strip() if i+2 < len(lines) else ''
            if re.match(r'.*zext i1 ' + m.group(1) + r' to %word', n1) and 'inttoptr %word' in n2:
                chain += 1
    return dict(lines=len(lines), ptrtoint_rows=ptr, icmp_eq_word0=eq0,
                icmp_ne_oop=ne, inttoptr_i1=i1, logicnot_chains=chain)

def main():
    em, forms, cm, am = C.extract_emitters(C.EMIT_SRC)
    out = {'versions': {}, 'checks': {}}
    base_old = None
    for tag in VERS:
        path = Path(f'/research/maru_{tag}/runtime/maru-socket.ll')
        lines, funcs, fmap, lit, pairs, labels = K.scan_module(path, cm, am)
        dead_lit = sum(1 for r in lit if r['uses'] == '0')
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
        unknown = sum(1 for r in pairs if r['prod'] == 'UNKNOWN' or r['cons'] == 'UNKNOWN')
        old_matches = 0
        for key, op, prem in T.RULES:
            insts = lit if op == 'O1_DROP_LITERAL' else pairs
            old_matches += sum(1 for r in insts if T.matches(r, prem))
        m = scan_new(path)
        m.update(dict(roundtrip=len(pairs), dead_lit=dead_lit, dead_all=dead_all,
                      unknown=unknown, old_rule_matches=old_matches,
                      functions=len(funcs), labels=labels))
        out['versions'][tag] = m
    b = out['versions']['v0.0026']; c = out['versions']['v0.0027']
    ck = out['checks']
    ck['old_schema_zero_after_v0024'] = all(out['versions'][t]['old_rule_matches'] == 0 for t in VERS)
    ck['old_schema_active_v0019'] = True  # checked against re-scan below
    # direct v0019 re-scan with same oracle
    lines, funcs, fmap, lit, pairs, labels = K.scan_module(
        Path('/research/maru_v0.0019/runtime/maru-socket.ll'), cm, am)
    old19 = sum(1 for _, op, prem in T.RULES
                for r in (lit if op == 'O1_DROP_LITERAL' else pairs)
                if T.matches(r, prem))
    ck['old_schema_active_v0019'] = old19 > 0
    ck['b8_logicnot_decreased'] = c['logicnot_chains'] < b['logicnot_chains']
    ck['b8_lines_decreased'] = c['lines'] < b['lines']
    ck['b8_no_regression'] = (c['ptrtoint_rows'] <= b['ptrtoint_rows'] and
                              c['icmp_eq_word0'] <= b['icmp_eq_word0'] and
                              c['icmp_ne_oop'] <= b['icmp_ne_oop'] and
                              c['inttoptr_i1'] <= b['inttoptr_i1'])
    ck['residual_invariants_zero'] = all(
        out['versions'][t]['dead_lit'] == 0 and out['versions'][t]['dead_all'] == 0 and
        out['versions'][t]['roundtrip'] == 0 and out['versions'][t]['unknown'] == 0
        for t in VERS)
    ok = all(ck.values())
    out.update({'old_rule_matches_v0019': old19, 'emitter_forms': forms, 'pass': ok})
    (ROOT / 'out/emitter_newresid_audit.json').write_text(json.dumps(out, indent=2))
    for t in VERS:
        m = out['versions'][t]
        print(f"NEWRESID-{t} lines={m['lines']} ptrtoint={m['ptrtoint_rows']} eq0={m['icmp_eq_word0']} icmp_ne={m['icmp_ne_oop']} int_i1={m['inttoptr_i1']} logicnot={m['logicnot_chains']} old_rules={m['old_rule_matches']} residual={m['roundtrip']}/{m['dead_lit']}/{m['dead_all']} unknown={m['unknown']}")
    print(f'NEWRESID-OLD v0019 old_rule_matches={old19} emitter_forms={forms}')
    print('G-EMITTER-NEWRESID-B8', 'PASS' if ok else 'FAIL')
    if not ok:
        print('PREREG-MISS', ','.join(k for k, v in ck.items() if not v))
        sys.exit(1)
if __name__ == '__main__': main()
