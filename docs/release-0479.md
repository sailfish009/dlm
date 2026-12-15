# dlm 0.0479 — putting the new layers into the core: one hypothesis held, one failed

Until now the compact surface and the clause layer lived mostly in tests (4 lines in the
core, `pattern.l` unused, `deduce.l` test-only). This release tried to move both into
the core and reports both outcomes.

## H1 — compactness on lambda-dense core code: **REJECTED**

`tools/compactify.py` (span-preserving, skips bodies with inner binders) applied to
`src/agent/agent.l`:

    agent.l   28985 -> 28952 chars  (-33, -0.11%),  3 lambdas converted

Pre-registered bar was 5%. Measured 0.11%, so the conversion was **reverted** under the
0.0465 rule (a change that does not meet its pre-registered bar is withdrawn, not kept
because it "seems harmless").

Why the number is so small: `agent.l` is 29 KB of tagged-tuple plumbing (`car (cdr …)`
appears 22 times) with three lambdas. The compact surface removes a fixed ~11 characters
per lambda, so it scales with lambda density — and this core is not lambda-dense. The
surface's real payoff is generated code, where 0.0475 measured **-35.6%**.

## H2 — routing the certificate path through the clause contract: **SUPPORTED**

`certify` used `p-prove` directly and collapsed every non-proof into "no certificate".
It now goes through `deduce-query`, and `admit-rule` reports the distinction:

    @@EX-1 (accept 1)@@            ; normal candidate
    @@EX-2 (reject exhausted)@@    ; *cert-budget* = 0
    @@EX-3 (accept 1)@@            ; budget restored

Observation counts: the dialogue path could previously report two rejection reasons
(vacuous / counterexample) plus one generic no-certificate; it now reports **three
distinct reasons plus exhausted**. `G-ADMIT-EXH` pins this, and `G-ADMIT` (9→11→9→11)
is unchanged, so certification still certifies.

`*cert-budget*` is a new knob, defaulting to 20000 — the same value the old code
hard-coded, so no behaviour change except the reported tag.

## Incidental repairs
Five `verify_*.sh` and `00-prereg.sh` had gone missing from the 0.0478 copy. They were
restored from 0.0477, the S2 credential hardening was re-applied, and every channel list
that loads `agent.l` (`verify.sh`, `verify_tls.sh`, `tools/label_via_kernel.py`) needed
`src/dlm/deduce.l` added, since `agent.l` now depends on it. Two of the three failed
runs during this release were exactly that missing dependency, not a logic error.

## Verified
    V0479-ALL-PASS (37 agent gates)   V0479-TLS-ALL-PASS (9 blocks)
    self-host fixed point             PASS (image1 == image0)
    S1–S5 credential gates            PASS

## Boundaries
- H1's rejection is about *this* codebase's shape. A lambda-heavy module (e.g. generated
  predicates) would show a different number; 0.0475 quantifies that case.
- `exhausted` is reachable only by lowering `*cert-budget*`; the default never exhausts
  on the current rule sets, so the new branch is exercised by the gate rather than by
  ordinary use.
- `pattern.l` remains unused: the 0.0472 compiler (`patc.l`) still has no caller in the
  core. That is the next honest target.
