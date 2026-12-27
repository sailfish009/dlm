#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
OUT=out; mkdir -p "$OUT"
python3 tools/download_superintelligence1.py --check > "$OUT/download_check.txt" 2>&1 || { echo "DOWNLOAD-CHECK FAIL"; cat "$OUT/download_check.txt"; exit 1; }
if find . -name '*.safetensors' | grep -q .; then echo "MODEL WEIGHTS IN DLM TREE FAIL"; exit 1; fi
python3 tools/run_symbolic_routing_0861.py --check > "$OUT/symbolic_routing_0861_verify.txt" 2>&1 || { echo "G-DLM-SYMBOLIC-ROUTING-0861 FAIL"; cat "$OUT/symbolic_routing_0861_verify.txt"; exit 1; }
grep -qF "G-DLM-SYMBOLIC-ROUTING-0861 PASS" "$OUT/symbolic_routing_0861_verify.txt" || { echo "G-DLM-SYMBOLIC-ROUTING-0861 FAIL (gate)"; cat "$OUT/symbolic_routing_0861_verify.txt"; exit 1; }
echo "G-DLM-SYMBOLIC-ROUTING-0861 PASS"
echo "V0861-AGENT-ALL-PASS"
