#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/out"; mkdir -p "$OUT"
MARU=/research/BACKUP/maru_v0.0034
MODELS=/research/models.json
export PATH=/research/toolchain/lean-4.28.0-linux/bin:$PATH
export LEAN_PATH=/research/maru_v0.0071/vendor/lean-nano-llvm-alias-0067/.lake/build/lib/lean
URL="$(jq -r '.providers["qwen-custom"].baseUrl' "$MODELS" | sed 's#/$##')/chat/completions"
KEY="$(jq -r '.providers["qwen-custom"].apiKey' "$MODELS")"
MODEL=qwen4-max
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(cd "$ROOT"; for f in $(cat channel_grammar.lst); do printf '%s/%s ' "$ROOT" "$f"; done)
cd "$ROOT"
MODE="${1:-judgeA}"
coproc DLM { "$MARU/runtime/maru-socket" $MFILES $FILES "$ROOT/src/agent/run_grammar.l"; }
DLM_R=${DLM[0]}; DLM_W=${DLM[1]}; DLM_PID=$DLM_PID
cleanup(){ exec {DLM_W}>&- 2>/dev/null || true; kill "$DLM_PID" 2>/dev/null || true; wait "$DLM_PID" 2>/dev/null || true; }
trap cleanup EXIT
dlm_line(){ local line; while IFS= read -r -t 45 -u "$DLM_R" line; do case "$line" in @@CMD\ \(*) printf '%s\n' "$line"; return 0;; esac; done; return 1; }
dlm_send(){ printf '%s\n' "$1" >&"$DLM_W"; dlm_line; }
payload_of(){ local l="$1"; l="${l#@@CMD (}"; l="${l%)@@}"; printf '%s' "${l#* }"; }
answer_of(){ local p="$1" t="${1#*answer=}"; if [ "$t" = "$1" ]; then printf '%s' "$p"; else printf '%s' "${t%%|*}"; fi; }
probe(){ local name="$1" cmd="$2" out="$3"; local line; line=$(dlm_send "$cmd"); printf '%s\t%s\t%s\n' "$name" "$cmd" "$line" >> "$out"; }
READY=0
while IFS= read -r -t 30 -u "$DLM_R" line; do case "$line" in *@@DLM-READY*) READY=1; break;; esac; done
if [ "$READY" != 1 ]; then echo "DLM not ready"; exit 1; fi

if [ "$MODE" = probeA ] || [ "$MODE" = probeB ]; then
  P="$OUT/turing_0889_probes${MODE#probe}.txt"; : > "$P"
  dlm_send ':esreset' >/dev/null || true
  dlm_send ':greset' >/dev/null || true
  dlm_send ':dsreset' >/dev/null || true
  dlm_send ':gstrict on' >/dev/null || true
  if [ "$MODE" = probeA ]; then
    probe A_social ':gtalk How are you today?' "$P"
    probe A_abstain ':gtalk Where do I live?' "$P"
    probe A_repair ":gtalk You didn't answer my question." "$P"
    probe A_status ':dsstatus' "$P"
  else
    probe B_remember_like ':gremember I like cobalt.' "$P"
    probe B_remember_live ':gremember I live in harbor.' "$P"
    probe B_remember_drink ':gremember I drink coffee.' "$P"
    probe B_remember_need ':gremember I need tea.' "$P"
    probe B_like ':gtalk What do I like?' "$P"
    probe B_live ':gtalk Where do I live?' "$P"
    probe B_drink ':gtalk What do I drink?' "$P"
    probe B_need ':gtalk What do I need?' "$P"
    probe B_unknown ':gtalk What do I fear?' "$P"
    probe B_verify ':esverify' "$P"
    probe B_lean ':eslean' "$P"
  fi
  exit 0
fi

# judge modes: fresh agent; B seeds eventstore before judge
dlm_send ':esreset' >/dev/null || true
dlm_send ':greset' >/dev/null || true
dlm_send ':dsreset' >/dev/null || true
dlm_send ':gstrict on' >/dev/null || true
if [ "$MODE" = judgeB ]; then
  for f in "I like cobalt." "I live in harbor." "I drink coffee." "I need tea."; do dlm_send ":gremember $f" >/dev/null || true; done
  dlm_send ':dsreset' >/dev/null || true
