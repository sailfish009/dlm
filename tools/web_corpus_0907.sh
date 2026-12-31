#!/usr/bin/env bash
# dlm_v0.0907 — shell-only clean web corpus retrieval runner (no authored dialogue modules)
# Usage: tools/web_corpus_0907.sh <commands_file> <trace_file>
set -euo pipefail
cd /research/dlm_v0.0907
CMDFILE="${1:?commands_file required}"
TRACE="${2:?trace_file required}"
MARU=/research/BACKUP/maru_v0.0034
DLM=/research/dlm_v0.0907
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(for f in $(cat "$DLM/channel_guide_webonly_0906.lst"); do printf '%s/%s ' "$DLM" "$f"; done)
FILES="$FILES $DLM/src/dlm/web_only_runtime_0906.l $DLM/src/dlm/web_corpus_0907.l"
timeout 900 "$MARU/runtime/maru-socket" $MFILES $FILES "$DLM/src/agent/run_grammar.l" < "$CMDFILE" > "$TRACE" 2>&1 || true
