#!/usr/bin/env bash
# dlm 0.0443 [A] 추출 연산자 개선 + 망-무시 통제. 미사용 확증 시드 140-159.
set -eu; cd "$(dirname "$0")"; mkdir -p out
clang -O2 -DNTRAIN=80 -DEPOCHS=64 -o out/core src/theory.c src/learn.c src/main.c -lm
./00-prereg.sh > out/prereg.txt; head -2 out/prereg.txt
out/core gradcheck | tee out/grad.txt
grep -q 'G-GRAD .*PASS' out/grad.txt || { echo GRADCHECK-FAIL; exit 1; }
SEED=141 out/core out/emit.l > out/one.txt
{ grep -v '^(define TH-W' out/emit.l; cat src/oracle_theory.l src/oracle_chain.l; } > out/unit.l
./runtime/maru-socket src/maru/boot.l src/dlm/logic.l src/maru/source/adt.l out/unit.l > out/oracle.txt 2>&1 || true
grep -E 'TH-MARU|OR-PARITY' out/oracle.txt
grep -q 'OR-PARITY PASS' out/oracle.txt || { echo ORACLE-FAIL; exit 1; }
python3 src/gates.py | tail -1
python3 src/measure.py | tee out/measure.txt
python3 src/measure_ext.py | tee out/measure_ext.txt
wc -l src/theory.c src/learn.c src/main.c src/net.h src/oracle_theory.l src/oracle_chain.l src/measure.py run.sh | tail -1
echo DLM0445-DONE
