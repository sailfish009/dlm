#!/usr/bin/env bash
# 0428 basis_port — #13·#74·철회를 본선 트리 안에서 계측
set -euo pipefail
cd "$(dirname "$0")"
BIN=${BIN:-$PWD/bin}; OUT=${OUT:-$PWD/out}; mkdir -p "$BIN" "$OUT"
clang -O2 -w -o "$BIN/bp" src/bp.c
for S in 11 111; do "$BIN/bp" 20 "$S" > "$OUT/bp_s${S}.txt"; done
grep -hE '^BP-(GATE-SUM|RET-SUM|K )' "$OUT"/bp_s*.txt
