#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
MARU_ROOT="${MARU_ROOT:-/research/BACKUP/maru_v0.0034}"
MARU="$MARU_ROOT/runtime/maru-socket"
[[ -x "$MARU" ]] || { echo "missing Maru runtime: $MARU (set MARU_ROOT)"; exit 1; }
export MARU_ROOT
MARU_FILES="$(cd "$MARU_ROOT" && for f in $(tr '\n' ' ' < channel.lst); do printf '%s/%s ' "$MARU_ROOT" "$f"; done)"
DLM_FILES="$(for f in $(tr '\n' ' ' < channel_grammar.lst); do printf '%s/%s ' "$PWD" "$f"; done)"
exec "$MARU" $MARU_FILES $DLM_FILES "$PWD/src/agent/repl_grammar_0835.l"
