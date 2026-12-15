# dlm 0.0478 — the credential gate now looks everywhere

S2 previously ran `find . -maxdepth 2 -name 'models.json'`. Two shapes slipped past:
a provider config at depth ≥ 3, and a credential field in a JSON whose name says
nothing about it. Both are now covered.

## Change
```sh
# (a) provider config at any depth
find . -name 'models*.json' -not -path './out/*' -not -path './.git/*'
# (b) any JSON in the tree carrying a credential field
grep -rIl --include='*.json' -E '"(apiKey|api_key|apiKeyId|secret|token)"\s*:' .
```
`out/` stays excluded: it holds generated run artefacts, not source.

## Negative tests (run against a copy of the tree, then discarded)
    models-evil.json at depth 1     -> S2 FAIL, exit 1
    data/cred.json {"token": ...}   -> S2 FAIL, exit 1
    out/ignored.json {"apiKey":...} -> S2 PASS, exit 0   (excluded by design)
    unmodified tree                 -> S2 PASS, exit 0

The exit codes matter: an earlier check piped through `head`, which hid the failure
status. The gate returns 1 so `verify.sh` cannot silently continue.

## Current tree
    S1 no key-shaped literal                       PASS
    S2 no provider config / credential JSON field   PASS
    S3 config path external (/research/models.json)  PASS
    S4 proxy output carries no key                  PASS
    S5 not a git worktree                           SKIP

    V0478-ALL-PASS (36 agent gates), V0478-TLS-ALL-PASS, self-host fixed point PASS

## Boundaries
- (b) matches field *names*; a key stored under an unusual name (e.g. `cred`) is not
  caught. The regex is a name list, not a secret detector.
- The check reads JSON as text; a credential inside a compressed or binary artefact is
  out of scope.
- `S5` still skips outside a git worktree, so "not committed" is not asserted here.
