#!/usr/bin/env bash
# 0.0402 — 비결정적 실행 데모 (평가기 개조 없이, 데이터 구조 위에서)
# 0.0403: 층위별 라벨을 출력에 명시한다. 1층(symbolic.l)은 실계산, 2층(machine78)은
#         n78_stubs.l 의 상수 스텁(sq-*/p78-* 14개) 위 제어 흐름 스모크일 뿐이다.
#         → 2층 답은 커널이 계산한 것이 아니므로 증거로 인용 금지(labels=demo-stub).
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
M="${MARU:-$ROOT/maru-compiler}"
echo "NONDET-LAYERS layer1=symbolic.l labels=real-search | layer2=machine78 labels=demo-stub stubs=14 | layer3=space79 absent"
echo "== layer1 (labels=real-search) 현재 트리의 명시적 비결정 탐색 (symbolic.l, all-solutions)"
"$M" "$ROOT/src/maru/boot.l" src/color_csp.l
echo "== layer2 (labels=demo-stub) 0.0078 machine78 (branch/queue/fuel) — 제어 흐름만"
echo "   주의: sq-verify/sq-problem?/p78-library?/sq-check-countermodel 이 상수를 반환한다."
echo "        여기서 나오는 answer78 은 스텁이 제조한 값이며 탐색 증거가 아니다."
"$M" "$ROOT/src/maru/boot.l" src/n78_stubs.l src/machine78.l src/n78_allvalues.l
echo "NONDET-DEMO-OK layer1=real layer2=demo-stub layer3=absent"