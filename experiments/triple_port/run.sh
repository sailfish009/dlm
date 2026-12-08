#!/usr/bin/env bash
# 0428-g2 — 3-리터럴 편입 측정
set -euo pipefail
cd "$(dirname "$0")"
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"
clang -O2 -w -o "$BIN/tp" src/tp.c
for S in 11 111; do "$BIN/tp" 20 "$S" > "$OUT/tp_s${S}.txt"; done
grep -hE '^TP-(AGG|RULE)' "$OUT"/tp_s*.txt
