#!/usr/bin/env bash
set -euo pipefail
cd /research/dlm_v0.0899
exec python3 /research/neurosym_v0.0183/tools/run_concept_turing_0183.py "$@"
