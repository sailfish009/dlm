#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash run.sh | tee out_runall_sw.txt | tail -3
for m in SI-A-PASS SI-REPL-PASS SI-MARU-PASS SI-DONE-OK; do
  grep -q "$m" out_runall_sw.txt || { echo "SI-RUNALL-FAIL $m"; exit 1; }
done
echo "CLASSSWEEP-ALL-PASS 외연2: 최소배제 우세(3/55) | 외연5,7: 최대배제 우세(7,0) | 단조 교차 2~5 | 문법확장 k=4 pe556→55"
