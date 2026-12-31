# dlm_v0.0888 — native Maru dialogue state, repair tracking, duplicate variation, and factual/social intent routing

## Scope
- Base: `dlm_v0.0887` frozen; untouched native source and Lean files hashed against base. New `src/dlm/dialogue_state.l` loaded last in `channel_grammar.lst`; no Python in gate or dialogue path.
- Gate `G-DLM-DIALOGUE-STATE-0888` in shell `verify.sh`; suite `V0888-DLM-DIALOGUE-STATE-ALL-PASS`; all **39 checks PASS**.

## Native dialogue state (`dialogue_state.l`)
- State: turns, last question/answer, pending question, repair count, duplicate prompt count, normalized input history, chronological user fact list.
- Commands: `:dsreset`, `:dsstatus`; final `:gtalk`/`:gtalkv` wrap calls `ds-talk`.
- Behavior:
  - recall requests (`what did I ask/say`, `quote me`) return last question or user fact;
  - repair triggers (`you dodged`, `didn't answer`, `never asked`, `got crossed`, `you repeated`, `ignored`, etc.) increment repair count, reference last question, retry eventstore-supported answer or state verified-answer absence; clears/keeps pending appropriately;
  - duplicate normalized prompt increments dup count and prefixes supported answer with `You asked that again—`;
  - factual questions use eventstore-backed `gd-query-cmd`; matched answers return `kind=answer`; unmatched factual questions store pending and return natural `kind=abstain` (second pending query gets "still do not have verified support");
  - social/opinion questions (`how are you`, favorite, opinion, etc.) fallback to `nc-talk` even in strict mode;
  - declarative input append native eventstore events via `gd-remember-cmd`, append user fact, and return `kind=remember`;
  - recall of user fact returns `kind=memory|answer=You said: ...`.

## Native trace result
- Seed `:gremember I like cobalt.` and `I drink coffee.`; `:gstrict on`.
- `:gtalk What do I like?` → `answer=cobalt`; repeated → `answer=You asked that again—cobalt`; `dups=1`.
- `:gtalk Where do I live?` → `kind=abstain` pending; `:dsstatus turns=3|last_q=Where do I live?|pending=Where do I live?|repairs=0|dups=1|user_facts=0`.
- Repair prompt `You didn't answer my question.` → `kind=repair|answer=You are right—I missed your question: Where do I live?. ...`.
- `:gtalk I need tea.` → event append (`kind=remember|ok|verb=need|object=tea`); `:gtalk What do I need?` → `answer=tea`; `:gtalk What did I say?` → `You said: I need tea.`.
- `:gtalk How are you today?` → social fallback `source=neural_chat`; `:gtalk What did I ask?` → `You asked: How are you today?.`.
- `:dsstatus turns=9|last_q=How are you today?|pending=|repairs=1|dups=1|user_facts=1`; `:esverify ok|3|h3` with independent shell `sha256sum` oracle h1..h3.

## Limits
- Repair policy is trigger/phrase-based and references last question/pending; it does not fully parse arbitrary multi-clause corrections or generate paraphrased new answers. Duplicate detection uses normalized exact match. User-fact recall returns latest declarative only. This gate certifies stateful mechanics; a fresh blind Turing run is still needed to measure human-likeness/verdict change.
