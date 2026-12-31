#!/usr/bin/env bash
# dlm_v0.0906 — shell-only clean web-only runtime (no authored dialogue modules)
# Usage: tools/web_only_0906.sh <commands_file> <trace_file>
set -euo pipefail
cd /research/dlm_v0.0906
CMDFILE="${1:?commands_file required}"
TRACE="${2:?trace_file required}"
MARU=/research/BACKUP/maru_v0.0034
DLM=/research/dlm_v0.0906
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(for f in $(cat "$DLM/channel_guide_webonly_0906.lst"); do printf '%s/%s ' "$DLM" "$f"; done)
FILES="$FILES $DLM/src/dlm/web_only_runtime_0906.l"
timeout 900 "$MARU/runtime/maru-socket" $MFILES $FILES "$DLM/src/agent/run_grammar.l" < "$CMDFILE" > "$TRACE" 2>&1 || true
