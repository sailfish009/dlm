#!/usr/bin/env bash
# dlm 0.0569 — live rerun: actual Maru HTTPS web + actual LLM proxy dialogue.
set -euo pipefail
cd "$(dirname "$0")"
python3 tools/run_live_baseline.py
python3 tools/check_live_baseline_record.py
