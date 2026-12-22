#!/usr/bin/env python3
"""Validate maru_v0.0017 G1 measurements and emit PREREG-MISS disclosures."""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
d = json.loads((ROOT / 'out/g1_summary.json').read_text())
b, c = d['baseline_v0016'], d['candidate_v0017']
checks = {
    'P1_correctness': d['passes']['P1_correctness'],
    'P2_cfgfix_gc_le_124': c['cfgfix']['gc_runs'] <= 124,
    'P2_moduleM_gc_le_3600': c['module_m']['gc_runs'] <= 3600,
    'P3_cfgfix_wall_le_3.8': c['cfgfix']['best_wall_s'] <= 3.8,
    'P3_moduleM_wall_le_170': c['module_m']['wall_s'] <= 170,
    'P4_cfgfix_rss_le_62000': c['cfgfix']['maxrss_kb'] <= 62000,
    'P4_moduleM_rss_le_138000': c['module_m']['maxrss_kb'] <= 138000,
    'P5_gc_pct_le_60': c['profile_module_m']['gc_pct'] <= 60,
    'P5_mark_reduction_ge_40pct': (1 - c['profile_module_m']['mark_samples']/b['profile_module_m']['mark_samples']) >= 0.40,
}
miss = [k for k,v in checks.items() if not v]
print('G1-SUMMARY baseline_cfgfix=%ss/GC%d/RSS%dKB moduleM=%ss/GC%d/RSS%dKB' % (
    b['cfgfix']['wall_s'], b['cfgfix']['gc_runs'], b['cfgfix']['maxrss_kb'],
    b['module_m']['wall_s'], b['module_m']['gc_runs'], b['module_m']['maxrss_kb']))
print('G1-SUMMARY candidate_cfgfix_best=%ss/GC%d/RSS%dKB moduleM=%ss/GC%d/RSS%dKB' % (
    c['cfgfix']['best_wall_s'], c['cfgfix']['gc_runs'], c['cfgfix']['maxrss_kb'],
    c['module_m']['wall_s'], c['module_m']['gc_runs'], c['module_m']['maxrss_kb']))
print('G1-PROFILE baseline_samples=%d gc_pct=%.2f mark=%d | candidate_samples=%d gc_pct=%.2f mark=%d' % (
    b['profile_module_m']['samples'], b['profile_module_m']['gc_pct'], b['profile_module_m']['mark_samples'],
    c['profile_module_m']['samples'], c['profile_module_m']['gc_pct'], c['profile_module_m']['mark_samples']))
if miss:
    print('PREREG-MISS ' + ','.join(miss) + ' cfgfix_wall_expected=3.8 observed=%s' % c['cfgfix']['best_wall_s'])
print('G-MARU0017-GC-ADAPTIVE', 'PASS' if not miss else 'PASS-WITH-MISS')
