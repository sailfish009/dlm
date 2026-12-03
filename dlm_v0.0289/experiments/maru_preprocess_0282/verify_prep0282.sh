#!/usr/bin/env bash
# 0.0282 게이트: Maru(Lisp) 전처리 실행 + 커널 보존 + 브리지 스키마 문서 확인.
set -euo pipefail
cd "$(dirname "$0")/../.."
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
FILES="src/maru/boot.l src/dlm/logic.l src/dlm/infer.l src/dlm/deduce.l src/dlm/fragment.l \
src/dlm/assemble.l src/dlm/match.l src/dlm/typed.l src/dlm/proof.l src/dlm/synth.l src/dlm/basis.l \
src/dlm/axiom.l src/dlm/axiom-graph.l src/dlm/dtir.l src/dlm/mlir.l src/dlm/graph-ir.l src/dlm/nl.l"
DRV="experiments/maru_preprocess_0282/data/web_facts.l experiments/maru_preprocess_0282/data/norm.l"

echo "== 1. Lisp 전처리 실행 + 결정성"
./maru-compiler $FILES $DRV > "$TMP/a.txt" 2>&1
./maru-compiler $FILES $DRV > "$TMP/b.txt" 2>&1
cmp -s "$TMP/a.txt" "$TMP/b.txt" || { echo DETERMINISM-FAIL; exit 1; }
cat "$TMP/a.txt" | sed 's/^/  /'
echo "DETERMINISM-PASS"

echo "== 2. 커널 보존 + 수치 보고"
python3 - "$TMP/a.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
assert 'MARU-PREPROCESS' in t, 'driver did not run'
m = {k: int(re.search(rf'{k}=(\d+)', t).group(1))
     for k in ('facts_raw','facts_canon','facts_unique','alias_rules','defeasible_axioms',
               'closure_with_aliases','compression','canon_new_forms')}
assert 'ALIAS-CLOSURE-PRESERVED' in t, 'aliases lost facts'
assert 'closure_status=complete' in t, 'closure not complete'
assert m['alias_rules'] > 0 and m['facts_unique'] <= m['facts_raw'], 'nonsense counts'
print(f"KERNEL-PASS raw={m['facts_raw']} unique={m['facts_unique']} alias_rules={m['alias_rules']} "
      f"defeasible={m['defeasible_axioms']} closure={m['closure_with_aliases']} "
      f"new_canon_forms={m['canon_new_forms']}")
PY

echo "== 3. 브리지 스키마/훅 문서 확인"
D=docs/release-0282.md
for pat in 'nfacts/64' 'closure_size/128' 'body_len/2' 'support_frac' 'prov_count/4' \
           'state_features' 'pst_infer.l' 'PARITY'; do
  grep -q "$pat" "$D" || { echo "BRIDGE-DOC-FAIL missing $pat"; exit 1; }
done
echo "BRIDGE-DOC-PASS"

echo "== 4. 문서 위생"
bash experiments/proof_state_transformer_maru/tools/doc_check.sh "$D" || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0282-LISPPREP-PASS"
