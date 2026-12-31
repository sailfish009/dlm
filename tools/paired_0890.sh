#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/out"; mkdir -p "$OUT"
MODE="${1:-dm}"
MARU=/research/BACKUP/maru_v0.0034
MODELS=/research/models.json
URL="$(jq -r '.providers["qwen-custom"].baseUrl' "$MODELS" | sed 's#/$##')/chat/completions"
KEY="$(jq -r '.providers["qwen-custom"].apiKey' "$MODELS")"
MODEL=qwen4-max
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(cd "$ROOT"; for f in $(cat channel_guide.lst); do printf '%s/%s ' "$ROOT" "$f"; done)
cd "$ROOT"
coproc DLM { "$MARU/runtime/maru-socket" $MFILES $FILES "$ROOT/src/agent/run_grammar.l"; }
DLM_R=${DLM[0]}; DLM_W=${DLM[1]}; DLM_PID=$DLM_PID
cleanup(){ exec {DLM_W}>&- 2>/dev/null || true; kill "$DLM_PID" 2>/dev/null || true; wait "$DLM_PID" 2>/dev/null || true; }
trap cleanup EXIT
dlm_line(){ local line; while IFS= read -r -t 60 -u "$DLM_R" line; do case "$line" in @@CMD\ \(*) printf '%s\n' "$line"; return 0;; esac; done; return 1; }
dlm_send(){ printf '%s\n' "$1" >&"$DLM_W"; dlm_line; }
ans_from_line(){
  local l="$1" p a t
  if [[ "$l" == "@@CMD (rtalk "* ]]; then
    p="${l#@@CMD (rtalk }"; p="${p%)@@}"; a="${p#*RESPONSE=}"; if [ "$a" = "$p" ]; then a="$p"; else a="${a%%|*}"; fi; printf '%s' "$a"; return 0
  fi
  if [[ "$l" == "@@CMD (gtalk "* ]]; then
    p="${l#@@CMD (gtalk }"; p="${p%)@@}"; t="${p#*answer=}"; if [ "$t" = "$p" ]; then printf '%s' "$p"; else printf '%s' "${t%%|*}"; fi; return 0
  fi
  printf '%s' "$l"
}
READY=0
while IFS= read -r -t 30 -u "$DLM_R" line; do case "$line" in *@@DLM-READY*) READY=1; break;; esac; done
if [ "$READY" != 1 ]; then echo "DLM not ready"; exit 1; fi
for c in ':numwords data/maru_number_words.tsv' ':arithload data/verified_axioms.tsv' ':udreset' ':screset' ':scresetlog' ':greset' ':direset' ':dmreset' ':dmload data/dm_store_0868.tsv' ':dmcontextreset' ':drreset' ':drset rotating' ':gstrict off'; do
  dlm_send "$c" >/dev/null || true
done
for c in ':dienable book_qualifier' ':dienable empty_response' ':dienable statement_when' ':dienable recall_mention' ':dienable contraction_neg' ':ditoken physician doctor' ':ditoken enjoy like' ':ditoken fond like' ':ditoken submarines submarine' ':ditoken smiled smile' ':ditoken laughed laugh' ':ditoken taste like' ':ditoken mentioned say'; do
  dlm_send "$c" >/dev/null || true
done
if [ "$MODE" = hybrid ]; then dlm_send ':rtmode hybrid' >/dev/null; else dlm_send ':rtmode dm' >/dev/null; fi

