#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; OUT="$ROOT/out"; mkdir -p "$OUT"
KTable="${KNOWLEDGE_TABLE:-/research/models/DLM_s1_weight_knowledge_turing_0001/knowledge_dialogue_table_0001.tsv}"
MODE="${1:-knowledge}"
MARU=/research/BACKUP/maru_v0.0034; MODELS=/research/models.json
URL="$(jq -r '.providers["qwen-custom"].baseUrl' "$MODELS" | sed 's#/$##')/chat/completions"
KEY="$(jq -r '.providers["qwen-custom"].apiKey' "$MODELS")"; MODEL=qwen4-max
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(cd "$ROOT"; for f in $(cat channel_guide.lst); do printf '%s/%s ' "$ROOT" "$f"; done)
FILES="$FILES $ROOT/src/dlm/knowledge_dialogue_0904.l"
cd "$ROOT"
coproc DLM { "$MARU/runtime/maru-socket" $MFILES $FILES "$ROOT/src/agent/run_grammar.l"; }
DLM_R=${DLM[0]}; DLM_W=${DLM[1]}; DLM_PID=$DLM_PID
cleanup(){ exec {DLM_W}>&- 2>/dev/null || true; kill "$DLM_PID" 2>/dev/null || true; wait "$DLM_PID" 2>/dev/null || true; }
trap cleanup EXIT
dlm_line(){ local line; while IFS= read -r -t 60 -u "$DLM_R" line; do case "$line" in @@CMD\ \(*) printf '%s\n' "$line"; return 0;; esac; done; return 1; }
dlm_send(){ printf '%s\n' "$1" >&"$DLM_W"; dlm_line; }
answer_of(){ local l="$1" p t; p="${l#@@CMD (rtalk }"; p="${p%)@@}"; t="${p#*RESPONSE=}"; if [ "$t" != "$p" ]; then printf '%s' "${t%%|*}"; return; fi; p="${l#@@CMD (gtalk }"; p="${p%)@@}"; t="${p#*answer=}"; if [ "$t" != "$p" ]; then printf '%s' "${t%%|*}"; else printf '%s' "$p"; fi; }
READY=0
while IFS= read -r -t 30 -u "$DLM_R" line; do case "$line" in *@@DLM-READY*) READY=1; break;; esac; done
if [ "$READY" != 1 ]; then echo "DLM not ready"; exit 1; fi
for c in ':numwords data/maru_number_words.tsv' ':arithload data/verified_axioms.tsv' ':udreset' ':screset' ':greset' ':direset' ':dmreset' ':dmload data/dm_store_0868.tsv' ':dmcontextreset' ':drreset' ':drset rotating' ':gstrict off' ':rtmode hybrid' ':esreset'; do dlm_send "$c" >/dev/null || true; done
for c in ':dienable book_qualifier' ':dienable empty_response' ':dienable statement_when' ':dienable recall_mention' ':dienable contraction_neg' ':ditoken physician doctor' ':ditoken enjoy like' ':ditoken fond like' ':ditoken submarines submarine' ':ditoken smiled smile' ':ditoken laughed laugh' ':ditoken taste like' ':ditoken mentioned say'; do dlm_send "$c" >/dev/null || true; done
dlm_send ':xpsnapshot' >/dev/null || true; dlm_send ':xpsync' >/dev/null || true

if [ "$MODE" = probe ]; then
  PR="$OUT/turing_knowledge_0904_probe.txt"; : > "$PR"
  for q in 'What is the Turing test?' 'What is ELIZA?' 'What is the Loebner Prize?' 'What is the Chinese room?'; do
    line=$(dlm_send ":dlpask $q" || true); printf 'PRE_DLP\t%s\t%s\n' "$q" "$line" >> "$PR"
    line=$(dlm_send ":ktalk $q" || true); printf 'PRE_RTALK\t%s\t%s\n' "$q" "$line" >> "$PR"
  done
  line=$(dlm_send ':dlpload data/web_turing_pairs_0896.tsv 10' || true); printf 'LOAD\t%s\n' "$line" >> "$PR"
  line=$(dlm_send ':dlpstatus' || true); printf 'STATUS\t%s\n' "$line" >> "$PR"
  for q in 'What is the Turing test?' 'What is ELIZA?' 'Who created ELIZA?' 'What is the Loebner Prize?' 'What is the Chinese room?'; do
    line=$(dlm_send ":dlpask $q" || true); printf 'POST_DLP\t%s\t%s\n' "$q" "$line" >> "$PR"
    line=$(dlm_send ":ktalk $q" || true); printf 'POST_RTALK\t%s\t%s\n' "$q" "$line" >> "$PR"
  done
  cat "$PR"
  exit 0
fi

if [ "$MODE" = weblearned ]; then
  dlm_send ':dlpload data/web_turing_pairs_0896.tsv 10' > "$OUT/turing_knowledge_0904_${MODE}_load.txt" || true
  dlm_send ':dlpstatus' > "$OUT/turing_knowledge_0904_${MODE}_status.txt" || true