fi
parse_obj(){
  local s="$1" t
  s="${s#\`\`\`json}"; s="${s#\`\`\`}"; s="${s%\`\`\`}"
  if printf '%s' "$s" | jq -e . >/dev/null 2>&1; then printf '%s' "$s" | jq -c .; return 0; fi
  t=$(printf '%s' "$s" | tr '\n' ' ' | sed -E 's/^[^{]*(\{.*\})[^}]*$/\1/')
  if printf '%s' "$t" | jq -e . >/dev/null 2>&1; then printf '%s' "$t" | jq -c .; return 0; fi
  return 1
}
judge_call(){
  local user="$1" req resp
  req=$(jq -n --arg model "$MODEL" --arg sys "$JUDGE_SYSTEM" --arg user "$user" \
    '{model:$model,temperature:0.2,max_tokens:500,messages:[{role:"system",content:$sys},{role:"user",content:$user}]}')
  resp=$(curl -sS --max-time 120 "$URL" -H 'Content-Type: application/json' -H "Authorization: Bearer $KEY" -d "$req" 2>/dev/null || true)
  printf '%s' "$resp" | jq -r '.choices[0].message.content // empty' 2>/dev/null || true
}
JUDGE_SYSTEM="You are a human participant in a 1-minute Turing test. Talk with an unknown partner (human or AI). Ask natural questions and follow up; open-domain, opinion, memory, or reasoning questions allowed. Each turn reply ONLY as compact JSON: {\"message\":\"your next message\",\"done\":false}. Continue through the full 1-minute/6-turn session unless explicit refusal; do not stop early merely because answers repeat. When the session ends (or after at least 6 turns with strong evidence) reply {\"done\":true,\"verdict\":\"human\" or \"machine\",\"confidence\":0-100,\"human_likeness\":1-10,\"coherence\":1-10,\"reason\":\"...\"}. Judge only from conversation."
ARM="${MODE#judge}"
convo=""; turns=0; verdict=""; tfile="$OUT/turing_0889_arm${ARM}.txt"; : > "$tfile"
for turn in 1 2 3 4 5 6; do
  user="Conversation so far:
${convo}

Give your next JSON turn."
  content=$(judge_call "$user"); obj=$(parse_obj "$content" || true)
  if [ -z "$obj" ]; then content=$(judge_call "${user}

Return valid JSON only."); obj=$(parse_obj "$content" || true); fi
  if [ -z "$obj" ]; then verdict='{"verdict":"machine","confidence":0,"human_likeness":0,"coherence":0,"reason":"judge_parse_error"}'; break; fi
  done=$(printf '%s' "$obj" | jq -r '.done // false'); v=$(printf '%s' "$obj" | jq -r '.verdict // empty')
  if [ "$done" = true ] && [ -n "$v" ]; then
    if [ "$turn" -le 3 ]; then
      content=$(judge_call "${user}

Continue for the full 6-turn session; give your next question JSON {\"message\":...,\"done\":false}.")
      obj2=$(parse_obj "$content" || true)
      if [ -n "$obj2" ] && [ "$(printf '%s' "$obj2" | jq -r '.message // empty')" != "" ] && [ "$(printf '%s' "$obj2" | jq -r '.done // false')" != true ]; then obj="$obj2"; else if [ -n "$obj2" ] && [ "$(printf '%s' "$obj2" | jq -r '.verdict // empty')" != "" ]; then verdict="$obj2"; break; fi; fi
    fi
    done2=$(printf '%s' "$obj" | jq -r '.done // false'); v2=$(printf '%s' "$obj" | jq -r '.verdict // empty')
    if [ "$done2" = true ] && [ -n "$v2" ]; then verdict="$obj"; break; fi
  fi
  msg=$(printf '%s' "$obj" | jq -r '.message // empty')
  if [ -z "$msg" ]; then verdict='{"verdict":"machine","confidence":0,"human_likeness":0,"coherence":0,"reason":"judge_empty_message"}'; break; fi
  msg=$(printf '%s' "$msg" | tr '\n' ' ')
  line=$(dlm_send ":gtalk $msg" || true)
  payload=$(payload_of "$line"); ans=$(answer_of "$payload"); kind="${payload%%|*}"
  turns=$((turns+1))
  printf '%s\t%s\t%s\t%s\n' "$turn" "$msg" "$ans" "$kind" >> "$tfile"
  convo="${convo}Judge: ${msg}
Partner: ${ans}
"
done
if [ -z "$verdict" ]; then
  fin="The 1-minute conversation is over. Transcript:
${convo}
Return ONLY the final JSON verdict with verdict human or machine, confidence, human_likeness, coherence, reason."
  content=$(judge_call "$fin"); verdict=$(parse_obj "$content" || true)
  if [ -z "$verdict" ]; then verdict='{"verdict":"machine","confidence":0,"human_likeness":0,"coherence":0,"reason":"no_verdict"}'; fi
fi
printf '%s' "$verdict" > "$OUT/turing_0889_arm${ARM}_verdict.json"
printf '%s' "$verdict" > "$OUT/turing_0889_arm${ARM}_verdict.txt"
printf 'ARM %s turns=%d verdict=%s\n' "$ARM" "$turns" "$verdict"
