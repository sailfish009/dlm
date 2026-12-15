# Maru dialect — a short syntax manual

This describes the Maru **as used in this tree** (`dlm_v0.05xx`: `runtime/maru-socket`). The core is
upstream Maru; the sections marked *dialect* are additions made here (`src/maru/source/arc.l`,
`patc.l`, `pattern.l`, `src/dlm/deduce.l`). Every example below was executed on this build.

Run a file:

    ./runtime/maru-socket src/maru/boot.l src/dlm/logic.l … src/agent/agent.l  your.l

(For the full channel list see `verify_agent.sh`; `repl.sh` runs the English sentence REPL.)

---

## 1. Read syntax

| token | meaning |
|---|---|
| `;` … | comment to end of line |
| `( … )` | list / call form |
| `[ … ]` | *dialect* Arc implicit lambda — see §6 |
| `'x` | `(quote x)` |
| `` ` `` `,` `,@` | quasiquote / unquote / unquote-splicing |
| `"abc"` | string, with `\n \t \r \" \\` escapes |
| `?a` | character literal — **an integer** ( `(= ?a 97)` → true ) |
| `123`, `-3` | integer only (no decimal literals; `0.25` reads as two tokens) |
| `x`, `Abc`, `p?` | symbol (case-sensitive, uppercase allowed) |
| `()` | empty list; truthy is anything else |

Truthiness: `()` is **false**; `0` and `"a"` are truthy. `not` returns `true` or `()`.

Numbers: `+ - * / < > <= >= =` are integer ops; **`/` truncates** (`(/ 7 2)` → 3, `(/ 6 3)` → 2).
There is no `mod` and no `l-rem`; write a subtract loop (see `modn` in `src/agent/test_query.l`).

---

## 2. Core forms

Only five special forms are fixed in the evaluator (`eval.l:535-605`):

    (define x EXPR)          ; top-level variable, evaluated at expand time
    (lambda (a b) BODY ...)  ; multiple body forms allowed (implicit begin)
    (let ((a 1) (b 2)) BODY ...)
    (quote X)
    (set x EXPR)             ; assign an existing variable, returns the value

Everything else (`if`, `cond`, `while`, …) is a **`define-form` macro** expanded at load time.

    (define a 1) (define b (+ a 1))     ; ok — expansion is sequential
    (set zzz 1)                          ; ERROR: set: undefined variable: zzz
    (let ((x 1)) (set x 5))              ; → 5

### define-function

    (define-function f (x) BODY ...)

- body may have several forms (last is the value)
- recursive self-calls fine
- **order matters**: a function must be defined before it is referenced. Forward reference and
  mutual recursion fail at definition time with
  `encode/symbol: failed for <name>`.

---

