#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
ID="$(cat docs/release.txt)"
VER="$(cat VERSION)"
echo "VERSION=$VER RUNTIME=$ID"
test -x maru-compiler
test "$(readlink -f maru-compiler)" = "$ROOT/runtime/releases/$ID/maru"
test -f "runtime/releases/$ID/artifacts.sha256"
echo "runtime symlink: ok"
sha256sum -c docs/release.sources.sha256 >/dev/null
sha256sum -c docs/release.tests.sha256 >/dev/null
# 0.0405 F1: manifest must be generated after the latest edit to covered files and *.md
STALE_MTIME=""
while read -r _h _f; do
  [ -n "$_f" ] || continue
  if [ "$_f" -nt docs/release.sources.sha256 ]; then STALE_MTIME="$STALE_MTIME $_f"; fi
done < docs/release.sources.sha256
for _md in README.md docs/release-040*.md; do
  [ -f "$_md" ] || continue
  if [ "$_md" -nt docs/release.sources.sha256 ]; then STALE_MTIME="$STALE_MTIME $_md"; fi
done
if [ -n "$STALE_MTIME" ]; then
  echo "MANIFEST-MTIME-FAIL edited after manifest:$STALE_MTIME"; exit 1
fi
echo "manifests: ok (sha256 + mtime)"
# no unapproved large files outside runtime
BAD="$(find . -path ./runtime -prune -o -type f -size +5M -print)"
if [ -n "$BAD" ]; then echo "large files outside runtime:"; echo "$BAD"; exit 1; fi
echo "tree size: ok"

