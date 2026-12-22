#!/usr/bin/env python3
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
d=json.loads((ROOT/'out/g3_probe_summary.json').read_text())
b,a,c=d['base_g1'],d['g3_probe_best'],d['g3_probe_variant_b']
print('G3-BASE cfgfix=%ss gc=%d rss=%dKB moduleM=%ss gc=%d rss=%dKB samples=%d mark=%d' % (
 b['cfgfix_best_s'],b['cfgfix_gc_runs'],b['cfgfix_rss_kb'],b['moduleM_wall_s'],b['moduleM_gc_runs'],b['moduleM_rss_kb'],b['profile_samples'],b['profile_mark_samples']))
print('G3-PROBE bestA cfgfix=%s moduleM=%ss rss=%dKB samples=%d mark=%d | variantB cfgfix=%s moduleM=%ss samples=%d mark_body=%d' % (
 a['cfgfix_wall_runs_s'],a['moduleM_wall_s'],a['moduleM_rss_kb'],a['profile_samples'],a['profile_mark_samples'],
 c['cfgfix_wall_runs_s'],c['moduleM_wall_s'],c['profile_samples'],c['profile_mark_body_samples']))
checks={
 'moduleM_not_regressed': a['moduleM_wall_s'] <= b['moduleM_wall_s'],
 'mark_reduction_ge_11pct': a['profile_mark_samples'] <= 22500,
 'samples_le_112000': a['profile_samples'] <= 112000,
 'variantB_no_regression': min(c['cfgfix_wall_runs_s']) <= 4.9,
}
for k,v in checks.items():
 if not v: print('PREREG-MISS',k,'recorded in g3_probe_summary.json')
print('G-MARU0019-G3-RETRACTED PASS-WITH-MISS (G3 retracted; C0 structural gates kept; final G1 baseline)')
