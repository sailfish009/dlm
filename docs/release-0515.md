# Release 0.0515 — observation allocation becomes dialogue (`:query` / `:yes` / `:no`)

## Why (dialogue thinness)
Until now the human in the REPL could only type sentences and facts; the learning steps were
driven by the test harness (0499's closure-difference loop). The dialogue itself had no way to
participate in *observation allocation*.

## What was added (agent.l)
- `:query` — the system builds the candidate set (`meta-compose` of grandparent over the predicates
  in the facts), computes each candidate's closure and picks an atom that **only one** candidate
  derives (closure difference), then asks the human about that atom.
- `:yes` — the atom is true: keep candidates that derive it, add it as an observed fact.
- `:no` — the atom is false: add it to `pv-prohibited`, keep candidates that do not derive it.
- `:cand` — number of remaining candidates.

## Measured (scripted dialogue, 3 candidate rules, chain a–b–c–d)
| path | turn 1 | turn 2 | converged |
|---|---|---|---|
| `:query` → `:yes` | ask `grandparent(a,c)` (cands 3) | cands 1 | **1 query** |
| `:query` → `:no` | ask `grandparent(a,c)` → cands 2 | ask `grandparent(a,b)` → cands 1 | **2 queries** |

Next `:query` reports `(query converged cands 1)`.

Fault found while measuring: adding the positive fact **before** filtering made every candidate
derive it (filter no-op, cands stayed 3). Fixed by filtering first, then adding the fact.

## Gates
Agent 67 → 68 (`G-DIALOG`), `V0515-AGENT-ALL-PASS` (full suites not rerun — per direction,
effort moved to dialogue and deductive structure).

## Dialogue still thin (open)
- The model (`:ask`/`:round`) does not see the kernel's verdict, so it cannot revise after a reject.
- Human corrections only enter as new sentences/facts/prohibitions; there is no concise "why" reply.
