#!/usr/bin/env python3
"""Independent audit of maru_v0.0016 emit-llvm literal word-alias candidate."""
import json, re, sys
from collections import Counter
from pathlib import Path
ROOT = Path('/research/maru_v0.0016')

def measure(path):
    lines = path.read_text().splitlines()
    instr = [l for l in lines if l.startswith('\t')]
    rt = Counter(); intops = {}
    for l in lines:
        if l.startswith('define '): intops = {}
        if not l.startswith('\t'): continue
        m = re.search(r'(%[^\s=]+)\s*=\s*inttoptr\s+(\S+)\s+(.+?)\s+to\s+%oop', l)
        if m: intops[m.group(1)] = (m.group(2), m.group(3).strip())
        m2 = re.search(r'(%[^\s=]+)\s*=\s*ptrtoint\s+%oop\s+(%[^\s]+)\s+to\s+%word\b', l)
        if m2 and m2.group(2) in intops:
            ty, src = intops[m2.group(2)]
            if ty == '%word' and re.match(r'^-?[0-9]+$', src): rt['word_const'] += 1
            elif ty == '%word': rt['word_reg'] += 1
            elif ty in ('i1','i8'): rt[ty] += 1
            else: rt['other'] += 1
    return {
        'lines': len(lines), 'instr_rows': len(instr),
        'ptrtoint_rows': sum(bool(re.search(r'ptrtoint', l)) for l in instr),
        'ptrtoint_fulltext': len(re.findall(r'ptrtoint %oop', path.read_text())),
        'word_const_roundtrips': rt['word_const'],
        'word_reg_roundtrips': rt['word_reg'],
        'i1_roundtrips': rt['i1'], 'i8_roundtrips': rt['i8'],
        'roundtrip_total': sum(rt.values()),
        'bitcast_rows': sum(bool(re.search(r'bitcast', l)) for l in instr),
        'bitcast_oop_ptr_rows': sum(bool(re.search(r'bitcast %oop\*', l)) for l in instr),
        'indirect_call_bitcast_rows': sum(bool(re.search(r'bitcast %oop \S+ to %oop \(.*\)\*', l)) for l in instr),
    }

def main():
    runtime = ROOT / 'runtime/maru-socket.ll'
    image0 = ROOT / 'out/selfhost16_image0.ll'
    a = measure(runtime); b = measure(image0)
    checks = {
        'runtime_lines': a['lines'] == 54351,
        'runtime_ptrtoint_rows': a['ptrtoint_rows'] == 2527,
        'runtime_word_const_zero': a['word_const_roundtrips'] == 0,
        'runtime_roundtrip_total': a['roundtrip_total'] == 356,
        'runtime_bitcast_rows': a['bitcast_rows'] == 17,
        'runtime_bitcast_oop_ptr_zero': a['bitcast_oop_ptr_rows'] == 0,
        'runtime_indirect_call_bitcast_zero': a['indirect_call_bitcast_rows'] == 0,
        'image0_matches_runtime': a == b,
        'ptrtoint_reduction_ge_3600': 6148 - a['ptrtoint_rows'] >= 3600,
    }
    ok = all(checks.values())
    out = {'runtime': a, 'selfhost_image0': b, 'checks': checks,
           'prereg_miss': [k for k,v in checks.items() if not v], 'pass': ok}
    (Path(__file__).resolve().parents[1] / 'out/maru0016_alias_audit.json').write_text(json.dumps(out, indent=2))
    print('MARU0016-ALIAS runtime lines=%d ptrtoint_rows=%d word_const=%d roundtrip_total=%d bitcast_rows=%d' % (
        a['lines'], a['ptrtoint_rows'], a['word_const_roundtrips'], a['roundtrip_total'], a['bitcast_rows']))
    print('MARU0016-ALIAS image0 lines=%d ptrtoint_rows=%d word_const=%d roundtrip_total=%d' % (
        b['lines'], b['ptrtoint_rows'], b['word_const_roundtrips'], b['roundtrip_total']))
    if out['prereg_miss']:
        print('PREREG-MISS', ','.join(out['prereg_miss']))
    print('G-MARU0016-LITERAL-ALIAS', 'PASS' if ok else 'FAIL')
    if not ok: sys.exit(1)
if __name__ == '__main__': main()
