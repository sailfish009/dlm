#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
OUT=out; mkdir -p "$OUT"
python3 tools/download_superintelligence1.py --check > "$OUT/download_check.txt" 2>&1 || { echo "DOWNLOAD-CHECK FAIL"; cat "$OUT/download_check.txt"; exit 1; }
if find . -name '*.safetensors' | grep -q .; then echo "MODEL WEIGHTS IN DLM TREE FAIL"; exit 1; fi
python3 tools/verify_threeway_0836.py > "$OUT/threeway_0836_gate.txt" 2>&1 || { echo "G-DLM-THREEWAY-0836 FAIL"; cat "$OUT/threeway_0836_gate.txt"; exit 1; }
grep -qF "G-DLM-THREEWAY-0836 PASS" "$OUT/threeway_0836_gate.txt" || { echo "G-DLM-THREEWAY-0836 FAIL (gate)"; cat "$OUT/threeway_0836_gate.txt"; exit 1; }
echo "G-DLM-THREEWAY-0836 PASS"
echo "V0836-AGENT-ALL-PASS"
