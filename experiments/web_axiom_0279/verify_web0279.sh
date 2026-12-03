#!/usr/bin/env bash
# 0.0279 게이트: 웹 텍스트 → 사실 → 기저공리 → 연역 평가 준비.
set -euo pipefail
cd "$(dirname "$0")"
echo "== 1. LLM/외부 fitter 없음 (파이프라인 순수성)"
if grep -nE 'import torch|openai|transformers|sklearn|scipy\.optimize' tools/web_axiom_probe.py; then
  echo "PURITY-FAIL"; exit 1
fi
echo "PURITY-PASS"

echo "== 2. 프로브 (결정성)"
python3 tools/web_axiom_probe.py > out_web.txt 2>&1
python3 tools/web_axiom_probe.py > out_web2.txt 2>&1
cmp -s out_web.txt out_web2.txt || { echo DETERMINISM-FAIL; exit 1; }
cat out_web.txt | sed 's/^/  /'
echo "DETERMINISM-PASS"

echo "== 3. 주장 강제: provenance 완전, 추출 누락 0, 오도출 0, 합성 recall 완전"
python3 - <<'PY' || { echo "WEB-CLAIM-FAIL"; exit 1; }
import re
t = open('out_web.txt').read()
assert 'PROVENANCE complete=True' in t, 'provenance incomplete'
m = re.search(r'CORPUS sentences=(\d+) extracted=(\d+) skipped=(\d+)', t)
assert m and m[1] == m[2], f'extraction dropped sentences: {m.groups()}'
m = re.search(r'FIXTURE edges=(\d+) closed=(\d+) contradictions=(\d+)', t)
assert m and int(m[1]) > 0, 'no facts extracted'
m = re.search(r'EVAL web .*redundant_held=(\d+) recall=(\d+)/(\d+) nonredundant_held=(\d+) false_derived=(\d+)', t)
web_red, web_fp = int(m[1]), int(m[5])
assert web_fp == 0, f'web false derivation: {web_fp}'
synth = re.findall(r'EVAL synth n=\s*(\d+) .*recall=(\d+)/(\d+) nonredundant_held=(\d+) false_derived=(\d+)', t)
assert len(synth) == 3, 'synth control missing'
for n, hit, red, nonred, fp in synth:
    assert int(hit) == int(red) and int(red) > 0, f'synth n={n}: recall {hit}/{red}'
    assert int(fp) == 0, f'synth n={n}: false derivation {fp}'
print(f'WEB-CLAIM-PASS web redundant_held={web_red} false_derived={web_fp}; '
      f'synth recall full at n={[s[0] for s in synth]}')
PY

echo "== 4. 평가 준비 보고서 요구사항 (문서)"
grep -q '평가 부적합' ../../docs/release-0279.md || { echo "DOC-ADEQUACY-MISSING"; exit 1; }
bash tools/doc_check.sh ../../docs/release-0279.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0279-WEBAXIOM-PASS"
