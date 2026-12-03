#!/usr/bin/env bash
# 0.0281 게이트: 0280 리뷰 F1-F7 수락시험.
set -euo pipefail
cd "$(dirname "$0")"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

echo "== F1 지표 회귀: 완전일치 픽스처에서 confirmed ≥ 1"
python3 tools/apply_axioms.py > "$TMP/apply.txt" 2>&1
grep -q '^SELFTEST derived=1 confirmed=1 PASS$' "$TMP/apply.txt" || { echo "F1-SELFTEST-FAIL"; grep SELFTEST "$TMP/apply.txt"; exit 1; }
echo "F1-SELFTEST-PASS"

echo "== F2 방향 게이트: confirmation 기반 + 동일확인 거부"
python3 - "$TMP/apply.txt" <<'PY'
import re, sys
t = open(sys.argv[1]).read()
m = re.search(r'TOTAL all=\[(\d+), (\d+), (\d+)\] strict=\[(\d+), (\d+), (\d+)\] '
              r'reverse=\[(\d+), (\d+), (\d+)\] shuffle=\[(\d+), (\d+), (\d+)\]', t)
assert m, 'missing TOTAL'
all_c, shuf_c, rev_c = int(m[2]), int(m[11]), int(m[8])
def verdict(a, s):
    return 'EVIDENCE' if (a > 0 and a > s) else 'NO-EVIDENCE'
v = verdict(all_c, shuf_c)
# 회귀: 동일 확인 수에서는 반드시 NO-EVIDENCE, 더 크면 EVIDENCE
assert verdict(5, 5) == 'NO-EVIDENCE', 'equal confirmation must not count as evidence'
assert verdict(10, 5) == 'EVIDENCE', 'higher confirmation must count as evidence'
print(f'F2-PASS measured all_c={all_c} shuf_c={shuf_c} rev_c={rev_c} -> {v}')
PY
grep -q 'shuffle' docs 2>/dev/null || true

echo "== F3 추출 정밀도 census"
python3 tools/build_dataset.py > "$TMP/build.txt" 2>&1
sed -n '1,14p' corpus/census.txt | sed 's/^/  /'
python3 - <<'PY'
import re
t = open('corpus/census.txt').read()
m = re.match(r'SUSPICIOUS (\d+)/(\d+)', t)
susp, total = int(m[1]), int(m[2])
rate = susp / total
assert rate <= 0.10, f'extraction noise {rate:.1%} exceeds 10%'
print(f'F3-PASS suspicious={susp}/{total} ({rate:.1%} <= 10%)')
PY

echo "== F4 페이지 해시 검증 + 변조 회귀"
grep -q 'HASH mismatch=0' corpus/adequacy.txt || { echo "F4-HASH-FAIL"; exit 1; }
cp -a . "$TMP/tamper"
python3 - "$TMP/tamper" <<'PY'
import sys, pathlib
p = pathlib.Path(sys.argv[1]) / 'corpus' / 'pages'
f = sorted(p.glob('*.html'))[0]
f.write_text(f.read_text().replace('</body>', '<p>a injected sentence causes a fake effect.</p></body>'))
PY
( cd "$TMP/tamper" && python3 tools/build_dataset.py > /dev/null 2>&1 )
if grep -q 'HASH mismatch=0' "$TMP/tamper/corpus/adequacy.txt"; then
  echo "F4-TAMPER-FAIL injected page still verified"; exit 1
fi
echo "F4-PASS hash verified and tampering detected"

echo "== F5 hedge 범위 (cue 주변 ±40자)"
python3 - <<'PY'
import re, json
rows=[json.loads(l) for l in open('corpus/causal.jsonl')]
glob=sum(1 for r in rows if not re.search(r'\b(may|can|could|might|often|sometimes|typically|usually)\b', r['sentence'].lower()))
loc=sum(r['strict'] for r in rows)
assert loc >= glob, f'local strict {loc} < global {glob}'
print(f'F5-PASS global_strict={glob} cue_local_strict={loc} total={len(rows)}')
PY

echo "== F7 산출물 이름/수치"
ls corpus/causal.jsonl corpus/test_docs.jsonl >/dev/null
grep -q '^SENTENCES 18548' corpus/adequacy.txt || { echo "F7-FAIL"; exit 1; }
echo "F7-PASS"

echo "== 문서 위생 + 정직 보고"
grep -q '방향성 증거가 아직 없습니다' ../../docs/release-0281.md || { echo "DOC-HONESTY-FAIL"; exit 1; }
bash ../proof_state_transformer_maru/tools/doc_check.sh ../../docs/release-0281.md || { echo DOC-CHECK-FAIL; exit 1; }
echo "V0281-CAUSALDATA2-PASS"
