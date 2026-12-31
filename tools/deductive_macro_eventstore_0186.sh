#!/usr/bin/env bash
# DLM v0.0900 / neurosym v0.0186 native eventstore macro bridge (shell + Maru; no Python).
# Usage: tools/deductive_macro_eventstore_0186.sh <events.tsv> <out_trace.txt> [normal|tamper]
set -euo pipefail
cd "$(dirname "$0")/.."
EVENTS="${1:?events.tsv required}"
TRACE="${2:?out_trace.txt required}"
MODE="${3:-normal}"
mkdir -p "$(dirname "$TRACE")"
MARU=/research/BACKUP/maru_v0.0034
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(for f in $(cat channel_guide.lst); do printf '%s/%s ' "$PWD" "$f"; done)
FILES="$FILES $PWD/src/dlm/deductive_macro_0186.l"
CMDS=$(mktemp)
{
  echo ":esreset"
  awk -F '\t' 'NF>=3 {printf ":d186append %s %s %s", $1, $2, $3; if (NF>=4 && $4!="") printf " %s", $4; printf "\n"}' "$EVENTS"
  if [ "$MODE" = "tamper" ]; then
    echo ":estamper ${4:-1}"
    echo ":esverify"
  else
    echo ":esverify"
    echo ":esactive"
    echo ":esretracted"
    echo ":esreplay"
    echo ":esstatus"
    tmp_save=$(mktemp)
    echo ":d186save $tmp_save"
    echo ":esreset"
    echo ":esload $tmp_save"
    echo ":esverify"
    echo ":esactive"
    echo ":esretracted"
    echo ":esstatus"
  fi
} > "$CMDS"
TMP_SAVE="${tmp_save:-}"
timeout 120 "$MARU/runtime/maru-socket" $MFILES $FILES "$PWD/src/agent/run_grammar.l" < "$CMDS" > "$TRACE" 2>&1 || true
[ -n "$TMP_SAVE" ] && rm -f "$TMP_SAVE" || true
rm -f "$CMDS"
