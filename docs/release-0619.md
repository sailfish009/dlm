# dlm v0.0619 — web-referenced Python-to-Maru-Lisp translation learning in DLM REPL

Base: `dlm_v0.0618`. Prereg: `00-prereg-0619.sh`
(`00-prereg-0619.sha256`).

## Goal

DLM REPL searches live web code references, fetches Python and Common-Lisp
implementations, induces construct translation rules with provenance, and
translates held-out Python snippets into real Maru Lisp sources. A fresh Maru
process executes the generated code; Python is only the stdin driver and
independent output oracle.

## Implementation

- `src/dlm/web_py2maru.l` loaded via `channel.lst`:
  - `wpm-raw-get`: DLM-native HTTPS raw fetch (DNS + TLS + header/body split,
    provenance in `pv-wpm-prov`), capped by runtime TLS buffer.
  - `:wsearch QUERY`: live fetch of RosettaCodeData `popular-tasks` raw index
    and query line matching -> task name.
  - `:wref TASK K`: live fetch of `Task/TASK/Python/<slug>-i.py` and
    `Common-Lisp/<slug>-i.lisp` plus `00-TASK.txt`; writes files to
    `out/wpm_refs/`; extracts evidence tokens from Python vs Lisp references
    and builds `pv-wpm-rules`.
  - `:wpmrules`, `:wpmstatus`, `:wpmreset`.
  - `:py2m IN.py OUT.l`: DLM-native bounded Python tokenizer/expression parser
    and block translator; requires learned rules for constructs
    (`def/return/if/for_range/print/mod/eq`), abstains on missing rules or
    syntax/unsupported input, emits Maru Lisp source via `file-open`/`wstr`.
  - `pm-mod` runtime helper for `%` -> `(pm-mod a b)`.
- `src/agent/web_py2maru_run.l`: actual DLM REPL driver.
- Held-out fixtures: `tests/py2m/is_even.py`, `triple.py`,
  `fizzbuzz_small.py`, `unknown.py`.
- Fresh Maru oracles: `src/agent/wpm_oracle_is_even_run.l`,
  `wpm_oracle_triple_run.l`, `wpm_oracle_fizzbuzz_run.l`.
- `tools/run_web_py2maru_bench.py`: drives baseline and learned REPL runs,
  executes generated sources in fresh Maru, computes independent Python
  expected outputs, and checks parity.

## Observed

- Live search:
  - `:wsearch fizzbuzz` -> `task FizzBuzz lines 557`
  - `:wsearch factorial` -> `task Factorial lines 557`
- Live refs:
  - FizzBuzz: `pyfiles 2 lispfiles 2 rules 5 prov 6`
  - Factorial: `pyfiles 2 lispfiles 2 rules 7 prov 12`
  - total refs written: 4 Python + 4 Common-Lisp + 2 task files.
- Learned rules: `7 (def if for_range print mod eq return)`.
- Baseline before refs:
  - `is_even.py` -> `abstain reason missing-rule:def`
  - `fizzbuzz_small.py` -> `abstain reason missing-rule:for_range`
- After learning translations:
  - `is_even.py` -> `(define-function is_even (n) (= (pm-mod n 2) 0))`
  - `triple.py` -> `(define-function triple (x) (+ (* x 3) 1))`
  - `fizzbuzz_small.py` -> Maru Lisp `let`/`while`/nested `if`/`emit` script
  - `unknown.py` (`while True`) -> `abstain reason syntax-or-unsupported`
- Fresh Maru execution parity:
  - `is_even`: expected `[true, false]`, observed `[true, false]`
  - `triple`: expected `[16, 1]`, observed `[16, 1]`
  - `fizzbuzz_small`: expected/observed `['1','2','Fizz','4','Buzz']`
- `G-WEB-PY2MARU PASS`, `V0619-AGENT-ALL-PASS`.

## Targeted regressions (PASS)

- `G-SELFCODED-MARU-GATE` (v0.0618)
- `G-DED-LANG-BRIDGE`

## Honest limits

- Bounded Python subset and Maru Lisp subset; not an arbitrary Python
  compiler and not semantic equivalence for all programs.
- Web references are live raw.githubusercontent.com RosettaCodeData files
  fetched by DLM; Maru TLS runtime exposes only the first 16 KB of a response,
  so reference files are chosen small (task index prefix + small code files).
- Learned rules are construct-correspondence evidence from fetched Python vs
  Common-Lisp pairs plus a target Maru backend; the web Lisp dialect is Common
  Lisp, mapped to Maru Lisp target forms.
- Python remains only the REPL driver, expected-output runner, and parity
  checker; translation/learning/search/ref parsing all execute in DLM Lisp.
- Full `verify_agent.sh` (~1 h+) was not rerun; new gate plus targeted
  regressions above were run.
