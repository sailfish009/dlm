#!/usr/bin/env bash
# Build a Maru binary from a supplied rewritten .ll using the v0015 C shim objects.
set -euo pipefail
LL="${1:?rewritten .ll}"
OUT="${2:?output binary}"
ROOT=/research/maru_v0.0015
BRSSL="${BEARSSL_DIR:-/research/BearSSL}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
clang -O3 -c "$ROOT/src/maru/source/c/array_view_join.c" -I"$ROOT/src/maru/source/c" -o "$WORK/array_view_join.o"
clang -O2 -fno-builtin -fno-stack-protector -c "$ROOT/src/maru/source/c/maru_crypto_shim.c" -I"$ROOT/src/maru/source/c" -o "$WORK/maru_crypto_shim.o"
clang -O2 -mstackrealign -fno-builtin -fno-stack-protector -c "$ROOT/src/maru/source/c/maru_packed.c" -I"$ROOT/src/maru/source/c" -o "$WORK/maru_packed.o"
OBJS="$WORK/array_view_join.o $WORK/maru_crypto_shim.o $WORK/maru_packed.o"
if [[ -d "$BRSSL/src" ]]; then
  mkdir -p "$WORK/br"
  BRFLAGS="-O2 -ffreestanding -fno-stack-protector -fno-builtin -mstackrealign -I$BRSSL/inc -I$BRSSL/src"
  clang $BRFLAGS -c "$ROOT/src/maru/source/c/maru_bearssl.c" -o "$WORK/maru_bearssl.o" || exit 1
  for f in $(find "$BRSSL/src" -name "*.c" | sort); do
    case "$f" in */rand/sysrng.c) continue ;; esac
    clang $BRFLAGS -c "$f" -o "$WORK/br/all_$(basename $f .c).o" || exit 1
  done
  clang $BRFLAGS -c "$ROOT/src/maru/source/c/maru_tls.c" -o "$WORK/maru_tls.o" || exit 1
  clang $BRFLAGS -c "$ROOT/src/maru/source/c/maru_ta.c" -o "$WORK/maru_ta.o" || exit 1
  clang $BRFLAGS -c "$ROOT/src/maru/source/c/maru_dns.c" -o "$WORK/maru_dns.o" || exit 1
  OBJS="$OBJS $WORK/maru_bearssl.o $WORK/maru_tls.o $WORK/maru_ta.o $WORK/maru_dns.o $WORK/br/*.o"
else
  OBJS="$OBJS $WORK/maru_bearssl.o"
fi
clang -O3 -fPIE -nostdlib -nostartfiles -ffreestanding \
 -Wl,-Bstatic,-no-pie -Qunused-arguments "$LL" $OBJS -o "$OUT"
chmod +x "$OUT"
echo "BUILT $OUT"
