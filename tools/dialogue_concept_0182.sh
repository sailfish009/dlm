#!/usr/bin/env bash
set -euo pipefail
# Host orchestration boundary for v0182 concept/role-gated dialogue probes.
cd /research/dlm_v0.0899
exec python3 /research/neurosym_v0.0182/tools/run_dlm_concept_dialogue_0182.py "$@"
