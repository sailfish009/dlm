#!/usr/bin/env python3
"""0559/0560 timing separation: routing-only vs kernel admit-rule wall time (Python perf_counter)."""
import os, subprocess, sys, tempfile, time
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from maru_runtime import ROOT, channel_files, require_runtime

CH = channel_files()
BIN = require_runtime()

def run(script_path, reps=3):
    best = None
    for _ in range(reps):
        t0 = time.perf_counter()
        p = subprocess.run([BIN] + CH + [str(script_path)], cwd=ROOT,
                           capture_output=True, text=True, timeout=300)
        dt = time.perf_counter() - t0
        if p.returncode != 0:
            raise SystemExit(f"measure script failed: {script_path}\n{p.stdout}\n{p.stderr}")
        if best is None or dt < best:
            best = dt
    return best

with tempfile.NamedTemporaryFile("w", suffix=".l", delete=False) as f:
    f.write('(emit "BASE" 1)\n')
    base_script = f.name
try:
    base = run(base_script)
finally:
    os.unlink(base_script)

route_script = ROOT / "src/agent/bench_cond_route.l"
kernel_script = ROOT / "src/agent/bench_cond_kernel.l"
t_route = run(route_script)
t_kernel = run(kernel_script)
route_net = max(0.0, t_route - base)
kernel_net = max(0.0, t_kernel - base)
route_ms = route_net * 1000.0 / 20.0
kernel_ms = kernel_net * 1000.0 / 50.0
print("COND-TIMING base_ms=%.1f route_total_ms=%.1f route_ms_per_call=%.2f kernel_total_ms=%.1f kernel_ms_per_call=%.2f"
      % (base * 1000, route_net * 1000, route_ms, kernel_net * 1000, kernel_ms))
