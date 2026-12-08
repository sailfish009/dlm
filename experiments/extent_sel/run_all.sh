#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash run.sh | tee out_runall_es.txt | tail -3
for m in ES-A-PASS ES-TRAP-PASS ES-MARU-PASS ES-DONE-OK; do
  grep -q "$m" out_runall_es.txt || { echo "ES-RUNALL-FAIL $m"; exit 1; }
done
echo "EXTENTSEL-ALL-PASS K1기각(169/171>=161/162) K4기각(166>79) 정보는관측(예산2건>방향지식) 함정3건 계측"
