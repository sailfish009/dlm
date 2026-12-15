#!/usr/bin/env bash
# dlm 0.0479 — no-credential gate. Makes "no key in the tree" a checked property.
set -euo pipefail
cd "$(dirname "$0")"
OUT=out; mkdir -p $OUT
fail=0

# S1: key-shaped literals in tracked text files (ignore binaries)
hits=$(grep -rInE 'sk-[A-Za-z0-9_-]{20,}' \
        --include='*.py' --include='*.sh' --include='*.l' --include='*.c' \
        --include='*.h' --include='*.md' --include='*.json' . 2>/dev/null | grep -v '^./out/' || true)
if [[ -n "$hits" ]]; then echo "S1 FAIL key-shaped literal:"; echo "$hits" | head -5; fail=1; else echo "S1 PASS no key-shaped literal"; fi

# S2: a provider config must not live anywhere inside the tree (any depth, any models*.json)
cfg=$(find . -name 'models*.json' -not -path './out/*' -not -path './.git/*' 2>/dev/null || true)
# S2b: no JSON file in the tree may carry a credential field
apik=$(grep -rIl --include='*.json' -E '"(apiKey|api_key|apiKeyId|secret|token)"\s*:' . 2>/dev/null | grep -v '^\./out/' || true)
if [[ -n "$cfg" ]]; then echo "S2 FAIL provider config inside tree: $cfg"; fail=1
elif [[ -n "$apik" ]]; then echo "S2 FAIL credential field in tree JSON:"; echo "$apik" | head -5; fail=1
else echo "S2 PASS no provider config (models*.json) and no credential field in tree JSON"; fi

# S3: proxy reads the key from outside the tree and never prints it
if grep -q 'CFG=os.environ.get("LLM_MODELS_JSON","/research/models.json")' tools/llm_proxy.py; then
  echo "S3 PASS config path is external (LLM_MODELS_JSON default /research/models.json)"
else
  echo "S3 FAIL config path not external"; fail=1
fi

# S4: proxy stderr/stdout must not contain the key when it runs
cp_of_models=/research/models.json
if [[ -r "$cp_of_models" ]]; then
  klen=$(python3 -c "import json;print(len(json.load(open('$cp_of_models'))['providers']['qwen-custom']['apiKey']))" 2>/dev/null || echo 0)
  LLM_MOCK=1 python3 tools/llm_proxy.py > $OUT/sec_proxy.out 2> $OUT/sec_proxy.err & P=$!
  sleep 1.0
  kill $P 2>/dev/null || true
  if grep -qE 'sk-[A-Za-z0-9_-]{20,}' $OUT/sec_proxy.out $OUT/sec_proxy.err 2>/dev/null; then
    echo "S4 FAIL proxy emitted a key"; fail=1
  else
    echo "S4 PASS proxy output carries no key (config key length $klen)"
  fi
else
  echo "S4 SKIP provider config not readable"
fi

# S5: git must not track a credential file
if git -C . rev-parse --git-dir >/dev/null 2>&1; then
  tracked=$(git -C . ls-files | grep -E '(^|/)models\.json$|\.env$|\.key$' || true)
  if [[ -n "$tracked" ]]; then echo "S5 FAIL credential file tracked: $tracked"; fail=1; else echo "S5 PASS no credential file tracked"; fi
else
  echo "S5 SKIP not a git worktree"
fi

[[ $fail -eq 0 ]] || { echo "V0513-SECRETS-FAIL"; exit 1; }
echo "V0513-SECRETS-ALL-PASS"
