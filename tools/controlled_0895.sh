#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; OUT="$ROOT/out"; mkdir -p "$OUT"
MARU=/research/BACKUP/maru_v0.0034; MODELS=/research/models.json
URL="$(jq -r '.providers["qwen-custom"].baseUrl' "$MODELS" | sed 's#/$##')/chat/completions"
KEY="$(jq -r '.providers["qwen-custom"].apiKey' "$MODELS")"; MODEL=qwen4-max
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(cd "$ROOT"; for f in $(cat channel_guide.lst); do printf '%s/%s ' "$ROOT" "$f"; done)
cd "$ROOT"
coproc DLM { "$MARU/runtime/maru-socket" $MFILES $FILES "$ROOT/src/agent/run_grammar.l"; }
DLM_R=${DLM[0]}; DLM_W=${DLM[1]}; DLM_PID=$DLM_PID
cleanup(){ exec {DLM_W}>&- 2>/dev/null || true; kill "$DLM_PID" 2>/dev/null || true; wait "$DLM_PID" 2>/dev/null || true; }
trap cleanup EXIT
dlm_line(){ local line; while IFS= read -r -t 60 -u "$DLM_R" line; do case "$line" in @@CMD\ \(*) printf '%s\n' "$line"; return 0;; esac; done; return 1; }
dlm_send(){ printf '%s\n' "$1" >&"$DLM_W"; dlm_line; }
READY=0
while IFS= read -r -t 30 -u "$DLM_R" line; do case "$line" in *@@DLM-READY*) READY=1; break;; esac; done
if [ "$READY" != 1 ]; then echo "DLM not ready"; exit 1; fi
for c in ':numwords data/maru_number_words.tsv' ':arithload data/verified_axioms.tsv' ':udreset' ':screset' ':greset' ':direset' ':dmreset' ':dmload data/dm_store_0868.tsv' ':dmcontextreset' ':drreset' ':drset rotating' ':gstrict off' ':rtmode dm' ':esreset'; do dlm_send "$c" >/dev/null || true; done
for c in ':dienable book_qualifier' ':dienable empty_response' ':dienable statement_when' ':dienable recall_mention' ':dienable contraction_neg' ':ditoken physician doctor' ':ditoken enjoy like' ':ditoken fond like' ':ditoken submarines submarine' ':ditoken smiled smile' ':ditoken laughed laugh' ':ditoken taste like' ':ditoken mentioned say'; do dlm_send "$c" >/dev/null || true; done
dlm_send ':xpsnapshot' >/dev/null || true; dlm_send ':xpsync' >/dev/null || true
for c in \
 ':xkwitness lex cracked laugh' ':xkpromote lex cracked laugh' \
 ':xkwitness lex meal breakfast' ':xkpromote lex meal breakfast' \
 ':xkwitness lex into like' ':xkpromote lex into like' \
 ':xkwitness real breakfast Breakfast was {VALUE}, and it hit the spot.' \
 ':xkpromote real breakfast Breakfast was {VALUE}, and it hit the spot.' \
 ':xkwitness real laugh_cause I got a laugh out of {VALUE}.' \
 ':xkpromote real laugh_cause I got a laugh out of {VALUE}.' \
 ':xkwitness real smile_cause What made me smile was {VALUE}.' \
 ':xkpromote real smile_cause What made me smile was {VALUE}.' \
 ':xkwitness real book_title It was called {VALUE}.' \
 ':xkpromote real book_title It was called {VALUE}.'; do dlm_send "$c" >/dev/null || true; done
