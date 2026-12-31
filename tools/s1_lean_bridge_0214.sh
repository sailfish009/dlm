#!/usr/bin/env bash
# DLM v0.0901 / neurosym v0.0214 — shell-only native Maru Lean certificate bridge.
# Usage: tools/s1_lean_bridge_0214.sh <cert.lean> <log.txt> <trace.txt>
set -euo pipefail
cd "$(dirname "$0")/.."
CERT="${1:?cert.lean required}"
LOG="${2:?log.txt required}"
TRACE="${3:?trace.txt required}"
export LEAN_PATH=/research/maru_v0.0071/vendor/lean-nano-llvm-alias-0067/.lake/build/lib/lean
MARU=/research/BACKUP/maru_v0.0034
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(for f in $(cat channel_guide.lst); do printf '%s/%s ' "$PWD" "$f"; done)
FILES="$FILES $PWD/src/dlm/s1_lean_bridge_0214.l"
CMDS=$(mktemp)
echo ":s1lean $CERT $LOG" > "$CMDS"
mkdir -p "$(dirname "$TRACE")" "$(dirname "$LOG")"
timeout 600 "$MARU/runtime/maru-socket" $MFILES $FILES "$PWD/src/agent/run_grammar.l" < "$CMDS" > "$TRACE" 2>&1 || true
rm -f "$CMDS"
