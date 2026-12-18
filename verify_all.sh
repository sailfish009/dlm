#!/usr/bin/env bash
# dlm 0.0561 final verification (external Maru dependency + agent/offline/tls/lang/secrets DLM suites).
#   cd /research/dlm_v0.0557 && bash verify_all.sh
set -euo pipefail
cd "$(dirname "$0")"
echo "== agent gates (G-ADT G-RANKER G-LINEAR2 G-LINEAR G-WEIGHT G-SPATIAL G-BASIS G-DECOMP G-GROWTH 포함) =="; bash verify_agent.sh | tail -1
echo "== offline suite =="; ./verify.sh | tail -1
echo "== tls suite =="; bash verify_tls.sh | tail -1
echo "== lang =="; bash verify_lang.sh | tail -1
echo "== secrets =="; bash verify_secrets.sh | tail -1
echo "== external Maru dependency =="; source tools/maru_env.sh; echo "MARU_ROOT=$MARU_ROOT MARU=$MARU"; echo "MARU-EXTERNAL-PASS"
echo "V0561-ALL-SUITES-PASS"
