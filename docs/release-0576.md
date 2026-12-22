# DLM v0.0576 — compiler-verified IR repair in the DLM REPL (`:irbench`)

Base: `dlm_v0.0575`. The v0.0575 compiler-oracle benchmark is now exposed as a
DLM REPL command, with the mechanical layer running in Maru Lisp inside the
REPL process.

## REPL command
```
./repl.sh
:irbench
```
Output:
```
@@CMD (irbench PASS valid true broken 8 learned ((phi phi) (br brtype)
(undef undef) (ret ret)) heldout 4 wrong 12 wrong_total 12 gap true)@@
```
The command runs in the REPL process without invoking the Python benchmark
harness. Maru Lisp (`src/dlm/ir_repair.l`) emits LLVM IR, mutates the three
real Maru functions, applies the four repair primitives, checks the proof
graph, and invokes `opt -passes=verify` / `clang -x ir -c` through
`run-program` (`/bin/sh -c`, output exit marker) as the compiler oracle.
`channel.lst` loads `src/dlm/ir_repair.l` after `src/dlm/ir_proof.l`; the
`:irbench` hook wraps the previous REPL hook chain.

## Results
- valid fixture: proof ok, `opt` ok
- 8 broken cases: proof fail + `opt` fail (8/8)
- learned mapping: `phi->phi`, `br->brtype`, `undef->undef`, `ret->ret`
- heldout: 4/4 proof ok + `opt` ok + `clang` ok + exact fixture restoration
- wrong-rule controls: 12/12 rejected
- duplicate phi predecessor gap closed (proof rejects `phi_test_broken`)
- `G-REPL-IRBENCH PASS`; suite marker `V0576-AGENT-ALL-PASS`
- prereg: `00-prereg-0576.sh`, `00-prereg-0576.sha256`.

## Honest limits
- `:irbench` is a fixed 4-error-class, 3-function fixture benchmark; it is a
  REPL-accessible demonstration and regression gate, not an open-ended IR
  repair system.
- Compiler acceptance checks well-formedness/type/CFG/phi; exact fixture
  restoration is our small reference oracle. No semantic-preservation claim
  for arbitrary IR rewrites.
- REPL command currently depends on the local `/bin/sh`, `opt`, and `clang`
  CLI availability in the host runtime environment.
