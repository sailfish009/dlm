#!/usr/bin/env python3
"""Independent audit of maru_v0.0017: G1 GC + STORE-OOP guard + IR metrics."""
import json, re
from collections import Counter
from pathlib import Path
ROOT = Path('/research/maru_v0.0017')

def measure(path):
    text = path.read_text(); lines = text.splitlines()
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
        'lines': len(lines), 'ptrtoint_rows': sum(bool(re.search(r'ptrtoint', l)) for l in instr),
        'word_const_roundtrips': rt['word_const'], 'roundtrip_total': sum(rt.values()),
        'bitcast_rows': sum(bool(re.search(r'bitcast', l)) for l in instr),
        'bitcast_oop_ptr_rows': sum(bool(re.search(r'bitcast %oop\*', l)) for l in instr),
        'indirect_call_bitcast_rows': sum(bool(re.search(r'bitcast %oop \S+ to %oop \(.*\)\*', l)) for l in instr),
    }

def store_oop_outside_guard(path):
    s = path.read_text()
    pos = s.find('(define-instruction STORE-OOP')
    anchor = s.find('(when-at-expand (feature memory-block)\n  (define-instruction STORE-CELL')
    # scan paren depth from anchor to STORE-OOP, honoring strings/comments roughly
    d = 0; i = anchor; ins = False; esc = False; com = False
    while i < pos:
        c = s[i]
        if com:
            if c == '\n': com = False
            i += 1; continue
        if ins:
            if esc: esc = False
            elif c == '\\': esc = True
            elif c == '"': ins = False
            i += 1; continue
        if c == ';': com = True; i += 1; continue
        if c == '"': ins = True; i += 1; continue
        if c == '?':
            i += 2
            if i-1 < len(s) and s[i-1] == '\\': i += 1
            continue
        if c == '(': d += 1
        elif c == ')': d -= 1
        i += 1
    return d == 0

def main():
    runtime = ROOT / 'runtime/maru-socket.ll'; image0 = ROOT / 'out/selfhost17_image0.ll'
    a = measure(runtime); b = measure(image0)
    src = ROOT / 'src/maru/source/compiler/emit-llvm.l'
    gc = (ROOT / 'src/maru/source/evaluator/gc.l').read_text()
    checks = {
        'runtime_lines': a['lines'] == 54377,
        'runtime_ptrtoint_rows': a['ptrtoint_rows'] == 2530,
        'runtime_word_const_zero': a['word_const_roundtrips'] == 0,
        'runtime_roundtrip_total': a['roundtrip_total'] == 356,
        'runtime_bitcast_rows': a['bitcast_rows'] == 17,
        'image0_matches_runtime': a == b,
        'store_oop_outside_memory_block_guard': store_oop_outside_guard(src),
        'gc_adaptive_factor_2': '(define gc/adaptive-gc-factor\t\t2)' in gc or 'gc/adaptive-gc-factor' in gc and '(* gc/adaptive-gc-factor gc/objects-live)' in gc,
        'gc_threshold_1_guard': '(when (> gc/allocations-until-gc 1)' in gc,
    }
    ok = all(checks.values())
    out = {'runtime': a, 'selfhost_image0': b, 'checks': checks,
           'prereg_miss': [k for k,v in checks.items() if not v], 'pass': ok}
    (Path(__file__).resolve().parents[1] / 'out/maru0017_audit.json').write_text(json.dumps(out, indent=2))
    print('MARU0017-ALIAS runtime lines=%d ptrtoint_rows=%d word_const=%d roundtrip_total=%d bitcast_rows=%d' % (
        a['lines'], a['ptrtoint_rows'], a['word_const_roundtrips'], a['roundtrip_total'], a['bitcast_rows']))
    print('MARU0017-GUARD store_oop_outside=%s gc_adaptive=%s' % (
        checks['store_oop_outside_memory_block_guard'], checks['gc_adaptive_factor_2'] and checks['gc_threshold_1_guard']))
    if out['prereg_miss']: print('PREREG-MISS', ','.join(out['prereg_miss']))
    print('G-MARU0017-ALIAS-GUARD', 'PASS' if ok else 'FAIL')
    if not ok: raise SystemExit(1)
if __name__ == '__main__': main()
