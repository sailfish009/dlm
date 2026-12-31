#!/usr/bin/env bash
# dlm v0.0910 — shell-only MNIST web-code memory runner (clean runtime + KIR core + new code module)
set -euo pipefail
cd /research/dlm_v0.0910
CMDFILE="${1:?commands_file required}"
TRACE="${2:?trace_file required}"
MARU=/research/BACKUP/maru_v0.0034
DLM=/research/dlm_v0.0910
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(for f in $(cat "$DLM/channel_guide_webonly_0906.lst"); do printf '%s/%s ' "$DLM" "$f"; done)
FILES="$FILES $DLM/src/dlm/web_only_runtime_0906.l $DLM/src/dlm/kir_0909.l $DLM/src/dlm/mnist_code_0910.l"
timeout 300 "$MARU/runtime/maru-socket" $MFILES $FILES "$DLM/src/agent/run_grammar.l" < "$CMDFILE" > "$TRACE" 2>&1 || true
