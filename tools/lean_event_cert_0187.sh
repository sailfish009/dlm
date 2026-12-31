#!/usr/bin/env bash
# DLM v0.0900 / neurosym v0.0187 — shell-only Lean event/transition cert checker.
# Usage: tools/lean_event_cert_0187.sh <cert.lean> <log.txt>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LEAN=/research/toolchain/lean-4.28.0-linux/bin/lean
VENDOR=/research/maru_v0.0071/vendor/lean-nano-llvm-alias-0067/.lake/build/lib/lean
export LEAN_PATH="$VENDOR"
CERT="${1:?cert.lean required}"
LOG="${2:?log.txt required}"
mkdir -p "$(dirname "$LOG")"
cd "$ROOT"
rc=0
timeout 180 "$LEAN" "$CERT" > "$LOG" 2>&1 || rc=$?
cat "$LOG"
exit "$rc"