## 3. Control

    (if c a)                     ; false branch omitted → ()
    (if c a b)
    (cond (c1 b1) (c2 b2) (else b))      ; `else` is supported (also `true` as a catch-all)
    (case v ((1 2) 'a) ((3) 'b) (else 'c))
    (when c body...)   (unless c body...)
    (and a b ...)      (or a b ...)      ; return the last value, not a boolean
    (begin e1 e2 ...)

`when` / `unless` have no `else`. `cond` clauses need no `else` clause; if none matches the value is `()`.

## 4. Iteration

    (while COND BODY ...)
    (until COND BODY ...)
    (loop ((i 0 (+ i 1))) COND BODY ...)          ; loop vars are (var init step)
    (list-do x LIST BODY ...)                     ; x bound to each element
    (for (i INIT LIMIT STEP) BODY ...)            ; NOTE: first argument is a LIST, 4 elements
    (times-do N BODY ...)

`(for i 0 4 1 body)` crashes — the form is `(for (i 0 4 1) body)`.

## 5. Lists, strings, misc

    car cdr cons pair? list equal assq member? apply map filter?  ; `filter` absent, see below
    l-len l-nth l-map l-filter l-append l-member? l-assoc        ; DLM helpers in src/dlm/logic.l

- **missing**: `null? length append reverse mod abs number? boolean?` (note: `assert` **does**
  exist as a form)
  Empty-list test: `(not (pair? x))`. DLM code uses `l-len` / `l-nth` / `l-map` / `l-filter`.
- `(pair? ())` → `()` ; `(equal '(1 2) (list 1 2))` → true
- strings: `concat-strings`, `string-length`, `string-at` (returns char code), `set-string-at`,
  `string-compare` (negative/0/positive), `string->symbol`, `symbol->string`, `number->string`,
  `string->number`
- `(defined? 'sym)` → truthy object or `()`
- errors: no `try`/`catch`/`throw`. `error` exists and aborts the run; there is no recovery.

---

## 6. *Dialect* — Arc surface (`src/maru/source/arc.l`, reader in `evaluator/reader.l`)

    [f a b]        ≡  (f a b)                 ; prefix, not infix
    [* _ 2]        ≡  (lambda (x) (* x 2))    ; `_` is the single placeholder
    [+ _1 _2]      ≡  (lambda (a b) (+ a b))  ; `_1.._3` for several args
    (fn (a b) (+ a b))        ≡ (lambda (a b) (+ a b))
    (def (sq x) (* x x))      ≡ (define-function sq (x) (* x x))
    (mac name (params...) body...)  ≡ (define-form name (params...) body...)
    (with ((a 1) (b 2)) body) ≡ (let ((a 1) (b 2)) body)
    (aif test then else)      ; binds `it` to test
    (awhen test body...)
    (mac twice (x) `(+ ,x ,x))    ; user macro — (twice 4) → 8

Combinators in `arc.l`: `arc-keep arc-rem arc-some arc-all arc-dedup arc-mappend arc-compose
arc-complement arc-append arc-accum`. Un-prefixed aliases exist for six of them:
`keep rem some all dedup mappend`.

Gotchas (measured):
- `[(and ...)]` is 2 tokens longer than `[and ...]` — the bracket replaces the call parens only when
  the body has more than one form.
- **Never use `[...]` in a pattern position.** `(match [a b] x t f)` is read as the literal pattern
  `(lambda () (a b))` and silently yields `()`, with no error.

## 7. *Dialect* — Shen-style pattern matching

Two implementations, same pattern language:

- `patc.l` — `(match PAT VEXPR BODY ELSE)` — a **`define-form`**: compiles to direct `let` bindings,
  0 interpreter steps. Exactly 4 arguments (no clause list).
- `pattern.l` — `(match-case V (PAT -> BODY) ... )` — a runtime interpreter with step budget,
  supports `where` guards; and `(pat-match PAT VALUE)` returning `(ok bindings)` / `(no-match)` /
  `(invalid reason)`.

Pattern syntax: `_` wildcard, `X` (uppercase symbol) pattern variable — a repeated variable must be
equal; literals (numbers, strings, lowercase symbols, `()`); `(quote e)`; exact-length list patterns
`(p1 p2 …)` with optional dotted tail `(p1 . R)`.

    (define-function m1 (x) (match (var N) x (symbol? N) false))
    (m1 (l-var 'a)) → true     (m1 '(x)) → ()

    (define-function mc (x) (match-case x ((var N) -> (symbol? N)) (_ -> false)))

## 8. *Dialect* — DLM layer (not Maru core, but in the same files)

    (clause HEAD <- BODY ...)      ; ≡ (list 'rule HEAD (list BODY ...))  (src/dlm/deduce.l)
    (deduce-query FACTS RULES GOAL BUDGET) → (ok proof) | (no-match) | (exhausted) | (rejected why)
    (deduce-proved FACTS RULES GOAL BUDGET) → (ok certified) | …
    (l-rule HEAD BODY) (l-atom PRED ARGS) (l-var NAME) (l-fact ID ATOM)

---

## 9. Pitfalls that cost real debugging time

| trap | rule |
|---|---|
| definition order | every `define-function` / `define-form` must precede its use; no mutual recursion |
| `define` | evaluated at expand time; use `set` to assign later |
| `cond` / `case` fallthrough | use `else` (or `true`); without it the form yields `()` |
| `match` arity | exactly 4 args: pattern, expr, then-branch, else-branch |
| `for` arg | `(for (i init limit step) body)` — a list in first position |
| `loop` | a built-in macro name (`iteration-min.l:38`). Naming a function `loop` crashes at load |
| variables in data | Maru compares variables (e.g. `(list 'var 'x)`) **by value**; sharing the same var
object across two rules makes them the same variable — always build fresh var objects per rule |
| `[...]` | prefix only, and never in a pattern position |
| `pair?` vs `null?` | `null?` does not exist — use `(not (pair? x))` |
| numbers | integers only; `/` truncates; no decimal literals |
| missing names | `number?`, `append`, `reverse`, `filter`, `length`, `mod`, `abs`, `null?` are absent |
| errors | no `try`/`catch`; a malformed form ends the session (`error` aborts) |
