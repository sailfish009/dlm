#!/usr/bin/env bash
set -euo pipefail
CMDFILE="${1:?commands}"; TRACE="${2:?trace}"
MARU=/research/build/media_ir_0001/maru_freestanding/runtime/maru-media-kernels
CH=/research/BACKUP/maru_v0.0034
DLM=/research/dlm_v0.0911
MFILES=$(for f in $(cat "$CH/channel.lst"); do printf '%s/%s ' "$CH" "$f"; done)
FILES=$(for f in $(cat "$DLM/channel_guide.lst"); do printf '%s/%s ' "$DLM" "$f"; done)
timeout 300 "$MARU" $MFILES $FILES "$DLM/src/agent/run_grammar.l" < "$CMDFILE" > "$TRACE" 2>&1 || true
