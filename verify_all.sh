#!/usr/bin/env bash
# dlm 0.0512 최종 검증 명령 (agent 66 게이트 + 오프라인 + TLS + lang + secrets + self-host).
#   cd /research/dlm_v0.0512 && bash verify_all.sh
set -euo pipefail
cd "$(dirname "$0")"
echo "== agent gates (66: G-ADT G-RANKER G-LINEAR2 G-LINEAR G-WEIGHT G-SPATIAL G-BASIS G-DECOMP 포함) =="; bash verify_agent.sh | tail -1
echo "== offline suite =="; ./verify.sh | tail -1
echo "== tls suite =="; bash verify_tls.sh | tail -1
echo "== lang =="; bash verify_lang.sh | tail -1
echo "== secrets =="; bash verify_secrets.sh | tail -1
echo "== self-host fixed point =="; bash tools/selfhost_fixedpoint.sh | tail -1
echo "V0513-ALL-SUITES-PASS"
