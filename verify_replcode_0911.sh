#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
sha256sum -c 00-prereg-0911.sha256 >/dev/null
python3 tools/verify_replcode_0911.py | tee out/verify_0911.log
