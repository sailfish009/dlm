# dlm v0.0621 — default Maru runtime rebase to v0.0027

Base: `dlm_v0.0620`. Prereg: `00-prereg-0621.sh` (`00-prereg-0621.sha256`).
Single variable: default Maru runtime in `tools/maru_env.sh` and
`tools/maru_runtime.py` moved from legacy `/research/maru_v0.0006` to
`/research/maru_v0.0027`. Emitter IR baselines remain pinned to v0006.

## Observed

- `require_runtime()` resolves to
  `/research/maru_v0.0027/runtime/maru-socket`.
- Default-runtime regression `G-MARU-LANG-LEARN` PASS:
  - 14 files / 2875 tokens / 217 vocab
  - heldout top1 145/321, top5 211/321
  - reversed 53/118, accumulation 83→128→145
  - generation 5 novel balanced forms; persistence parity.
- Gate `G-MARU-RUNTIME-REBASE PASS`; suite `V0621-AGENT-ALL-PASS`.
