#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
OUT=out; mkdir -p "$OUT"
BASE=/research/dlm_v0.0896
MARU=/research/BACKUP/maru_v0.0034
RT_SHA=ad48cdf85e670c7a4061faddf3aee1ee3044edb0f26fc5c1f1c7529837c2152f
fail=0
check(){ if [ "$1" = 1 ]; then echo "CHECK PASS $2"; else echo "CHECK FAIL $2"; fail=1; fi; }
for f in src/dlm/util.l src/dlm/proof.l src/dlm/chunks.l src/dlm/arith.l src/dlm/webdlg.l src/dlm/deliberation.l src/dlm/atoms.l src/dlm/eventstore.l src/dlm/weights.l src/dlm/dialogue.l src/dlm/repl.l src/dlm/grammar.l src/dlm/grammar_dialogue.l src/dlm/grounded_dialogue.l src/dlm/dialogue_state.l src/dlm/pattern_index.l src/dlm/proof_patterns.l src/dlm/dialogue_policy.l src/dlm/dialogue_meaning.l src/dlm/dialogue_induction.l src/dlm/dialogue_realization.l src/dlm/dialogue_staged.l src/dlm/dialogue_merge.l src/dlm/experiment_guide.l src/dlm/router_dialogue.l src/dlm/experience_router.l src/dlm/experience_kernel.l src/dlm/compound_router.l src/dlm/web_learn_router.l src/agent/run_grammar.l channel.lst channel_grammar.lst data/open_script_0872.json data/dm_store_0868.tsv data/controlled_tasks_0895.tsv data/web_turing_pairs_0896.tsv data/web_turing_0896/manifest.tsv lean/MaruTraceBase0887.lean lean/MaruSemanticsProofStore0067.lean tools/run_turing_llm_judge.py tools/paired_0892.sh tools/paired_0894.sh tools/controlled_0895.sh tools/blind_0895.sh tools/web_turing_0896.sh tools/fetch_web_turing_0896.sh; do
  if cmp -s "$f" "$BASE/$f"; then check 1 "base_frozen_$f"; else check 0 "base_frozen_$f"; fi
