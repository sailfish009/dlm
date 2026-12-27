#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
OUT=out; mkdir -p "$OUT"
python3 tools/run_code_agent_0834.py > "$OUT/code_agent_0834_verify.txt" 2>&1 || { echo "G-DLM-CODE-AGENT-0834 FAIL"; cat "$OUT/code_agent_0834_verify.txt"; exit 1; }
grep -qF "G-DLM-CODE-AGENT-0834 PASS" "$OUT/code_agent_0834_verify.txt" || { echo "G-DLM-CODE-AGENT-0834 FAIL (gate)"; cat "$OUT/code_agent_0834_verify.txt"; exit 1; }
python3 tools/verify_repl_demo_0834.py > "$OUT/repl_demo_0834_verify.txt" 2>&1 || { echo "G-DLM-REPL-DEMO-0834 FAIL"; cat "$OUT/repl_demo_0834_verify.txt"; exit 1; }
grep -qF "G-DLM-REPL-DEMO-0834 PASS" "$OUT/repl_demo_0834_verify.txt" || { echo "G-DLM-REPL-DEMO-0834 FAIL (gate)"; cat "$OUT/repl_demo_0834_verify.txt"; exit 1; }
echo "G-DLM-CODE-AGENT-0834 PASS"
echo "G-DLM-REPL-DEMO-0834 PASS"
echo "V0834-AGENT-ALL-PASS"
