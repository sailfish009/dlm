#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
MARU_ROOT="${MARU_ROOT:-/research/BACKUP/maru_v0.0034}"
MARU="${MARU_BIN:-$MARU_ROOT/runtime/maru-socket}"
if [[ ! -x "$MARU" ]]; then
  MARU=/research/build/media_ir_0001/maru_freestanding/runtime/maru-media-kernels
fi
[[ -x "$MARU" ]] || { echo "missing Maru runtime: $MARU (set MARU_ROOT or MARU_BIN)" >&2; exit 1; }
export MARU_ROOT
MARU_FILES="$(cd "$MARU_ROOT" && for f in $(tr '\n' ' ' < channel.lst); do printf '%s/%s ' "$MARU_ROOT" "$f"; done)"
DLM_FILES="$(for f in $(tr '\n' ' ' < channel_guide.lst); do printf '%s/%s ' "$PWD" "$f"; done)"
ENGLDG="${ENGLDG_ROOT:-/research/engdlg_v0.0001}"
CHAT_FILES="$ENGLDG/tools/dlg_0001.l $ENGLDG/tools/dlg_chat_0911.l"
exec "$MARU" $MARU_FILES $DLM_FILES $CHAT_FILES