done
rtsha=$(sha256sum "$MARU/runtime/maru-socket" | awk '{print $1}')
if [ "$rtsha" = "$RT_SHA" ]; then check 1 native_runtime_hash; else check 0 native_runtime_hash; fi
if [ "$(sha256sum 00-prereg-0897.sh | awk '{print $1}')" = "$(awk '{print $1}' 00-prereg-0897.sha256)" ]; then check 1 prereg_sha; else check 0 prereg_sha; fi
if ! grep -Eq '(^|[;&|[:space:]])python[0-9]*[[:space:]]' verify.sh tools/turing_0897.sh; then check 1 no_python_in_harness; else check 0 no_python_in_harness; fi
MFILES=$(for f in $(cat "$MARU/channel.lst"); do printf '%s/%s ' "$MARU" "$f"; done)
FILES=$(for f in $(cat channel_guide.lst); do printf '%s/%s ' "$PWD" "$f"; done)
TRACE="$OUT/turing_fix_0897_trace.txt"
cat <<'CMDS' | timeout 120 "$MARU/runtime/maru-socket" $MFILES $FILES "$PWD/src/agent/run_grammar.l" > "$TRACE" 2>&1 || true
:numwords data/maru_number_words.tsv
:arithload data/verified_axioms.tsv
:udreset
:screset
:greset
:direset
:dmreset
:dmload data/dm_store_0868.tsv
:dmcontextreset
:drreset
:drset rotating
:gstrict off
:rtmode hybrid
:esreset
:dlpload data/web_turing_pairs_0896.tsv 10
:dienable book_qualifier
:dienable empty_response
:dienable statement_when
:dienable recall_mention
:dienable contraction_neg
:ditoken physician doctor
:ditoken enjoy like
:ditoken fond like
:ditoken submarines submarine
:ditoken smiled smile
:ditoken laughed laugh
:ditoken taste like
:ditoken mentioned say
:xpsnapshot
:xpsync
:rtalk cold pizza straight from the fridge or did you heat it up?
:rtalk what's something you find genuinely funny? like a show or a dumb video that gets you every time
:rtalk What did you have for breakfast today?
:rtalk What did you have for breakfast today?
:rtalk wait coffee? i asked about the pizza
:rtalk What is the Turing test?
:rstatus
CMDS
if grep -Fq '@@DLM-READY grammar-v0823@@' "$TRACE"; then check 1 ready; else check 0 ready; fi
hasf(){ if grep -Fq "$2" "$1"; then check 1 "$3"; else check 0 "$3"; fi; }
# cold pizza response must not contain coffee canned line; check line after prompt
cold_line=$(awk '/@@CMD \(xpsync/{f=1;next} f&&/^@@CMD \(/{c++; if(c==1){print; exit}}' "$TRACE")
fun_line=$(awk '/@@CMD \(xpsync/{f=1;next} f&&/^@@CMD \(/{c++; if(c==2){print; exit}}' "$TRACE")
if [ -n "$cold_line" ] && ! printf '%s' "$cold_line" | grep -Eiq 'cold coffee|dumped it|fresh cup'; then check 1 cold_pizza_no_coffee_trigger; else check 0 cold_pizza_no_coffee_trigger; fi
if [ -n "$fun_line" ] && printf '%s' "$fun_line" | grep -Fq 'cat missing a jump' && ! printf '%s' "$fun_line" | grep -Fq 'Seoul' && ! printf '%s' "$fun_line" | grep -Fq 'ocean life'; then check 1 funny_no_clock_no_multitopic; else check 0 funny_no_clock_no_multitopic; fi
hasf "$TRACE" 'FOCUS=unified|RESPONSE=I think I already covered that point. What would you like me to clarify?|route=dedup' duplicate_guard
hasf "$TRACE" 'rstatus turns=6|repairs=1|dups=1|recent=' rstatus_state
hasf "$TRACE" 'STATUS=ok|FOCUS=web_learned|RESPONSE=The Turing test was designed by Alan Turing' web_answer_still_works
# blind test on fixed profile
timeout 300 bash tools/turing_0897.sh weblearned > "$OUT/turing_0897_blind.log" 2>&1 || true
V="$OUT/turing_0897_weblearned_verdict.json"; TT="$OUT/turing_0897_weblearned_transcript.txt"
if [ -f "$V" ] && jq -e '(.verdict=="human" or .verdict=="machine") and (.confidence|type=="number") and (.human_likeness|type=="number") and (.coherence|type=="number") and (.reason|type=="string" and length>0)' "$V" >/dev/null 2>&1; then check 1 blind_valid_verdict; else check 0 blind_valid_verdict; fi
if [ -f "$V" ] && ! grep -Eq 'api_error|parse_error|no_verdict|empty_message' "$V"; then check 1 blind_no_harness_error; else check 0 blind_no_harness_error; fi
turns=$(wc -l < "$TT" 2>/dev/null | tr -d ' ' || echo 0)
if [ "${turns:-0}" -ge 3 ]; then check 1 blind_turns_ge3; else check 0 blind_turns_ge3; fi
rows=$(awk -F '\t' 'NF==4 && $1!="" && $2!="" && $3!="" && $4!=""{n++} END{print n+0}' "$TT" 2>/dev/null || echo 0)
if [ "$rows" = "$turns" ] && [ "$turns" -ge 3 ]; then check 1 blind_transcript_rows; else check 0 blind_transcript_rows; fi
REP="$OUT/turing_fix_0897_report.txt"
{
 echo "DLM v0.0897 failed-Turing root-cause fixes + blind test (shell; no Python)"
 echo "maru_runtime_sha256=$rtsha"
 echo "prereg_sha256=$(sha256sum 00-prereg-0897.sh | awk '{print $1}')"
 echo "unified_router_sha256=$(sha256sum src/dlm/unified_router.l | awk '{print $1}')"
 echo "--- native trace ---"; cat "$TRACE" 2>/dev/null || true
 echo "--- blind verdict ---"; cat "$V" 2>/dev/null || true
 echo "--- blind transcript ---"; cat "$TT" 2>/dev/null || true
} > "$REP"
MF="$OUT/turing_fix_0897_manifest.txt"
{
 echo "version=dlm_v0.0897"
 echo "gate=G-DLM-TURING-FIX-0897"
 echo "verify_sha256=$(sha256sum verify.sh | awk '{print $1}')"
 echo "prereg_sha256=$(sha256sum 00-prereg-0897.sh | awk '{print $1}')"
 echo "neurosym_chat_sha256=$(sha256sum src/dlm/neurosym_chat.l | awk '{print $1}')"
 echo "unified_router_sha256=$(sha256sum src/dlm/unified_router.l | awk '{print $1}')"
 echo "harness_sha256=$(sha256sum tools/turing_0897.sh | awk '{print $1}')"
 echo "report_sha256=$(sha256sum "$REP" | awk '{print $1}')"
} > "$MF"
if [ "$fail" = 0 ]; then echo "G-DLM-TURING-FIX-0897 PASS"; echo "V0897-DLM-TURING-FIX-ALL-PASS"; else echo "G-DLM-TURING-FIX-0897 FAIL"; exit 1; fi
