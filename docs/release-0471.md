# dlm 0.0471 — Arc surface completed as define-forms

0.0470 added the reader bracket and the list combinators. This release adds the
remaining Arc surface, each bound to a gate through an actual call.

## Added (`src/maru/source/arc.l`)
| form | expands to | check |
|---|---|---|
| `(fn (x) body...)` | `(lambda (x) body...)` (one form) or `(begin body...)` | `((fn (x) (+ x 1)) 41)` → 42 |
| `(def (f x) body...)` | `(define-function f (x) body...)` | `(arc-test-sq 7)` → 49 |
| `(mac n (args) body...)` | `(define-form n (args) body...)` | macro defined then called → 2 |
| `(with ((v e)...) body)` | `(let ((v e)...) body)` | → 5 |
| `(aif c then else)` | `(let ((it c)) (if it then else))` | → 30 |
| `(awhen c body...)` | `(let ((it c)) (if it (begin body...) ()))` | → 6 |
| `arc-mappend` | map + local append | `(1 1 2 2)` |

`append` is not available in the runtime channel environment, so `arc-append` is
implemented locally; the same absence forced `string-compare` over `equal` in the
reader (0.0470).

## Verified
    G-ARC (17 assertions: 3 reader, 7 combinators, 7 surface forms)   PASS
    offline suite (32 agent gates)                                    V0471-ALL-PASS
    TLS suite (9 blocks)                                              V0471-TLS-ALL-PASS
    self-host fixed point                                             PASS (image1 == image0)

All six new forms are `define-form`s expanded at load time, so the compiler and the
evaluator still see core s-expressions only — the tree has one node kind.

## Boundaries
- `fn` does not implement Arc's argument destructuring; parameters are plain.
- `aif`/`awhen` bind the literal symbol `it`, so nesting shadows (as in Arc).
- No `f:g` composition or `~f` complement reader sugar yet; `:` and `~` remain plain
  symbol characters.
- `mac` cannot introduce helper bindings visible to the macro body at expansion time
  beyond what `define-form` already provides.
