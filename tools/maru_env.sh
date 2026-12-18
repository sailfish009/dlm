#!/usr/bin/env bash
# External Maru runtime dependency for dlm.
# Override MARU_ROOT (default /research/maru_v0.0002) or MARU_RUNTIME.
MARU_ROOT="${MARU_ROOT:-/research/maru_v0.0002}"
if [[ ! -d "$MARU_ROOT" ]]; then
  echo "missing external Maru tree: MARU_ROOT=$MARU_ROOT" >&2
  return 1 2>/dev/null || exit 1
fi
MARU_ROOT="$(cd "$MARU_ROOT" && pwd)"
MARU_RUNTIME="${MARU_RUNTIME:-$MARU_ROOT/runtime/maru-socket}"
if [[ ! -x "$MARU_RUNTIME" ]]; then
  echo "missing external Maru runtime: $MARU_RUNTIME" >&2
  return 1 2>/dev/null || exit 1
fi
MARU="$MARU_RUNTIME"
MARU_CHANNEL_FILES=""
while IFS= read -r p; do
  [[ -n "$p" ]] || continue
  MARU_CHANNEL_FILES+="$MARU_ROOT/$p "
done < "$MARU_ROOT/channel.lst"
DLM_CHANNEL_FILE="${DLM_ROOT:-$PWD}/channel.lst"
DLM_CHANNEL_FILES=""
while IFS= read -r p; do
  [[ -n "$p" ]] || continue
  DLM_CHANNEL_FILES+="$p "
done < "$DLM_CHANNEL_FILE"
FILES="${MARU_CHANNEL_FILES}${DLM_CHANNEL_FILES}"
