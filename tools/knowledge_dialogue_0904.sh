#!/usr/bin/env bash
# DLM v0.0904 / turing_v0.0002 — shell-only native Maru knowledge dialogue command runner.
# Usage: tools/knowledge_dialogue_0904.sh <commands_file> <trace_file>
set -euo pipefail
cd /research/dlm_v0.0904
CMDFILE="${1:?commands_file required}"
TRACE="${2:?trace_file required}"
MARU=/research/BACKUP/maru_v0.0034
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(for f in $(cat channel_guide.lst); do printf '%s/%s ' "$PWD" "$f"; done)
FILES="$FILES $PWD/src/dlm/knowledge_dialogue_0904.l"
mkdir -p "$(dirname "$TRACE")"
timeout 300 "$MARU/runtime/maru-socket" $MFILES $FILES "$PWD/src/agent/run_grammar.l" < "$CMDFILE" > "$TRACE" 2>&1 || true
