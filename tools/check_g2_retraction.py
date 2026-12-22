#!/usr/bin/env python3
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
d = json.loads((ROOT/'out/g2_probe_summary.json').read_text())
b, g = d['base_v0017'], d['g2_probe']
print('G2-BASE cfgfix_best=%ss gc=%d rss=%dKB moduleM=%ss gc=%d rss=%dKB profile_samples=%d gc_pct=%.2f alloc=%d' % (
 b['cfgfix_wall_best_s'], b['cfgfix_gc_runs'], b['cfgfix_rss_kb'],
 b['moduleM_wall_s'], b['moduleM_gc_runs'], b['moduleM_rss_kb'],
 b['profile_samples'], b['profile_gc_pct'], b['profile_allocate_samples']))
print('G2-PROBE cfgfix_runs=%s gc=%d rss=%dKB moduleM=%ss gc=%d rss=%dKB profile_samples=%d gc_pct=%.2f alloc=%d sweep=%d' % (
 g['cfgfix_wall_runs_s'], g['cfgfix_gc_runs'], g['cfgfix_rss_kb'],
 g['moduleM_wall_s'], g['moduleM_gc_runs'], g['moduleM_rss_kb'],
 g['profile_samples'], g['profile_gc_pct'], g['profile_allocate_samples'], g['profile_sweep_samples']))
checks = {
 'P2_cfgfix_wall': min(g['cfgfix_wall_runs_s']) <= 4.64,
 'P3_moduleM_wall': g['moduleM_wall_s'] <= 100,
 'P4_allocate_le_10000': g['profile_allocate_samples'] <= 10000,
 'P4_total_le_105000': g['profile_samples'] <= 105000,
}
for k,v in checks.items():
 if not v: print('PREREG-MISS', k, 'expected/failed; recorded in g2_probe_summary.json')
print('G-MARU0018-G2-RETRACTED PASS-WITH-MISS (G2 retracted; final tree keeps G1 v0.0017 baseline)')
