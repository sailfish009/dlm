#!/usr/bin/env bash
# 영문 문장 REPL — 한 줄에 한 문장을 입력하면 Maru 안에서 토큰화하고 커널이 판정한 뒤 학습한다.
#   $ ./repl.sh
#   alice can read report
#   no one can write report
#   (Ctrl-D 로 종료: 수용/거부 요약과 최종 상태를 출력)
set -euo pipefail
cd "$(dirname "$0")"
MARU=runtime/maru-socket
[[ -x $MARU ]] || { echo "missing $MARU (bash tools/build_maru_socket.sh)"; exit 1; }
FILES="src/maru/boot.l src/dlm/logic.l src/maru/source/adt.l src/dlm/spatial.l src/dlm/boundary.l src/dlm/infer.l src/dlm/neg.l \
 data/lang/lexfeat_data.l src/dlm/lang/conversion.l src/dlm/lang/lexfeat.l \
 src/dlm/lang/pname.l src/dlm/lang/langdata.l src/dlm/lang/deep_sem.l data/lang/decomp_rules.l src/dlm/lang/decomp.l src/dlm/lang/fgw.l src/dlm/lang/fgrammar.l \
 src/dlm/proof.l src/dlm/deduce.l src/dlm/meta.l src/dlm/uneval.l src/dlm/audit.l \
 src/maru/source/pattern.l src/maru/source/patc.l src/maru/source/arc.l src/agent/agent.l"
exec $MARU $FILES src/agent/repl.l
