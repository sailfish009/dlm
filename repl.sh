#!/usr/bin/env bash
# 영문 문장 REPL — 한 줄에 한 문장을 입력하면 Maru 안에서 토큰화하고 커널이 판정한 뒤 학습한다.
#   $ ./repl.sh
#   alice can read report
#   no one can write report
#   (Ctrl-D 로 종료: 수용/거부 요약과 최종 상태를 출력)
set -euo pipefail
cd "$(dirname "$0")"
# External Maru runtime dependency (default /research/maru_v0.0001; override MARU_ROOT).
source tools/maru_env.sh
[[ -x "$MARU" ]] || { echo "missing external Maru runtime: $MARU"; exit 1; }
exec $MARU $FILES src/agent/repl.l