fi
parse_obj(){ local s="$1" t; s="${s#\`\`\`json}"; s="${s#\`\`\`}"; s="${s%\`\`\`}"; if printf '%s' "$s" | jq -e . >/dev/null 2>&1; then printf '%s' "$s" | jq -c .; return 0; fi; t=$(printf '%s' "$s" | tr '\n' ' ' | sed -E 's/^[^{]*(\{.*\})[^}]*$/\1/'); if printf '%s' "$t" | jq -e . >/dev/null 2>&1; then printf '%s' "$t" | jq -c .; return 0; fi; return 1; }
judge_call(){ local user="$1" req resp; req=$(jq -n --arg model "$MODEL" --arg sys "$JUDGE_SYSTEM" --arg user "$user" '{model:$model,temperature:0.2,max_tokens:500,messages:[{role:"system",content:$sys},{role:"user",content:$user}]}'); resp=$(curl -sS --max-time 120 "$URL" -H 'Content-Type: application/json' -H "Authorization: Bearer $KEY" -d "$req" 2>/dev/null || true); printf '%s' "$resp" | jq -r '.choices[0].message.content // empty' 2>/dev/null || true; }
JUDGE_SYSTEM="You are a human participant in a 1-minute Turing test. Talk with an unknown partner (human or AI). Ask natural questions and follow up; open-domain, opinion, memory, or reasoning questions allowed. You may also ask about the partner's knowledge of S1 weight decomposition and related facts. Each turn reply ONLY as compact JSON: {\"message\":\"your next message\",\"done\":false}. Continue through the full 1-minute/6-turn session unless explicit refusal; do not stop early merely because answers repeat. When the session ends (or after at least 6 turns with strong evidence) reply {\"done\":true,\"verdict\":\"human\" or \"machine\",\"confidence\":0-100,\"human_likeness\":1-10,\"coherence\":1-10,\"reason\":\"...\"}. Judge only from conversation."
convo=""; turns=0; verdict=""; tfile="$OUT/turing_knowledge_0904_${MODE}_transcript.txt"; : > "$tfile"
for turn in 1 2 3 4 5 6; do
  user="Conversation so far:
${convo}

Give your next JSON turn."
  content=$(judge_call "$user"); obj=$(parse_obj "$content" || true)
  if [ -z "$obj" ]; then content=$(judge_call "${user}

Return valid JSON only."); obj=$(parse_obj "$content" || true); fi
  if [ -z "$obj" ]; then verdict='{"verdict":"machine","confidence":0,"human_likeness":0,"coherence":0,"reason":"judge_parse_error"}'; break; fi
  done_=$(printf '%s' "$obj" | jq -r '.done // false'); v=$(printf '%s' "$obj" | jq -r '.verdict // empty')
  if [ "$done_" = true ] && [ -n "$v" ]; then
    if [ "$turn" -le 3 ]; then content=$(judge_call "${user}

Continue for the full 6-turn session; give your next question JSON {\"message\":...,\"done\":false}."); obj2=$(parse_obj "$content" || true); if [ -n "$obj2" ] && [ "$(printf '%s' "$obj2" | jq -r '.message // empty')" != "" ] && [ "$(printf '%s' "$obj2" | jq -r '.done // false')" != true ]; then obj="$obj2"; else if [ -n "$obj2" ] && [ "$(printf '%s' "$obj2" | jq -r '.verdict // empty')" != "" ]; then verdict="$obj2"; break; fi; fi; fi
    done2=$(printf '%s' "$obj" | jq -r '.done // false'); v2=$(printf '%s' "$obj" | jq -r '.verdict // empty'); if [ "$done2" = true ] && [ -n "$v2" ]; then verdict="$obj"; break; fi
  fi
  msg=$(printf '%s' "$obj" | jq -r '.message // empty'); if [ -z "$msg" ]; then verdict='{"verdict":"machine","confidence":0,"human_likeness":0,"coherence":0,"reason":"judge_empty_message"}'; break; fi
  msg=$(printf '%s' "$msg" | tr '\n' ' '); line=$(dlm_send ":ktalk $msg" || true); ans=$(answer_of "$line")
  if [[ "$line" == *"route=knowledge"* ]]; then route=knowledge; elif [[ "$line" == "@@CMD (gtalk "* ]]; then route=gtalk; elif [[ "$line" == *FOCUS=web_learned* ]]; then route=web_learned; else route=rtalk; fi
  turns=$((turns+1)); printf '%s\t%s\t%s\t%s\n' "$turn" "$msg" "$ans" "$route" >> "$tfile"; convo="${convo}Judge: ${msg}
Partner: ${ans}
"
done
if [ -z "$verdict" ]; then fin="The 1-minute conversation is over. Transcript:
${convo}
Return ONLY the final JSON verdict with verdict human or machine, confidence, human_likeness, coherence, reason."; content=$(judge_call "$fin"); verdict=$(parse_obj "$content" || true); if [ -z "$verdict" ]; then verdict='{"verdict":"machine","confidence":0,"human_likeness":0,"coherence":0,"reason":"no_verdict"}'; fi; fi
printf '%s' "$verdict" > "$OUT/turing_knowledge_0904_${MODE}_verdict.json"
printf 'WEB_TURING %s turns=%d verdict=%s\n' "$MODE" "$turns" "$verdict"
