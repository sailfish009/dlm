#!/usr/bin/env bash
# Reproducible Lean 4.37.1 toolchain fetch for dlm_v0.0669 external verification.
set -euo pipefail
DEST="${LEAN_DEST:-/tmp/lean4}"
URL="https://github.com/leanprover/lean4/releases/download/v4.37.1/lean-4.37.1-linux.tar.zst"
SHA="dd354d8f12414de3ca9c53290c70c38f4272bd6d6c9b659da24fd3438873bea1"
if [ -x "$DEST/bin/lean" ]; then "$DEST/bin/lean" --version; exit 0; fi
TMP="$(mktemp /tmp/lean4-XXXXXX.tar.zst)"
curl -L -s "$URL" -o "$TMP"
echo "$SHA  $TMP" | sha256sum -c -
rm -rf "$DEST"; mkdir -p "$DEST"
tar --zstd -xf "$TMP" -C "$DEST" --strip-components=1
rm -f "$TMP"
"$DEST/bin/lean" --version
