# Release 0.0519 — a wider deductive-learning demo: observation query, retraction, staleness

## Why
The recorded demo PNG showed only ingest / model abstain / model ingest / rule round / prohibition.
Deduction's other moves — asking for a distinguishing atom, retracting a fact, seeing that a rule
lost its evidence — were missing from the picture.

## Changes
- `:retract A B` REPL command (`pv-retract-pair`): withdraw an observed parent fact, rebuild the
  closure, run the warrant cascade, report the fact count. (Bug fixed while testing: second
  argument index, same class as the `:observe` bug — use `(car (cdr (cdr toks)))`.)
- `:help` lists `retract` and `sources` (`G-REPL2` expectation updated).
- `tools/make_png_llm.py`: new scenario + prettify for `query` / `answer` / `stale`.

## Demo now shows (PNG regenerated, 68,608 bytes)
1. human sentence → ingested; model free text → **abstained**; constrained model text → **ingested**
2. `:observe a b` / `b c` / `c d`
3. `:query` → `? is grandparent(a c) true?  (12 candidates)` → `:yes` → candidates 1;
   `:query` again → `query converged cands 1` (observation allocation)
4. `:round` → model rule `grandparent:parent,parent` → **admitted** (`accept 1`), warrant tier base
5. `no one can write report` → 3 prohibitions; `alice can write report` → rejected conflict
6. `:retract b c` → facts 2; `:stale` → **1 rule lost evidence (fact)**
7. `:status` → facts 2 derived 7 rules 3 negs 3 guards 0 sentences 3 fromModel 1

## Gates
Agent 69 → 70 (`G-RETRACT-PAIR`): `:query` ask cands 3 → `:yes` cands 1 → converged; admit; retract
→ facts 2 and stale=fact.
