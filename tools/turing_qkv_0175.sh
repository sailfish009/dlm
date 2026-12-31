#!/usr/bin/env bash
set -euo pipefail
# Host orchestration boundary for v0175 QKV-gated paired Turing test.
# DLM core/eventstore/verify path untouched; runs actual DLM v0.0898 Maru stack.
cd /research/dlm_v0.0898
exec python3 /research/neurosym_v0.0175/tools/run_qkv_turing_0175.py "$@"