# --- version consistency (capabilities.json is a release source) -------------
CAPVER="$(sed -n 's/.*"version": "\([^"]*\)".*/\1/p' capabilities.json | head -1)"
if [ "$CAPVER" != "$VER" ]; then
  echo "VERSION-MISMATCH capabilities.json=$CAPVER VERSION=$VER"; exit 1
fi
echo "VERSION-MATCH capabilities.json=$CAPVER"

# --- native scope: release sources and release gate must be torch-free -------
PY_SRC="$(awk '{print $2}' docs/release.sources.sha256 | grep '\.py$' || true)"
if [ -n "$PY_SRC" ] && grep -l "import torch\|from torch" $PY_SRC 2>/dev/null | grep -q .; then
  echo "NATIVE-SCOPE-FAIL: torch imported by release python sources:"
  grep -l "import torch\|from torch" $PY_SRC 2>/dev/null
  exit 1
fi
if grep -q "import torch\|from torch" scripts/teacher_transformer.sh scripts/compiler.sh; then
  echo "NATIVE-SCOPE-FAIL: torch import on the release-gate path"; exit 1
fi
sha256sum -c docs/research-snapshots.sha256 >/dev/null
echo "NATIVE-SCOPE-PASS release sources/gate are torch-free"
echo "SCOPE torch_files_outside_native_scope=$(wc -l < docs/research-snapshots.sha256) (pinned in docs/research-snapshots.sha256)"

# --- headline lab gate (0.0243) ---------------------------------------------
( cd experiments/native_integral && SEEDS="${LEGACY_SEEDS:-5}" ./run_all.sh > /tmp/native_integral_release_0256.log 2>&1 ) \
  || { echo LAB-GATE-FAIL; tail -30 /tmp/native_integral_release_0256.log; exit 1; }
grep -q '^V0243-NATIVE-INTEGRAL-PASS$' /tmp/native_integral_release_0256.log || { echo LAB-GATE-FAIL; exit 1; }
echo "LAB-GATE native_integral: $(grep -c '^DISCRIMINATIVE\|^SIGNIFICANCE' /tmp/native_integral_release_0256.log) checks, V0243-NATIVE-INTEGRAL-PASS"

# --- PST 실험 배터리: 0.0406 에서 RETIRED ------------------------------------
# 0.0244–0.0284 의 PST 실험 게이트 22종(run.sh/verify.sh, hybrid, eml0275–0278, basis0271–0274,
# loop0269/simple0269, rel0270, recomb0267/0268, decomp0266, onpath0265, reg0263, scale0264,
# value0262, pair0261)은 각 버전의 연구 기록이며, 그중 살아있는 PST 커널 수치는 0.0406 부터
# verify_nightly.sh 의 S0406 이 **50초**에 재검증한다(gate_check 기준 로그 + 17 변이 +
# pair_viol=0 + M1/M2/M3). 전체 배터리를 그대로 돌리면 verify_release.sh 가 수 시간이 되어
# 실제로 아무도 실행하지 않았다(0.0261 이후 게이트 부패). C280/281/283 은퇴와 같은 이유다.
# 개별 기록은 docs/release-02xx.md 와 각 실험의 out/ 에 보존된다.
# **보호 공백(명시)**: S0406 이 덮는 것은 살아있는 PST 커널 수치(hard 기준 로그 + 17 변이 +
# pair_viol=0 + M1/M2/M3)뿐이다. 아래 역사적 주장 게이트는 이제 **회귀 미보호** 상태다:
#   hybrid0260(rocq/silicon/screamer 결합), eml0275–0278(EML 법칙), basis0271–0274(기저 습득),
#   loop/simple0269, rel0270, recomb0267/0268, decomp0266(라벨 분해), onpath0265(증명경로 라벨),
#   reg0263(다중 레지스터), scale0264(용량 스케일), value0262(DP 가치), pair0261(학습 계약).
# 그 수치를 다시 주장하려면 해당 run_*/verify_* 를 개별 실행해 결과를 새 게이트로 승격해야 한다.
echo "LAB-GATE PST battery (22 gates): retired in 0.0406 -> verify_nightly.sh S0406 (V-0406-SCIENCE-GATE-PASS)"
# --- 0.0284 redesigned causal corpus gate ----------------------------------
( cd experiments/web_causal_0280 && ./verify_causal0284.sh > /tmp/pst_c284.log 2>&1 ) \
  || { echo C284-LAB-GATE-FAIL; tail -n 20 /tmp/pst_c284.log; exit 1; }
grep -q '^V0284-CORPUS2-PASS$' /tmp/pst_c284.log || { echo C284-LAB-GATE-FAIL; exit 1; }
echo "LAB-GATE redesigned causal corpus: $(grep -c 'PASS$' /tmp/pst_c284.log) checks, V0284-CORPUS2-PASS"

# --- 0.0283/0.0281/0.0280 causal corpus gates: RETIRED in 0.0405 -------------
# Superseded by the 0.0284 redesigned 88-page corpus (AXIOMS 476, SENTENCES 44768);
# the old 0.0280/0281/0283 gates expected the pre-0284 38-page corpus (262 axioms /
# 18548 sentences) and were left failing since 0.0284. Active gate: V0284-CORPUS2-PASS.
echo "LAB-GATE causal 0280/0281/0283: retired (superseded by V0284-CORPUS2-PASS)"

# --- 0.0282 Lisp preprocessing / feature-bridge gate ------------------------
( cd . && ./experiments/maru_preprocess_0282/verify_prep0282.sh > /tmp/pst_p282.log 2>&1 ) \
  || { echo P282-LAB-GATE-FAIL; tail -n 20 /tmp/pst_p282.log; exit 1; }
grep -q '^V0282-LISPPREP-PASS$' /tmp/pst_p282.log || { echo P282-LAB-GATE-FAIL; exit 1; }
echo "LAB-GATE Lisp preprocessing: $(grep -c 'PASS$' /tmp/pst_p282.log) checks, V0282-LISPPREP-PASS"

# --- 0.0279 web-axiom fixture gate -------------------------------------------
( cd experiments/web_axiom_0279 && ./verify_web0279.sh > /tmp/pst_w279.log 2>&1 ) \
  || { echo W279-LAB-GATE-FAIL; tail -n 20 /tmp/pst_w279.log; exit 1; }
grep -q '^V0279-WEBAXIOM-PASS$' /tmp/pst_w279.log || { echo W279-LAB-GATE-FAIL; exit 1; }
echo "LAB-GATE web axiom fixture: $(grep -c 'PASS$' /tmp/pst_w279.log) checks, V0279-WEBAXIOM-PASS"

# --- relational closure lab gate (0.0253) ----------------------------------
( cd experiments/relational_closure_maru && SEEDS="${LEGACY_SEEDS:-5}" ./run.sh > /tmp/rc_run_0256.log 2>&1 && SEEDS="${LEGACY_SEEDS:-5}" ./verify.sh > /tmp/rc_verify_0256.log 2>&1 ) \
  || { echo RC-LAB-GATE-FAIL; tail -n 20 /tmp/rc_run_0256.log /tmp/rc_verify_0256.log; exit 1; }
grep -q '^V0253-CLOSURE-PRIMITIVE-NEGATIVE-PASS$' /tmp/rc_verify_0256.log || { echo RC-LAB-GATE-FAIL; exit 1; }
echo "LAB-GATE relational_closure_maru: V0253-CLOSURE-PRIMITIVE-NEGATIVE-PASS (closure primitive sound but not distinctive vs attention)"

./scripts/run.sh test
./scripts/compiler.sh verify "$ID"
echo "RELEASE-VERIFY-PASS version=$VER runtime=$ID"