dlm_send ':xkstatus' > "$OUT/controlled_0895_xkstatus.txt" || true
dlm_send ':esverify' > "$OUT/controlled_0895_esverify.txt" || true
JUDGE_PROMPT="You are evaluating one assistant reply to a user prompt.
Score the assistant reply only. Use 0-10 for relevance (does it answer the user), semantic_fidelity (does it preserve answer type/focus/negation/context and avoid unrelated content), coherence (is it organized and mutually consistent), and human_likeness (1-10).
Return JSON ONLY: {\"relevance\":0-10,\"semantic_fidelity\":0-10,\"coherence\":0-10,\"human_likeness\":1-10,\"reason\":\"...\"}"
judge_call(){ local user="$1" req resp; req=$(jq -n --arg model "$MODEL" --arg user "$user" '{model:$model,temperature:0.2,max_tokens:300,messages:[{role:"user",content:$user}]}'); resp=$(curl -sS --max-time 120 "$URL" -H 'Content-Type: application/json' -H "Authorization: Bearer $KEY" -d "$req" 2>/dev/null || true); printf '%s' "$resp" | jq -r '.choices[0].message.content // empty' 2>/dev/null || true; }
parse_score(){ local s="$1" t; s="${s#\`\`\`json}"; s="${s#\`\`\`}"; s="${s%\`\`\`}";
  if printf '%s' "$s" | jq -e '(.relevance|type=="number") and (.semantic_fidelity|type=="number") and (.coherence|type=="number") and (.human_likeness|type=="number")' >/dev/null 2>&1; then printf '%s' "$s" | jq -c '{relevance,semantic_fidelity,coherence,human_likeness}'; return 0; fi
  t=$(printf '%s' "$s" | tr '\n' ' ' | sed -E 's/^[^{]*(\{.*\})[^}]*$/\1/'); if printf '%s' "$t" | jq -e '(.relevance|type=="number") and (.semantic_fidelity|type=="number") and (.coherence|type=="number") and (.human_likeness|type=="number")' >/dev/null 2>&1; then printf '%s' "$t" | jq -c '{relevance,semantic_fidelity,coherence,human_likeness}'; return 0; fi
  local r sf co hl; r=$(printf '%s' "$s" | tr '\n' ' ' | grep -oE '"relevance"[^0-9]*[0-9]+(\.[0-9]+)?' | head -1 | grep -oE '[0-9]+(\.[0-9]+)?$' || true); sf=$(printf '%s' "$s" | tr '\n' ' ' | grep -oE '"semantic_fidelity"[^0-9]*[0-9]+(\.[0-9]+)?' | head -1 | grep -oE '[0-9]+(\.[0-9]+)?$' || true); co=$(printf '%s' "$s" | tr '\n' ' ' | grep -oE '"coherence"[^0-9]*[0-9]+(\.[0-9]+)?' | head -1 | grep -oE '[0-9]+(\.[0-9]+)?$' || true); hl=$(printf '%s' "$s" | tr '\n' ' ' | grep -oE '"human_likeness"[^0-9]*[0-9]+(\.[0-9]+)?' | head -1 | grep -oE '[0-9]+(\.[0-9]+)?$' || true)
  if [ -n "$r" ] && [ -n "$sf" ] && [ -n "$co" ] && [ -n "$hl" ]; then printf '{"relevance":%s,"semantic_fidelity":%s,"coherence":%s,"human_likeness":%s}' "$r" "$sf" "$co" "$hl"; return 0; fi; return 1; }
SCORES="$OUT/controlled_0895_scores.tsv"; : > "$SCORES"; TRANS="$OUT/controlled_0895_transcript.txt"; : > "$TRANS"
while IFS=$'\t' read -r id prompt; do
  [ -n "$id" ] || continue
  line=$(dlm_send ":ctalk $prompt" || true); p="${line#@@CMD (rtalk }"; p="${p%)@@}"; a="${p#*RESPONSE=}"; if [ "$a" = "$p" ]; then a="$p"; else a="${a%%|*}"; fi
  printf '%s\t%s\t%s\n' "$id" "$prompt" "$a" >> "$TRANS"
  user="$JUDGE_PROMPT

User: ${prompt}
Assistant: ${a}

Return JSON only with the four numeric keys relevance, semantic_fidelity, coherence, human_likeness; no markdown, no extra text."
  sc=""
  for attempt in 1 2 3 4 5; do raw=$(judge_call "$user"); if sc=$(parse_score "$raw"); then break; fi; if [ "$attempt" -ge 4 ]; then user="Return ONLY single compact JSON object with numeric keys relevance, semantic_fidelity, coherence, human_likeness for assistant reply: ${a}"; else user="${user}

Return only one compact JSON object with numeric keys."; fi; done
  if [ -z "$sc" ]; then sc='{"relevance":null,"semantic_fidelity":null,"coherence":null,"human_likeness":null}'; fi
  printf '%s\t%s\n' "$id" "$sc" >> "$SCORES"
done < "$ROOT/data/controlled_tasks_0895.tsv"
cut -f2 "$SCORES" | jq -s 'map(select(.relevance != null)) | {n:length, relevance:(map(.relevance)|add/length), semantic_fidelity:(map(.semantic_fidelity)|add/length), coherence:(map(.coherence)|add/length), human_likeness:(map(.human_likeness)|add/length)}' > "$OUT/controlled_0895_means.json"
cat "$OUT/controlled_0895_means.json"
