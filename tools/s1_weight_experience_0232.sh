#!/usr/bin/env bash
# DLM v0.0902 / neurosym v0.0232 — shell-only native Maru S1 weight-experience bridge.
# Usage: tools/s1_weight_experience_0232.sh <commands_file> <trace_file>
set -euo pipefail
cd "$(dirname "$0")/.."
CMDFILE="${1:?commands_file required}"
TRACE="${2:?trace.txt required}"
MARU=/research/BACKUP/maru_v0.0034
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(for f in $(cat channel_guide.lst); do printf '%s/%s ' "$PWD" "$f"; done)
FILES="$FILES $PWD/src/dlm/s1_weight_experience_0232.l"
mkdir -p "$(dirname "$TRACE")"
timeout 300 "$MARU/runtime/maru-socket" $MFILES $FILES "$PWD/src/agent/run_grammar.l" < "$CMDFILE" > "$TRACE" 2>&1 || true