JUDGE_PROMPT="You are evaluating one assistant reply in a scripted 12-turn conversation.
Score the FINAL assistant reply only. Use 0-10 for relevance (does it address the user's turn), semantic_fidelity (does it preserve answer type, focus, negation/quantifier, and avoid unrelated content), and coherence (does it fit the conversation/context). Use 1-10 for human_likeness.
Return JSON ONLY: {\"relevance\":0-10,\"semantic_fidelity\":0-10,\"coherence\":0-10,\"human_likeness\":1-10,\"reason\":\"...\"}"
judge_call(){
  local user="$1" req resp
  req=$(jq -n --arg model "$MODEL" --arg user "$user" '{model:$model,temperature:0.2,max_tokens:300,messages:[{role:"user",content:$user}]}')
  resp=$(curl -sS --max-time 120 "$URL" -H 'Content-Type: application/json' -H "Authorization: Bearer $KEY" -d "$req" 2>/dev/null || true)
  printf '%s' "$resp" | jq -r '.choices[0].message.content // empty' 2>/dev/null || true
}
parse_score(){
  local s="$1" t
  s="${s#\`\`\`json}"; s="${s#\`\`\`}"; s="${s%\`\`\`}"
  if printf '%s' "$s" | jq -e '(.relevance|type=="number") and (.semantic_fidelity|type=="number") and (.coherence|type=="number") and (.human_likeness|type=="number")' >/dev/null 2>&1; then printf '%s' "$s" | jq -c '{relevance,semantic_fidelity,coherence,human_likeness}'; return 0; fi
  t=$(printf '%s' "$s" | tr '\n' ' ' | sed -E 's/^[^{]*(\{.*\})[^}]*$/\1/')
  if printf '%s' "$t" | jq -e '(.relevance|type=="number") and (.semantic_fidelity|type=="number") and (.coherence|type=="number") and (.human_likeness|type=="number")' >/dev/null 2>&1; then printf '%s' "$t" | jq -c '{relevance,semantic_fidelity,coherence,human_likeness}'; return 0; fi
  local r sf co hl
  r=$(printf '%s' "$s" | tr '\n' ' ' | grep -oE '"relevance"[^0-9]*[0-9]+(\.[0-9]+)?' | head -1 | grep -oE '[0-9]+(\.[0-9]+)?$' || true)
  sf=$(printf '%s' "$s" | tr '\n' ' ' | grep -oE '"semantic_fidelity"[^0-9]*[0-9]+(\.[0-9]+)?' | head -1 | grep -oE '[0-9]+(\.[0-9]+)?$' || true)
  co=$(printf '%s' "$s" | tr '\n' ' ' | grep -oE '"coherence"[^0-9]*[0-9]+(\.[0-9]+)?' | head -1 | grep -oE '[0-9]+(\.[0-9]+)?$' || true)
  hl=$(printf '%s' "$s" | tr '\n' ' ' | grep -oE '"human_likeness"[^0-9]*[0-9]+(\.[0-9]+)?' | head -1 | grep -oE '[0-9]+(\.[0-9]+)?$' || true)
  if [ -n "$r" ] && [ -n "$sf" ] && [ -n "$co" ] && [ -n "$hl" ]; then
    printf '{"relevance":%s,"semantic_fidelity":%s,"coherence":%s,"human_likeness":%s}' "$r" "$sf" "$co" "$hl"; return 0
  fi
  return 1
}
SCORES="$OUT/paired_0890_${MODE}_scores.tsv"; : > "$SCORES"
TRANS="$OUT/paired_0890_${MODE}_transcript.txt"; : > "$TRANS"
convo=""; idx=0
while IFS= read -r msg; do
  idx=$((idx+1))
  line=$(dlm_send ":rtalk $msg" || true)
  ans=$(ans_from_line "$line")
  if [[ "$line" == "@@CMD (gtalk "* ]]; then route=gtalk; else route=dm; fi
  printf '%s\t%s\t%s\t%s\n' "$idx" "$msg" "$ans" "$route" >> "$TRANS"
  user="$JUDGE_PROMPT

Conversation so far:
${convo}

Final user turn: ${msg}
Final assistant reply: ${ans}

Return JSON only with the four numeric keys relevance, semantic_fidelity, coherence, human_likeness; no markdown, no extra text."
  sc=""
  for attempt in 1 2 3 4 5; do
    raw=$(judge_call "$user")
    if sc=$(parse_score "$raw"); then break; fi
    printf '%s' "$raw" > "$OUT/paired_0890_${MODE}_judge_fail_${idx}_try${attempt}.txt"
    if [ "$attempt" -ge 4 ]; then user="Return ONLY a single compact JSON object with numeric keys relevance, semantic_fidelity, coherence, human_likeness for the assistant reply: ${ans}"; else user="${user}

Return only one compact JSON object with numeric keys relevance, semantic_fidelity, coherence, human_likeness. Example: {\"relevance\":5,\"semantic_fidelity\":5,\"coherence\":5,\"human_likeness\":3,\"reason\":\"brief\"}"; fi
  done
  if [ -z "$sc" ]; then sc='{"relevance":null,"semantic_fidelity":null,"coherence":null,"human_likeness":null}'; fi
  printf '%s\t%s\n' "$idx" "$sc" >> "$SCORES"
  convo="${convo}User: ${msg}
Assistant: ${ans}
"
done < <(jq -r '.turns[].message' "$ROOT/data/open_script_0872.json")
# means via jq over scored TSV rows
cut -f2 "$SCORES" | jq -s 'map(select(.relevance != null)) | {n:length, relevance:(map(.relevance)|add/length), semantic_fidelity:(map(.semantic_fidelity)|add/length), coherence:(map(.coherence)|add/length), human_likeness:(map(.human_likeness)|add/length)}' > "$OUT/paired_0890_${MODE}_means.json"
means=$(jq -r '"relevance=\(.relevance) semantic_fidelity=\(.semantic_fidelity) coherence=\(.coherence) human_likeness=\(.human_likeness) turns=\(.n)"' "$OUT/paired_0890_${MODE}_means.json")
printf 'MODE %s MEANS %s\n' "$MODE" "$means" > "$OUT/paired_0890_${MODE}_summary.txt"
printf 'MODE %s MEANS %s\n' "$MODE" "$means"
