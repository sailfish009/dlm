#!/usr/bin/env bash
# DLM v0.0903 / decomp_v0.0008 — shell-only native Maru DLM decomposition reflection runner.
# Usage: tools/s1_decomp_0008.sh <commands_file> <trace_file>
set -euo pipefail
cd /research/decomp_v0.0008
CMDFILE="${1:?commands_file required}"
TRACE="${2:?trace_file required}"
MARU=/research/BACKUP/maru_v0.0034
DLM=/research/dlm_v0.0903
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(for f in $(cat "$DLM/channel_guide.lst"); do printf '%s/%s ' "$DLM" "$f"; done)
FILES="$FILES $DLM/src/dlm/s1_decomp_0008.l"
mkdir -p "$(dirname "$TRACE")"
timeout 300 "$MARU/runtime/maru-socket" $MFILES $FILES "$DLM/src/agent/run_grammar.l" < "$CMDFILE" > "$TRACE" 2>&1 || true
