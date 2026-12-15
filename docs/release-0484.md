# dlm 0.0484 — the uneval invariant, and what was deliberately not taken

Reviewed `/research/uneval` (69 lines of Common Lisp): `uneval` returns a form whose
evaluation reproduces the object, so a printed structure can be read back instead of
being *evaluated as code*.

## The defect it addresses is present in Maru
```
(print (list 'atom 'can (list "alice" "read" "report")))
  => (atom can (alice read report))        ; read back as a call to `atom`
(eval (list 'atom 'can '(...)))            => error: atom is not a function
```
That is exactly the paper-adjacent failure the library documents: a symbol-headed list
prints as something that reads as a call. The library's fix is a generator, not a
printer setting.

## Taken (15 lines, `src/dlm/uneval.l`)
    (un x) = (cons (un car) (un cdr))     for pairs
           = (quote x)                    for symbols and ()
           = x                            for strings and numbers

    UN-SYM  quote      UN-NIL quote      UN-PAIR cons      UN-STR alice
    UN-1 … UN-8  true  (fact, rule, atom, (), nested, symbol-head with empty args,
                        substitution, depth-4)

## Not taken, with reasons
1. **The `#.` reader.** Maru has no `#.` syntax; adding it makes a *data file* execute
   nested code on load. DLM state already round-trips through `load`, which evaluates
   top-level forms; nested read-eval is a new exposure with no benefit.
2. **Circularity / sharing (`with-detect-circle`, `#1=`).** DLM state is an acyclic list
   graph-free structure and Maru has no `*print-circle*` counterpart. The machinery would
   add code without a case that needs it.

## Where it is actually useful
`k-save` hand-writes three of the eleven `pv-*` globals and rebuilds the rest by replay.
That is correct today (every other global is derivable), but a *non-derivable* global
added later would be silently dropped. `un` is the generator that makes a data-driven
saver possible, and `G-UNEVAL` is the law that saver must satisfy.

`k-save` was **not** rewritten here: `G-SENT`, `G-PERSIST` and `G-CMD-PERSIST` are
registered against the current format, and rewriting a persistence path on the strength
of a library demo is exactly the kind of change that should come with its own
pre-registration. The generator and the law ship now; the migration is a separate step.

## Verified
    G-UNEVAL PASS (8 shapes, plus the three structural assertions)
    V0484-ALL-PASS (41 agent gates)   V0484-TLS-ALL-PASS
    self-host fixed point             PASS (image1 == image0)

## Boundaries
- `un` covers pairs, symbols, `()` and self-evaluating atoms. Records and
  `<memory-block>` values are passed through unchanged and are **not** read-back safe;
  a `define-un` per record type would be the natural extension (the library's
  `uneval-object` generic method is the CL analogue).
- No sharing preservation: two references to the same list become two copies on
  read-back. Acceptable while state is a tree.
