#!/usr/bin/env bash
set -euo pipefail
# Host orchestration boundary for v0188 paired live Turing test.
cd /research/dlm_v0.0900
exec python3 /research/neurosym_v0.0188/tools/run_dialogue_repair_0188.py "$@"
